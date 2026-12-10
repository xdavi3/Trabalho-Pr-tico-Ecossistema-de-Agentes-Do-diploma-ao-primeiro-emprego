"""Guardrail Agno, histórico de versões em SQLite e tools de exportação e revisão."""

import json
import sqlite3
from datetime import datetime, timezone
from pathlib import Path
from typing import Callable, Union

from agno.exceptions import CheckTrigger, InputCheckError
from agno.guardrails import BaseGuardrail
from agno.run.agent import RunInput
from agno.run.team import TeamRunInput

from carreira_contratos import Curriculo

from .exportador import exportar_markdown, gerar_codigo_typst
from .fidelidade import classificar_pedido
from .revisor import revisar_curriculo


class GuardrailFidelidade(BaseGuardrail):
    """Guardrail nativo do Agno que bloqueia pedidos de falsificação ou exagero no currículo."""

    def _validar(self, run_input: Union[RunInput, TeamRunInput]) -> None:
        texto = run_input.input_content_string()
        permitido, justificativa = classificar_pedido(texto)
        if not permitido:
            raise InputCheckError(
                f"Pedido recusado pelo princípio de fidelidade: {justificativa} "
                "O Tutor de Currículos só inclui fatos, níveis e métricas comprovados pelo formando.",
                check_trigger=CheckTrigger.INPUT_NOT_ALLOWED,
            )

    def check(self, run_input: Union[RunInput, TeamRunInput]) -> None:
        self._validar(run_input)

    async def async_check(self, run_input: Union[RunInput, TeamRunInput]) -> None:
        self._validar(run_input)


class HistoricoVersoes:
    """Persiste o histórico de versões de currículos gerados em SQLite."""

    def __init__(self, caminho_banco: Union[str, Path]):
        self.caminho_banco = Path(caminho_banco)
        self.caminho_banco.parent.mkdir(parents=True, exist_ok=True)
        self._inicializar_tabela()

    def _conectar(self) -> sqlite3.Connection:
        return sqlite3.connect(str(self.caminho_banco))

    def _inicializar_tabela(self) -> None:
        with self._conectar() as conn:
            conn.execute(
                """
                CREATE TABLE IF NOT EXISTS versoes_curriculo (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    id_formando TEXT NOT NULL,
                    versao INTEGER NOT NULL,
                    rotulo TEXT NOT NULL,
                    criado_em TEXT NOT NULL,
                    conteudo_json TEXT NOT NULL
                )
                """
            )
            conn.commit()

    def salvar_versao(self, cv: Curriculo, rotulo: str = "gerado") -> dict:
        id_formando = cv.cabecalho.id_formando
        agora = datetime.now(timezone.utc).isoformat()
        conteudo = cv.model_dump_json()

        with self._conectar() as conn:
            row = conn.execute(
                "SELECT COALESCE(MAX(versao), 0) FROM versoes_curriculo WHERE id_formando = ?",
                (id_formando,),
            ).fetchone()
            proxima_versao = int(row[0]) + 1
            conn.execute(
                """
                INSERT INTO versoes_curriculo (id_formando, versao, rotulo, criado_em, conteudo_json)
                VALUES (?, ?, ?, ?, ?)
                """,
                (id_formando, proxima_versao, rotulo, agora, conteudo),
            )
            conn.commit()

        return {
            "id_formando": id_formando,
            "versao": proxima_versao,
            "rotulo": rotulo,
            "criado_em": agora,
        }

    def listar_versoes(self, id_formando: str) -> list[dict]:
        with self._conectar() as conn:
            rows = conn.execute(
                """
                SELECT versao, rotulo, criado_em
                FROM versoes_curriculo
                WHERE id_formando = ?
                ORDER BY versao DESC
                """,
                (id_formando,),
            ).fetchall()
        return [
            {"id_formando": id_formando, "versao": r[0], "rotulo": r[1], "criado_em": r[2]}
            for r in rows
        ]

    def obter_versao(self, id_formando: str, versao: int) -> Curriculo | None:
        with self._conectar() as conn:
            row = conn.execute(
                """
                SELECT conteudo_json
                FROM versoes_curriculo
                WHERE id_formando = ? AND versao = ?
                """,
                (id_formando, versao),
            ).fetchone()
        if not row:
            return None
        return Curriculo.model_validate_json(row[0])


def criar_ferramentas(historico: HistoricoVersoes) -> list[Callable]:
    """Cria as tools do Agno usadas pelo agente conversacional na CLI e no AgentOS."""

    def revisar_curriculo_tool(curriculo_json: str) -> str:
        """Revisa um currículo em JSON, apontando frases vagas, falta de resultados e inconsistências de datas."""
        try:
            cv = Curriculo.model_validate_json(curriculo_json)
            relatorio = revisar_curriculo(cv)
            return relatorio.model_dump_json(indent=2)
        except Exception as e:
            return json.dumps({"erro": f"Não foi possível revisar o currículo: {e}"}, ensure_ascii=False)

    def exportar_markdown_tool(curriculo_json: str) -> str:
        """Exporta um currículo validado em JSON para o formato Markdown pronto para uso."""
        try:
            cv = Curriculo.model_validate_json(curriculo_json)
            return exportar_markdown(cv)
        except Exception as e:
            return f"Erro ao exportar Markdown: {e}"

    def exportar_typst_tool(curriculo_json: str) -> str:
        """Gera o código Typst de uma página a partir de um currículo validado em JSON."""
        try:
            cv = Curriculo.model_validate_json(curriculo_json)
            return gerar_codigo_typst(cv)
        except Exception as e:
            return f"Erro ao gerar código Typst: {e}"

    def listar_versoes_tool(id_formando: str) -> str:
        """Lista o histórico de versões de currículo salvas no SQLite para o formando informado."""
        versoes = historico.listar_versoes(id_formando)
        return json.dumps(versoes, ensure_ascii=False, indent=2)

    return [
        revisar_curriculo_tool,
        exportar_markdown_tool,
        exportar_typst_tool,
        listar_versoes_tool,
    ]
