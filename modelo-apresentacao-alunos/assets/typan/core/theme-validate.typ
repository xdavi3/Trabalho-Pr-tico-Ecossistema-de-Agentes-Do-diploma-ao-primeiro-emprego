// Palette validation: WCAG contrast of every color pair used for text, and structural coherence between tokens. Validation never runs while a deck compiles; it is an explicit check.

#import "engine-oklch.typ": derive-semantic, derive-accent-on-dark
#import "state.typ": current-tokens
#import "contrast.typ": contrast, readable-on, worst-contrast, dimmed-on
#import "utils.typ": kind-color, block-tint, text-on-dark, title-on-dark, dark-surfaces
#import "../layouts/base.typ": nav-bar-color, nav-dim-color
#import "i18n.typ": tr

// Contrast of each text/background pair drawn by the library. `min` follows WCAG: 4.5 for normal text, 3.0 for large text (18pt, or 14pt bold). `where` says where the pair appears.
#let validate-theme(colors) = {
  let semantic = derive-semantic(colors)
  let accent-on-dark = colors.at("accent-on-dark", default: derive-accent-on-dark(colors))
  // Text on the dark surface is checked against its worst point: `dark` or any stop of the gradient. The muted color is the palette's or, when it has none, the one the token resolution derives.
  let surfaces = dark-surfaces(colors)
  let worst-surface(ink) = surfaces.sorted(key: sf => contrast(ink, sf)).first()
  let muted-on-dark = colors.at("text-muted-on-dark", default: dimmed-on(text-on-dark(colors), surfaces))
  let tints = ("info", "success", "warning", "danger").map(k => (kind-color(colors + semantic, k), kind-color(colors + semantic, k).lighten(90%)))
  let worst-title-tint = tints.sorted(key: t => contrast(t.at(0), t.at(1))).first()
  let worst-body-tint = tints.sorted(key: t => contrast(colors.text-primary, t.at(1))).first().at(1)
  // titled-block, checked on the kind with the lowest contrast: its title on the bar, and body text on the tinted body.
  let all = colors + semantic
  let bars = ("accent", "info", "success", "warning", "danger", "neutral").map(k => kind-color(all, k))
  let worst-bar = bars.sorted(key: b => contrast(readable-on(b), b)).first()
  let worst-tint = bars.map(b => block-tint(b, colors.bg)).sorted(key: t => contrast(colors.text-primary, t)).first()

  let checks = (
    (name: "text-primary vs bg", a: colors.text-primary, b: colors.bg, min: 4.5,
      where: "Body text on any slide."),
    (name: "text-muted vs bg", a: colors.text-muted, b: colors.bg, min: 4.5,
      where: "Subtitles, captions and footer."),
    (name: "text-primary vs bg-alt", a: colors.text-primary, b: colors.bg-alt, min: 4.5,
      where: "Text inside cards: note-box, two-cards, icon-grid, chat replies, tables."),
    (name: "accent-primary vs bg", a: colors.accent-primary, b: colors.bg, min: 4.5,
      where: "Links and the current section in the beamer outline, at body size."),
    (name: "text-primary vs note-box tint", a: colors.text-primary, b: worst-body-tint, min: 4.5,
      where: "Body of note-box on its tint, for the kind with the lowest contrast."),
    (name: "kind title vs note-box tint", a: worst-title-tint.at(0), b: worst-title-tint.at(1), min: 3.0,
      where: "Title of note-box (bold, 16pt) on its tint, for the kind with the lowest contrast."),
    (name: "text-muted vs bg-alt", a: colors.text-muted, b: colors.bg-alt, min: 4.5,
      where: "Descriptions inside cards (metrics-row, steps-row, stat-cards)."),
    (name: "accent-primary vs bg-alt", a: colors.accent-primary, b: colors.bg-alt, min: 3.0,
      where: "Card titles and stat-cards values."),
    (name: "accent-secondary vs bg", a: colors.accent-secondary, b: colors.bg, min: 3.0,
      where: "Kickers (14pt bold)."),
    (name: "accent-secondary vs bg-alt", a: colors.accent-secondary, b: colors.bg-alt, min: 3.0,
      where: "metrics-row values (30pt bold)."),
    (name: "info vs bg", a: semantic.info, b: colors.bg, min: 3.0,
      where: "note-box title, kind \"info\" (drawn on its own tinted background, this is a floor check)."),
    (name: "success vs bg", a: semantic.success, b: colors.bg, min: 3.0,
      where: "note-box title, kind \"success\" (drawn on its own tinted background, this is a floor check)."),
    (name: "warning vs bg", a: semantic.warning, b: colors.bg, min: 3.0,
      where: "note-box title, kind \"warning\" (drawn on its own tinted background, this is a floor check)."),
    (name: "danger vs bg", a: semantic.danger, b: colors.bg, min: 3.0,
      where: "note-box title, kind \"danger\" (drawn on its own tinted background, this is a floor check)."),
    (name: "info vs bg-alt", a: semantic.info, b: colors.bg-alt, min: 3.0,
      where: "icon-grid and flow-row title, kind \"info\"."),
    (name: "success vs bg-alt", a: semantic.success, b: colors.bg-alt, min: 3.0,
      where: "icon-grid and flow-row title, kind \"success\"."),
    (name: "warning vs bg-alt", a: semantic.warning, b: colors.bg-alt, min: 3.0,
      where: "icon-grid and flow-row title, kind \"warning\"."),
    (name: "danger vs bg-alt", a: semantic.danger, b: colors.bg-alt, min: 3.0,
      where: "icon-grid and flow-row title, kind \"danger\"."),
    (name: "readable-on(dark) vs dark", a: readable-on(colors.dark), b: colors.dark, min: 4.5,
      where: "Table header text on `dark`."),
    (name: "text-on-dark vs dark", a: text-on-dark(colors), b: worst-surface(text-on-dark(colors)), min: 4.5,
      where: "Running text on the cover, section openers and closing slides, over `dark` and every stop of the gradient."),
    (name: "title-on-dark vs dark", a: title-on-dark(colors), b: worst-surface(title-on-dark(colors)), min: 3.0,
      where: "Titles on the cover, section openers and closing slides, over `dark` and every stop of the gradient; large text."),
    (name: "muted-on-dark vs dark", a: muted-on-dark, b: worst-surface(muted-on-dark), min: 4.5,
      where: "Secondary text on dark surfaces: cover details, subtitles, kickers of the title band, contacts, captions of dark metrics, the footer on dark pages."),
    (name: "accent-on-dark vs dark", a: accent-on-dark, b: worst-surface(accent-on-dark), min: 4.5,
      where: "Accent text and rules on dark surfaces: covers, section openers, closing slides, dark panels, metric-tile labels."),
    (name: "block title vs bar", a: readable-on(worst-bar), b: worst-bar, min: 4.5,
      where: "Title of titled-block on its bar, for the kind with the lowest contrast."),
    (name: "text-primary vs block tint", a: colors.text-primary, b: worst-tint, min: 4.5,
      where: "Body of titled-block on its tint, for the kind with the lowest contrast."),
    (name: "nav dimmed vs nav bar", a: nav-dim-color(colors), b: nav-bar-color(colors), min: 3.0,
      where: "Sections that are not current in the navigation bar of beamer; dimmed on purpose, like the mini-frames of LaTeX Beamer."),
    (name: "readable-on vs accent-primary", a: readable-on(colors.accent-primary), b: colors.accent-primary, min: 4.5,
      where: "steps-row numbers and solid flow-row steps."),
  )

  checks.map(chk => {
    let ratio = contrast(chk.a, chk.b)
    (
      name: chk.name,
      ratio: ratio,
      min: chk.min,
      passed: ratio >= chk.min,
      where: chk.where,
    )
  })
}

