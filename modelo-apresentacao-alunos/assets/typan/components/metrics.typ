// Metric components: one large figure, or a row of figures in cards. Both use (value:, label:, caption:).

#import "../core/state.typ": current-tokens
#import "../core/utils.typ": equal-height-grid, text-on-dark

// Single large metric. `on-dark: true` draws light text for dark panels; `on-dark: false` draws dark text for light backgrounds.
#let metric-tile(value: "", label: "", caption: "", on-dark: true) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()

  let val-color = if on-dark { text-on-dark(c) } else { c.accent-secondary }
  let lbl-color = if on-dark { c.accent-on-dark } else { c.text-primary }
  let caption-color = if on-dark { c.text-muted-on-dark } else { c.text-muted }

  align(center, stack(
    spacing: 0.4em,
    pad(bottom: sz.display * 0.2, text(font: f.heading, size: sz.display, weight: "bold", fill: val-color)[#value]),
    ..if label != "" { (text(font: f.body, size: sz.label, weight: "bold", fill: lbl-color)[#label],) },
    ..if caption != "" { (text(font: f.body, size: sz.small, fill: caption-color)[#caption],) },
  ))
}

// Row of metric cards with a uniform height.
#let metrics-row(metrics) = context {
  let tokens = current-tokens.get()
  let (colors: c, fonts: f, sizes: sz) = tokens

  let render(m, height) = {
    let val = m.value
    let lbl = m.at("label", default: "")
    let cap = m.at("caption", default: "")

    block(
      width: 100%,
      height: height,
      breakable: false,
      fill: c.bg-alt,
      radius: tokens.radius,
      stroke: 1pt + c.stroke-subtle,
      inset: (x: 14pt, y: 16pt),
      align(center, stack(
        spacing: 0.4em,
        pad(bottom: sz.metric * 0.2, text(font: f.heading, size: sz.metric, weight: "bold", fill: c.accent-secondary)[#val]),
        ..if lbl != "" { (text(font: f.body, size: sz.label, weight: "bold", fill: c.text-primary)[#lbl],) },
        ..if cap != "" { (text(font: f.body, size: sz.small, fill: c.text-muted)[#cap],) },
      )),
    )
  }

  equal-height-grid(metrics, render, columns: metrics.len(), gutter: tokens.spacing.gutter)
}
