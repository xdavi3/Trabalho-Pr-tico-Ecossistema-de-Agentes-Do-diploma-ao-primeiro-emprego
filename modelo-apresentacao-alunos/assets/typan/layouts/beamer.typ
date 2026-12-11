// Beamer layout, after the familiar Madrid theme: slide titles in a full-width band, triangle bullets, a three-segment footer (author | title | date and number), a colored title box on a light cover and an outline with the current section highlighted at each section opener.

#import "../core/state.typ": *
#import "../core/utils.typ": join-meta
#import "../core/i18n.typ": tr
#import "base.typ" as base

// Visual parameters of this layout.
#let look = (
  margin: (x: 0.5, top: 0.45, bottom: auto),
  kicker: (size: "small", fill: "text-muted", tracking: 0pt, gap: 0.1em),
  title: (fill: "text-primary", rule: "band", band-height: 2.1cm, rule-gap: 0pt, after: 0pt),
  focus: (fill: none, width: 80%, italic: false),
  footer: (
    style: "segments",
    left: ("author",),
    center: ("title",),
    right: ("date", "number"),
  ),
  markers: "triangle",
)

// Shared slide functions, bound to this layout's look.
// Options this layout accepts in `layout-options`, with their defaults. `navigation: true` adds a navigation bar above the title band, with the sections and one dot per slide, as in the Berlin and Frankfurt themes of LaTeX Beamer.
#let options = (navigation: false)

#let setup = base.setup.with(look)
#let footer-spec = base.footer-spec.with(look)
#let slide = base.slide.with(look)
#let continuation-header = base.continuation-header.with(look)
#let focus-slide = base.focus-slide.with(look)
#let closing-slide = base.closing-slide
#let agenda-slide = base.agenda-slide.with(look)
#let split-slide = base.split-slide.with(look)
#let tokens-guide-slide = base.tokens-guide-slide.with(look)

// Where title-slide places the deck banner: bottom center of the cover, below the authors; `plate` puts it on a light plate.
#let banner-spot = (align: bottom + center, dx: 0pt, dy: 0pt, plate: false)

// Cover after Madrid: a light page, with the title and subtitle in a rounded box in `dark` and the authors, institution and date below it on the paper.
#let title-slide(title: "", subtitle: none, authors: (), institution: none, date: none, logo: none, banner: none) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()
  let ink = base.title-on-dark(c)

  open-slide(counted: false)
  base.place-banner(banner-spot, banner)

  if logo != none {
    place(top + right, base.sized-logo(logo))
  }

  align(center + horizon, pad(bottom: if banner != none { base.banner-room } else { 0pt })[
    #block(width: 88%, fill: c.dark, radius: 14pt, inset: (x: 1.2cm, y: 0.9cm))[
      #text(font: f.heading, size: sz.title, weight: "bold", fill: ink)[#title]
      #if subtitle != none [
        #v(0.3em)
        #text(font: f.body, size: sz.h2, fill: c.text-muted-on-dark)[#subtitle]
      ]
    ]
    #v(1.1em)
    #if authors.len() > 0 [
      #text(font: f.body, size: sz.body, fill: c.text-primary)[#authors.join(", ")]
      #v(0.3em)
    ]
    #let meta = join-meta(institution, date)
    #if meta != none [
      #text(font: f.body, size: sz.small, fill: c.text-muted)[#meta]
    ]
  ])
}

// Section opener: an outline of every section in the deck, read from the <deck-section> markers, with the current one in bold and the accent color and the others in the muted text color.
#let section-slide(title: "", number: none) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()

  open-slide(counted: false)
  current-section.update(title)
  base.title-band(look, tr("outline"), none)

  let here-page = here().page()
  let sections = query(<deck-section>)
  align(horizon, stack(
    spacing: 0.75em,
    ..sections.map(m => {
      let current = m.location().page() == here-page
      text(
        font: f.heading,
        size: sz.h2,
        weight: if current { "bold" } else { "regular" },
        fill: if current { c.accent-primary } else { c.text-muted },
      )[#join-meta(m.value.number, m.value.title, sep: "  ")]
    }),
  ))
}
