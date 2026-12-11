// Overflow detection: a page without a <slide-start> marker continues the previous slide, meaning its content did not fit, unless that slide carries a <slide-breakable> marker (the references slide), whose extra pages are expected.

#import "i18n.typ": tr

// Checks the current page. `mode`: "mark" draws a warning band over the page, "error" stops compilation, "ignore" does nothing.
#let overflow-guard(mode) = context {
  let page = here().page()
  let starts = query(<slide-start>).map(m => m.location().page())
  if mode == "ignore" or page in starts { return }
  let origin = starts.filter(s => s < page).at(-1, default: 1)
  if origin in query(<slide-breakable>).map(m => m.location().page()) { return }
  if mode == "error" {
    panic("Content overflow: page " + str(page) + " continues the slide that starts on page " + str(origin) + ".")
  }
  place(top + left, block(width: 100%, fill: rgb("#C0392B"), inset: 8pt,
    text(size: 11pt, weight: "bold", fill: white)[⚠ #tr("overflow")(page, origin)]))
}