// Rules that keep a palette in one color family, since covers, sections, panels and highlights use `dark` or the gradient:
// - `dark` is colored: OKLCH chroma of at least 0.03, not gray.
// - `dark` has the hue of `accent-primary`, within 15°.
// - `text-primary` has the hue of `dark`, within 15° (checked only when the text has a chroma of at least 0.02).
// - a defined `gradient` starts at `dark`.
// - `bg` is an off-white paper: OKLCH lightness from 0.95 to 0.99 and chroma from 0.003 to 0.025, tinted in the hue of `bg-alt` (within 25°).
// - the paper steps down: `bg-alt` at least 0.015 darker than `bg`, and `stroke-subtle` at least 0.02 darker than `bg-alt`.
// Palettes imported from an external source (`imported: true`) keep their own colors; only the rules marked as aesthetic, which describe the library's own palettes, are skipped for them.
#let validate-structure(colors) = {
  let lch(col) = oklch(col).components()
  let hue-gap(a, b) = {
    let d = calc.abs(lch(a).at(2).deg() - lch(b).at(2).deg())
    calc.min(d, 360 - d)
  }
  let results = (
    (name: "dark is colored", aesthetic: true, passed: lch(colors.dark).at(1) >= 0.03,
      detail: "chroma " + str(calc.round(lch(colors.dark).at(1), digits: 3))),
    (name: "dark ~ accent-primary", aesthetic: true, passed: hue-gap(colors.dark, colors.accent-primary) <= 15,
      detail: str(calc.round(hue-gap(colors.dark, colors.accent-primary), digits: 1)) + "°"),
  )
  if lch(colors.text-primary).at(1) >= 0.02 {
    results.push((name: "text-primary ~ dark", aesthetic: true, passed: hue-gap(colors.text-primary, colors.dark) <= 15,
      detail: str(calc.round(hue-gap(colors.text-primary, colors.dark), digits: 1)) + "°"))
  }
  if "gradient" in colors {
    let start = oklab(colors.gradient.stops().first().first()).components()
    let target = oklab(colors.dark).components()
    let same = range(3).all(i => calc.abs(float(start.at(i)) - float(target.at(i))) < 0.005)
    results.push((name: "gradient starts at dark", passed: same, detail: ""))
  }
  let (paper-l, paper-c, _, ..) = lch(colors.bg)
  let paper-l = paper-l / 100%
  results.push((name: "bg is an off-white paper", aesthetic: true, passed: paper-l >= 0.95 and paper-l <= 0.99 and paper-c >= 0.003 and paper-c <= 0.025 and hue-gap(colors.bg, colors.bg-alt) <= 25,
    detail: "lightness " + str(calc.round(paper-l, digits: 3)) + ", chroma " + str(calc.round(paper-c, digits: 3))))
  let step-card = paper-l - lch(colors.bg-alt).at(0) / 100%
  let step-line = lch(colors.bg-alt).at(0) / 100% - lch(colors.stroke-subtle).at(0) / 100%
  results.push((name: "paper steps", passed: step-card >= 0.015 and step-line >= 0.02,
    detail: "bg→bg-alt " + str(calc.round(step-card, digits: 3)) + ", bg-alt→stroke " + str(calc.round(step-line, digits: 3))))
  if colors.at("imported", default: false) { results.filter(r => not r.at("aesthetic", default: false)) } else { results }
}

