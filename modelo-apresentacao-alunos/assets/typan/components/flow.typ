// Process components: numbered steps and flow blocks, in a row of cards with a uniform height.

#import "../core/state.typ": current-tokens
#import "../core/contrast.typ": readable-on
#import "../core/utils.typ": kind-color, equal-height-grid

// Numbered steps, each (title:, body:, number: auto); without `number`, steps are numbered 1, 2, 3...
#let steps-row(steps) = context {
  let tokens = current-tokens.get()
  let (colors: c, fonts: f, sizes: sz) = tokens
  let steps = steps.enumerate().map(((i, s)) => (number: str(i + 1)) + s)

  let render(s, height) = block(
    width: 100%,
    height: height,
    breakable: false,
    fill: c.bg-alt,
    stroke: 0.6pt + c.stroke-subtle,
    radius: tokens.radius,
    inset: 14pt,
  )[
    #circle(radius: 13pt, fill: c.accent-primary)[
      #set align(center + horizon)
      #text(font: f.body, fill: readable-on(c.accent-primary), weight: "bold", size: sz.small)[#s.number]
    ]
    #v(0.5em)
    #text(font: f.heading, weight: "bold", size: sz.label, fill: c.text-primary)[#s.title]
    #v(0.2em)
    #text(font: f.body, size: sz.small, fill: c.text-muted)[#s.body]
  ]

  equal-height-grid(steps, render, columns: steps.len(), gutter: 0.6cm)
}

// Flow blocks, each (title:, body:, kind: "neutral", solid: false). `kind` sets the block color, shown on the title only or, with `solid: true`, as the background of the whole block.
#let flow-row(items) = context {
  let tokens = current-tokens.get()
  let (colors: c, sizes: sz) = tokens

  let render(it, height) = {
    let is-solid = it.at("solid", default: false)
    let tone = kind-color(c, it.at("kind", default: "neutral"))
    let background = if is-solid { tone } else { c.bg-alt }
    let text-color = if is-solid { readable-on(tone) } else { c.text-primary }
    let title-color = if is-solid { readable-on(tone) } else { tone }

    block(
      width: 100%,
      height: height,
      breakable: false,
      fill: background,
      stroke: 0.6pt + c.stroke-subtle,
      radius: tokens.radius,
      inset: 14pt,
    )[
      #text(weight: "bold", size: sz.label, fill: title-color)[#it.title]
      #v(0.3em)
      #text(size: sz.small, fill: text-color)[#it.body]
    ]
  }

  equal-height-grid(items, render, columns: items.len(), gutter: 0.6cm)
}
