// Shared implementation of the layouts, parameterized by a `look` dictionary that holds only what differs between layouts. A layout binds these functions to its look with `.with(look)` and writes by hand only what has its own composition (usually title-slide and section-slide).
//
// Structure of `look`:
// - margin: multipliers of the margin tokens, (x:, top:, bottom:); `bottom: auto` uses `footer-clearance`.
// - kicker: (size: size token name, fill: color token name, tracking:, gap: space below).
// - title: (fill: color token name, rule: "bar" | "line" | "band" | none, rule-gap: space before the rule, after: space after the header). With "band", the title and the kicker sit in a full-width `dark` band at the top of the page, `band-height` tall; the top margin is measured from the bottom of the band.
// - focus: (fill: page background token name or none, width: text width, italic: bool).
// - footer: default footer without `inset-x`, which is derived from the side margin.
// - markers (optional): "triangle" for triangle list bullets and bold enumeration numbers in `accent-secondary`.

#import "../core/state.typ": *
#import "../core/tokens.typ": color-roles
#import "../core/contrast.typ": readable-on, contrast
#import "../core/utils.typ": table-style, text-on-dark, title-on-dark
#import "../core/i18n.typ": tr

// Document text styles. `size` overrides the body size.
#let text-styles(tokens, size: auto, body) = {
  let (colors: c, fonts: f, sizes: sz) = tokens
  set text(
    font: f.body,
    size: if size == auto { sz.body } else { size },
    fill: c.text-primary,
    variations: f.at("variations", default: (:)),
  )
  show heading: set text(font: f.heading, fill: c.text-primary)
  show raw: set text(font: f.mono)
  show math.equation: set text(font: f.math) if "math" in f
  show raw.where(block: true): set text(size: sz.small)
  // Academic conventions: table captions above the table, smaller captions and footnotes, links in the primary accent.
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: sz.small, fill: c.text-muted)
  show footnote.entry: set text(size: sz.small)
  show link: set text(fill: c.accent-primary)
  show: table-style.with(tokens)
  // Thematic break: a thin rule across the text width.
  show divider: block(above: 0.9em, below: 0.9em, line(length: 100%, stroke: 0.6pt + c.stroke-subtle))
  body
}

// Background of the navigation bar, a separate strip above the title band: `dark` deepened with 35% black, or, when `dark` is a light surface (light mode), with 10% black, so that the bar stays light and its dimmed text keeps its contrast.
#let nav-bar-color(c) = if oklch(c.dark).components().at(0) > 60% { color.mix((c.dark, 90%), (black, 10%)) } else { color.mix((c.dark, 65%), (black, 35%)) }

// Text and dots of the sections that are not current: the bar's readable text color, mixed with the bar at the lowest share (from 50%) that still keeps 3.2:1 against it.
#let nav-dim-color(c) = {
  let bar = nav-bar-color(c)
  let ink = readable-on(bar)
  let shares = (50%, 60%, 70%, 80%, 90%, 100%)
  shares.map(s => color.mix((ink, s), (bar, 100% - s))).find(m => contrast(m, bar) >= 3.2)
}

// Height of the navigation bar drawn above the title band when the deck enables the `navigation` option of a layout that offers it.
#let nav-height = 0.95cm

// `look` with the deck's layout options applied: `navigation: true` puts the navigation bar above the title band, which grows by `nav-height`.
#let with-options(look, options) = {
  let look = look
  if options.at("navigation", default: false) {
    look.title.band-height += nav-height
    look.insert("nav", true)
  }
  look
}

// Top margin of a layout: the margin itself plus the title band, when there is one.
#let top-margin(look, tokens) = {
  let band = if look.title.rule == "band" { look.title.band-height } else { 0pt }
  tokens.spacing.margin-y * look.margin.top + band
}

#let setup(look, tokens, options: (:), body) = {
  let look = with-options(look, options)
  let (colors: c, spacing: sp) = tokens
  let m = look.margin
  set page(
    paper: "presentation-16-9",
    margin: (
      x: sp.margin-x * m.x,
      top: top-margin(look, tokens),
      bottom: if m.bottom == auto { sp.footer-clearance } else { sp.margin-y * m.bottom },
    ),
    fill: c.bg,
  )
  show: text-styles.with(tokens)
  set list(marker: text(size: 0.7em, fill: c.accent-secondary)[▶]) if look.at("markers", default: none) == "triangle"
  set enum(numbering: n => text(weight: "bold", fill: c.accent-secondary)[#n.]) if look.at("markers", default: none) == "triangle"
  body
}

#let footer-spec(look, tokens) = (inset-x: tokens.spacing.margin-x * look.margin.x) + look.footer

// Height a banner takes at the bottom of a cover, plate included, plus the gap above it; covers centered vertically keep this much room free at the bottom when there is a banner.
#let banner-room = 1.1in

// The cover logo at the banner's height: an image passed without a height of its own is shown 0.55in tall, while an image with an explicit height, or a logo that is not an image, keeps its own size.
#let sized-logo(logo) = {
  set image(height: 0.55in)
  logo
}

