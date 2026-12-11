// Design tokens: font sets, required colors and the resolution of a palette into colors, fonts, sizes and spacing.

#import "engine-oklch.typ": derive-palette, derive-semantic, derive-accent-on-dark, derive-light-mode
#import "contrast.typ": contrast, dimmed-on
#import "utils.typ": text-on-dark, dark-surfaces

// Font sets. `builtin` uses only the fonts embedded in Typst. Each list of the other sets holds the set's own font, Noto Sans Symbols 2 (symbols such as ✓ ✗ ⚠ ● ▲, missing from text fonts) and, where available, a fallback embedded in Typst (Libertinus Serif, DejaVu Sans Mono). Fonts from other sets are left out because Typst warns about every missing family in a list, even when an earlier one is available.
//
// `variations` fixes variable-font axes for the whole deck; fonts without an axis ignore it. For Fraunces, `WONK: 0` selects the regular letterforms. The optional `math` sets the font of equations; without it, equations use New Computer Modern Math, embedded in Typst.
#let font-presets = (
  // The fonts embedded in Typst, so that a deck works with nothing installed (the default set): Libertinus Serif for headings and body, DejaVu Sans Mono for code, and New Computer Modern Math for equations. Symbols missing from these fonts are taken from the other embedded fonts by Typst's own fallback.
  builtin: (
    heading: ("Libertinus Serif",),
    body:    ("Libertinus Serif",),
    mono:    ("DejaVu Sans Mono",),
  ),
  academic: (
    heading: ("Fraunces", "Noto Sans Symbols 2", "Libertinus Serif"),
    body:    ("Inter", "Noto Sans Symbols 2"),
    mono:    ("JetBrains Mono", "DejaVu Sans Mono"),
    variations: (WONK: 0),
  ),
  executive: (
    heading: ("Poppins", "Noto Sans Symbols 2"),
    body:    ("IBM Plex Sans", "Noto Sans Symbols 2"),
    mono:    ("IBM Plex Mono", "DejaVu Sans Mono"),
  ),
  lecture: (
    heading: ("IBM Plex Sans", "Noto Sans Symbols 2"),
    body:    ("IBM Plex Sans", "Noto Sans Symbols 2"),
    mono:    ("Fira Code", "DejaVu Sans Mono"),
  ),
  // The typefaces of the University of Oxford identity: Noto Serif for headings, Roboto for the body. The files in fonts/ are static instances with the weights the layouts use and the Latin, punctuation and symbol ranges.
  institutional: (
    heading: ("Noto Serif", "Noto Sans Symbols 2"),
    body:    ("Roboto", "Noto Sans Symbols 2"),
    mono:    ("JetBrains Mono", "DejaVu Sans Mono"),
  ),
  // Libertinus Serif is embedded in Typst; Libertinus Sans and Libertinus Math are bundled in fonts/libertinus.
  scholarly: (
    heading: ("Libertinus Serif", "Noto Sans Symbols 2"),
    body:    ("Libertinus Sans", "Noto Sans Symbols 2"),
    mono:    ("JetBrains Mono", "DejaVu Sans Mono"),
    math:    ("Libertinus Math",),
  ),
)

// Color tokens every palette defines. `gradient`, `accent-on-dark`, `text-on-dark`, `title-on-dark`, `text-muted-on-dark` and `footer-shades` are optional.
#let required-colors = ("bg", "bg-alt", "text-primary", "text-muted", "accent-primary", "accent-secondary", "stroke-subtle", "dark")

// Color tokens in display order, as shown by slide-tokens.
#let color-roles = ("dark", "accent-primary", "accent-secondary", "bg", "bg-alt", "text-primary", "text-muted", "stroke-subtle")

