// Color contrast as defined by WCAG 2.1 (relative luminance).

// Linearized sRGB channel.
#let channel(x) = {
  let v = x / 100%
  if v <= 0.03928 { v / 12.92 } else { calc.pow((v + 0.055) / 1.055, 2.4) }
}

#let rel-luminance(color) = {
  let (r, g, b, ..) = rgb(color).components()
  0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b)
}

// Contrast ratio between two colors, from 1 to 21.
#let contrast(a, b) = {
  let la = rel-luminance(a)
  let lb = rel-luminance(b)
  let hi = calc.max(la, lb)
  let lo = calc.min(la, lb)
  (hi + 0.05) / (lo + 0.05)
}

// Text color that is readable on `surface`: the surface mixed with white or black (whichever contrasts more), using the smallest mix that reaches `target`, found by bisection. The default target of 12 gives a crisp near-white or near-black; combine with `.transparentize()` for secondary text. When not even pure white or black reaches the target, the pure color is returned.
#let readable-on(surface, target: 12) = {
  let white = rgb("#FFFFFF")
  let black = rgb("#000000")
  let extreme = if contrast(white, surface) >= contrast(black, surface) { white } else { black }

  if contrast(extreme, surface) < target {
    extreme
  } else {
    let lo = 0%
    let hi = 100%
    let best = extreme
    let steps = 0
    while steps < 25 {
      let mid = (lo + hi) / 2
      let candidate = color.mix((surface, 100% - mid), (extreme, mid))
      if contrast(candidate, surface) >= target {
        best = candidate
        hi = mid
      } else {
        lo = mid
      }
      steps += 1
    }
    best
  }
}

// Lowest contrast of `ink` over a list of surfaces, such as the stops of a gradient.
#let worst-contrast(ink, surfaces) = calc.min(..surfaces.map(s => contrast(ink, s)))

// Secondary text color: `ink` mixed with the first surface, using the smallest share of ink (from 75%, in steps of 5%) that reaches `target` against every surface in the list, so that it reads on a whole gradient. When even pure `ink` does not reach it, `ink` is returned.
#let dimmed-on(ink, surfaces, target: 5.0) = {
  let shares = range(15, 21).map(i => i * 5%)
  let mixes = shares.map(s => color.mix((ink, s), (surfaces.first(), 100% - s)))
  let found = mixes.find(m => worst-contrast(m, surfaces) >= target)
  if found == none { ink } else { found }
}
