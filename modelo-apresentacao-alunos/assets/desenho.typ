// Peças para desenhar figuras em Typst nas cores da paleta da apresentação: caixa, seta, etiqueta, moldura e figura. As figuras feitas com elas acompanham a troca de paleta em apresentacao.typ.
#import "typan/core/state.typ": current-tokens

// Cores da paleta em uso, com nomes em português.
#let _cores() = {
  let c = current-tokens.get().colors
  (principal: c.accent-primary, destaque: c.accent-secondary, neutra: c.text-muted, texto: c.text-primary, texto-suave: c.text-muted, fundo: c.bg, fundo-suave: c.bg-alt, linha: c.stroke-subtle)
}

// Cores que uma peça aceita na opção `cor`.
#let _cores-das-pecas = ("principal", "destaque", "neutra")
#let _tinta(cores, cor) = {
  assert(cor in _cores-das-pecas, message: "Cor desconhecida: " + repr(cor) + ". Opções: " + _cores-das-pecas.join(", ") + ".")
  cores.at(cor)
}

// Tamanho de letra de uma peça, como fração do texto do slide; não muda quando uma peça fica dentro de outra.
#let _letra(fracao) = current-tokens.get().sizes.body * fracao
#let _letra-do-titulo = 0.8
#let _letra-do-detalhe = 0.62
#let _letra-do-rotulo = 0.55
#let _letra-da-etiqueta = 0.5
#let _letra-da-legenda = 0.6

#let _direcoes = (direita: 0deg, baixo: 90deg, esquerda: 180deg, cima: 270deg)
#let _espessura = 1.2pt

// Entrega as cores da paleta a um desenho livre: `cores-do-slide(cores => rect(fill: cores.principal))`. As cores são principal, destaque, neutra, texto, texto-suave, fundo, fundo-suave e linha.
#let cores-do-slide(desenho) = context desenho(_cores())

// Caixa com título e, se houver, uma linha de detalhe. `cor` é "principal", "destaque" ou "neutra"; `cheia` pinta o fundo com a cor; `tracejada` troca a borda por um tracejado; `largura` vale a largura da célula em que a caixa está.
#let caixa(titulo, detalhe: none, cor: "principal", cheia: false, tracejada: false, largura: 100%) = context {
  let cores = _cores()
  let tinta = _tinta(cores, cor)
  let cor-do-titulo = if cheia { cores.fundo } else { tinta }
  let cor-do-detalhe = if cheia { cores.fundo } else { cores.texto-suave }
  box(
    width: largura,
    inset: (x: 8pt, y: 9pt),
    radius: 5pt,
    fill: if cheia { tinta } else { cores.fundo-suave },
    stroke: (paint: tinta, thickness: _espessura, dash: if tracejada { "dashed" } else { none }),
    align(center, {
      set par(justify: false, leading: 0.45em, spacing: 0.5em)
      set text(hyphenate: false)
      text(size: _letra(_letra-do-titulo), weight: "bold", fill: cor-do-titulo, titulo)
      if detalhe != none {
        parbreak()
        text(size: _letra(_letra-do-detalhe), fill: cor-do-detalhe, detalhe)
      }
    }),
  )
}

// Seta desenhada. `direcao` é "direita", "esquerda", "baixo" ou "cima"; `rotulo` é um texto curto junto da seta; `tracejada` indica um caminho opcional ou de volta; `comprimento` é o tamanho da seta.
#let seta(direcao: "direita", rotulo: none, tracejada: false, comprimento: 0.9cm) = context {
  assert(direcao in _direcoes, message: "Direção desconhecida: " + repr(direcao) + ". Opções: " + _direcoes.keys().join(", ") + ".")
  let cores = _cores()
  let ponta = 7pt
  let meia-altura = 3.6pt
  let desenho = box(width: comprimento, height: 2 * meia-altura, {
    place(left + horizon, line(length: 100% - ponta, stroke: (paint: cores.texto-suave, thickness: _espessura, dash: if tracejada { "dashed" } else { none })))
    place(right + horizon, polygon(fill: cores.texto-suave, (0pt, 0pt), (ponta, meia-altura), (0pt, 2 * meia-altura)))
  })
  let girada = rotate(_direcoes.at(direcao), reflow: true, desenho)
  if rotulo == none { girada } else {
    let texto = text(size: _letra(_letra-do-rotulo), fill: cores.texto-suave, hyphenate: false, rotulo)
    if direcao in ("direita", "esquerda") { stack(dir: ttb, spacing: 4pt, align(center, texto), align(center, girada)) } else { stack(dir: ltr, spacing: 5pt, girada, align(horizon, texto)) }
  }
}

// Etiqueta em fonte de código, para nomes de documentos, arquivos e funções.
#let etiqueta(texto, cor: "destaque") = context {
  let cores = _cores()
  let tinta = _tinta(cores, cor)
  box(
    inset: (x: 4pt, y: 2.5pt),
    radius: 3pt,
    fill: color.mix((tinta, 12%), (cores.fundo, 88%)),
    stroke: 0.6pt + tinta,
    text(size: _letra(_letra-da-etiqueta), font: current-tokens.get().fonts.mono, fill: tinta.darken(10%), texto),
  )
}

// Moldura tracejada com um título, para agrupar peças, como os agentes de um time.
#let moldura(titulo, corpo, cor: "principal") = context {
  let cores = _cores()
  let tinta = _tinta(cores, cor)
  box(
    width: 100%,
    inset: 8pt,
    radius: 6pt,
    stroke: (paint: tinta, thickness: 0.9pt, dash: "dashed"),
    stack(dir: ttb, spacing: 7pt, align(center, text(size: _letra(_letra-do-detalhe), weight: "bold", fill: tinta, hyphenate: false, titulo)), corpo),
  )
}

// Figura: centraliza o desenho e, se houver, põe uma legenda embaixo. `largura` é a fração da largura disponível que a figura ocupa; `tamanho` amplia ou reduz a figura inteira, com letras e traços (120% deixa tudo 20 % maior). Uma figura mais alta do que a área em que está é reduzida até caber.
#let figura(desenho, legenda: none, largura: 100%, tamanho: 100%) = align(center, layout(area => {
  let cores = _cores()
  let fator = tamanho / 100%
  let corpo = block(width: area.width * (largura / 100%) / fator, {
    set par(justify: false)
    set text(size: _letra(1))
    desenho
    if legenda != none {
      v(6pt)
      text(size: _letra(_letra-da-legenda), fill: cores.texto-suave, legenda)
    }
  })
  let altura = measure(corpo).height
  let fator-que-cabe = calc.min(fator, area.height / altura)
  scale(fator-que-cabe * 100%, reflow: true, corpo)
}))
