// Figura do ecossistema nas cores da paleta da apresentação: o fluxo de documentos entre os seis módulos do trabalho, desenhado em coordenadas absolutas (cm) numa área de 16 cm × 8,4 cm e reduzido ou ampliado para caber na área em que é posto.
#import "typan/core/state.typ": current-tokens

#let _nomes = ("Orientador de carreira", "Tutor de currículos", "Radar de vagas", "Tutor de estudos", "Preparador de entrevistas", "Mentor de integração")
#let _tipos = ("conversacional + RAG", "conversacional", "processamento", "conversacional", "conversacional", "conversacional + RAG")
#let _largura = 16cm
#let _altura = 8.4cm

// Desenho na medida original; `destaque` é o número do módulo em destaque, ou `none`.
#let _desenho(destaque) = {
  let c = current-tokens.get().colors
  let p = (primary: c.accent-primary, tint: c.bg-alt, dark: c.text-primary, muted: c.text-muted, line: c.stroke-subtle, paper: c.bg)
  let L = _largura
  let H = _altura
  let bw = 2.5cm
  let bh = 2.15cm
  let gap = (L - 4 * bw) / 3
  let col(i) = i * (bw + gap)
  let y1 = 1.55cm
  let y2 = 5.75cm
  let laranja = c.accent-secondary
  let cinza = c.text-muted

  // O módulo em destaque tem o cabeçalho e a borda na cor de destaque, com a borda mais grossa.
  let modulo(n, nome, tipo) = {
    let cor = if n == destaque { laranja } else { p.primary }
    box(width: bw, height: bh, radius: 5pt, clip: true, stroke: (if n == destaque { 2pt } else { 0.9pt }) + cor, fill: p.paper, {
    block(width: 100%, height: 0.62cm, fill: cor, inset: (x: 6pt), spacing: 0pt,
      align(horizon, grid(columns: (1fr, auto),
        text(size: 7.5pt, weight: "bold", fill: p.paper)[MÓDULO #n],
        box(fill: p.paper, radius: 50%, width: 0.42cm, height: 0.42cm, align(center + horizon, text(size: 7.5pt, weight: "bold", fill: cor, str(n)))),
      )))
    block(width: 100%, height: bh - 0.62cm, fill: p.tint, inset: (x: 5pt), spacing: 0pt,
      align(center + horizon, {
        set par(justify: false, leading: 0.4em)
        text(size: 9pt, weight: "bold", fill: p.dark, hyphenate: false, nome)
        linebreak()
        v(0.1em)
        text(size: 6.8pt, style: "italic", fill: p.muted, tipo)
      }))
    })
  }

  let doc(t, cor: laranja) = box(fill: color.mix((cor, 14%), (p.paper, 86%)), stroke: 0.5pt + cor, radius: 2.5pt, inset: (x: 3pt, y: 2pt), text(size: 6pt, font: current-tokens.get().fonts.mono, fill: cor.darken(15%), t))
  let insumo(t) = box(fill: p.paper, stroke: (paint: cinza, thickness: 0.7pt, dash: "dashed"), radius: 3pt, inset: (x: 5pt, y: 3pt), text(size: 7pt, fill: cinza, t))

  let traco(a, b, cor: p.primary, tracejado: false, ponta: true) = {
    let st = (paint: cor, thickness: 1.1pt, dash: if tracejado { "dashed" } else { none }, cap: "round")
    place(top + left, line(start: a, end: b, stroke: st))
    if ponta {
      let (ax, ay) = a
      let (bx, by) = b
      let s = 0.17cm
      let w = 0.09cm
      let pts = if bx > ax { ((bx, by), (bx - s, by - w), (bx - s, by + w)) }
        else if bx < ax { ((bx, by), (bx + s, by - w), (bx + s, by + w)) }
        else if by > ay { ((bx, by), (bx - w, by - s), (bx + w, by - s)) }
        else { ((bx, by), (bx - w, by + s), (bx + w, by + s)) }
      place(top + left, polygon(fill: cor, ..pts))
    }
  }
  let em(x, y, corpo) = place(top + left, dx: x, dy: y, corpo)
  let centro(x, y, corpo) = place(top + left, dx: x, dy: y, move(dx: -50%, dy: -50%, corpo))
  let centro2(x, y, corpo) = em(x, y, layout(sz => { let m = measure(corpo); move(dx: -m.width / 2, dy: -m.height / 2, corpo) }))

  set text(hyphenate: false)
  set par(justify: false, first-line-indent: 0em)
  box(width: L, height: H, {
    let ym = y1 + bh / 2
    // Linha principal: M1 → M2 → M3 → M4.
    for i in range(4) { em(col(i), y1, modulo(i + 1, _nomes.at(i), _tipos.at(i))) }
    let rotulos = (("PerfilCarreira",), ("Curriculo",), ("Lacunas", "Curriculo"))
    for i in range(3) {
      let x0 = col(i) + bw + 0.08cm
      let x1 = col(i + 1) - 0.1cm
      traco((x0, ym), (x1, ym))
      let r = rotulos.at(i)
      centro2((x0 + x1) / 2, ym - 0.3cm - (r.len() - 1) * 0.2cm, stack(dir: ttb, spacing: 2.5pt, ..r.map(t => align(center, doc(t)))))
    }
    // Insumo do radar.
    let c3 = col(2) + bw / 2
    centro2(c3, 0.35cm, stack(dir: ltr, spacing: 4pt, insumo[conjunto de vagas do kit], doc("ConjuntoVagas", cor: cinza)))
    traco((c3, 0.62cm), (c3, y1 - 0.08cm), cor: cinza, tracejado: true)
    // Vaga escolhida: barra que distribui VagaAlvo e Curriculo para M5 e M6.
    let c5 = col(1) + bw / 2
    let c6 = col(2) + bw / 2
    let yb = 4.55cm
    traco((c3, y1 + bh + 0.06cm), (c3, yb), ponta: false)
    traco((c5, yb), (c6, yb), ponta: false)
    place(top + left, dx: c3 - 0.07cm, dy: yb - 0.07cm, circle(radius: 0.07cm, fill: p.primary))
    traco((c5, yb), (c5, y2 - 0.08cm))
    traco((c6, yb), (c6, y2 - 0.08cm))
    centro2((c5 + c6) / 2, yb - 0.32cm, stack(dir: ltr, spacing: 3pt, doc("VagaAlvo"), doc("Curriculo")))
    centro2((c5 + c6) / 2, yb + 0.32cm, text(size: 6.8pt, style: "italic", fill: p.muted)[vaga escolhida no ranking e currículo])
    em(col(1), y2, modulo(5, _nomes.at(4), _tipos.at(4)))
    em(col(2), y2, modulo(6, _nomes.at(5), _tipos.at(5)))
    // Insumo do mentor.
    let ym2 = y2 + bh / 2
    let xi = col(3) + bw / 2
    centro2(xi, ym2, insumo[documentos da empresa \ fictícia (Vértice)])
    traco((col(3) + 0.05cm, ym2), (col(2) + bw + 0.1cm, ym2), cor: cinza, tracejado: true)
    // Legenda.
    em(0cm, y2 + 0.05cm, block(width: 3.5cm, inset: 6pt, radius: 4pt, stroke: 0.5pt + p.line, fill: p.paper, {
      set text(size: 6.8pt)
      text(weight: "bold", size: 7.2pt, fill: p.primary)[Legenda]
      v(0.15em)
      grid(columns: (0.9cm, 1fr), row-gutter: 6pt, align: horizon,
        box(width: 0.8cm, height: 0.3cm, place(horizon, line(length: 100%, stroke: 1.1pt + p.primary))), [envio de documento],
        box(width: 0.8cm, height: 0.3cm, place(horizon, line(length: 100%, stroke: (paint: cinza, thickness: 1.1pt, dash: "dashed")))), [insumo do kit],
        doc("Nome"), [documento JSON],
      )
    }))
  })
}

// Figura do ecossistema ajustada à largura e à altura disponíveis.
#let ecossistema(destaque) = layout(area => context {
  let fator = calc.min(area.width / _largura, area.height / _altura)
  set text(size: 11pt)
  scale(fator * 100%, reflow: true, _desenho(destaque))
})
