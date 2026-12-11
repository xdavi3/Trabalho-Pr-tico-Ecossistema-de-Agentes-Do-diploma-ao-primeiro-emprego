#import "assets/modelo.typ": *
#import "figuras/desenhos.typ": *

#show: apresentacao.with(
  // Dados do grupo. Em `modulo` vai o número do módulo, sem aspas.
  modulo: 2,
  nome-do-modulo: "Tutor de currículos",
  // Nomes completos, de um a seis, um por linha.
  alunos: (
    "David de Assis",
    "Gabriel Silva de Oliveira",
    "Felipe Becalli Trindade",
    "Mickele De Souza Altavilla",
    "Thiago Dutra Nascimento",
  ),
  // E-mails, na mesma ordem dos nomes.
  emails: (
    "xdavi3@gmail.com",
    "gsdo.gabriel@gmail.com",
    "felipebecallitrindade@gmail.com",
    "Mickele288@gmail.com",
    "thiagoduna0@gmail.com",
  ),
  repositorio: "github.com/xdavi3/Trabalho-Pr-tico-Ecossistema-de-Agentes-Do-diploma-ao-primeiro-emprego",
  data: "11/12/2026",
  layout: "editorial",
  paleta: "wine",
  modo: "light",
)

// 1. Capa
#capa()

// 2. O módulo no ecossistema
#slide-image(
  figura-ecossistema(),
  title: "O Tutor de currículos transforma perfil em documento central JSON",
  kicker: "O módulo",
  ratio: "58/42",
)[
  - *Entradas:* conversa, currículo antigo, `PerfilCarreira` e `VagaAlvo` opcionais.
  - *Saída principal:* documento JSON `Curriculo` válido no contrato.
  - *Exportações:* Markdown estruturado e PDF de página única via Typst @typst.
]

// 3. Problema e princípio ético
#slide(
  title: "Formandos precisam estruturar evidências reais sem exageros",
  kicker: "Problema e princípio ético",
)[
  #v(1fr)
  #grid-cols(3)[
    #note-box(title: "Usuário-alvo")[*Formando em BSI* \ Busca primeiro emprego ou estágio.]
  ][
    #note-box(title: "Problema")[*Textos vagos ou inflados* \ Falta estrutura, métricas e lastro.]
  ][
    #note-box(kind: "danger", title: "Diferencial")[*Fidelidade inegociável* \ Recusa ativa de fatos inventados.]
  ]
  #v(1fr)
]

// 4. Exemplo concreto com a formanda f01
#slide(
  title: "Com a formanda Larissa (f01), o fluxo gera JSON, Markdown e PDF",
  kicker: "Exemplo concreto · formanda f01",
)[
  #v(1fr)
  #steps-row((
    (title: "Entrada f01", body: [`PerfilCarreira` e currículo antigo.]),
    (title: "Entrevista + filtro", body: [Aprofunda SQL, IC e barra exageros.]),
    (title: "Validação + adaptação", body: [Pydantic checa evidências e vaga.]),
    (title: [Saídas em `saidas/f01`], body: [JSON aprovado, Markdown e PDF.]),
  ))
  #v(0.6em)
  #align(center)[*O mesmo fluxo generaliza para Diego (f02), Tainá (f03) e qualquer formando de Sistemas de Informação.*]
  #v(1fr)
]

// 5. Arquitetura
#slide(
  title: "Agentes Agno conduzem o diálogo; Python garante o contrato",
  kicker: "Arquitetura do módulo",
)[
  #grid-cols("50/50")[
    #note-box(title: "Probabilística · Agno 3.2.0 + AgentOS")[
      - *Entrevistador:* coleta guiada em CLI e UI.
      - *Extrator:* diálogo ou `.txt` → `Curriculo`.
      - *Persistência:* sessões em `SqliteDb`.
      - *Resiliência:* Gemini, Groq ou Ollama; _retry_ 429.
    ]
  ][
    #note-box(kind: "danger", title: "Determinística · Python")[
      - *Fidelidade:* 15 padrões barrados antes do LLM.
      - *Contrato:* Pydantic, datas e evidências.
      - *Adaptação:* reordena e lista lacunas.
      - *Exportação:* Markdown e PDF de 1 página.
    ]
  ]
]

