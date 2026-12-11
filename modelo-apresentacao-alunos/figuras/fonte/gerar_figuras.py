"""Gera a imagem provisória figuras/video.png a partir de video.typ, desta pasta.

Uso: python3 figuras/fonte/gerar_figuras.py

Atenção: o comando substitui o arquivo figuras/video.png; não o usem depois de pôr ali o quadro do vídeo do grupo. As outras figuras do modelo são desenhadas em Typst, em figuras/desenhos.typ, e não passam por aqui. Exige o typst no PATH.
"""

import subprocess
import sys
from pathlib import Path

FONTE = Path(__file__).resolve().parent
FIGURAS = FONTE.parent
# Com 254 pontos por polegada, a página de 16 cm × 9 cm sai com 1600 × 900 pixels.
PPI = "254"


def main():
    if len(sys.argv) > 1:
        print(__doc__)
        sys.exit(0 if sys.argv[1] in ("-h", "--help") else 2)
    destino = FIGURAS / "video.png"
    r = subprocess.run(["typst", "compile", "--ignore-system-fonts", "--ppi", PPI, str(FONTE / "video.typ"), str(destino)], capture_output=True, text=True)
    if r.returncode != 0 or "warning" in r.stderr:
        sys.exit(f"erro ao gerar {destino.name}:\n{r.stderr}")
    print("ok:", destino.name)


if __name__ == "__main__":
    main()
