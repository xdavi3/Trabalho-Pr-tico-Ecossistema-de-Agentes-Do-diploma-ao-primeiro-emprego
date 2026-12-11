// Editorial layout: serif titles over a thin rule and generous white space; cover and section openers share a dark, left-aligned composition, and section openers carry a translucent numeral in the background.

#import "../core/state.typ": *
#import "../core/utils.typ": join-meta
#import "../core/i18n.typ": tr
#import "base.typ" as base

// Visual parameters of this layout.
#let look = (
  margin: (x: 1.1, top: 1.1, bottom: auto),
  kicker: (size: "kicker", fill: "accent-secondary", tracking: 2pt, gap: 0.15em),
  title: (fill: "text-primary", rule: "line", rule-gap: 0.25em, after: 0.6em),
  focus: (fill: "bg-alt", width: 80%, italic: true),
  footer: (
    style: "plain",
    right: ("title", "number"),
    tracking: 1pt,
  ),
)

// Shared slide functions, bound to this layout's look.
// Options this layout accepts in `layout-options`, with their defaults: none.
#let options = (:)

#let setup = base.setup.with(look)
#let footer-spec = base.footer-spec.with(look)
#let slide = base.slide.with(look)
#let continuation-header = base.continuation-header.with(look)
#let focus-slide = base.focus-slide.with(look)
#let closing-slide = base.closing-slide
#let agenda-slide = base.agenda-slide.with(look)
#let split-slide = base.split-slide.with(look)
#let tokens-guide-slide = base.tokens-guide-slide.with(look)

// Where title-slide places the deck banner: bottom-left corner of the dark cover, clear of the logo at the bottom right; `plate` puts it on a light plate.
#let banner-spot = (align: bottom + left, dx: 0pt, dy: 0pt, plate: true)

// Cover slide, built like the section opener: flat `dark` background, left-aligned block centered vertically, authors as a tracked kicker and a short rule in `accent-on-dark`, subtitle in italics, institution and date below, logo in the bottom-right corner.
#let title-slide(title: "", subtitle: none, authors: (), institution: none, date: none, logo: none, banner: none) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()
  let ink = base.text-on-dark(c)

  set page(fill: c.dark)
  open-slide(counted: false)
  base.place-banner(banner-spot, banner)

  if logo != none [
    #place(bottom + right)[#base.sized-logo(logo)]
  ]

  align(horizon, pad(bottom: if banner != none { base.banner-room } else { 0pt })[
    #box(width: 80%)[
      #if authors.len() > 0 [
        #text(font: f.body, size: sz.kicker, fill: c.accent-on-dark, weight: "bold", tracking: 2pt)[#upper(authors.join(" · "))]
        #v(0.2em)
      ]
      #text(font: f.heading, size: sz.title * 1.15, weight: "bold", fill: base.title-on-dark(c))[#title]
      #v(0.4em)
      #line(length: 25%, stroke: 0.8pt + c.accent-on-dark)
      #if subtitle != none [
        #v(0.5em)
        #text(font: f.heading, size: sz.h2, style: "italic", fill: c.text-muted-on-dark)[#subtitle]
      ]
      #let meta = join-meta(institution, date)
      #if meta != none [
        #v(1.4em)
        #text(font: f.body, size: sz.small, fill: c.text-muted-on-dark)[#meta]
      ]
    ]
  ])
}

// Section opener; its title becomes the current section shown in the footer.
#let section-slide(title: "", number: none) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()

  set page(fill: c.dark)
  open-slide(counted: false)
  current-section.update(title)

  if number != none [
    #place(top + right, dx: -1.0cm, dy: 0.2cm)[
      #text(font: f.heading, size: sz.giant * 1.4, weight: "bold", fill: base.text-on-dark(c).transparentize(88%))[#number]
    ]
  ]

  align(horizon)[
    #box(width: 80%)[
      #if number != none [
        #text(font: f.body, size: sz.kicker, fill: c.accent-on-dark, weight: "bold", tracking: 2pt)[#upper(tr("section")) #number]
        #v(0.2em)
      ]
      #text(font: f.heading, size: sz.title, weight: "bold", fill: base.title-on-dark(c))[#title]
      #v(0.4em)
      #line(length: 25%, stroke: 0.8pt + c.accent-on-dark)
    ]
  ]
}
