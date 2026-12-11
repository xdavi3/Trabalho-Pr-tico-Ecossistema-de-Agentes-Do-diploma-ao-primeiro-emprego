// Figuras da apresentação desenhadas em Typst. Elas usam as cores da paleta escolhida em apresentacao.typ e acompanham a troca de paleta. Cada figura é uma função, chamada no slide pelo nome: #figura-metodo().
#import "../assets/modelo.typ": *

// Visão geral do método: o caminho da entrada à saída, com as etapas do módulo.
#let figura-metodo() = figura(
  grid(
    columns: (1fr, auto, 1fr, auto, 1fr, auto, 1fr),
    column-gutter: 6pt,
    align: horizon,
    caixa([Entrada], detalhe: [o que o módulo recebe], cor: "neutra"),
    seta(),
    caixa([Etapa 1], detalhe: [o que o módulo faz primeiro]),
    seta(),
    caixa([Etapa 2], detalhe: [o que faz em seguida]),
    seta(),
    caixa([Saída], detalhe: [o documento JSON gerado], cor: "neutra"),
  ),
  legenda: [Troquem os textos pelas etapas do método do grupo, da entrada à saída],
  tamanho: 120%,
)

// Arquitetura: os agentes, o que eles usam e os documentos de entrada e de saída.
#let figura-arquitetura() = figura(
  grid(
    columns: (1fr, auto, 2.6fr, auto, 1fr),
    column-gutter: 6pt,
    row-gutter: 6pt,
    align: center + horizon,
    caixa([Entrada], detalhe: [documento JSON recebido], cor: "neutra"),
    seta(),
    moldura([Time de agentes], grid(
      columns: (1fr, 1fr),
      column-gutter: 6pt,
      caixa([Agente 1], detalhe: [o papel dele]),
      caixa([Agente 2], detalhe: [o papel dele]),
    )),
    seta(),
    caixa([Saída], detalhe: [documento JSON gerado], cor: "neutra"),
    [], [], seta(direcao: "baixo"), [], [],
    [], [], caixa([_Tool_], detalhe: [o que ela calcula ou consulta: #etiqueta("nome_da_funcao")], cor: "destaque"), [], [],
  ),
  legenda: [Modelo de linguagem e provedor usados pelos agentes],
)
