// Registry of layouts: the only place that maps layout names to modules.

#import "state.typ": current-layout
#import "../layouts/classic.typ" as layout-classic
#import "../layouts/editorial.typ" as layout-editorial
#import "../layouts/split.typ" as layout-split
#import "../layouts/minimal.typ" as layout-minimal
#import "../layouts/beamer.typ" as layout-beamer

// Every registered module exposes the same functions with the same signatures, under the names of this contract; the public slide functions in slides.typ (`slide-title`, `slide-section`, `slide-split`...) call them on the active layout:
// - options: dictionary of the options the layout accepts in `layout-options`, with their defaults; `(:)` when there are none.
// - setup(tokens, options, body): page and text styles, given the deck's options merged over the defaults. It sets neither `footer` nor `foreground`, and its bottom margin is at least `tokens.spacing.footer-clearance`.
// - footer-spec(tokens): the layout's default footer.
// - title-slide(title, subtitle, authors, institution, date, logo, banner), section-slide(title, number), closing-slide(title, contact, qr): structural slides, opened with `open-slide(counted: false)`; section-slide also updates `current-section`.
// - banner-spot: (align:, dx:, dy:, plate:), where title-slide places the banner through base.place-banner; title-slide places the logo through base.sized-logo, which gives an image the banner's height.
// - continuation-header(title): the title repeated, in the page foreground, on a page that continues a breakable slide.
// - slide(title, kicker, body), focus-slide(body, attribution), agenda-slide(title, items, dark-side), split-slide(title, kicker, ratio, dark-side, left-body, right-body), tokens-guide-slide(title): counted slides, opened with `open-slide()` and the surface under the footer when it is not light.
#let layout-modules = (
  classic: layout-classic,
  editorial: layout-editorial,
  split: layout-split,
  minimal: layout-minimal,
  beamer: layout-beamer,
)

#let get-layout-module(name) = {
  if name in layout-modules {
    layout-modules.at(name)
  } else {
    panic("Unknown layout: " + repr(name) + ". Valid options: " + layout-modules.keys().join(", ") + ".")
  }
}

// Module of the active layout. Must be called inside `context` and opens none of its own, so that calls such as `resolve-layout().slide(...)` receive the module rather than opaque content.
#let resolve-layout() = get-layout-module(current-layout.get())
