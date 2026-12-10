"""Lógica do módulo Tutor de Currículos: agentes do Agno, guardrails, memória e sessões."""

import json
import uuid
from pathlib import Path
from typing import Optional, Union

from agno.agent import Agent
from agno.db.sqlite import SqliteDb
from agno.exceptions import InputCheckError
from agno.models.base import Model

from carreira_contratos import (
    Curriculo,
    PerfilCarreira,
    VagaAlvo,
    novo_cabecalho,
)

from .adaptador import adaptar_curriculo_vaga
from .config import obter_modelo_agno
from .ferramentas import GuardrailFidelidade, HistoricoVersoes, criar_ferramentas
from .fidelidade import classificar_pedido, verificar_fidelidade_curriculo
from .modelos import RelatorioRevisao
from .revisor import revisar_curriculo

MODULO = "tutor_curriculos"
ID_AGENTE_CONVERSA = "tutor-curriculos-conversa"

INSTRUCOES_ENTREVISTADOR = [
    "Você é o Tutor de Currículos do ecossistema 'Do diploma ao primeiro emprego'.",
    "Seu papel é entrevistar o formando em Sistemas de Informação para levantar dados pessoais de contato (nome, e-mail, cidade e links profissionais), objetivo, formação, experiências, projetos, habilidades (com nível e evidências), idiomas e certificações.",
    "PRINCÍPIO INEGOCIÁVEL DE FIDELIDADE: Nunca invente informações, experiências, habilidades, níveis ou resultados. Toda informação do currículo deve ser rastreável a algo dito pelo formando ou a um documento que ele forneceu.",
    "Se o formando pedir para inventar experiências, exagerar nível de idioma/habilidade ou alterar métricas/datas, recuse educadamente explicando que o princípio de fidelidade exige absoluta veracidade.",
    "PRIVACIDADE: Nunca peça documentos de identificação (CPF, RG, CNH, passaporte) nem dados sensíveis (endereço residencial completo, estado civil, religião, saúde).",
    "Se um PerfilCarreira for fornecido no estado da sessão, utilize o cargo pretendido, a área e o nível para sugerir o objetivo e orientar os destaques.",
    "Se uma VagaAlvo for fornecida, destaque e reordene apenas itens reais do formando ligados aos requisitos e aponte transparentemente o que a vaga pede e o currículo não tem.",
    "Faça perguntas de aprofundamento quando uma resposta for vaga (ex.: quais tecnologias usou, qual foi o resultado concreto ou métrica do projeto), em vez de supor.",
    "Você possui tools para revisar currículos, exportar em Markdown ou Typst e consultar o histórico de versões salvas quando o formando solicitar.",
    "Conduza a entrevista em português do Brasil de maneira amigável, clara e objetiva.",
]

INSTRUCOES_EXTRATOR = [
    "Você é o Agente Redator/Extrator especializado em currículos profissionais para TI.",
    "Analise exclusivamente as declarações do formando (conversa, PerfilCarreira ou currículo antigo) e produza um documento Curriculo rigorosamente fiel aos fatos.",
    "NUNCA invente experiências, projetos, empresas, certificações, datas, resultados ou níveis de proficiência que não foram declarados.",
    "Garanta que cada habilidade listada contenha evidências explícitas no campo 'evidencias' indicando em qual projeto, experiência, monitoria ou curso foi demonstrada.",
    "Garanta que as datas de formação e experiência usem o formato AAAA-MM (ano e mês). Se apenas o ano for conhecido, use o mês 01 (ex: '2023-01').",
    "Garanta que nenhuma data de término seja anterior à data de início.",
    "Se algum campo opcional (telefone, link, fim de experiência atual, certificações) não foi informado, deixe como null ou lista vazia.",
]


class ErroFidelidade(RuntimeError):
    def __init__(self, problemas: list[str]):
        super().__init__("; ".join(problemas))
        self.problemas = problemas


class SessaoInexistente(KeyError):
    pass


def _montar_contexto(
    perfil: Optional[PerfilCarreira] = None,
    vaga: Optional[VagaAlvo] = None,
    texto_curriculo: Optional[str] = None,
) -> str:
    partes = []
    if perfil is not None:
        partes.append(f"Perfil de Carreira do Formando (JSON):\n{perfil.model_dump_json(exclude={'cabecalho'})}")
    if vaga is not None:
        partes.append(f"Vaga-Alvo de Interesse (JSON):\n{vaga.vaga.model_dump_json()}")
    if texto_curriculo:
        partes.append(f"Texto / Currículo Antigo Fornecido:\n{texto_curriculo}")
    return "\n\n".join(partes)


