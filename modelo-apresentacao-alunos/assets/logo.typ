// Logo do Ifes na capa, conforme o manual da marca: a logo branca sobre fundo escuro e a colorida, num contêiner branco, sobre fundo claro, sempre no canto superior direito.

#let _texto-alternativo = "Logo do Instituto Federal do Espírito Santo"
#let _margem-direita = 0.5in
#let _margem-superior = 0.35in

// Verdadeiro quando a cor é escura (luminância abaixo da metade).
#let cor-escura(cor) = {
  let (r, g, b, ..) = rgb(cor).components()
  0.2126 * r / 100% + 0.7152 * g / 100% + 0.0722 * b / 100% < 0.5
}

// A logo na versão certa para a cor do fundo.
#let logo-ifes(fundo) = if cor-escura(fundo) {
  image("logos/logo_ifes_branco.png", height: 0.66in, alt: _texto-alternativo)
} else {
  box(fill: white, radius: 6pt, inset: (x: 9pt, y: 7pt), image("logos/logo_ifes.png", height: 0.56in, alt: _texto-alternativo))
}

// Põe a logo no canto superior direito das páginas criadas por `corpo` (a capa), sobre o fundo da cor dada.
#let com-logo-ifes(fundo, corpo) = {
  set page(foreground: place(top + right, dx: -_margem-direita, dy: _margem-superior, logo-ifes(fundo)))
  corpo
}