// Contrast checks of `colors`, or of the active palette when omitted. On a wide text area the rows are split in half between two tables side by side, so that the report fits a single slide; on a narrow one they stay in one table. Pass and fail colors are fixed, independent of the palette being checked.
#let theme-report(colors: auto) = context {
  let results = validate-theme(if colors == auto { current-tokens.get().colors } else { colors })
  let sz = current-tokens.get().sizes

  // A show-set rule, since the deck's table style sets the type size inside every table.
  show table: set text(size: sz.small * 0.8)
  let report-table(rows) = table(
    columns: (1fr, auto, auto, auto),
    align: (left, right, right, center),
    inset: (x: 6pt, y: 2pt),
    table.header([#tr("report-pair")], [#tr("report-contrast")], [#tr("report-minimum")], [#tr("report-status")]),
    ..rows.map(r => (
      [#r.name],
      [#calc.round(r.ratio, digits: 2):1],
      [#r.min:1],
      if r.passed {
        text(fill: rgb("#1E8449"), weight: "bold")[#tr("report-pass")]
      } else {
        text(fill: rgb("#C0392B"), weight: "bold")[#tr("report-fail")]
      },
    )).flatten()
  )
  let half = calc.ceil(results.len() / 2)
  layout(size => if size.width >= 22cm {
    grid(
      columns: (1fr, 1fr),
      column-gutter: 1.2em,
      report-table(results.slice(0, half)),
      report-table(results.slice(half)),
    )
  } else {
    report-table(results)
  })
}
