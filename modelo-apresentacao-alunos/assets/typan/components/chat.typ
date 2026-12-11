// Conversation with a language model, as chat bubbles. Each message is a dictionary with `role` ("user", "assistant" or "system"), `body` (content) and an optional `name` shown instead of the role, such as the model's name. The user speaks on the right in the primary accent, the assistant on the left on a card, and the system in the center, muted and in italics. Role labels follow the deck language.

#import "../core/state.typ": current-tokens
#import "../core/contrast.typ": readable-on
#import "../core/i18n.typ": tr

// `size` scales the text of the bubbles (1 is the small text size); `width` is the widest a bubble grows, as a share of the line.
#let chat(size: 1, width: 75%, ..messages) = context {
  let tokens = current-tokens.get()
  let (colors: c, fonts: f, sizes: sz) = tokens
  let body-size = sz.small * size
  for m in messages.pos() {
    assert(type(m) == dictionary and "role" in m and "body" in m, message: "each chat message is a dictionary with `role` and `body`, such as (role: \"user\", body: [...]); got " + repr(m) + ".")
  }
  let label(m) = text(font: f.body, size: body-size * 0.72, weight: "bold", tracking: 1pt, fill: c.text-muted)[#upper(m.at("name", default: tr("chat-" + m.role)))]
  let bubble(m) = {
    assert(m.role in ("user", "assistant", "system"), message: "chat role must be \"user\", \"assistant\" or \"system\"; got " + repr(m.role) + ".")
    if m.role == "system" {
      return align(center, block(width: width, inset: (x: 12pt, y: 8pt), radius: tokens.radius, stroke: (dash: "dashed", paint: c.stroke-subtle, thickness: 0.8pt))[
        #set align(center)
        #label(m)
        #v(0.15em, weak: true)
        #text(size: body-size, style: "italic", fill: c.text-muted, m.body)
      ])
    }
    let user = m.role == "user"
    let fill = if user { c.accent-primary } else { c.bg-alt }
    let ink = if user { readable-on(c.accent-primary) } else { c.text-primary }
    align(if user { right } else { left }, stack(
      spacing: 0.3em,
      align(if user { right } else { left }, label(m)),
      box(width: auto, block(
        fill: fill,
        stroke: if user { none } else { 0.6pt + c.stroke-subtle },
        inset: (x: 12pt, y: 9pt),
        radius: if user { (top-left: 12pt, bottom-left: 12pt, top-right: 12pt, bottom-right: 3pt) } else { (top-left: 12pt, top-right: 12pt, bottom-right: 12pt, bottom-left: 3pt) },
      )[
        #set text(size: body-size, fill: ink)
        #set align(left)
        #m.body
      ]),
    ))
  }
  // A user or assistant bubble sits in a grid column `width` wide, on its side of the line: short messages stay narrow, aligned to that side, and long ones wrap at `width`.
  stack(spacing: 0.7em, ..messages.pos().map(m => if m.role == "system" { bubble(m) } else if m.role == "user" {
    grid(columns: (1fr, width), [], bubble(m))
  } else {
    grid(columns: (width, 1fr), bubble(m), [])
  }))
}