// Resolves a palette (dictionary of tokens or a color to derive one from) and a font set (preset name or dictionary with heading, body, mono and optional variations and math) into the token dictionary used by layouts and components.
#let resolve-tokens(palette-val, fonts: "builtin", mode: "dark") = {
  assert(mode in ("dark", "light"), message: "mode must be \"dark\" or \"light\"; got " + repr(mode) + ".")
  let base-colors = if type(palette-val) == dictionary {
    palette-val
  } else if type(palette-val) == color {
    derive-palette(palette-val)
  } else {
    panic("Invalid palette: expected a dictionary of tokens or a color.")
  }

  let missing = required-colors.filter(k => k not in base-colors)
  if missing.len() > 0 {
    panic("Incomplete palette: missing " + missing.join(", ") + ". Every palette defines: " + required-colors.join(", ") + ".")
  }

  // Semantic colors are derived for every palette; `accent-on-dark` and `text-muted-on-dark` are derived unless the palette defines them; the gradient, when not defined, runs from `dark` to a darker shade of it: 50% darker when white text reads on `dark`, and only 15% darker when `dark` is a light surface that takes dark text, so that the gradient never moves toward the color of the text.
  // Light mode takes the palette's own `light` colors when it defines them, and derives the rest; dark mode ignores them. The tokens that describe the dark surface (the kicker and the text on it, the footer segments) are dropped in light mode unless `light` sets them again, so that they are derived from the light surface.
  let own-light = base-colors.at("light", default: (:))
  let base-colors = base-colors
  let _ = base-colors.remove("light", default: none)
  if mode == "light" {
    for key in ("accent-on-dark", "title-on-dark", "text-on-dark", "text-muted-on-dark", "footer-shades") {
      if key not in own-light { let _ = base-colors.remove(key, default: none) }
    }
  }
  let base-colors = if mode == "light" { derive-light-mode(base-colors) + own-light } else { base-colors }
  if mode == "light" and "dark" in own-light and "gradient" not in own-light {
    base-colors.insert("gradient", gradient.linear(own-light.dark, own-light.dark.darken(6%), angle: 135deg))
  }
  let colors = base-colors + derive-semantic(base-colors)
  if "gradient" not in colors {
    let white-reads = contrast(white, colors.dark) >= contrast(black, colors.dark)
    colors.insert("gradient", gradient.linear(colors.dark, colors.dark.darken(if white-reads { 50% } else { 15% }), angle: 135deg))
  }
  if "accent-on-dark" not in colors {
    colors.insert("accent-on-dark", derive-accent-on-dark(colors))
  }
  if "text-muted-on-dark" not in colors {
    colors.insert("text-muted-on-dark", dimmed-on(text-on-dark(colors), dark-surfaces(colors)))
  }

  let fonts = if type(fonts) == dictionary {
    fonts
  } else if fonts in font-presets {
    font-presets.at(fonts)
  } else {
    panic("Unknown font set: " + repr(fonts) + ". Valid options: " + font-presets.keys().join(", ") + ", or a dictionary (heading:, body:, mono:).")
  }

  (
    colors: colors,
    fonts: fonts,
    // No content text goes below `small` (14pt); `footer` is navigation, not content. `kicker` is bold at 14pt, the WCAG threshold for large text.
    sizes: (
      title: 32pt,     // cover, section, closing and focus titles
      h1: 26pt,        // slide titles
      h2: 20pt,        // subtitles
      body: 18pt,      // running text and lists
      label: 16pt,     // card and box titles, metric labels
      small: 14pt,     // descriptions, captions, tables and code
      kicker: 14pt,    // short uppercase labels above titles
      footer: 10pt,    // footer
      metric: 30pt,    // metrics-row values
      stat: 40pt,      // stat-cards values
      display: 54pt,   // metric-tile value
      giant: 100pt,    // decorative section numerals
    ),
    spacing: (
      margin-x: 2.4cm,
      margin-y: 1.6cm,
      gutter: 1.2cm,
      footer-offset: 0.75cm,      // page bottom edge to footer baseline
      footer-clearance: 1.4cm,    // minimum bottom margin above the footer
      footer-band-height: 0.95cm, // height of the "band" footer
      footer-rule-gap: 0.45cm,    // "rule" footer: line above the baseline
    ),
    radius: 6pt,
  )
}
