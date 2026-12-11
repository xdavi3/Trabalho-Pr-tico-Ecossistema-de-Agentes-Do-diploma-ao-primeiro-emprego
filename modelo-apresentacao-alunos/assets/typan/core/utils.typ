// Helpers shared by layouts and components.

#import "contrast.typ": readable-on

// The dark surface: `dark` and every stop of the gradient, so that text on a panel is checked against its worst point.
#let dark-surfaces(c) = if "gradient" in c { (c.dark, ..c.gradient.stops().map(s => s.first())) } else { (c.dark,) }

// Colors of text on the `dark` surface (covers, section openers, closing slides, dark panels, the footer on dark pages): the palette's `text-on-dark` and `title-on-dark` when it defines them, otherwise black or white, whichever reads best. `text-muted-on-dark` is the secondary text color, derived by the token resolution unless the palette defines it.
#let text-on-dark(c) = c.at("text-on-dark", default: readable-on(c.dark))
#let title-on-dark(c) = c.at("title-on-dark", default: text-on-dark(c))

// Joins metadata (authors, institution, date...) with a separator, skipping `none`, "" and []. Returns `none` when nothing is left, so the caller can omit the whole line.
#let join-meta(..parts, sep: " · ") = {
  let vals = parts.pos().filter(p => p != none and p != "" and p != [])
  if vals.len() == 0 { none } else { vals.map(v => [#v]).join(sep) }
}

#let kinds = ("accent", "info", "success", "warning", "danger", "neutral")

// Theme color for a `kind`: "accent" is `accent-primary`, "info"/"success"/"warning"/"danger" are the semantic colors and "neutral" is `neutral` (default `text-muted`). Any other value stops compilation with the list of valid kinds.
#let kind-color(c, kind, neutral: auto) = {
  if kind == "accent" {
    c.accent-primary
  } else if kind in ("info", "success", "warning", "danger") {
    c.at(kind)
  } else if kind == "neutral" {
    if neutral == auto { c.text-muted } else { neutral }
  } else {
    panic("Unknown kind: " + repr(kind) + ". Valid options: " + kinds.join(", ") + ".")
  }
}

// Body background of titled-block: 10% of the bar color over the page background.
#let block-tint(bar, bg) = color.mix((bar, 10%), (bg, 90%))

// Grid of cards with a uniform height per row. `render(item, height)` returns a card of the given height (`auto` while measuring); each row is measured at the real column width and redrawn with its tallest height.
#let equal-height-grid(items, render, columns: 2, gutter: 1cm, row-gutter: auto) = layout(size => {
  let rg = if row-gutter == auto { gutter } else { row-gutter }
  let col-w = (size.width - gutter * (columns - 1)) / columns
  let cells = ()
  for row in items.chunks(columns) {
    let h = calc.max(..row.map(it => measure(block(width: col-w, render(it, auto))).height))
    cells += row.map(it => render(it, h))
    cells += (none,) * (columns - row.len())
  }
  grid(columns: (col-w,) * columns, column-gutter: gutter, row-gutter: rg, ..cells)
})

// Default table look: the first row is a header on `dark`, the other rows alternate `bg-alt` and transparent, separated by thin lines. Arguments given to `table(...)` still take precedence.
#let table-style(tokens, body) = {
  let c = tokens.colors
  let sz = tokens.sizes

  set table(
    stroke: (x, y) => (bottom: 0.6pt + c.stroke-subtle),
    inset: (x: 10pt, y: 7pt),
    fill: (x, y) => if y == 0 { c.dark } else if calc.even(y) { c.bg-alt } else { none },
  )
  show table: set text(size: sz.small)
  show table.cell.where(y: 0): set text(fill: text-on-dark(c), weight: "bold")

  body
}

// Icon whose edges are pinned to cap height and baseline, so that a symbol from a font with larger metrics does not push its line down.
#let inline-icon(icon) = text(top-edge: 0.7em, bottom-edge: 0em, icon)
