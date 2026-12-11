// Split layout: pages without margin, where backgrounds and panels are drawn with `place` and text content flows inside explicit insets.

#import "../core/state.typ": *
#import "../core/tokens.typ": color-roles
#import "../core/utils.typ": join-meta
#import "../core/i18n.typ": tr
#import "base.typ" as base

// Page geometry and content insets.
#let page-w = 13.333in
#let page-h = 7.5in
#let pad-x = 0.9in        // side inset of the content
#let pad-top = 0.8in      // top inset of the content
#let pad-bottom = 0.75in  // space kept free above the footer
#let panel-gap = 0.5in    // inner inset between panels

// Header and footer parameters; the other functions of this layout have their own composition.
#let look = (
  kicker: (size: "kicker", fill: "accent-secondary", tracking: 1.5pt, gap: 0.1em),
  title: (fill: "text-primary", rule: "bar", rule-gap: 0.2em, after: 0.6em),
  footer: (
    style: "plain",
    left: ("section",),
    right: ("number",),
  ),
)

#let continuation-header = base.continuation-header.with(look)

// Options this layout accepts in `layout-options`, with their defaults: none.
#let options = (:)

// The page margins are the content insets, so that text flowing onto a slide, footnotes included, stays inside them; full-bleed panels are placed with `at`.
#let setup(tokens, options: (:), body) = {
  set page(width: page-w, height: page-h, margin: (x: pad-x, top: pad-top, bottom: pad-bottom), fill: tokens.colors.bg)
  show: base.text-styles.with(tokens, size: tokens.sizes.body * 0.9)
  set footnote.entry(separator: line(length: 2in, stroke: 0.5pt + tokens.colors.stroke-subtle))
  body
}

// Places `body` in page coordinates, measured from the edges of the page rather than from the margins: the offsets undo the margins on the side named by `alignment`, and center on the whole page for `center` and `horizon`.
#let at(alignment, dx: 0pt, dy: 0pt, body) = {
  let ax = alignment.x
  let ay = alignment.y
  let off-x = if ax == left { -pad-x } else if ax == right { pad-x } else { 0pt }
  let off-y = if ay == top { -pad-top } else if ay == bottom { pad-bottom } else if ay == horizon { (pad-bottom - pad-top) / 2 } else { 0pt }
  place(alignment, dx: dx + off-x, dy: dy + off-y, body)
}

// Full-page background.
#let full-bg(fill) = at(top + left, rect(width: page-w, height: page-h, fill: fill))

// Slides declare in `open-slide` which footer corners sit on a dark panel.
#let footer-spec(tokens) = (inset-x: pad-x) + look.footer

// Content slide inside the page margins; content that does not fit flows onto an extra page.
#let slide(title: none, kicker: none, body) = context {
  open-slide()
  base.slide-header(look, title, kicker)
  body
}

// Two full-height panels, one light and one dark. `ratio` is the width of the left panel; `dark-side` ("left" | "right") picks the dark one.
#let split-slide(title: none, kicker: none, ratio: (60%, 40%), dark-side: "right", left-body: [], right-body: []) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()

  open-slide(surface: if dark-side == "left" { "dark-left" } else { "dark-right" }, compact: true)

  let w-left = page-w * (ratio.at(0) / 100%)
  let w-right = page-w - w-left
  let left-dark = dark-side == "left"

  let bg-left = if left-dark { c.dark } else { c.bg }
  let bg-right = if left-dark { c.bg } else { c.dark }
  let text-left = if left-dark { base.text-on-dark(c) } else { c.text-primary }
  let text-right = if left-dark { c.text-primary } else { base.text-on-dark(c) }

  at(top + left, rect(width: w-left, height: page-h, fill: bg-left))
  at(top + left, dx: w-left, rect(width: w-right, height: page-h, fill: bg-right))

  // The grid spans the whole page width from the top edge; its cells restore the insets.
  pad(left: -pad-x, right: -pad-x, top: -pad-top, grid(
    columns: (w-left, w-right),
    pad(left: pad-x, right: panel-gap, top: pad-top)[
      #set text(fill: text-left)
      #if kicker != none [
        #text(font: f.body, size: sz.kicker, fill: if left-dark { c.accent-on-dark } else { c.accent-secondary }, weight: "bold", tracking: 1.5pt)[#upper(kicker)]
        #v(0.1em)
      ]
      #if title != none [
        #text(font: f.heading, size: sz.h1, weight: "bold")[#title]
        #v(0.6em)
      ]
      #left-body
    ],
    pad(x: panel-gap, top: pad-top)[
      #set text(fill: text-right)
      #right-body
    ],
  ))
}

