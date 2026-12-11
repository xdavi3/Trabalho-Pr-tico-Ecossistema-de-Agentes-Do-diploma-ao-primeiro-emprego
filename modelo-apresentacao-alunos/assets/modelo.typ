// Modelo da apresentação do trabalho "Ecossistema de Agentes" (Inteligência Artificial, BSI, Ifes Campus Serra). Os alunos editam só apresentacao.typ, na pasta acima desta; este arquivo monta a capa, o encerramento e as referências a partir dos dados preenchidos lá e repassa as funções de slide da biblioteca.
#import "typan/lib.typ": *
#import "typan/core/state.typ": current-layout, open-slide
#import "typan/core/utils.typ": title-on-dark
#import "logo.typ": com-logo-ifes
#import "desenho.typ": caixa, seta, etiqueta, moldura, figura, cores-do-slide
#import "ecossistema.typ": ecossistema

// Dados fixos da disciplina, mostrados na capa e no rodapé.

#let _disciplina = ("Ecossistema de Agentes", "Inteligência Artificial", "Prof. Dr. Sérgio Nery Simões")
#let _instituicao = "Ifes · Campus Serra · Bacharelado em Sistemas de Informação"
#let _marca-de-exemplo = "exemplo fictício"

// Opções aceitas em `apresentacao`.

#let _layouts = ("split", "editorial", "classic", "minimal", "beamer")
#let _modos = ("dark", "light")
#let _paletas = ("navy", "slate", "carmine", "wine", "pine", "plum", "beamer", "black", "orange", "yellow", "bluish-green", "vermillion", "blue", "reddish-purple", "teal", "terracotta", "forest", "magenta", "cobalt", "violet", "raspberry")
#let _maximo-de-alunos = 6

// Conteúdo da caixa da capa no layout "beamer": "titulo" (só o título, com a disciplina e os nomes abaixo, no papel), "titulo-e-disciplina" (título e disciplina na caixa, nomes abaixo) ou "tudo" (título, disciplina e nomes na caixa).
#let _caixa-beamer = "titulo-e-disciplina"

// Dados do grupo, gravados por `apresentacao` e lidos pela capa e pelo encerramento.
#let _dados = state("dados-da-apresentacao", none)

// Linhas da disciplina na capa, sem itálico; a apresentação de exemplo leva a marca de exemplo na primeira linha.
#let _linhas-da-disciplina(d) = {
  let linhas = if d.exemplo { (_disciplina.first() + " · " + _marca-de-exemplo,) + _disciplina.slice(1) } else { _disciplina }
  text(style: "normal", linhas.join(linebreak()))
}

// Nomes dos alunos em negrito, na cor dada, com " · " entre eles; cada nome fica inteiro numa linha.
#let _nomes(alunos, cor) = {
  set text(fill: cor, weight: "bold", style: "normal")
  alunos.map(box).join(h(0.5em) + sym.dot.c + h(0.5em))
}

// Capa no layout "beamer": página clara com uma caixa arredondada na cor escura da paleta e o restante abaixo dela, no papel.
#let _capa-beamer(d) = context {
  let (colors: c, fonts: f, sizes: sz) = current-tokens.get()
  let tinta = title-on-dark(c)
  let disciplina(cor) = text(font: f.body, size: sz.h2, fill: cor, _linhas-da-disciplina(d))
  let disciplina-na-caixa = _caixa-beamer in ("titulo-e-disciplina", "tudo")
  let nomes-na-caixa = _caixa-beamer == "tudo"
  show: com-logo-ifes.with(c.bg)
  open-slide(counted: false)
  align(center + horizon)[
    #block(width: 88%, fill: c.dark, radius: 14pt, inset: (x: 1.2cm, y: 0.8cm))[
      #text(font: f.heading, size: sz.title, weight: "bold", fill: tinta)[#d.titulo]
      #if disciplina-na-caixa [
        #v(0.2em)
        #disciplina(c.text-muted-on-dark)
      ]
      #if nomes-na-caixa [
        #v(0.1em)
        #_nomes(d.alunos, tinta)
      ]
    ]
    #v(0.9em)
    #if not disciplina-na-caixa [
      #disciplina(c.text-muted)
      #v(0.5em)
    ]
    #if not nomes-na-caixa [
      #_nomes(d.alunos, c.text-primary)
      #v(0.6em)
    ]
    #text(font: f.body, size: sz.small, fill: c.text-muted)[#_instituicao · #d.data]
  ]
}

// Capa nos outros layouts: a capa da biblioteca, com a disciplina e os nomes dos alunos no subtítulo.
#let _capa-padrao(d, layout) = context {
  let c = current-tokens.get().colors
  let capa-escura = layout in ("split", "editorial")
  let cor-dos-nomes = (classic: c.accent-primary, minimal: c.text-primary).at(layout, default: title-on-dark(c))
  // No layout "classic", o título ocupa toda a largura no alto da capa e termina antes da logo, e a data vai na linha da instituição, para a capa caber com seis nomes.
  let titulo = if layout == "classic" { block(width: 100% - 1.9in, d.titulo) } else { d.titulo }
  let rodape = if layout == "classic" { (institution: _instituicao + " · " + d.data, date: none) } else { (:) }
  show: com-logo-ifes.with(if capa-escura { c.dark } else { c.bg })
  slide-title(title: titulo, ..rodape, subtitle: [
    #_linhas-da-disciplina(d)
    #v(0.4cm)
    #_nomes(d.alunos, cor-dos-nomes)
  ])
}