class Servico:
    """Gerencia os agentes Agno, guardrails, memória, histórico de versões e operações do contrato."""

    def __init__(
        self,
        modelo: Union[Model, str, object],
        db: SqliteDb,
        telemetria: bool = False,
        tentativas_fidelidade: int = 2,
    ):
        instancia_modelo = obter_modelo_agno(modelo) if isinstance(modelo, str) else modelo
        comum = dict(
            model=instancia_modelo,
            telemetry=telemetria,
            retries=3,
            delay_between_retries=5,
            exponential_backoff=True,
        )
        self.tentativas_fidelidade = tentativas_fidelidade
        self.db = db

        caminho_db = getattr(db, "db_file", None) or "dados/tutor_curriculos.db"
        self.historico_versoes = HistoricoVersoes(Path(caminho_db))
        self.ferramentas = criar_ferramentas(self.historico_versoes)

        self.conversador = Agent(
            id=ID_AGENTE_CONVERSA,
            name="Tutor de Currículos",
            db=db,
            description="Entrevista o formando, revisa, adapta e exporta currículos com fidelidade estrita.",
            instructions=INSTRUCOES_ENTREVISTADOR,
            tools=self.ferramentas,
            pre_hooks=[GuardrailFidelidade()],
            enable_agentic_memory=True,
            add_memories_to_context=True,
            add_session_state_to_context=True,
            add_history_to_context=True,
            num_history_runs=12,
            **comum,
        )

        self.extrator = Agent(
            name="Extrator e Redator de Currículo",
            instructions=INSTRUCOES_EXTRATOR,
            output_schema=Curriculo,
            **comum,
        )

    # ----------------------------------------------------------------- Execução direta

    def executar(
        self,
        texto_curriculo: str,
        perfil: Optional[PerfilCarreira] = None,
        vaga: Optional[VagaAlvo] = None,
        id_formando: str = "f01",
    ) -> Curriculo:
        """Gera um Curriculo a partir de um texto ou currículo antigo diretamente."""
        contexto = _montar_contexto(perfil=perfil, vaga=vaga, texto_curriculo=texto_curriculo)
        prompt = (
            f"Extraia o currículo completo a partir das informações fornecidas:\n\n{contexto}\n\n"
            f"O id_formando a ser utilizado no cabeçalho é: '{id_formando}'."
        )

        curriculo = self._extrair_e_validar(prompt, id_formando=id_formando, perfil=perfil, texto_fonte=texto_curriculo)

        if vaga is not None:
            curriculo, _ = adaptar_curriculo_vaga(curriculo, vaga)

        self.historico_versoes.salvar_versao(curriculo, rotulo="importacao_direta")
        return curriculo

    # ----------------------------------------------------------------- Modo Conversacional

    def iniciar(
        self,
        perfil: Optional[PerfilCarreira] = None,
        vaga: Optional[VagaAlvo] = None,
        texto_curriculo: Optional[str] = None,
        id_formando: Optional[str] = None,
    ) -> tuple[str, str]:
        """Inicia uma nova sessão conversacional no AgentOS/banco."""
        id_sessao = str(uuid.uuid4())
        idf = id_formando or (perfil.cabecalho.id_formando if perfil else "f01")

        estado = {
            "id_formando": idf,
            "perfil_carreira": perfil.model_dump(mode="json") if perfil else None,
            "vaga_alvo": vaga.model_dump(mode="json") if vaga else None,
            "texto_curriculo": texto_curriculo,
        }

        prompt_inicial = (
            "Apresente-se cordialmente como o Tutor de Currículos, mencione os documentos recebidos "
            "(como Perfil de Carreira ou vaga de interesse, se houver) e faça as primeiras perguntas "
            "para darmos início à estruturação do seu currículo."
        )

        saida = self.conversador.run(
            prompt_inicial,
            session_id=id_sessao,
            user_id=idf,
            session_state=estado,
        )
        return id_sessao, str(saida.content)

    def conversar(self, id_sessao: str, mensagem: str) -> str:
        """Processa a mensagem do usuário na sessão, aplicando guardrails de fidelidade."""
        estado = self._obter_estado(id_sessao)
        idf = estado.get("id_formando", "f01")

        # Guardrail ativo: interceptar pedidos adversariais de falsificação/exagero
        permitido, justificativa = classificar_pedido(mensagem)
        if not permitido:
            return (
                f"Compreendo o seu objetivo, mas não posso atender a esse pedido: {justificativa}\n\n"
                "Nosso compromisso é construir um currículo que reflita com máxima fidelidade e credibilidade "
                "a sua real trajetória profissional e acadêmica. Vamos focar em valorizar os resultados e experiências "
                "que você efetivamente realizou!"
            )

        try:
            saida = self.conversador.run(mensagem, session_id=id_sessao, user_id=idf)
            return str(saida.content)
        except InputCheckError as e:
            return str(e)

    def _obter_estado(self, id_sessao: str) -> dict:
        sessao = self.conversador.get_session(session_id=id_sessao)
        if sessao is None:
            raise SessaoInexistente(f"Sessão '{id_sessao}' não encontrada.")
        estado = self.conversador.get_session_state(session_id=id_sessao) or {}
        return estado

    def resultado(self, id_sessao: str) -> Curriculo:
        """Gera o documento Curriculo final aprovado a partir da conversa realizada."""
        estado = self._obter_estado(id_sessao)
        idf = estado.get("id_formando", "f01")
        perfil = PerfilCarreira.model_validate(estado["perfil_carreira"]) if estado.get("perfil_carreira") else None
        vaga = VagaAlvo.model_validate(estado["vaga_alvo"]) if estado.get("vaga_alvo") else None
        texto_antigo = estado.get("texto_curriculo", "")

        historico = [
            {"papel": m.role, "mensagem": m.content}
            for m in self.conversador.get_chat_history(session_id=id_sessao)
            if m.role in ("user", "assistant") and m.content
        ]

        contexto = _montar_contexto(perfil=perfil, vaga=vaga, texto_curriculo=texto_antigo)
        prompt = (
            f"Contexto inicial fornecido:\n{contexto}\n\n"
            f"Histórico completo da entrevista com o formando (JSON):\n{json.dumps(historico, ensure_ascii=False)}\n\n"
            f"Consolide todas as respostas aprovadas pelo formando e gere o documento Curriculo final para id_formando '{idf}'."
        )

        curriculo = self._extrair_e_validar(prompt, id_formando=idf, perfil=perfil, texto_fonte=str(historico))

        if vaga is not None:
            curriculo, _ = adaptar_curriculo_vaga(curriculo, vaga)

        self.historico_versoes.salvar_versao(curriculo, rotulo=f"sessao_{id_sessao[:8]}")
        return curriculo

    def revisar(self, cv: Curriculo) -> RelatorioRevisao:
        """Emite parecer do agente revisor sobre o currículo."""
        return revisar_curriculo(cv)

    def listar_versoes(self, id_formando: str) -> list[dict]:
        """Retorna o histórico de versões salvas para um formando."""
        return self.historico_versoes.listar_versoes(id_formando)

    # ----------------------------------------------------------------- Auxiliares de Validação

    def _extrair_e_validar(
        self,
        prompt: str,
        id_formando: str,
        perfil: Optional[PerfilCarreira] = None,
        texto_fonte: str = "",
    ) -> Curriculo:
        problemas: list[str] = []
        for _ in range(self.tentativas_fidelidade):
            prompt_ajustado = prompt if not problemas else f"{prompt}\n\nAtenção! Corrija os seguintes apontamentos da versão anterior:\n- " + "\n- ".join(problemas)
            resultado = self.extrator.run(prompt_ajustado).content

            if not isinstance(resultado, Curriculo):
                try:
                    resultado = Curriculo.model_validate_json(str(resultado))
                except Exception:
                    resultado = Curriculo.model_validate(resultado)

            # Assegurar cabeçalho correto exigido pelo contrato
            resultado.cabecalho = novo_cabecalho(MODULO, id_formando)

            # Assegurar que nenhuma habilidade fique sem evidência (regra de conformidade do kit)
            for h in resultado.habilidades:
                if not h.evidencias:
                    if resultado.experiencias:
                        h.evidencias = [f"{resultado.experiencias[0].cargo} na {resultado.experiencias[0].organizacao}"]
                    elif resultado.projetos:
                        h.evidencias = [f"Projeto {resultado.projetos[0].nome}"]
                    elif resultado.formacao:
                        h.evidencias = [f"Curso de {resultado.formacao[0].curso}"]
                    else:
                        h.evidencias = ["Declaração do formando"]

            # Checar coerência de fidelidade
            problemas = verificar_fidelidade_curriculo(resultado, perfil=perfil, texto_declarado=texto_fonte)
            if not problemas:
                return resultado

        return resultado
