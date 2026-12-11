// Slide functions: every slide of a deck is one call, and every name starts with `slide`, so that an editor completes the list of slide types. `slide` is a content slide and `slide-section` a section opener (core/structure.typ); the others are full-page slides: cover, agenda, panels, focus, checkpoint, closing and the theme guides. Each function delegates to the active layout, so all of them work in any layout. Default texts (`auto`) follow the deck language.

#import "core/state.typ": current-tokens, doc-meta
#import "themes/palettes.typ": palettes as catalog, collections
#import "core/layout-registry.typ": resolve-layout
#import "core/i18n.typ": tr
#import "core/structure.typ"
#import "components/grids.typ": tracks
#import "core/meta.typ": normalize-authors, normalize-institution, format-date

// Content slide: its title, its kicker (`auto` takes the title of the current section when the deck kicker is "section"; `none` hides it; any content replaces it) and its body. Without a title, the slide has no header text and no PDF bookmark.
#let slide(title: none, kicker: auto, body) = structure.content-slide(title, kicker, body)

// Section opener, numbered by position; its title is the kicker of the slides that follow and an entry of the agenda and of the PDF bookmarks.
#let slide-section(title) = structure.section(title)

// Cover. Every argument left at `auto` takes the matching value from initialize-deck; an explicit value replaces it on this cover only, and accepts the same forms as in initialize-deck.
#let slide-title(
  title: auto,
  subtitle: auto,
  authors: auto,
  institution: auto,
  date: auto,
  logo: auto,
  banner: auto,
) = context {
  let meta = doc-meta.get()
  let pick(value, key) = if value == auto { meta.at(key) } else { value }
  let author-info = normalize-authors(pick(authors, "authors-raw"))
  let institution-info = normalize-institution(pick(institution, "institution-raw"), numbered: author-info.numbered)
  resolve-layout().title-slide(
    title: pick(title, "title"),
    subtitle: pick(subtitle, "subtitle"),
    authors: author-info.display,
    institution: institution-info.display,
    date: if date == auto { meta.date } else { format-date(date, text.lang) },
    logo: pick(logo, "logo"),
    banner: pick(banner, "banner"),
  )
}

// Two panels, one light and one dark. `ratio` is the width of the left panel; `dark-side` ("left" | "right") picks the dark one.
#let slide-split(title: none, kicker: none, ratio: (55%, 45%), dark-side: "right", left: [], right: []) = context {
  resolve-layout().split-slide(title: title, kicker: kicker, ratio: ratio, dark-side: dark-side, left-body: left, right-body: right)
}

// Numbered agenda. With `items: auto` it lists the deck's section openers in order, numbered by their `number` or, when a section has none, by position (01, 02...); an explicit array of (number, text) pairs replaces that list.
#let slide-agenda(title: auto, items: auto, dark-side: "left") = context {
  let entries = if items == auto {
    query(<deck-section>).enumerate().map(((i, m)) => {
      let n = m.value.number
      let position = if i < 9 { "0" + str(i + 1) } else { str(i + 1) }
      (if n == none { position } else { n }, m.value.title)
    })
  } else { items }
  resolve-layout().agenda-slide(title: if title == auto { tr("agenda") } else { title }, items: entries, dark-side: dark-side)
}

#let slide-focus(body, attribution: none) = context {
  resolve-layout().focus-slide(body, attribution: attribution)
}

// Pause for a question or exercise: a focus slide with a small label above the text.
#let slide-checkpoint(body, label: auto) = context {
  let (sizes: sz) = current-tokens.get()
  let label = if label == auto { tr("checkpoint") } else { label }
  resolve-layout().focus-slide([
    #text(size: sz.kicker, weight: "bold", tracking: 2pt)[#upper(label)]
    #v(0.5em)
    #body
  ])
}

// Swatches of the active palette's color tokens.
#let slide-tokens(title: auto) = context {
  resolve-layout().tokens-guide-slide(title: if title == auto { tr("tokens-guide") } else { title })
}

