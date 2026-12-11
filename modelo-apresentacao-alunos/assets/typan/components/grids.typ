// Grids with proportions, for content placed side by side or stacked inside a slide. `ratio` takes the proportions as text ("60/40", "1/2/1"), as a number of equal parts (3), or as an array of track sizes ((2fr, 1fr), (40%, 1fr)); the cells follow as content blocks, one per part.

#import "../core/state.typ": current-tokens

// Track sizes from a ratio: text and numbers become fractions, an array is used as given.
#let tracks(ratio) = {
  if type(ratio) == int { return (1fr,) * ratio }
  if type(ratio) == array { return ratio }
  assert(type(ratio) == str and ratio.match(regex("^\d+(\.\d+)?(/\d+(\.\d+)?)+$")) != none, message: "ratio must be text such as \"60/40\" or \"1/2/1\", a number of equal parts, or an array of track sizes; got " + repr(ratio) + ".")
  ratio.split("/").map(p => float(p) * 1fr)
}

// Checks that there is one cell per part.
#let check-cells(sizes, cells, name) = assert(cells.len() == sizes.len(), message: name + " has " + str(sizes.len()) + " parts but " + str(cells.len()) + " cells were given.")

// Columns with proportions, e.g. `#grid-cols("60/40")[left][right]`. `gutter` defaults to the theme's column gutter.
#let grid-cols(ratio, gutter: auto, ..cells) = context {
  let sizes = tracks(ratio)
  let cells = cells.pos()
  check-cells(sizes, cells, "grid-cols")
  grid(columns: sizes, column-gutter: if gutter == auto { current-tokens.get().spacing.gutter } else { gutter }, ..cells)
}

// Rows with proportions of the height left on the slide, e.g. `#grid-rows("35/65")[top][bottom]`; a row may hold a `grid-cols`. Each row has the height its proportion gives, whatever it holds, so content taller than its row runs into the next one: the proportions must leave room for the content. `gutter` defaults to half the theme's column gutter.
#let grid-rows(ratio, gutter: auto, ..cells) = context {
  let sizes = tracks(ratio)
  let cells = cells.pos()
  check-cells(sizes, cells, "grid-rows")
  block(width: 100%, height: 1fr, grid(rows: sizes, row-gutter: if gutter == auto { current-tokens.get().spacing.gutter / 2 } else { gutter }, ..cells))
}