// Agenda with a gradient side panel; `items` holds (number, text) pairs listed on the light side.
#let agenda-slide(title: "Agenda", items: (), dark-side: "left") = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()

  open-slide(surface: if dark-side == "left" { "dark-left" } else { "dark-right" }, compact: dark-side != "left")

  let panel-bg = c.gradient
  let panel-w = 4.6in
  let dark-x = if dark-side == "left" { 0in } else { page-w - panel-w }
  let light-start = if dark-side == "left" { panel-w } else { 0in }

  at(top + left, dx: dark-x, rect(width: panel-w, height: page-h, fill: panel-bg))

  at(top + left, dx: dark-x + 0.6in, dy: 3.25in, box(width: 3.6in)[
    #text(font: f.heading, size: sz.title, weight: "bold", fill: base.title-on-dark(c))[#title]
  ])

  for (i, item) in items.enumerate() {
    let (n, t) = item
    let y = 1.1in + i * 1.05in

    at(top + left, dx: light-start + 0.7in, dy: y)[
      #text(font: f.heading, size: sz.h2, weight: "bold", fill: c.accent-secondary)[#n]
    ]

    at(top + left, dx: light-start + 1.6in, dy: y + 0.03in)[
      #text(font: f.body, size: sz.body, weight: "medium", fill: c.text-primary)[#t]
    ]

    if i < items.len() - 1 {
      at(top + left, dx: light-start + 0.7in, dy: y + 0.85in)[
        #line(length: 6.6in, stroke: 1pt + c.stroke-subtle)
      ]
    }
  }
}

// Where title-slide places the deck banner: top-left corner of the gradient cover, level with the logo at the top right; `plate` puts it on a light plate.
#let banner-spot = (align: top + left, dx: 0pt, dy: 0pt, plate: true)

// Cover on the palette gradient.
#let title-slide(title: "", subtitle: none, authors: (), institution: none, date: none, logo: none, banner: none) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()

  open-slide(counted: false)
  let bg = c.gradient
  let meta-color = c.text-muted-on-dark

  full-bg(bg)
  base.place-banner(banner-spot, banner)

  if logo != none {
    at(top + right, dx: -pad-x, dy: pad-top, base.sized-logo(logo))
  }

  at(top + left, dx: pad-x, dy: 2.4in, box(width: page-w - 2 * pad-x)[
    #text(font: f.heading, size: sz.title * 1.1, weight: "bold", fill: base.title-on-dark(c))[#title]
    #if subtitle != none [
      #v(0.4em)
      #text(font: f.body, size: sz.h2, fill: c.accent-on-dark)[#subtitle]
    ]
  ])

  at(top + left, dx: pad-x, dy: 6.5in, line(length: 3.0in, stroke: 1.5pt + c.accent-on-dark))
  at(top + left, dx: pad-x, dy: 6.65in, box(width: 8in)[
    #text(font: f.body, size: sz.small, fill: meta-color)[#join-meta(..authors, institution)]
  ])
  if date != none {
    at(top + right, dx: -pad-x, dy: 6.65in, text(font: f.body, size: sz.small, fill: meta-color)[#date])
  }
}

// Section opener: title on a dark panel, number on the light side; the title becomes the current section.
#let section-slide(title: "", number: none) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()

  open-slide(counted: false)
  current-section.update(title)

  let panel-w = 8.5in

  at(top + left, rect(width: panel-w, height: page-h, fill: c.dark))

  at(left + horizon, dx: 0.8in, box(width: panel-w - 1.6in)[
    #text(font: f.heading, size: sz.title, weight: "bold", fill: base.title-on-dark(c))[#title]
  ])

  if number != none {
    at(left + horizon, dx: panel-w, box(width: page-w - panel-w, align(center)[
      #text(font: f.body, size: sz.giant, fill: c.accent-secondary, weight: "bold", tracking: 2pt)[#number]
    ]))
  }
}

