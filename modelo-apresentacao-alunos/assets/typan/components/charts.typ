// Charts from data: `bar-chart` and `line-chart` take category labels and either one series of values (`values`) or several (`series`, each `(name:, values:)`), and draw them with native Typst primitives in the colors of the active theme. The value axis starts at zero and ends at a round number, with evenly spaced round ticks; several series get a legend of their names. Values must be zero or positive. `alt` describes the chart for screen readers, which cannot read a drawing: the chart then goes inside a figure of its own kind, with that alternative text and without number or caption, so the numbering of the deck's figures does not change.

#import "../core/state.typ": current-tokens

// Series in drawing order: `series` as given, or `values` as a single unnamed series.
#let normalize(values, series) = {
  assert((values == none) != (series == none), message: "give either `values` (one series) or `series` (several), not both nor neither.")
  if series != none { series } else { ((name: none, values: values),) }
}

// The chart wrapped for accessibility when it has an alternative text.
#let with-alt(chart, alt: none) = if alt == none { chart } else {
  figure(chart, alt: alt, kind: "chart", supplement: none, numbering: none, outlined: false)
}

// Colors of the series, in order: the two accents first, then the semantic colors.
#let series-colors(c) = (c.accent-primary, c.accent-secondary, c.info, c.success, c.warning, c.danger)

// Round step for about `n` intervals up to `highest`: 1, 2, 2.5 or 5 times a power of ten.
#let nice-step(highest, n) = {
  if highest <= 0 { return 1 }
  let raw = highest / n
  let mag = calc.pow(10, calc.floor(calc.log(raw, base: 10)))
  let f = raw / mag
  mag * if f <= 1 { 1 } else if f <= 2 { 2 } else if f <= 2.5 { 2.5 } else if f <= 5 { 5 } else { 10 }
}

// Tick label: whole numbers without decimals, others with up to two, which suits the round steps of the axis.
#let tick-text(v) = if calc.round(v) == v { str(int(v)) } else { str(calc.round(v, digits: 2)) }

// Value label: the value as written in the data, so that no digit is rounded away.
#let value-text(v) = str(v)

// Axes, grid, category labels and legend shared by both charts; `draw` places the data marks, given the plot geometry.
#let chart-frame(labels, all, height, y-max, ticks, draw) = context {
  let (colors: c, sizes: sz) = current-tokens.get()
  for s in all {
    assert(s.values.len() == labels.len(), message: "each series needs one value per label: " + str(labels.len()) + " labels, " + str(s.values.len()) + " values.")
    assert(s.values.all(v => v >= 0), message: "chart values must be zero or positive.")
  }
  let highest = calc.max(..all.map(s => calc.max(..s.values)))
  let step = nice-step(if y-max == auto { highest } else { y-max }, ticks)
  let limit = if y-max == auto { calc.max(step, step * calc.ceil(highest / step)) } else { y-max }
  let colors = series-colors(c)
  let label-size = sz.small * 0.9
  // The legend lists the named series; without any name there is nothing to tell apart, and no legend.
  let named = all.enumerate().filter(((i, s)) => s.at("name", default: none) != none)
  let legend = if all.len() > 1 and named.len() > 0 {
    align(right, stack(dir: ltr, spacing: 1em, ..named.map(((i, s)) => stack(dir: ltr, spacing: 0.35em,
      box(width: 0.8em, height: 0.8em, radius: 2pt, fill: colors.at(calc.rem(i, colors.len()))),
      text(size: label-size, fill: c.text-muted, s.at("name", default: none)),
    ))))
  }
  layout(size => {
    let ox = 1.2cm
    let legend-room = if legend != none { 1.6em } else { 0pt }
    let plot-w = size.width - ox
    let plot-h = height - 0.9cm - legend-room
    let y0 = legend-room + plot-h
    let mapy(v) = y0 - v / limit * plot-h
    box(width: size.width, height: height, {
      if legend != none { place(top + right, legend) }
      let n = calc.floor(limit / step + 0.001)
      for k in range(n + 1) {
        let v = k * step
        place(top + left, dx: ox, dy: mapy(v), line(length: plot-w, stroke: (if k == 0 { 0.9pt } else { 0.4pt }) + c.stroke-subtle))
        place(top + left, dy: mapy(v) - label-size * 0.6, box(width: ox - 0.25cm, align(right, text(size: label-size, fill: c.text-muted, tick-text(v)))))
      }
      let slot = plot-w / labels.len()
      for (i, l) in labels.enumerate() {
        place(top + left, dx: ox + slot * i, dy: y0 + 0.2cm, box(width: slot, align(center, text(size: label-size, fill: c.text-muted, l))))
      }
      draw(ox, slot, mapy, colors, label-size, c)
    })
  })
}

// Bar chart: one bar per label, or a group of bars per label with several series. `show-values` writes each value above its bar; `height` is the height of the whole chart; `y-max` fixes the top of the value axis and `ticks` sets about how many intervals it shows; `alt` describes it for screen readers.
#let bar-chart(labels: (), values: none, series: none, height: 7cm, y-max: auto, ticks: 4, show-values: true, alt: none) = {
  let all = normalize(values, series)
  with-alt(alt: alt, chart-frame(labels, all, height, y-max, ticks, (ox, slot, mapy, colors, label-size, c) => {
    let m = all.len()
    let group = slot * 0.7
    let bar = group / m
    for (j, s) in all.enumerate() {
      let color = colors.at(calc.rem(j, colors.len()))
      for (i, v) in s.values.enumerate() {
        let x = ox + slot * i + (slot - group) / 2 + bar * j
        let y = mapy(v)
        place(top + left, dx: x + bar * 0.08, dy: y, rect(width: bar * 0.84, height: mapy(0) - y, fill: color, radius: (top: 2pt)))
        if show-values {
          place(top + left, dx: x, dy: y - label-size * 1.5, box(width: bar, align(center, text(size: label-size, weight: "bold", fill: c.text-primary, value-text(v)))))
        }
      }
    }
  }))
}

// Line chart: one line per series across the labels, with a marker on each point. `height`, `y-max`, `ticks` and `alt` work as in bar-chart.
#let line-chart(labels: (), values: none, series: none, height: 7cm, y-max: auto, ticks: 4, alt: none) = {
  let all = normalize(values, series)
  with-alt(alt: alt, chart-frame(labels, all, height, y-max, ticks, (ox, slot, mapy, colors, label-size, c) => {
    for (j, s) in all.enumerate() {
      let color = colors.at(calc.rem(j, colors.len()))
      let pts = s.values.enumerate().map(((i, v)) => (ox + slot * (i + 0.5), mapy(v)))
      for i in range(pts.len() - 1) {
        place(top + left, line(start: pts.at(i), end: pts.at(i + 1), stroke: 2.5pt + color))
      }
      for (x, y) in pts {
        place(top + left, dx: x - 4pt, dy: y - 4pt, circle(radius: 4pt, fill: color, stroke: 1.2pt + c.bg))
      }
    }
  }))
}
