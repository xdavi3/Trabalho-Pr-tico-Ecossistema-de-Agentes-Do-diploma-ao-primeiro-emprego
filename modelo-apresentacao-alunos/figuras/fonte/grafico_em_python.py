"""Exemplo de gráfico feito em Python (matplotlib) nas cores da paleta da apresentação.

Uso: python3 figuras/fonte/grafico_em_python.py

O programa lê em apresentacao.typ as cores da paleta escolhida e grava figuras/grafico.png, com fundo transparente, para o gráfico ficar sobre a cor do slide. Para usar: copiem este arquivo, troquem os dados e o nome da imagem e ponham a imagem no slide com image("figuras/grafico.png", alt: "..."). Depois de trocar a paleta em apresentacao.typ, rodem o programa de novo. Exige o typst no PATH e o matplotlib (pip install matplotlib).
"""

import json
import subprocess
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

FIGURAS = Path(__file__).resolve().parent.parent
MODELO = FIGURAS.parent


def cores_do_slide(apresentacao=MODELO / "apresentacao.typ"):
    """Cores da paleta em uso: principal, destaque, texto, texto-suave, fundo, fundo-suave e linha, em hexadecimal."""
    r = subprocess.run(["typst", "eval", "query(<cores-do-slide>).first().value", "--in", str(apresentacao), "--root", str(MODELO)], capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(f"erro ao ler as cores de {apresentacao.name}:\n{r.stderr}")
    return json.loads(r.stdout)


def aplicar_estilo(cores):
    """Letras grandes, eixos discretos e as cores da paleta em todos os elementos do gráfico."""
    plt.rcParams.update({
        "font.size": 15,
        "text.color": cores["texto"],
        "axes.labelcolor": cores["texto"],
        "axes.edgecolor": cores["texto-suave"],
        "xtick.color": cores["texto-suave"],
        "ytick.color": cores["texto-suave"],
        "axes.spines.top": False,
        "axes.spines.right": False,
        "legend.frameon": False,
    })


def main():
    cores = cores_do_slide()
    aplicar_estilo(cores)

    # Dados de exemplo: troquem pelos resultados do módulo do grupo.
    configuracoes = ["Sem exemplos", "Com exemplos", "Com revisor"]
    acertos_no_kit = [55, 70, 90]
    acertos_nos_casos_proprios = [40, 60, 80]

    largura = 0.38
    posicoes = range(len(configuracoes))
    fig, ax = plt.subplots(figsize=(7.5, 4.2))
    barras_do_kit = ax.bar([p - largura / 2 for p in posicoes], acertos_no_kit, largura, color=cores["principal"], label="Casos do kit")
    barras_proprias = ax.bar([p + largura / 2 for p in posicoes], acertos_nos_casos_proprios, largura, color=cores["destaque"], label="Casos próprios")
    for barras in (barras_do_kit, barras_proprias):
        ax.bar_label(barras, padding=3)
    ax.set_xticks(list(posicoes), configuracoes)
    ax.set_ylabel("Acertos (%)")
    ax.set_ylim(0, 100)
    ax.legend(loc="upper left")

    destino = FIGURAS / "grafico.png"
    fig.savefig(destino, dpi=200, bbox_inches="tight", transparent=True)
    print("ok:", destino.name)


if __name__ == "__main__":
    main()
