// Deck metadata: authors with numbered affiliations, one or several institutions, dates given as `datetime`, and the short title used by the footer.

#import "i18n.typ": translations

// `value` as an array: `none` gives (), a single value gives a one-item array.
#let as-array(value) = if value == none { () } else if type(value) == array { value } else { (value,) }

// A date as text in language `lang`; a `datetime` is written out in full ("September 27, 2026", "27 de setembro de 2026"), anything else is kept as given.
#let format-date(date, lang) = {
  if type(date) == datetime { (translations.at(lang, default: translations.en).format-date)(date) } else { date }
}

// Authors as given to initialize-deck: one name, or an array whose items are names or dictionaries (name:, affiliation:), where `affiliation` is the 1-based index of an institution, or an array of indices. Returns `display`, the names with their affiliation indices as superscripts, `names`, the plain names, and `numbered`, whether any author has an affiliation.
#let normalize-authors(authors) = {
  let items = as-array(authors).map(a => if type(a) == dictionary { a } else { (name: a) })
  for a in items {
    assert("name" in a, message: "an author given as a dictionary needs a `name`; got " + repr(a) + ".")
  }
  let marks(a) = as-array(a.at("affiliation", default: none)).map(str).join(",")
  (
    display: items.map(a => {
      let m = marks(a)
      if m == none { [#a.name] } else { [#a.name#super(m)] }
    }),
    names: items.map(a => a.name),
    numbered: items.any(a => a.at("affiliation", default: none) != none),
  )
}

// Institutions as given to initialize-deck: one institution, or an array. Returns `display`, the institutions joined by " · ", each preceded by its index as a superscript when `numbered` is true, and `plain`, the same without indices; both are `none` when there is no institution.
#let normalize-institution(institution, numbered: false) = {
  let items = as-array(institution)
  if items.len() == 0 { return (display: none, plain: none) }
  (
    display: items.enumerate().map(((i, inst)) => if numbered { [#super(str(i + 1))#inst] } else { [#inst] }).join(" · "),
    plain: items.map(inst => [#inst]).join(" · "),
  )
}
