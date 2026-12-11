// Public API of typan. A deck needs only this file:
//
//   #import "typan/lib.typ": *
//   #show: initialize-deck.with(layout: "editorial", palette: "pine", title: [...])
//   #slide-title()
//   #slide-section[Section]
//   #slide(title: "Slide title")[Slide body.]

// Internal modules, imported as modules so that they stay out of `*`.
#import "core/state.typ" as _state
#import "core/tokens.typ" as _tokens
#import "core/layout-registry.typ" as _registry
#import "core/footer.typ" as _footer
#import "core/overflow.typ" as _overflow
#import "core/meta.typ" as _meta
#import "core/structure.typ" as _structure

// Slide functions: one call per slide, every name starting with `slide`.
#import "slides.typ": slide, slide-section, slide-title, slide-agenda, slide-split, slide-focus, slide-checkpoint, slide-image, slide-references, slide-tokens, slide-palettes, slide-closing

// Components.
#import "components/cards.typ": note-box, titled-block, two-cards, icon-grid, stat-cards
#import "components/metrics.typ": metric-tile, metrics-row
#import "components/flow.typ": steps-row, flow-row
#import "components/grids.typ": grid-cols, grid-rows
#import "components/chat.typ": chat
#import "components/charts.typ": bar-chart, line-chart
#import "core/notes.typ": speaker-note

// Theme: active tokens, palettes, semantic colors and contrast.
#import "core/state.typ": current-tokens
#import "themes/dynamic.typ": get-palette
#import "core/utils.typ": kind-color
#import "core/contrast.typ": readable-on, contrast
#import "core/theme-validate.typ": validate-theme, theme-report

// Deck configuration, applied as a show rule:
// - layout: "classic" | "editorial" | "split" | "minimal" | "beamer"
// - palette: catalog name, color ("#6C4EE3" or rgb(...)) or dictionary of tokens
// - mode: "dark" (covers, section openers and panels on the palette's deep color) | "light" (the same surfaces in a light color, the palette's own or derived from it)
// - fonts: "builtin" (default; only fonts embedded in Typst, so the deck works with nothing installed) | "academic" | "executive" | "lecture" | "scholarly" | "institutional" or dictionary (heading:, body:, mono:, variations:, math:)
// - title, subtitle, authors, institution, date, logo: deck metadata, used by the cover, the footer and the PDF metadata; `logo` is a compact emblem, shown 0.55in tall unless the image sets its own height
// - short-title: title shown in the footer instead of `title`
// - authors: a name, or an array of names and dictionaries (name:, affiliation:), where `affiliation` is the 1-based index of an institution or an array of indices
// - institution: one institution or an array of them; with affiliations, the cover numbers them
// - date: text, or a `datetime` written out in the deck language
// - banner: the wide institutional logotype shown on the cover, 0.55in tall, on a light plate when the cover is dark
// - layout-options: options of the chosen layout, e.g. (navigation: true) for beamer
// - kicker: "section" (the title of the current section above each slide title) | none; a slide replaces it with `slide(kicker: ...)`
// - footer: auto | none | "plain" | "rule" | "band" | "segments" | dictionary
// - overflow: "mark" | "error" | "ignore"; `--input overflow=...` takes precedence
// - lang, region: text language, which also selects the language of default texts

#let initialize-deck(
  layout: "editorial",
  layout-options: (:),
  palette: "navy",
  mode: "dark",
  fonts: "builtin",
  title: "",
  short-title: none,
  subtitle: none,
  authors: (),
  institution: none,
  date: none,
  logo: none,
  banner: none,
  kicker: "section",
  footer: auto,
  overflow: "mark",
  lang: "en",
  region: none,
  body,
) = {
  let overflow-mode = sys.inputs.at("overflow", default: overflow)
  assert(
    overflow-mode in ("mark", "error", "ignore"),
    message: "overflow must be \"mark\", \"error\" or \"ignore\"; got " + repr(overflow-mode) + ".",
  )

  let tokens = _tokens.resolve-tokens(get-palette(palette), fonts: fonts, mode: mode)
  let layout-module = _registry.get-layout-module(layout)
  let accepted = layout-module.options
  for (key, value) in layout-options {
    assert(
      key in accepted,
      message: "layout " + repr(layout) + " has no option " + repr(key) + ". " + if accepted.len() == 0 { "It accepts no options." } else { "Valid options: " + accepted.keys().join(", ") + "." },
    )
    assert(
      type(value) == type(accepted.at(key)),
      message: "layout option " + repr(key) + " must be of type " + str(type(accepted.at(key))) + "; got " + repr(value) + ".",
    )
  }
  let options = accepted + layout-options
  let footer-spec = _footer.resolve-footer(layout-module.footer-spec(tokens), footer)

  let author-info = _meta.normalize-authors(authors)
  let institution-info = _meta.normalize-institution(institution, numbered: author-info.numbered)

  set document(
    title: if type(title) == str { title } else { none },
    author: author-info.names.filter(a => type(a) == str),
  )
  set text(lang: lang, region: region)
  // The page foreground holds the footer, the overflow warning and the title of a page that continues the references slide.
  set page(foreground: {
    _footer.render-footer(footer-spec)
    _overflow.overflow-guard(overflow-mode)
    context {
      let title = _structure.continuation-title()
      if title != none { (_registry.resolve-layout().continuation-header)(title) }
    }
  })

  _state.current-tokens.update(tokens)
  _state.current-layout.update(layout)
  _state.layout-options.update(options)
  assert(kicker in ("section", none), message: "kicker must be \"section\" or none; got " + repr(kicker) + ".")
  _state.deck-kicker.update(kicker)
  // Raw authors and institutions are kept for covers that override one of them; the other fields are ready to display.
  _state.doc-meta.update((
    title: title,
    short-title: short-title,
    subtitle: subtitle,
    authors: author-info.display,
    author-names: author-info.names,
    authors-raw: authors,
    institution: institution-info.display,
    institution-plain: institution-info.plain,
    institution-raw: institution,
    date: _meta.format-date(date, lang),
    logo: logo,
    banner: banner,
  ))

  show: layout-module.setup.with(tokens, options: options)
  show: _structure.subheading-rules
  body
}
