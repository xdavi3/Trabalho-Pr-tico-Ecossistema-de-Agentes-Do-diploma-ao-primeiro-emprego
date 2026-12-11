// Card components. Every card uses the same fields: `title`, `body`, `icon` and `kind` ("accent", "info", "success", "warning", "danger" or "neutral"). Cards placed side by side share the height of their row.

#import "../core/state.typ": current-tokens
#import "../core/contrast.typ": readable-on
#import "../core/utils.typ": kind-color, block-tint, equal-height-grid, inline-icon, text-on-dark

// Call-out box with a side bar in the color of `kind`. Semantic kinds (info, success, warning, danger) get a tinted background; "accent" and "neutral" use `bg-alt`.
#let note-box(kind: "accent", title: none, body) = context {
  let tokens = current-tokens.get()
  let (colors: c, sizes: sz) = tokens

  let border = kind-color(c, kind, neutral: c.stroke-subtle)
  let tinted = kind in ("info", "success", "warning", "danger")
  let background = if tinted { border.lighten(90%) } else { c.bg-alt }
  // A "neutral" border is a divider tone, too faint for text.
  let title-color = if kind == "neutral" { c.text-primary } else { border }

  block(
    width: 100%,
    fill: background,
    stroke: (left: 3.5pt + border),
    inset: (x: 14pt, y: 12pt),
    radius: (right: tokens.radius),
  )[
    #set text(fill: c.text-primary)
    #if title != none [
      #text(weight: "bold", size: sz.label, fill: title-color)[#title]
      #v(0.25em)
    ]
    #body
  ]
}

// Box with a title bar, like a Beamer block (definition, theorem, example). The bar takes the color of `kind`, with its title in the readable text color on it; the body sits on a light tint of the same color. Without a title, the bar becomes a thin top edge.
#let titled-block(kind: "accent", title: none, body) = context {
  let tokens = current-tokens.get()
  let (colors: c, sizes: sz) = tokens
  let bar = kind-color(c, kind)
  let r = tokens.radius

  stack(
    if title != none {
      block(width: 100%, fill: bar, radius: (top: r), inset: (x: 14pt, y: 8pt), below: 0pt,
        text(weight: "bold", size: sz.label, fill: readable-on(bar))[#title])
    } else {
      block(width: 100%, height: 4pt, fill: bar, radius: (top: r), below: 0pt)
    },
    block(width: 100%, fill: block-tint(bar, c.bg), radius: (bottom: r), inset: (x: 14pt, y: 12pt))[
      #set text(fill: c.text-primary)
      #body
    ],
  )
}

// Two comparison cards, each (title:, body:, icon: none, kind: "accent"). `body` is content or an array of items, shown as a list.
#let two-cards(c1, c2) = context {
  let tokens = current-tokens.get()
  let (colors: c, sizes: sz) = tokens

  let render(item, height) = {
    let tone = kind-color(c, item.at("kind", default: "accent"))
    let icon = item.at("icon", default: none)
    block(
      width: 100%,
      height: height,
      breakable: false,
      fill: tone.lighten(92%),
      stroke: 1pt + tone.lighten(60%),
      radius: tokens.radius,
      inset: 16pt,
    )[
      #text(size: sz.body, weight: "bold", fill: tone)[#if icon != none [#inline-icon(icon)~~]#item.title]
      #v(0.4em)
      #if type(item.body) == array { list(..item.body) } else { item.body }
    ]
  }

  equal-height-grid((c1, c2), render, columns: 2, gutter: tokens.spacing.gutter)
}

// Grid of short cards, each (title:, body:, icon: none, kind: "neutral"), in `cols` columns.
#let icon-grid(items, cols: 4) = context {
  let tokens = current-tokens.get()
  let (colors: c, sizes: sz) = tokens

  let render(it, height) = {
    let tone = kind-color(c, it.at("kind", default: "neutral"))
    let icon = it.at("icon", default: none)
    block(
      width: 100%,
      height: height,
      breakable: false,
      fill: c.bg-alt,
      stroke: 0.8pt + c.stroke-subtle,
      radius: tokens.radius,
      inset: 12pt,
    )[
      #text(size: sz.label, weight: "bold", fill: tone)[#if icon != none [#inline-icon(icon)~~]#it.title]
      #v(0.3em)
      #text(size: sz.small, fill: c.text-primary)[#it.body]
    ]
  }

  equal-height-grid(items, render, columns: cols, gutter: 0.6cm)
}

// "N options + 1 winner" comparison. Each item is (value:, label:, caption: "", highlight: false): `value` large, `caption` below it and `label` as the name. The highlighted item uses the palette gradient; the others use `bg-alt`. With `height: auto` all cards take the height of the tallest one; a fixed height applies to all.
#let stat-cards(items, height: auto) = context {
  let tokens = current-tokens.get()
  let (colors: c, fonts: f, sizes: sz) = tokens

  let render(item, h) = {
    let hl = item.at("highlight", default: false)
    let on-dark = text-on-dark(c)
    let bg = if hl { c.gradient } else { c.bg-alt }
    let val-color = if hl { on-dark } else { c.accent-primary }
    let label-color = if hl { c.text-muted-on-dark } else { c.text-muted }
    let name-color = if hl { on-dark } else { c.accent-primary }

    block(
      width: 100%,
      height: if height == auto { h } else { height },
      radius: tokens.radius + 2pt,
      fill: bg,
      stroke: if hl { 1.5pt + c.accent-secondary } else { 1pt + c.stroke-subtle },
      inset: (x: 12pt, y: 0.3in),
      breakable: false,
      align(center, stack(
        pad(bottom: sz.stat * 0.25, text(font: f.heading, size: sz.stat, weight: "bold", fill: val-color)[#item.value]),
        text(font: f.body, size: sz.small, fill: label-color)[#item.at("caption", default: "")],
        v(0.35in),
        text(font: f.body, size: sz.label, weight: "bold", fill: name-color)[#item.label],
      )),
    )
  }

  equal-height-grid(items, render, columns: items.len(), gutter: tokens.spacing.gutter)
}