// Closing slide on `dark`, with the same side insets as the other slides.
#let closing-slide(title: "Thank you", contact: (), qr: none) = context {
  open-slide(counted: false)
  full-bg(current-tokens.get().colors.dark)
  at(top + left, dx: pad-x, box(width: page-w - 2 * pad-x, height: page-h, align(horizon, base.closing-content(title, contact, qr))))
}

// Highlighted sentence on the palette gradient.
#let focus-slide(body, attribution: none) = context {
  let tokens = current-tokens.get()
  let (colors: c, fonts: f, sizes: sz) = tokens

  open-slide(surface: "dark")

  let bg = c.gradient
  full-bg(bg)
  at(center + horizon, box(width: page-w - 3in, align(center)[
    #text(font: f.heading, size: sz.h1, weight: "bold", fill: base.title-on-dark(c))[#body]
    #if attribution != none [
      #v(0.6em)
      #text(font: f.body, size: sz.small, fill: c.text-muted-on-dark)[— #attribution]
    ]
  ]))
}

// Swatches of the active palette's color tokens, with the role of each one.
#let tokens-guide-slide(title: "Design tokens · active palette") = context {
  let tokens = current-tokens.get()
  let (colors: c, fonts: f, sizes: sz) = tokens

  open-slide()


  at(top + left, dx: pad-x, dy: 0.6in, box(width: page-w - 2 * pad-x)[
    #text(font: f.body, size: sz.kicker, weight: "bold", fill: c.accent-secondary, tracking: 1.5pt)[#upper(title)]
    #v(0.1em)
    #text(font: f.heading, size: sz.h2, weight: "bold", fill: c.text-primary)[#tr("tokens-heading")]
  ])

  let items = color-roles.map(name => (name, c.at(name), tr("role-" + name)))

  let cols = 3
  let gap-x = 0.28in
  let gap-y = 0.18in
  let card-w = (page-w - 2 * pad-x - (cols - 1) * gap-x) / cols
  let card-h = 1.5in
  let start-y = 1.6in

  for (i, item) in items.enumerate() {
    let (name, col, desc) = item
    let x = pad-x + calc.rem(i, cols) * (card-w + gap-x)
    let y = start-y + calc.div-euclid(i, cols) * (card-h + gap-y)

    at(top + left, dx: x, dy: y, rect(
      width: card-w,
      height: card-h,
      radius: tokens.radius,
      fill: c.bg,
      stroke: 1pt + c.stroke-subtle,
      inset: 0.16in,
    )[
      #grid(
        columns: (0.55in, 1fr),
        column-gutter: 0.16in,
        rect(width: 0.55in, height: 0.55in, radius: 4pt, fill: col, stroke: 0.5pt + c.stroke-subtle),
        [
          #text(font: f.mono, size: sz.small, weight: "bold", fill: c.text-primary)[#name] \
          #text(font: f.mono, size: sz.small, fill: c.text-muted)[#upper(col.to-hex())]
        ],
      )
      #v(0.3em)
      #text(font: f.body, size: sz.small, fill: c.text-muted)[#desc]
    ])
  }
}
