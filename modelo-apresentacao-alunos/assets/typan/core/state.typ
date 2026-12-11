// Document-wide state: resolved tokens, active layout, deck metadata, current section and slide counter.

#let current-tokens  = state("current-tokens", (:))
#let current-layout  = state("current-layout", "classic")
#let layout-options  = state("layout-options", (:))
#let deck-kicker     = state("deck-kicker", "section")
#let pending-bookmarks = state("pending-bookmarks", ())
#let doc-meta        = state("doc-meta", (title: "", subtitle: none, authors: (), institution: none, date: none, logo: none))
#let current-section = state("current-section", "")
#let slide-counter   = counter("slide-counter")

// Background under the footer: fully light, fully dark, or a dark panel on one side.
#let surfaces = ("light", "dark", "dark-left", "dark-right")

// Opens a slide: weak page break, a <slide-start> marker on the new page and, for counted slides, a step of `slide-counter`.
//
// The marker records how the footer is drawn on this page: `counted` (numbered, with footer), `surface` (one of `surfaces`) and `compact` (narrow right panel, reduced footer). A page without a marker is overflow from the previous slide.
//
// Call it inside the slide's `context` block, before any visible content.
#let open-slide(counted: true, surface: "light", compact: false) = {
  assert(surface in surfaces, message: "surface must be one of: " + surfaces.join(", "))
  pagebreak(weak: true)
  [#metadata((counted: counted, surface: surface, compact: compact)) <slide-start>]
  if counted {
    slide-counter.step()
  }
  // Sections opened since the previous slide left their bookmarks pending: hidden headings at the top of the page, so that the PDF bookmarks point here.
  context {
    let pending = pending-bookmarks.get()
    for b in pending {
      place(hide[#heading(level: b.level, outlined: true, bookmarked: true, b.body) <slide-bookmark>])
    }
    if pending.len() > 0 { pending-bookmarks.update(()) }
  }
}

// Slide number as "n / N", where N is the number of counted slides. Must be called inside `context`.
#let slide-number() = {
  let current = slide-counter.get().first()
  let total = slide-counter.final().first()
  [#current / #total]
}