// Capa da apresentação: título do módulo, disciplina, nomes dos alunos, instituição, data e logo do Ifes.
#let capa() = context {
  let d = _dados.get()
  let layout = current-layout.get()
  if layout == "beamer" { _capa-beamer(d) } else { _capa-padrao(d, layout) }
}

// Slide de encerramento, com o nome e o e-mail de cada aluno e o endereço do repositório.
#let encerramento() = context {
  let d = _dados.get()
  let contatos = d.alunos.zip(d.emails).map(((nome, email)) => nome + " · " + email)
  slide-closing(contact: contatos + ("Repositório: " + d.repositorio,))
}

// Figura do ecossistema nas cores da paleta, com o módulo do grupo em destaque. `destaque` aceita o número de outro módulo ou `none`, para a figura sem destaque.
#let figura-ecossistema(destaque: auto) = context {
  let modulo = if destaque == auto { _dados.get().modulo } else { destaque }
  ecossistema(modulo)
}

// Slide de referências, no estilo da ABNT, com as obras de referencias.bib citadas nos slides.
#let referencias() = slide-references(bibliography("../referencias.bib", style: "associacao-brasileira-de-normas-tecnicas"))

// Configuração da apresentação, usada com `#show: apresentacao.with(...)` no início de apresentacao.typ. Confere os dados do grupo e as opções de aparência e prepara os slides; `exemplo: true` marca a apresentação de exemplo como fictícia na capa e no rodapé.
#let apresentacao(
  modulo: 1,
  nome-do-modulo: "",
  alunos: (),
  emails: (),
  repositorio: "",
  data: "11/12/2026",
  layout: "editorial",
  paleta: "navy",
  modo: "dark",
  exemplo: false,
  corpo,
) = {
  // Um único aluno pode vir como texto, sem a vírgula final que o Typst pede numa lista de um item.
  let alunos = if type(alunos) == str { (alunos,) } else { alunos }
  let emails = if type(emails) == str { (emails,) } else { emails }
  assert(type(modulo) == int and modulo >= 1, message: "Em `modulo`, informe o número do módulo, sem aspas (por exemplo, modulo: 3).")
  assert(nome-do-modulo != "", message: "Informe o nome do módulo em `nome-do-modulo`.")
  assert(alunos.len() >= 1 and alunos.len() <= _maximo-de-alunos, message: "Informe de um a " + str(_maximo-de-alunos) + " nomes em `alunos`.")
  assert(emails.len() == alunos.len(), message: "Informe um e-mail para cada aluno, na mesma ordem de `alunos`.")
  assert(repositorio != "", message: "Informe o endereço do repositório em `repositorio`.")
  assert(layout in _layouts, message: "Layout desconhecido: \"" + layout + "\". Opções: " + _layouts.join(", ") + ".")
  assert(modo in _modos, message: "Modo desconhecido: \"" + modo + "\". Opções: " + _modos.join(", ") + ".")
  assert(paleta in _paletas or paleta.starts-with("#"), message: "Paleta desconhecida: \"" + paleta + "\". Opções: " + _paletas.join(", ") + ", ou uma cor em hexadecimal, como \"#13294B\".")

  let rotulo = "Módulo " + str(modulo)
  let titulo = rotulo + ": " + nome-do-modulo
  let titulo-do-rodape = rotulo + (if exemplo { " (" + _marca-de-exemplo + ")" } else { "" }) + " · " + nome-do-modulo
  show: initialize-deck.with(
    layout: layout,
    palette: paleta,
    mode: modo,
    fonts: "builtin",
    lang: "pt",
    title: titulo,
    short-title: titulo-do-rodape,
    subtitle: none,
    authors: (),
    institution: _instituicao,
    date: data,
    logo: none,
    overflow: "error",
  )
  // Cores da paleta em hexadecimal, lidas por figuras/fonte/grafico_em_python.py com `typst query`.
  context {
    let c = current-tokens.get().colors
    [#metadata((principal: c.accent-primary.to-hex(), destaque: c.accent-secondary.to-hex(), texto: c.text-primary.to-hex(), texto-suave: c.text-muted.to-hex(), fundo: c.bg.to-hex(), fundo-suave: c.bg-alt.to-hex(), linha: c.stroke-subtle.to-hex()))<cores-do-slide>]
  }
  _dados.update((modulo: modulo, titulo: titulo, alunos: alunos, emails: emails, repositorio: repositorio, data: data, exemplo: exemplo))
  corpo
}
