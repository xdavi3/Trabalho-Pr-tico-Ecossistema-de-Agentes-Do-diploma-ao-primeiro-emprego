# Typan

Presentation slides for [Typst](https://typst.app), with independent layouts, palettes and font sets. The name joins *Ty*pst with the Greek *pan*, "all": one package for the whole range of slides, from five layouts and 21 palettes to dark and light modes. Change the look of a whole deck with one line; the content stays untouched.

## Features

- **One function per slide**: every slide type is named `slide-*` (`slide`, `slide-section`, `slide-title`...), so an editor lists them all as you type.
- **Five layouts**: `classic`, `editorial`, `minimal`, `split` and `beamer` (after the Madrid theme of LaTeX Beamer).
- **21 palettes** in three collections of seven (academic, accessible, expressive), all checked for WCAG contrast in both modes, plus a full palette derived from any color you pass.
- **Dark and light mode**: `mode: "light"` turns covers, section openers and panels into light surfaces, each palette with its own light color.
- **Six font sets**: the default `builtin` uses only the fonts embedded in Typst, so a deck works with nothing installed; five more use fonts that this embedded copy does not include (see the end of Quick start), including `scholarly` (Libertinus) with its own math font and `institutional` (Noto Serif and Roboto).
- **Beamer navigation bar**, optional in the `beamer` layout: `layout-options: (navigation: true)`.
- **Components** for cards, metrics, process flows, proportional grids, chat bubbles for language-model examples and Beamer-style titled blocks, sharing one vocabulary.
- **Citations and figures**: a references slide built from a `.bib` file, with `@key` citations anywhere in the deck, and an image slide that fits any figure beside the text.
- **Charts from data**: bar and line charts in the theme's colors, from labels and values.
- **Speaker notes** with `speaker-note[...]`, stored as metadata that `typst eval 'query(<speaker-note>)' --in deck.typ` reads (for example, to export them to the pdfpc presenter; Typst versions before 0.15 use `typst query`).
- **Academic metadata**: authors with numbered affiliations, several institutions, dates written out in the deck language, a short title for the footer and an institutional banner on the cover.
- **Configurable footer**, automatic slide numbering, section tracking and an overflow warning when a slide does not fit.
- **English and Portuguese** default texts, following the deck language.
- **16:9 slides**, in every layout.

## Quick start

Keep the `typan/` folder next to your deck (this works the same in VSCodium/Tinymist and on typst.app):

```typ
#import "typan/lib.typ": *

#show: initialize-deck.with(
  layout: "editorial",   // classic | editorial | minimal | split | beamer
  palette: "pine",       // catalog name or a color, e.g. "#6C4EE3"
  mode: "dark",          // dark | light
  fonts: "academic",     // builtin (default, nothing to install) | academic | executive | lecture | scholarly | institutional
  title: "Presentation Title",
  subtitle: "A one-line description of the talk",
  authors: ("Author Name",),
  institution: "Institution",
  date: "2026",
)

#slide-title()

#slide-section[Results]

#slide(title: "External Validation Performance")[
  #metrics-row((
    (value: "0.87", label: "AUC-ROC", caption: "95% CI: 0.84–0.90"),
    (value: "81%", label: "Sensitivity", caption: "Youden threshold"),
  ))
  #note-box(kind: "success", title: "Generalization")[
    AUC dropped only 0.02 from internal to external validation.
  ]
]

#slide-closing(contact: ("author@example.org",))
```

With the default `builtin` fonts, `typst compile deck.typ` is enough. The other font sets need their font families installed, or a folder with them passed to the compiler:

```bash
typst compile --font-path FONT_FOLDER deck.typ
```

Typst does not load fonts from project folders by itself. On typst.app, upload the fonts to the project; in Tinymist, point `tinymist.fontPaths` to the font folder.

### As a local package

```bash
mkdir -p ~/.local/share/typst/packages/local/typan/0.4.3
cp -r typan/* ~/.local/share/typst/packages/local/typan/0.4.3/
```

and, in a deck, `#import "@local/typan:0.4.3": *`.

### This copy

This folder is an embedded copy of the library only: `lib.typ`, `slides.typ`, `layouts/`, `components/`, `themes/`, `core/`, `typst.toml`, `LICENSE` and this file. The fonts, the manual, the cheatsheet, the catalogs, the example decks, the tests and the development scripts belong to the full Typan distribution and are not included here.

## Palettes

Three collections of seven palettes, each with its own personality. The **academic** collection (`slate`, `carmine`, `wine`, `navy`, `pine`, `plum`, `beamer`) is institutional and classic: deep colors, warm paper, discreet accents; `navy` is the default. The **accessible** collection (`black`, `orange`, `bluish-green`, `yellow`, `blue`, `vermillion`, `reddish-purple`) takes one palette per color of the Okabe-Ito palette, with its Okabe-Ito partner as the accent, so that the pair stays distinguishable with color vision deficiencies. The **expressive** collection (`teal`, `terracotta`, `forest`, `magenta`, `cobalt`, `violet`, `raspberry`) has mid, saturated tones on near-white paper, for outreach and events. Every palette works in both modes: `mode: "light"` uses its own light surface. Any color also works: `palette: "#6C4EE3"` derives a complete palette from it.

## Quick reference

| Where | What |
|---|---|
| `initialize-deck` | `layout`, `layout-options`, `palette`, `mode`, `fonts`, `title`, `short-title`, `subtitle`, `authors`, `institution`, `date`, `logo`, `banner`, `kicker`, `footer`, `overflow`, `lang`, `region` |
| Slides | `slide` (`title`, `kicker`), `slide-section`, `slide-title`, `slide-agenda`, `slide-split`, `slide-image`, `slide-focus`, `slide-checkpoint`, `slide-references`, `slide-tokens`, `slide-palettes`, `slide-closing` |
| Cards | `note-box`, `titled-block`, `two-cards`, `icon-grid`, `steps-row`, `flow-row`, with items `(title:, body:, icon:, kind:)` |
| Metrics | `metric-tile`, `metrics-row`, `stat-cards`, with items `(value:, label:, caption:)` |
| Layout and conversation | `grid-cols`, `grid-rows` with proportions such as `"60/40"`; `chat` with messages `(role:, body:, name:)` |
| Charts and notes | `bar-chart`, `line-chart` with `labels` and `values` or `series`, and `alt` for screen readers; `speaker-note[...]`, read with `typst eval 'query(<speaker-note>)'` (or `typst query` before Typst 0.15) |
| Theme | `theme-report`, `validate-theme`, `contrast`, `readable-on`, `kind-color`, `get-palette`, `current-tokens` |
| `kind` | `"accent"`, `"info"`, `"success"`, `"warning"`, `"danger"`, `"neutral"` |
| `footer` | `auto`, `none`, `"plain"`, `"rule"`, `"band"`, `"segments"` or a dictionary, e.g. `(style: "band", left: ("author",), right: ("number",))` |
| `overflow` | `"mark"` (warning band on the extra page), `"error"`, `"ignore"` |
| `lang` | `"en"` (default) or `"pt"` |

## Project structure

```text
typan/
├── lib.typ          public API: initialize-deck, slides, components
├── slides.typ       full-page slide functions
├── layouts/         base.typ + classic, editorial, minimal, split, beamer
├── components/      cards, metrics, flow
├── themes/          palette catalog and palette resolution
└── core/            state, tokens, footer, contrast, validation, i18n
```

## Requirements and scope

- **Typst version**: requires Typst 0.15.1 or later, the version the library is developed and tested with (`compiler` in `typst.toml`).
- **Slide format**: 16:9 only; there is no 4:3 mode.
- **Sections**: the navigation bar of the `beamer` layout lists all sections side by side and is designed for up to six, which is also the recommended maximum for a talk.

## Credits and licenses

- Code: MIT (see [`LICENSE`](LICENSE)).
- Palette colors taken from or inspired by external references; this project is not affiliated with any of them:
  - `cobalt`, `violet` and `raspberry`: grade 60 of the blue, purple and magenta families of the [IBM Carbon Design System](https://carbondesignsystem.com) color scale (`@carbon/colors`, Apache 2.0).
  - Accessible collection: the palette of Masataka Okabe and Kei Ito, *Color Universal Design* (2008), as popularized by Bang Wong, *Points of view: Color blindness*, Nature Methods 8, 441 (2011).
  - `slate`: colors of the Financial Times (`o-colors` package of the Origami design system).
  - `carmine`: Harvard crimson and the neutrals of Harvard Medical School.
  - `navy`: Oxford blue, the official color of the University of Oxford.
  - `beamer`: the colors of the Madrid theme of LaTeX Beamer.
  - `pine`: the "pine" color of the xkcd color survey.
  - `institutional` font set: the typefaces of the University of Oxford visual identity.
- The `beamer` layout is inspired by the Madrid theme of the LaTeX Beamer class; its navigation bar, by the mini-frames of the Berlin and Frankfurt themes.
- Libertinus Sans and Libertinus Math: SIL Open Font License, from the [Libertinus](https://github.com/alerque/libertinus) project.
- Noto Serif and Roboto: SIL Open Font License, from [Google Fonts](https://fonts.google.com).
