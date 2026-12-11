// Palette resolution from a catalog name, a color (as a value or as hexadecimal text) or a dictionary of tokens.

#import "../core/engine-oklch.typ": derive-palette
#import "palettes.typ": palettes

// Hexadecimal color with 3 or 6 digits, with or without "#".
#let hex-color = regex("^#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$")

// A palette name returns the catalog palette; a color, as `rgb(...)` or as text such as "#6C4EE3", "6c4ee3" or "#63E", returns a palette derived from it; a dictionary is returned as is.
#let get-palette(theme-spec) = {
  if type(theme-spec) == str {
    let spec = theme-spec.trim()
    if spec in palettes {
      palettes.at(spec)
    } else if spec.match(hex-color) != none {
      derive-palette(rgb("#" + spec.trim("#", at: start)))
    } else {
      panic(
        "Invalid palette: " + repr(theme-spec) + ". Use a palette name ("
        + palettes.keys().join(", ")
        + ") or a hexadecimal color with 3 or 6 digits, such as \"#6C4EE3\"."
      )
    }
  } else if type(theme-spec) == color {
    derive-palette(theme-spec)
  } else if type(theme-spec) == dictionary {
    theme-spec
  } else {
    panic("Invalid palette: expected a name, a color or a dictionary of tokens; got " + str(type(theme-spec)) + ".")
  }
}