// Places the deck banner on a cover, at the layout's `spot` (align:, dx:, dy:, plate:) and a fixed height; with `plate: true` it sits on a plate in `bg`, so that a logo drawn for white paper stays legible on a dark cover. Must be called inside `context`, right after `open-slide`.
#let place-banner(spot, banner) = {
  if banner == none { return }
  let c = current-tokens.get().colors
  let logo-box = {
    set image(height: 0.55in)
    box(height: 0.55in, banner)
  }
  place(spot.align, dx: spot.dx, dy: spot.dy,
    if spot.plate { box(fill: c.bg, radius: 6pt, inset: (x: 12pt, y: 8pt), logo-box) } else { logo-box })
}

// Navigation bar, after the mini-frames of LaTeX Beamer: one column per section, with its title and one dot per counted slide in it. The current section is in full color and the others are dimmed; the dot of the current slide is filled. Sections come from the <deck-section> markers left by section-slide; slides before the first section have no dot. Must be called inside `context`.
#let nav-bar(tokens, x) = {
  let (colors: c, fonts: f, sizes: sz) = tokens
  let bar = nav-bar-color(c)
  let ink = readable-on(bar)
  let dim = nav-dim-color(c)
  let here-page = here().page()
  let sections = query(<deck-section>)
  let slide-pages = query(<slide-start>).filter(m => m.value.counted).map(m => m.location().page())
  let columns = sections.enumerate().map(((i, s)) => {
    let from = s.location().page()
    let to = if i + 1 < sections.len() { sections.at(i + 1).location().page() } else { calc.inf }
    let active = here-page >= from and here-page < to
    let tone = if active { ink } else { dim }
    stack(
      spacing: 3pt,
      text(font: f.body, size: sz.footer, weight: if active { "bold" } else { "regular" }, fill: tone)[#s.value.title],
      stack(dir: ltr, spacing: 2.5pt, ..slide-pages.filter(p => p > from and p < to).map(p => circle(radius: 2.8pt, fill: if p == here-page { ink } else { none }, stroke: 0.6pt + tone))),
    )
  })
  block(width: page.width, height: nav-height, fill: bar, inset: (x: x), clip: true, align(horizon, stack(dir: ltr, spacing: 1.4em, ..columns)))
}

// Title band across the top of the page: title with the kicker below it as a subtitle. Takes no vertical space, since the top margin already leaves room for it. Must be called inside `context`.
#let title-band(look, title, kicker) = {
  let tokens = current-tokens.get()
  let (colors: c, fonts: f, sizes: sz) = tokens
  let look = with-options(look, layout-options.get())
  let nav = look.at("nav", default: false)
  let x = tokens.spacing.margin-x * look.margin.x
  let ink = text-on-dark(c)
  let band-height = look.title.band-height - if nav { nav-height } else { 0pt }
  // The title keeps the h1 size when it fits the band; a longer title steps down in size until the title and the kicker fit inside the band, with a small vertical padding.
  let content(scale) = stack(
    spacing: 0.35em,
    text(font: f.heading, size: sz.h1 * scale, weight: "bold", fill: ink)[#title],
    ..if kicker != none { (text(font: f.body, size: sz.small, fill: c.text-muted-on-dark)[#kicker],) },
  )
  let scale = (1, 0.9, 0.8, 0.72, 0.65, 0.6).find(k => measure(content(k), width: page.width - 2 * x).height <= band-height - 0.4cm)
  place(top + left, dx: -x, dy: -top-margin(look, tokens), stack(
    if nav { nav-bar(tokens, x) },
    block(
      width: page.width,
      height: band-height,
      fill: c.dark,
      inset: (x: x),
      align(horizon, content(if scale == none { 0.6 } else { scale })),
    ),
  ))
}

// Kicker, title and rule of a content slide. Must be called inside `context`.
#let slide-header(look, title, kicker) = {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()
  let k = look.kicker
  let t = look.title
  if t.rule == "band" {
    if title != none or kicker != none { return title-band(look, if title == none { "" } else { title }, kicker) }
    // A slide with neither title nor kicker has no band, as a Beamer frame without a title: only the navigation bar, when the deck has one, and the body moves up into the band's place.
    let tokens = current-tokens.get()
    let look = with-options(look, layout-options.get())
    let nav = look.at("nav", default: false)
    let x = tokens.spacing.margin-x * look.margin.x
    return [
      #if nav { place(top + left, dx: -x, dy: -top-margin(look, tokens), nav-bar(tokens, x)) }
      #v(-(look.title.band-height - if nav { nav-height } else { 0pt }))
    ]
  }
  [
    #if kicker != none [
      #text(font: f.body, size: sz.at(k.size), fill: c.at(k.fill), weight: "bold", tracking: k.tracking)[#upper(kicker)]
      #v(k.gap)
    ]
    #if title != none [
      #text(font: f.heading, size: sz.h1, weight: "bold", fill: c.at(t.fill))[#title]
      #if t.rule == "bar" [
        #v(t.rule-gap)
        #rect(width: 2.5cm, height: 3.5pt, fill: c.accent-secondary)
      ] else if t.rule == "line" [
        #v(t.rule-gap)
        #line(length: 100%, stroke: 0.6pt + c.stroke-subtle)
      ]
      #v(t.after)
    ]
  ]
}