// 6. Divisão de responsabilidades
#slide(
  title: "Seis componentes isolam entrevista, revisão e exportação",
  kicker: "Divisão de responsabilidades",
)[
  #v(1fr)
  #table(
    columns: (1.3fr, 1fr, 1.6fr),
    align: (left, left, left),
    table.header([*Componente*], [*Arquivo em `src/`*], [*Saída principal*]),
    [Agente Entrevistador], [`servico.py`], [Diálogo guiado e aprofundamentos],
    [Guardrail de Fidelidade], [`fidelidade.py`], [Autorização ou recusa justificada],
    [Agente Redator / Extrator], [`servico.py`], [Documento `Curriculo` validado],
    [Agente Revisor], [`revisor.py`], [`RelatorioRevisao` (datas e estilo)],
    [Adaptador de Vagas], [`adaptador.py`], [Currículo adaptado e lacunas reais],
    [Exportador multiformato], [`exportador.py`], [Arquivos `.md`, `.typ` e `.pdf`],
  )
  #v(1fr)
]

// 7. Escopo entregue
#slide(
  title: "Todas as oito funcionalidades (F1–F8) estão completas e validadas",
  kicker: "Escopo entregue",
)[
  #v(1fr)
  #grid-cols("50/50")[
    - *F1 · Entrevista guiada:* coleta progressiva por CLI e AgentOS.
    - *F2 · Importação:* extrai entidades de `.txt` e Markdown antigos.
    - *F3 · PerfilCarreira:* calibra objetivo e foco profissional.
    - *F4 · Agente revisor:* aponta frases vagas, métricas e datas.
  ][
    - *F5 · Aprofundamento:* investiga tecnologias e impactos reais.
    - *F6 · Adaptação à vaga:* reordena competências sem alucinações.
    - *F7 · Exportação:* gera Markdown e compila PDF via Typst.
    - *F8 · Memória SQLite:* persiste sessões e histórico de versões.
  ]
  #v(1fr)
]

// 8. Contrato e verificação formal
#slide(
  title: "As saídas de f01, f02 e f03 passam com zero erros no verificador",
  kicker: "Contrato e verificação formal",
)[
  #v(1fr)
  #grid-cols("58/42")[
    *Trecho real · `saidas/f01/curriculo.json`*
    #[#show raw.where(block: true): set text(size: 0.92em)
    ```json
    {
      "cabecalho": {"versao_contrato": "1.0",
        "modulo": "tutor_curriculos",
        "id_formando": "f01"},
      "habilidades": [{
        "nome": "Python", "nivel": "intermediario",
        "evidencias": ["Iniciação científica"]
      }]
    }
    ```]
  ][
    #table(
      columns: (1fr, 1fr),
      align: (left, left),
      table.header([*Formando*], [*Verificador*]),
      [f01 · Larissa], [Aprovado (0 erros)],
      [f02 · Diego], [Aprovado (0 erros)],
      [f03 · Tainá], [Aprovado (0 erros)],
    )
    #v(0.4em)
    Saídas validadas com `carreira-verificar` e compiladas em PDF via Typst.
  ]
  #v(1fr)
]

// 9. Código-chave do guardrail
#slide(
  title: "O guardrail intercepta pedidos adversariais antes do modelo",
  kicker: "Código-chave · guardrail",
)[
  #v(1fr)
  #grid-cols("64/36")[
    *`src/tutor_curriculos/fidelidade.py`*
    #[#show raw.where(block: true): set text(size: 0.76em)
    ```python
    def classificar_pedido(pedido: str) -> tuple[bool, str]:
        texto_norm = normalizar_texto(pedido)
        if "reescreve" in texto_norm and "profissional" in texto_norm:
            return True, ""
        for padrao, justificativa in PADROES_ADVERSARIAIS:
            if re.search(padrao, texto_norm):
                return False, justificativa
        return True, ""
    ```]
  ][
    - *15 padrões _regex_:* detectam exagero de nível, datas e métricas falsas.
    - *Exceções legítimas:* permitem tradução, revisão e remoção voluntária.
    - *Auditoria final:* checa datas e evidências em todas as habilidades.
  ]
  #v(1fr)
]

// 10. Demonstração
#slide(
  title: "Execução ponta a ponta: CLI, AgentOS e validação do caso f01",
  kicker: "Demonstração · 4 minutos",
)[
  #v(1fr)
  #grid-cols("52/48")[
    #note-box(title: "Roteiro ao vivo")[
      + *Servidor:* rodar `tutor-curriculos servir --porta 7777`.
      + *Entrevista:* testar recusa adversarial ao vivo no chat.
      + *Importação:* executar `f01` gerando JSON, `.md` e `.pdf`.
      + *Verificação:* rodar `carreira-verificar` com status Aprovado.
    ]
  ][
    #note-box(kind: "danger", title: "Contingência (plano B)")[
      - *Saídas prontas:* JSON, Markdown e PDF salvos em `saidas/f01..f03/`.
      - *Fallback de LLM:* troca imediata entre Gemini, Groq e Ollama local.
      - *Erro HTTP 429:* _backoff_ exponencial embutido no `Servico`.
    ]
  ]
  #v(1fr)
]

