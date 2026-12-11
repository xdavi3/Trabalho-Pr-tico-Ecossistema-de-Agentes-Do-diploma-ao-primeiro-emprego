// Classic layout: title in the accent color over a solid bar, left-aligned cover, sections on a dark background and a band footer.

#import "../core/state.typ": *
#import "../core/i18n.typ": tr
#import "base.typ" as base

// Visual parameters of this layout.
#let look = (
  margin: (x: 1, top: 1, bottom: auto),
  kicker: (size: "kicker", fill: "accent-secondary", tracking: 1.5pt, gap: 0.1em),
  title: (fill: "accent-primary", rule: "bar", rule-gap: 0.2em, after: 0.6em),
  focus: (fill: "bg-alt", width: 85%, italic: false),
  footer: (
    style: "band",
    left: ("author", "institution"),
    center: ("section",),
    right: ("number",),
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

// Where title-slide places the deck banner: bottom-right corner of the cover, clear of the logo at the top left; `plate` puts it on a light plate.
#let banner-spot = (align: bottom + right, dx: 0pt, dy: 0pt, plate: false)

// Cover slide.
#let title-slide(title: "", subtitle: none, authors: (), institution: none, date: none, logo: none, banner: none) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()

  open-slide(counted: false)
  base.place-banner(banner-spot, banner)

  if logo != none [
    #place(top + left, dx: 0pt, dy: 0pt)[#base.sized-logo(logo)]
  ]

  align(horizon)[
    #text(font: f.heading, size: sz.title, weight: "bold", fill: c.accent-primary)[#title]
    #if subtitle != none [
      #v(0.4em)
      #text(font: f.body, size: sz.h2, fill: c.text-muted)[#subtitle]
    ]
    #v(0.8em)
    #rect(width: 3.2cm, height: 4.5pt, fill: c.accent-secondary)
    #v(1.2em)
    #if authors.len() > 0 [
      #text(font: f.body, size: sz.body, fill: c.text-primary)[#authors.join(" · ")] \
    ]
    #if institution != none [
      #v(0.2em)
      #text(font: f.body, size: sz.small, fill: c.text-muted)[#institution] \
    ]
    #if date != none [
      #v(0.2em)
      #text(font: f.body, size: sz.small, fill: c.text-muted)[#date]
    ]
  ]
}

// Section opener; its title becomes the current section shown in the footer.
#let section-slide(title: "", number: none) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()

  set page(fill: c.dark)
  open-slide(counted: false)
  current-section.update(title)

  align(horizon)[
    #if number != none [
      #text(font: f.body, size: sz.kicker, fill: c.accent-on-dark, weight: "bold", tracking: 2pt)[#upper(tr("section")) #number]
      #v(0.2em)
    ]
    #text(font: f.heading, size: sz.title, weight: "bold", fill: base.title-on-dark(c))[#title]
    #v(0.5em)
    #rect(width: 2.6cm, height: 4pt, fill: c.accent-on-dark)
  ]
}