#let slide(look, title: none, kicker: none, body) = context {
  open-slide()
  slide-header(look, title, kicker)
  body
}

#let focus-slide(look, body, attribution: none) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()
  let focus = look.focus

  set page(fill: c.at(focus.fill)) if focus.fill != none
  open-slide()

  align(center + horizon)[
    #box(width: focus.width)[
      #text(font: f.heading, size: sz.title, style: if focus.italic { "italic" } else { "normal" }, weight: "bold", fill: c.accent-primary)[#body]
      #if attribution != none [
        #v(0.6em)
        #text(font: f.body, size: sz.small, style: "normal", fill: c.text-muted)[— #attribution]
      ]
    ]
  ]
}

// Content of a closing slide on a dark background: title, rule, contact lines and an optional QR code beside them. Must be called inside `context`.
#let closing-content(title, contact, qr) = {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()
  grid(
    columns: (1fr,) + (if qr != none { (auto,) } else { () }),
    column-gutter: 2.5em,
    align: horizon,
    [
      #text(font: f.heading, size: sz.title, weight: "bold", fill: title-on-dark(c))[#title]
      #v(0.6em)
      #line(length: 30%, stroke: 1.5pt + c.accent-on-dark)
      #v(0.8em)
      #stack(spacing: 0.6em, ..contact.map(item => text(font: f.body, size: sz.small, fill: c.text-muted-on-dark)[#item]))
    ],
    ..(if qr != none { (qr,) } else { () })
  )
}

#let closing-slide(title: "Thank you", contact: (), qr: none) = context {
  set page(fill: current-tokens.get().colors.dark)
  open-slide(counted: false)
  align(horizon, closing-content(title, contact, qr))
}

// Agenda as a content slide; `items` holds (number, text) pairs. `dark-side` is accepted for a uniform signature and has no effect here.
#let agenda-slide(look, title: "Agenda", items: (), dark-side: "left") = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()
  slide(look, title: title)[
    #grid(
      columns: (auto, 1fr),
      column-gutter: 1.2em,
      row-gutter: 0.9em,
      ..items.map(((n, t)) => (
        text(font: f.heading, size: sz.h2, weight: "bold", fill: c.accent-secondary)[#n],
        align(horizon, text(size: sz.body)[#t]),
      )).flatten()
    )
  ]
}

// Two panels in a grid. `ratio` holds the column widths; the side named by `dark-side` becomes a rounded dark panel with light text, for content that expects a dark background.
#let split-slide(look, title: none, kicker: none, ratio: (60%, 40%), dark-side: "right", left-body: [], right-body: []) = context {
  let tokens = current-tokens.get()
  let (colors: c) = tokens
  let dark-panel(body) = block(width: 100%, fill: c.dark, radius: tokens.radius, inset: 18pt)[#set text(fill: text-on-dark(c)); #body]
  let (l, r) = if dark-side == "left" { (dark-panel(left-body), right-body) } else { (left-body, dark-panel(right-body)) }
  slide(look, title: title, kicker: kicker)[
    #grid(columns: ratio, column-gutter: 1.5cm, l, r)
  ]
}

// Swatches of the active palette's color tokens.
#let tokens-guide-slide(look, title: "Design tokens · active palette") = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()
  slide(look, title: title)[
    #grid(
      columns: (1fr,) * 3,
      column-gutter: 0.6cm,
      row-gutter: 0.35cm,
      ..color-roles.map(n => grid(
        columns: (0.9cm, 1fr),
        column-gutter: 0.3cm,
        align: horizon,
        rect(width: 0.9cm, height: 0.9cm, radius: 3pt, fill: c.at(n), stroke: 0.5pt + c.stroke-subtle),
        [
          #text(font: f.mono, size: sz.small, weight: "bold")[#n] \
          #text(font: f.mono, size: sz.small, fill: c.text-muted)[#upper(c.at(n).to-hex())]
        ],
      ))
    )
  ]
}

// Header of a page that continues a breakable slide (the references slide), drawn in the page foreground since the page has no header of its own: the slide title followed by "(cont.)", in the title band for a band layout, otherwise at the kicker size in the top margin, which such a page leaves free. Page margins come from the page itself, so every layout, split included, places it right.
#let continuation-header(look, title) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()
  let m = page.margin
  let label = [#title (#tr("continued"))]
  if look.title.rule == "band" {
    place(top + left, dx: m.left, dy: m.top, title-band(look, label, none))
  } else {
    place(top + left, dx: m.left, dy: m.top * 0.4, text(font: f.body, size: sz.kicker, weight: "bold", tracking: 2pt, fill: c.accent-primary, upper(label)))
  }
}
