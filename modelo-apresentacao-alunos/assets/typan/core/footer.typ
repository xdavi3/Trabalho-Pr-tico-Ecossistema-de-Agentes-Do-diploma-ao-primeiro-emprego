// Deck footer, drawn in the page foreground at a fixed distance from the bottom edge, identical in every layout.

#import "state.typ": *
#import "contrast.typ": readable-on
#import "utils.typ": join-meta, text-on-dark

#let footer-styles = ("plain", "rule", "band", "segments")
#let footer-keys = ("style", "left", "center", "right", "inset-x", "font", "size", "tracking")
#let footer-fields = ("section", "title", "number", "author", "institution", "date")

// Merges a layout's default footer with the deck's `footer` argument, checking styles, keys and fields:
// - auto or "auto": the layout default
// - none or "none": no footer
// - a style name ("plain", "rule", "band", "segments"): the layout default with that style
// - a dictionary: the layout default with the given keys replaced
#let resolve-footer(layout-spec, user) = {
  if user == auto or user == "auto" { return layout-spec }
  if user == none or user == "none" { return none }

  let override = if type(user) == str { (style: user) } else if type(user) == dictionary { user } else {
    panic("footer must be auto, none, a style name or a dictionary; got " + str(type(user)) + ".")
  }
  for k in override.keys() {
    if k not in footer-keys {
      panic("Unknown footer key: " + repr(k) + ". Valid options: " + footer-keys.join(", ") + ".")
    }
  }

  let spec = layout-spec + override
  let style = spec.at("style", default: "plain")
  if style not in footer-styles {
    panic("Unknown footer style: " + repr(style) + ". Valid options: " + footer-styles.join(", ") + " (or none).")
  }
  for position in ("left", "center", "right") {
    for field in spec.at(position, default: ()) {
      if type(field) == str and field not in footer-fields {
        panic("Unknown footer field: " + repr(field) + ". Valid options: " + footer-fields.join(", ") + ".")
      }
    }
  }
  spec
}

// Content of one footer field; anything that is not a field name is shown as is. Must be called inside `context`.
#let footer-field(name) = {
  if type(name) != str {
    name
  } else if name == "section" {
    current-section.get()
  } else if name == "title" {
    let meta = doc-meta.get()
    if meta.short-title != none { meta.short-title } else { meta.title }
  } else if name == "number" {
    box(slide-number())
  } else if name == "author" {
    let a = doc-meta.get().author-names
    if a.len() > 0 { a.join(", ") } else { none }
  } else if name == "institution" {
    doc-meta.get().institution-plain
  } else if name == "date" {
    doc-meta.get().date
  }
}

// Fields of one position joined by " · ", with empty fields left out.
#let footer-group(fields) = join-meta(..fields.map(footer-field), sep: "  ·  ")

// Marker data of the slide on the current page: the slide that starts here, or the breakable slide this page continues; `none` on an overflow page.
#let slide-info() = {
  let current = here().page()
  let starts = query(<slide-start>)
  let own = starts.filter(m => m.location().page() == current)
  if own.len() > 0 { return own.first().value }
  // A page without a marker continues the slide before it; it takes that slide's footer only when the slide is breakable (the references slide), since elsewhere it is overflow.
  let before = starts.filter(m => m.location().page() < current)
  if before.len() == 0 { return none }
  let origin = before.last()
  if origin.location().page() in query(<slide-breakable>).map(m => m.location().page()) { origin.value } else { none }
}

// Draws the footer of the current page from a resolved `spec` (or nothing when `spec` is none or the slide is not counted).
//
// The three positions form a grid: (1fr, auto, 1fr) keeps the center centered; without a center field, (auto, 1fr, auto) lets each side take the space it needs. Text wraps instead of overlapping. Text color follows the slide surface on each side, except in the "band" style, where it always sits on the `dark` band, and in the "segments" style, where each position is a segment with its own shade. A compact slide shows only the last right-hand field.
#let render-footer(spec) = context {
  if spec == none { return }
  let info = slide-info()
  if info == none or not info.counted { return }

  let tokens = current-tokens.get()
  let (colors: c, fonts: f, spacing: sp) = tokens
  let style = spec.at("style", default: "plain")
  let x = spec.inset-x

  let on-dark = text-on-dark(c)
  let dark-left = info.surface in ("dark", "dark-left")
  let dark-right = info.surface in ("dark", "dark-right")
  let ink(dark) = if style == "band" { on-dark } else if dark { c.text-muted-on-dark } else { c.text-muted }

  let font = if spec.at("font", default: "body") == "mono" { f.mono } else { f.body }
  // `size` is a length, or a factor of the `footer` size token.
  let styled(dark, body) = if body == none { none } else {
    text(
      font: font,
      size: {
        let s = spec.at("size", default: 1)
        if type(s) == length { s } else { tokens.sizes.footer * s }
      },
      tracking: spec.at("tracking", default: 0pt),
      fill: ink(dark),
      body,
    )
  }

  let right-fields = spec.at("right", default: ())
  if info.compact and right-fields.len() > 0 { right-fields = (right-fields.last(),) }

  let left-group = footer-group(spec.at("left", default: ()))
  let center-group = footer-group(spec.at("center", default: ()))
  let row = grid(
    columns: if center-group == none { (auto, 1fr, auto) } else { (1fr, auto, 1fr) },
    column-gutter: 1em,
    align: (left + bottom, center + bottom, right + bottom),
    styled(dark-left, left-group),
    styled(info.surface == "dark", center-group),
    styled(dark-right, footer-group(right-fields)),
  )

  if style == "segments" {
    // Three equal segments, each with its own readable text color: the palette's `footer-shades` when it defines them (Beamer's Madrid runs from `dark` mixed with 50% and 25% black to `dark`), otherwise `dark` on the left and lighter shades of it on the right.
    let shades = c.at("footer-shades", default: (c.dark, c.dark.lighten(22%), c.dark.lighten(44%)))
    let groups = (left-group, center-group, footer-group(right-fields))
    place(bottom + left, grid(
      columns: (1fr, 1fr, 1fr),
      ..range(3).map(i => block(
        width: 100%,
        height: sp.footer-band-height,
        fill: shades.at(i),
        inset: (x: 0.8em),
        align(center + horizon, if groups.at(i) != none {
          text(font: font, size: tokens.sizes.footer, tracking: spec.at("tracking", default: 0pt), fill: readable-on(shades.at(i)), groups.at(i))
        }),
      )),
    ))
  } else if style == "band" {
    place(bottom + left, block(
      width: 100%,
      height: sp.footer-band-height,
      fill: c.dark,
      inset: (x: x),
      align(horizon, row),
    ))
  } else {
    if style == "rule" {
      let rule-color = if info.surface == "dark" { on-dark.transparentize(70%) } else { c.stroke-subtle }
      place(bottom + left, dx: x, dy: -(sp.footer-offset + sp.footer-rule-gap), line(length: 100% - 2 * x, stroke: 0.6pt + rule-color))
    }
    place(bottom + left, dx: x, dy: -sp.footer-offset, block(width: 100% - 2 * x, row))
  }
}
