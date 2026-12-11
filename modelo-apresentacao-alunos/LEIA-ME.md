# Modelo de apresentação: Ecossistema de Agentes

Modelo para a apresentação final do trabalho. Vocês alteram só três coisas: o arquivo `apresentacao.typ`, as figuras da pasta `figuras/` e, se citarem outras obras, o arquivo `referencias.bib`. O resto já está pronto.

## O que há na pasta

```
modelo-apresentacao/
├── LEIA-ME.md          este arquivo
├── TUTORIAL.pdf        como escrever os slides, passo a passo, com exemplos
├── apresentacao.typ    a apresentação do grupo: é aqui que vocês trabalham
├── referencias.bib     as obras citadas nos slides
├── figuras/            as figuras da apresentação do grupo
│   ├── desenhos.typ    as figuras desenhadas em Typst, nas cores do slide
│   ├── video.png       imagem provisória do quadro do vídeo
│   └── fonte/          o código da imagem provisória e um gráfico de exemplo em Python
├── exemplo/            uma apresentação pronta, para consulta
└── assets/             o motor do modelo: não precisa abrir nem alterar
```

- **`apresentacao.typ`** já traz os 16 slides na ordem da apresentação: capa, apresentação do módulo, problema, visão geral do método, construção do módulo, arquitetura, um caso passo a passo, contrato, demonstração, casos de teste, resultados, uma falha analisada, conclusão, limitações e próximos passos, agradecimento e referências.
- **`figuras/`** traz `desenhos.typ`, com a visão geral do método e o diagrama da arquitetura desenhados em Typst, com textos de orientação para vocês trocarem, e `video.png`, uma imagem provisória, com borda tracejada, para vocês substituírem pelo quadro do vídeo (veja "Figuras nas cores do slide").
- **`exemplo/`** traz a apresentação de um módulo 7 fictício, que não faz parte do trabalho: o código em `exemplo_modulo7.typ`, o resultado em `exemplo_modulo7.pdf` e as figuras dela, em `exemplo/figuras/`. Traz também `previa_do_modelo.pdf`, que mostra o modelo antes de ser preenchido.
- **`assets/`** guarda o que faz o modelo funcionar: a capa, a logo do Ifes, as peças de desenho, a figura do ecossistema e a biblioteca de slides.

## Como começar

1. Abram `exemplo/exemplo_modulo7.pdf` para ver aonde vocês vão chegar.
2. Compilem `apresentacao.typ` sem mudar nada, para conferir que tudo funciona (veja "Como compilar").
3. No início de `apresentacao.typ`, preencham os dados do grupo: `modulo` (o número), `nome-do-modulo`, `alunos` (os nomes completos, de um a seis), `emails` (na mesma ordem dos nomes) e `repositorio`. A capa, o rodapé e o slide de agradecimento são montados com esses dados.
4. Escolham a aparência nas três linhas seguintes: `layout`, `paleta` e `modo`. Os comentários ao lado listam as opções.
5. Preencham os slides, um por vez, trocando os textos de orientação pelos do grupo, nos slides e nas figuras de `figuras/desenhos.typ`. O `TUTORIAL.pdf` mostra como fazer cada tipo de slide.

## Como compilar

Usem o Typst 0.15.1 ou mais recente, de uma destas formas:

- **No navegador (typst.app):** criem um projeto vazio e enviem todo o conteúdo desta pasta, mantendo as subpastas como estão. Abram `apresentacao.typ` e o resultado aparece ao lado.
- **No VS Code:** instalem a extensão Tinymist e abram esta pasta inteira (Arquivo, Abrir Pasta). Com `apresentacao.typ` aberto, o comando "Typst Preview" mostra os slides ao lado do texto.
- **Na linha de comando:** baixem o Typst em github.com/typst/typst/releases e, nesta pasta, rodem `typst watch apresentacao.typ`, que gera `apresentacao.pdf` e o atualiza a cada vez que o arquivo é salvo.

Para compilar o exemplo pela linha de comando, rodem, nesta pasta, `typst compile --root . exemplo/exemplo_modulo7.typ`. No typst.app e no VS Code, basta abrir o arquivo.

