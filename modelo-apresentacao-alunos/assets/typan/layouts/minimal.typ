// Minimal layout: no rules or ornaments, hierarchy through size and color only; cover anchored bottom left, sections centered on a light background.

#import "../core/state.typ": *
#import "../core/utils.typ": join-meta
#import "base.typ" as base

// Visual parameters of this layout.
#let look = (
  margin: (x: 1.2, top: 1.2, bottom: 1.2),
  kicker: (size: "small", fill: "text-muted", tracking: 1pt, gap: 0.1em),
  title: (fill: "text-primary", rule: none, rule-gap: 0pt, after: 0.8em),
  focus: (fill: none, width: 80%, italic: false),
  footer: (
    style: "plain",
    right: ("number",),
    font: "mono",
    size: 0.9,          // factor of the footer size token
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

// Where title-slide places the deck banner: top-left corner of the cover, level with the logo at the top right and clear of the text at the bottom; `plate` puts it on a light plate.
#let banner-spot = (align: top + left, dx: 0pt, dy: 0pt, plate: false)

// Cover slide.
#let title-slide(title: "", subtitle: none, authors: (), institution: none, date: none, logo: none, banner: none) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()

  open-slide(counted: false)
  base.place-banner(banner-spot, banner)

  if logo != none {
    place(top + right, base.sized-logo(logo))
  }

  align(bottom + left)[
    #box(width: 85%)[
      #text(font: f.heading, size: sz.title * 1.2, weight: "bold", fill: c.text-primary)[#title]
      #if subtitle != none [
        #v(0.5em)
        #text(font: f.body, size: sz.h2, fill: c.text-muted)[#subtitle]
      ]
      #v(1.5em)
      #if authors.len() > 0 [
        #text(font: f.body, size: sz.body, fill: c.text-primary)[#authors.join(" · ")] \
      ]
      #let meta = join-meta(institution, date)
      #if meta != none [
        #v(0.2em)
        #text(font: f.body, size: sz.small, fill: c.text-muted)[#meta]
      ]
    ]
  ]
}

// Section opener; its title becomes the current section shown in the footer.
#let section-slide(title: "", number: none) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()

  open-slide(counted: false)
  current-section.update(title)

  align(center + horizon)[
    #if number != none [
      #text(font: f.mono, size: sz.small, fill: c.text-muted)[#number]
      #v(0.4em)
    ]
    #text(font: f.heading, size: sz.title, weight: "bold", fill: c.text-primary)[#title]
  ]
}
