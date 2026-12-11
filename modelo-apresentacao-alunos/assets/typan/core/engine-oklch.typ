// Perceptual color derivation in OKLCH: semantic colors for any palette and complete palettes from a single color.

#import "contrast.typ": contrast, worst-contrast
#import "utils.typ": dark-surfaces

#let lightness(color) = oklch(color).components().at(0)

// Darkens `color` step by step until its OKLCH lightness is at most `target` (at most 8 steps).
#let ensure-max-lightness(color, target, step: 15%) = {
  let current = color
  let steps = 0
  while lightness(current) > target and steps < 8 {
    current = current.darken(step)
    steps += 1
  }
  current
}

// Lightens `color` step by step until its OKLCH lightness is at least `target` (at most 8 steps).
#let ensure-min-lightness(color, target, step: 15%) = {
  let current = color
  let steps = 0
  while lightness(current) < target and steps < 8 {
    current = current.lighten(step)
    steps += 1
  }
  current
}

// Reduces chroma until the OKLCH lightness of `rgb(oklch(l, c, h))` round-trips within 2 percentage points of `l`, which signals the requested color was inside the sRGB gamut (an out-of-gamut request gets silently clipped by Typst's color conversion, shifting its lightness away from `l`).
#let oklch-safe(l, c, h) = {
  let chroma = c
  let color = rgb(oklch(l, chroma, h))
  let steps = 0
  while calc.abs(oklch(color).components().at(0) - l) > 2% and steps < 40 {
    chroma = chroma * 0.92
    color = rgb(oklch(l, chroma, h))
    steps += 1
  }
  color
}

// (lightness, chroma * cos(hue), chroma * sin(hue)) — Cartesian OKLab, for measuring perceptual distance between colors.
#let oklab-of(c) = {
  let (l, ch, h, ..) = oklch(c).components()
  (l / 100%, ch * calc.cos(h), ch * calc.sin(h))
}

// Euclidean distance between two colors in OKLab; below about 0.08 they read as the same color.
#let delta-e(a, b) = {
  let (l1, a1, b1) = oklab-of(a)
  let (l2, a2, b2) = oklab-of(b)
  calc.sqrt((l1 - l2) * (l1 - l2) + (a1 - a2) * (a1 - a2) + (b1 - b2) * (b1 - b2))
}

// Fixed hue and target chroma of each semantic color, so that "danger" always reads as red, "warning" as amber, "success" as green and "info" as blue.
#let semantic-hues = (
  danger:  (27deg, 0.18),
  warning: (68deg, 0.15),
  success: (150deg, 0.14),
  info:    (255deg, 0.14),
)

// The most vivid color at (hue, chroma) that still reads on `surface` (a contrast of at least `target`) and stays visually distinct (an OKLab distance of at least 0.08) from every color in `avoid`, typically the palette's own accents. Scans lightness from a vivid midpoint outward, away from the surface's own lightness, so lighter surfaces get a darker, still-vivid color and darker surfaces get a lighter one.
#let vivid-semantic(hue, chroma, surface, avoid, target: 3.5) = {
  let surface-light = lightness(surface) > 50%
  let start = if surface-light { 72% } else { 22% }
  let stop = if surface-light { 20% } else { 78% }
  let step = if surface-light { -1% } else { 1% }
  let l = start
  let found = none
  while (step < 0% and l >= stop) or (step > 0% and l <= stop) {
    let candidate = oklch-safe(l, chroma, hue)
    if contrast(candidate, surface) >= target and avoid.all(a => delta-e(candidate, a) >= 0.08) {
      found = candidate
      break
    }
    l += step
  }
  if found == none { oklch-safe(stop, chroma, hue) } else { found }
}

// Semantic colors vivid enough to read as red/amber/green/blue, chosen so each is legible on the palette's card color (`bg-alt`, where they render as icon-grid and flow-row titles) and distinct from the palette's own accents.
#let derive-semantic(colors) = {
  let avoid = (colors.accent-primary, colors.accent-secondary)
  semantic-hues.pairs().fold((:), (acc, pair) => {
    let (name, hc) = pair
    acc.insert(name, vivid-semantic(hc.at(0), hc.at(1), colors.bg-alt, avoid))
    acc
  })
}

// `accent-secondary` made legible on `dark`: the same hue and chroma, moved one OKLCH lightness point at a time (raised on a dark surface, lowered on a light one) until it reaches `target` against `dark` and every stop of the gradient, 5:1 by default for a margin above the 4.5:1 minimum; it stops at the ends of the lightness range, where the minimum may be all that is reachable. Every accent drawn on a dark surface uses it.
#let derive-accent-on-dark(colors, target: 5.0) = {
  let (l, ch, h, ..) = oklch(colors.accent-secondary).components()
  let color = colors.accent-secondary
  // A light `dark` (light mode) needs a darker accent; a dark one needs a lighter accent.
  let step = if lightness(colors.dark) > 60% { -1% } else { 1% }
  while worst-contrast(color, dark-surfaces(colors)) < target and ((step > 0% and l < 98%) or (step < 0% and l > 5%)) {
    l += step
    color = oklch-safe(l, ch, h)
  }
  color
}

// Light mode of a palette: `dark` becomes a light surface in the hue of the deep color (OKLCH lightness 0.90, low chroma), so that covers, section openers and panels are light with dark text; `accent-primary` keeps the deep color for titles on paper.
#let derive-light-mode(colors) = {
  let (_, ch, h, ..) = oklch(colors.dark).components()
  let surface = oklch-safe(90%, calc.min(0.05, ch * 0.6 + 0.01), h)
  let result = colors
  result.insert("dark", surface)
  result.insert("gradient", gradient.linear(surface, oklch-safe(85%, calc.min(0.06, ch * 0.7 + 0.01), h), angle: 135deg))
  result
}

// Complete light palette from one color, which becomes `accent-primary` (darkened in the same hue when it is too light to read on cards). The other tokens keep the lightness hierarchy the layouts expect (light background, dark surfaces, dark text), and the light tokens form a paper system in the hue of the color: off-white background, cards and dividers.
#let derive-palette(primary) = {
  let hue         = oklch(primary).components().at(2)
  let bg          = rgb(oklch(97.5%, 0.010, hue))
  let bg-alt      = rgb(oklch(94.2%, 0.020, hue))
  // `accent-primary` also draws links at body size on the page background and card titles on cards, so it is darkened until it reaches 4.6:1 on both.
  let accent      = {
    let col = ensure-max-lightness(primary, 58%)
    let steps = 0
    while worst-contrast(col, (bg, bg-alt)) < 4.6 and steps < 12 {
      col = col.darken(8%)
      steps += 1
    }
    col
  }
  let dark        = ensure-max-lightness(primary.darken(65%), 25%)
  let deepest     = ensure-max-lightness(primary.darken(75%), 18%)
  let accent2     = ensure-max-lightness(primary.darken(28%), 55%)
  let gray-text   = ensure-max-lightness(primary.desaturate(85%).darken(35%), 50%)

  (
    bg:               bg,
    bg-alt:           bg-alt,
    text-primary:     deepest,
    text-muted:       gray-text,
    accent-primary:   accent,
    accent-secondary: accent2,
    stroke-subtle:    rgb(oklch(88%, 0.023, hue)),
    dark:             dark,
  )
}
