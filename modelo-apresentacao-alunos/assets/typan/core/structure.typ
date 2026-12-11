// Structure of the deck, written with functions: `slide-section` opens a section with a section opener and `slide` opens a content slide. Sections are numbered by position, leave a <deck-section> marker for agendas and navigation bars, and a PDF bookmark; each titled slide leaves a bookmark under its section. Headings written inside a slide body are subheadings of that slide, never slides or bookmarks. Every lookup goes through counters and states rather than document queries, so compilation time grows linearly with the deck.

#import "state.typ": current-tokens, deck-kicker, pending-bookmarks, current-section
#import "layout-registry.typ": resolve-layout

// Label of the hidden headings that carry the PDF bookmarks, each placed on the slide it names.
#let bookmark-label = <slide-bookmark>

// Hidden heading that adds a PDF bookmark at the current position without taking space.
#let bookmark(level, body) = place(hide[#heading(level: level, outlined: true, bookmarked: true, body) #bookmark-label])

// Queues a PDF bookmark for the next slide: a section opener uses it, since anything placed after a full-page opener would open a new page. Sections are few, so the queue stays short and cheap to read.
#let queue-bookmark(level, body) = pending-bookmarks.update(p => p + ((level: level, body: body),))

// Number of sections so far, read in constant time by each opener.
#let section-count = counter("deck-sections")

// Section number shown by openers and agendas: the position of the section, on two digits.
#let section-number(n) = if n < 10 { "0" + str(n) } else { str(n) }

// Kicker of a content slide: the one it passes, or `none`; with `auto`, the title of the current section when the deck kicker is "section" and the slide has a title, since a kicker alone would stand above nothing.
#let resolve-kicker(title, kicker) = {
  if kicker != auto { return kicker }
  if title == none { return none }
  let section = current-section.get()
  if deck-kicker.get() == "section" and section != "" { section } else { none }
}

// Section opener: steps the section count, queues the section's bookmark, draws the layout's opener and leaves the <deck-section> marker.
#let section(title) = {
  section-count.step()
  context {
    let number = section-number(section-count.get().first())
    queue-bookmark(1, title)
    resolve-layout().section-slide(title: title, number: number)
    [#metadata((title: title, number: number)) <deck-section>]
  }
}

// Content slide: the layout's header with its title and kicker, the slide's bookmark right after the header, then the body. A slide without a title has no header text and no bookmark.
#let content-slide(title, kicker, body) = context {
  resolve-layout().slide(title: title, kicker: resolve-kicker(title, kicker), [#if title != none { bookmark(2, title) } #body])
}

// Headings written inside a slide body, at any level, are subheadings of that slide: bold, in the heading font and the primary accent, a `=` heading at 1.1 times the h2 size (between the h2 size and a slide title) and deeper ones at the body size, kept out of the PDF bookmarks and outline. They are offset by two levels, below sections (level 1) and slides (level 2), since the PDF bookmark tree takes the level of every heading, bookmarked or not, and a level-1 heading inside a slide would close its section there. The hidden bookmark headings set their level explicitly, which the offset does not change, and pass through unchanged.
#let subheading-rules(body) = context {
  let (fonts: f, sizes: sz, colors: c) = current-tokens.get()
  set heading(outlined: false, bookmarked: false, offset: 2)
  show heading: it => {
    if it.at("label", default: none) == bookmark-label { return it }
    let size = if it.depth == 1 { sz.h2 * 1.1 } else { sz.body }
    block(above: 0.9em, below: 0.55em, sticky: true, text(font: f.heading, size: size, weight: "bold", fill: c.accent-primary, it.body))
  }
  body
}

// Title that the current page repeats when it continues a breakable slide (the references slide): a page with no slide of its own, after a slide that carries a <slide-breakable> marker; `none` on any other page.
#let continuation-title() = {
  let current = here().page()
  let starts = query(<slide-start>)
  if starts.any(m => m.location().page() == current) { return none }
  let before = starts.filter(m => m.location().page() < current)
  if before.len() == 0 { return none }
  let origin = before.last().location().page()
  let marks = query(<slide-breakable>).filter(m => m.location().page() == origin)
  if marks.len() == 0 { none } else { marks.first().value.title }
}