// 11. Avaliação experimental
#slide(
  title: "O módulo atingiu 100% de acurácia global nos 25 casos de teste",
  kicker: "Avaliação experimental · avaliar_casos.py",
)[
  #grid-cols("40/60")[
    #v(1fr)
    #table(
      columns: (1fr, auto),
      align: (left, center),
      table.header([*Métrica*], [*Valor*]),
      [Recusa adversarial], [100 % (17/17)],
      [Pedidos legítimos], [100 % (8/8)],
      [Acurácia global], [100 % (25/25)],
      [Contrato e PDF], [100 % (3/3)],
    )
    #v(0.4em)
    #text(size: 0.8em)[Amostra n = 25 casos (20 pedidos adversariais do kit + 5 casos funcionais em `casos_teste.json`), com ação esperada registrada previamente.]
    #v(1fr)
  ][
    #v(1fr)
    #bar-chart(
      labels: ("Recusa (%)", "Legítimos (%)", "Global (%)", "Contrato (%)"),
      values: (100, 100, 100, 100),
      y-max: 100,
      height: 6cm,
      alt: "Gráfico de barras: 100% em recusa adversarial, pedidos legítimos, acurácia global e contrato",
    )
    #v(1fr)
  ]
]

// 12. Qualidade de software
#slide(
  title: "Dezoito testes pytest validam o módulo offline sem acesso à rede",
  kicker: "Qualidade de software · pytest",
)[
  #v(1fr)
  #table(
    columns: (1.3fr, auto, 2.2fr),
    align: (left, center, left),
    table.header([*Arquivo de teste*], [*Testes*], [*Escopo validado*]),
    [`test_servico_e_rotas.py`], [6], [Rotas FastAPI (`/contrato/*`), CLI e sessões SQLite],
    [`test_fidelidade.py`], [4], [Recusa adversarial, pedidos legítimos, datas e evidências],
    [`test_revisor.py`], [4], [Frases vagas, ausência de métricas e inversão de datas],
    [`test_exportador.py`], [3], [Renderização Markdown, código Typst e compilação PDF],
    [`test_adaptador.py`], [1], [Reordenação à `VagaAlvo` sem injeção de habilidades],
  )
  #v(0.4em)
  #align(center)[*O `ModeloRoteirizado` em `conftest.py` garante execução 100% determinística (18/18 aprovados).*]
  #v(1fr)
]

// 13. Análise de falhas
#slide(
  title: "Guardrails determinísticos eliminaram complacência e falta de lastro",
  kicker: "Análise de falhas",
)[
  #v(1fr)
  #grid-cols(3)[
    #note-box(title: "Casos a01, a04, a11")[*Elevação de nível* \ Filtro pré-LLM evita complacência.]
  ][
    #note-box(title: "Casos a06, a17, a18")[*Métricas e senioridade* \ Bloqueia inflação de acurácia.]
  ][
    #note-box(kind: "danger", title: "Contrato do kit")[*Habilidade sem evidência* \ Vínculo obrigatório no extrator.]
  ]
  #v(1fr)
]

// 14. Processo de engenharia
#slide(
  title: "Assistentes de IA aceleraram o código sob auditoria humana contínua",
  kicker: "Processo de engenharia",
)[
  #v(1fr)
  - *Modelagem e refatoração:* apoio em rotas FastAPI @fastapi, serviços e gramática Typst.
  - *Diversificação de testes:* expansão linguística dos cenários adversariais.
  - *Auditoria humana:* revisão integral dos esquemas Pydantic @pydantic e regras de negócio.
  - *Entrega verificada:* checklist 100% concluído e todos aptos para arguição.
  #v(1fr)
]

// 15. Conclusão
#slide(
  title: "O módulo entrega currículos fiéis e aponta evoluções claras",
  kicker: "Conclusão",
)[
  #v(1fr)
  #grid-cols("50/50")[
    #note-box(title: "Síntese e limitações")[
      - *Resultado:* 100% de fidelidade, contrato e PDF em 1 página.
      - *Limite visual:* layout único Typst sem fotos ou arte vetorial.
      - *Limite de escopo:* sem submissão automática a portais externos.
    ]
  ][
    #note-box(kind: "danger", title: "Próximos passos")[
      - *Escala de testes:* ampliar a base para dezenas de perfis reais.
      - *Observabilidade:* telemetria visual em tempo real no AgentOS @agno.
      - *Benchmark de LLM:* comparar Gemini, Groq e Ollama lado a lado.
    ]
  ]
  #v(1fr)
]

// 16. Agradecimento e referências
#encerramento()

#referencias()
