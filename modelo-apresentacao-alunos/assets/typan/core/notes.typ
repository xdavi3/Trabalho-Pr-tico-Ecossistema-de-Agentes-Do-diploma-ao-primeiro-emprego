// Speaker notes: `speaker-note` records a note for the page it stands on, without drawing anything, and `scripts/export-notes.sh` writes the notes of a compiled deck to a pdfpc file, the format read by the pdfpc presenter. Notes are kept as plain text, since pdfpc shows plain text.

// Plain text of a note: the text of every element in reading order, list items on lines of their own, formatting dropped.
#let plain(c) = {
  if type(c) == str { return c }
  if type(c) != content { return "" }
  if c.func() in (list.item, enum.item) { return "\n- " + plain(c.body) }
  if c.func() in (linebreak, parbreak) { return "\n" }
  if c.func() == [ ].func() { return " " }
  if c.has("text") { return c.text }
  if c.has("children") { return c.children.map(plain).join() }
  if c.has("body") { return plain(c.body) }
  ""
}

// A note for the page it stands on, written anywhere in a slide body; several notes on one page are joined in order.
#let speaker-note(body) = [#metadata(plain(body).replace(regex(" +\n"), "\n").trim()) <speaker-note>]