Se o conteúdo de um slide não couber na página, a compilação para e informa, em inglês, a página em que esse slide começa; o `TUTORIAL.pdf` mostra a mensagem e como resolver. Um slide que não cabe fica melhor dividido em dois ou encurtado do que com a fonte menor.

## Figuras nas cores do slide

Há dois caminhos para as figuras, e os dois podem ser usados na mesma apresentação.

- **Figuras desenhadas em Typst.** Ficam em `figuras/desenhos.typ` e são montadas com peças prontas: `caixa`, `seta`, `etiqueta`, `moldura` e `figura`. Elas usam as cores da paleta escolhida em `apresentacao.typ` e mudam junto quando a paleta é trocada. O modelo traz `figura-metodo()` e `figura-arquitetura()`: troquem os textos e acrescentem ou tirem peças. A apresentação de exemplo tem outras três, em `exemplo/figuras/desenhos.typ`, para copiar e adaptar.
- **Figura do ecossistema.** `figura-ecossistema()` desenha a figura do enunciado nas cores da paleta e destaca sozinha o módulo informado em `modulo`.
- **Imagens prontas.** Telas do sistema, quadros de vídeo e gráficos feitos em outro programa são salvos em `figuras/` e postos no slide com `image("figuras/arquivo.png", alt: "...")`.
- **Gráficos em Python.** `figuras/fonte/grafico_em_python.py` é um exemplo com o matplotlib que lê as cores da paleta em `apresentacao.typ` e grava `figuras/grafico.png` com fundo transparente. Rodem, nesta pasta, `python3 figuras/fonte/grafico_em_python.py`; depois de trocar a paleta, rodem de novo. Exige o Typst e o matplotlib instalados.

O `TUTORIAL.pdf` mostra cada caminho com código e resultado. A subpasta `figuras/fonte/` também guarda o código da imagem provisória `video.png`; o comando `python3 figuras/fonte/gerar_figuras.py` gera essa imagem de novo e substitui o arquivo que estiver em `figuras/video.png`.

## Dicas para o conteúdo

- **Títulos.** O título de cada slide é uma frase que afirma a mensagem, como "O radar acertou 9 das 10 vagas mais aderentes", e não só o assunto, como "Resultados".
- **Figuras.** A visão geral do método é a figura mais importante da apresentação: o método inteiro numa figura só, da entrada à saída. Adaptem `figura-metodo()`, em `figuras/desenhos.typ`, ou troquem a chamada no slide por uma imagem do grupo. Na figura do ecossistema, o módulo do grupo já aparece em destaque.
- **Demonstração.** Gravem um vídeo curto do sistema funcionando com a formanda f01, ponham um quadro do vídeo em `figuras/video.png` e o endereço do vídeo no link do slide. Na apresentação, mostrem o sistema ao vivo ou o vídeo; o vídeo também serve de plano B.
- **Tabelas, gráfico e código.** Troquem os valores das tabelas pelos números do grupo, com vírgula decimal e o tamanho da amostra. No gráfico de resultados, troquem `labels` e `values` pelas métricas do caderno do módulo, em porcentagem. Nos blocos de código, ponham só o trecho que importa, com no máximo umas dez linhas.
- **Citações.** Para citar, escrevam `@` seguido da chave da obra: `@agno` produz "(Agno, 2026)". O slide de referências lista só as obras citadas. Para citar outra obra, acrescentem a entrada dela em `referencias.bib`; toda referência corresponde a uma obra real, consultada pelo grupo.

## Antes de entregar

- A apresentação cabe em 15 minutos, cronometrada.
- Cada slide tem uma ideia, de 6 a 8 linhas, e o título afirma a mensagem.
- Nenhum texto de orientação ficou nas figuras, e a imagem provisória `video.png` foi trocada.
- Os números têm vírgula decimal e o tamanho da amostra.
- O vídeo da demonstração está gravado e o link funciona.
- O PDF foi testado no computador e no projetor da sala.