// Swatches of every catalog palette (dark, accent-primary, accent-secondary, bg-alt, bg), grouped by collection (academic, accessible, expressive), to compare palettes before choosing one with `initialize-deck(palette: ...)`.
#let slide-palettes(title: auto) = context {
  let (fonts: f, sizes: sz, colors: c) = current-tokens.get()

  let chip(col) = box(width: 0.5cm, height: 0.5cm, radius: 2pt, fill: col, stroke: 0.4pt + c.stroke-subtle)
  let row(name) = grid(
    columns: (3.4cm, auto),
    column-gutter: 0.3cm,
    align: horizon,
    text(font: f.mono, size: sz.small * 0.8, weight: "bold")[#name],
    {
      let p = catalog.at(name)
      stack(dir: ltr, spacing: 0.12cm, chip(p.dark), chip(p.accent-primary), chip(p.accent-secondary), chip(p.bg-alt), chip(p.bg))
    },
  )
  let group(label, items) = [
    #text(font: f.body, size: sz.small, weight: "bold", fill: c.text-muted, tracking: 1pt)[#upper(label)]
    #v(0.2em)
    #grid(columns: (1fr, 1fr, 1fr, 1fr), column-gutter: 0.5cm, row-gutter: 0.3cm, ..items.map(row))
  ]

  resolve-layout().slide(
    title: if title == auto { tr("palette-gallery") } else { title },
    kicker: none,
  )[
    #for (i, (id, names)) in collections.pairs().enumerate() {
      if i > 0 { v(0.5em) }
      group(tr(id + "-collection"), names)
    }
  ]
}

// Content slide with an image beside the text. `img` is an image created in the deck file (`image("figure.png")`, since Typst resolves the path from the file that calls it) and fitted whole into its side, without cropping or distortion; `side` ("left" | "right") places it, `ratio` sets the widths of image and text in that order (as in grid-cols: "50/50", "60/40"...), and `caption`, when given, goes under the image; `alt` describes the image for screen readers, unless the image carries its own (`image("...", alt: "...")`). Title and kicker work as in `slide`.
#let slide-image(img, title: none, kicker: auto, side: "left", ratio: "50/50", caption: none, alt: none, body) = context {
  assert(type(img) == content, message: "slide-image takes an image created in the deck file, such as image(\"figure.png\"), since Typst resolves the path from the file that calls `image`; got " + repr(type(img)) + ".")
  assert(side in ("left", "right"), message: "side must be \"left\" or \"right\"; got " + repr(side) + ".")
  let (colors: c, sizes: sz, spacing: sp) = current-tokens.get()
  let sizes = tracks(ratio)
  assert(sizes.len() == 2, message: "ratio of slide-image has two parts, the image and the text; got " + repr(ratio) + ".")
  let picture = block(width: 100%, height: 100%, {
    set image(width: 100%, height: 100%, fit: "contain")
    set image(alt: alt) if alt != none
    if caption == none { align(center + horizon, img) } else {
      grid(rows: (1fr, auto), row-gutter: 0.5em, align(center + horizon, img), align(center, text(size: sz.small, fill: c.text-muted, caption)))
    }
  })
  let text-cell = align(horizon, body)
  structure.content-slide(title, kicker, block(width: 100%, height: 1fr, grid(
    columns: if side == "left" { sizes } else { sizes.rev() },
    rows: (1fr,),
    column-gutter: sp.gutter,
    ..if side == "left" { (picture, text-cell) } else { (text-cell, picture) },
  )))
}

// References slide: the bibliography of the deck, created in the deck file with `bibliography("refs.bib")` (Typst resolves the path from the file that calls it) and passed here; citations are written anywhere in the deck with `@key`. Its text is the small size, the bibliography's own heading is removed in favor of the slide title, and a long list continues on the next pages without an overflow warning, each repeating the title with "(cont.)".
#let slide-references(bib, title: auto) = context {
  assert(type(bib) == content, message: "slide-references takes a bibliography created in the deck file, such as bibliography(\"refs.bib\"), since Typst resolves the path from the file that calls `bibliography`; got " + repr(type(bib)) + ".")
  let (sizes: sz) = current-tokens.get()
  let title = if title == auto { tr("references") } else { title }
  structure.content-slide(title, none, [
    #metadata((title: title)) <slide-breakable>
    #set text(size: sz.small)
    #set bibliography(title: none)
    #bib
  ])
}

#let slide-closing(title: auto, contact: (), qr: none) = context {
  resolve-layout().closing-slide(title: if title == auto { tr("thank-you") } else { title }, contact: contact, qr: qr)
}
