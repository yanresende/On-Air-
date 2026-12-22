"""Desenha o que ainda falta na pasta arte/: a panela, o bolo, o fogão sem panela e a fonte.

python visual/provisorio/gerar.py   (precisa do Pillow)
"""
import os
from PIL import Image, ImageDraw

PASTA = os.path.dirname(os.path.abspath(__file__))
CONTORNO = "#2B1E34"


def nova(w, h):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def panela():
    im, d = nova(30, 22)
    d.rounded_rectangle((0, 7, 29, 12), 2, fill=CONTORNO)
    d.rectangle((1, 8, 28, 11), fill="#5b6480")
    d.rounded_rectangle((4, 4, 25, 21), 5, fill=CONTORNO)
    d.rounded_rectangle((5, 5, 24, 20), 4, fill="#4d86c9")
    d.rectangle((19, 10, 23, 18), fill="#3a62ac")
    d.rectangle((7, 11, 8, 17), fill="#8fc4f0")
    d.ellipse((4, 0, 25, 9), fill=CONTORNO)
    d.ellipse((5, 1, 24, 8), fill="#8fc4f0")
    d.ellipse((7, 2, 22, 7), fill="#dd3b46")
    for x, y in ((11, 4), (17, 3), (15, 6)):
        d.rectangle((x, y, x + 1, y), fill="#ffc05a")
    return im


def bolo():
    im, d = nova(32, 30)
    d.ellipse((0, 20, 31, 29), fill=CONTORNO)
    d.ellipse((1, 21, 30, 28), fill="#fff8ea")
    d.rounded_rectangle((3, 9, 28, 26), 4, fill=CONTORNO)
    d.rounded_rectangle((4, 10, 27, 25), 3, fill="#d98a4e")
    d.rectangle((4, 18, 27, 19), fill="#fff8ea")
    d.ellipse((3, 6, 28, 15), fill=CONTORNO)
    d.ellipse((4, 7, 27, 14), fill="#ff9ec4")
    for x, h in ((4, 5), (9, 3), (14, 6), (19, 3), (24, 5)):
        d.rectangle((x, 11, x + 3, 11 + h), fill="#ff9ec4")
    d.ellipse((7, 8, 24, 12), fill="#ffc4dc")
    d.rectangle((14, 2, 17, 9), fill=CONTORNO)
    d.rectangle((15, 3, 16, 9), fill="#ffd84d")
    d.rectangle((15, 0, 16, 2), fill="#fb8b24")
    return im


def fogao():
    """O fogão de arte/, sem a panela em cima: a boca da direita é espelhada na esquerda."""
    im = Image.open(os.path.join(PASTA, "../../arte/sprites/cenario/fogao.png")).convert("RGBA")
    contorno = im.getpixel((30, 12))
    for x in range(36):
        for y in range(12):
            im.putpixel((x, y), (0, 0, 0, 0))
        if 2 <= x <= 33:
            im.putpixel((x, 12), contorno)
    for y in range(13, 29):
        for x in range(2, 20):
            im.putpixel((x, y), im.getpixel((35 - x if x < 16 else 33, y)))
    return im


# Letras de 6 x 7, com as hastes verticais de 2 pixels.
LETRAS = {
    "A": ".####. ##..## ##..## ###### ##..## ##..## ##..##",
    "B": "#####. ##..## ##..## #####. ##..## ##..## #####.",
    "C": ".####. ##..## ##.... ##.... ##.... ##..## .####.",
    "D": "#####. ##..## ##..## ##..## ##..## ##..## #####.",
    "E": "###### ##.... ##.... #####. ##.... ##.... ######",
    "F": "###### ##.... ##.... #####. ##.... ##.... ##....",
    "G": ".####. ##..## ##.... ##.### ##..## ##..## .####.",
    "H": "##..## ##..## ##..## ###### ##..## ##..## ##..##",
    "I": "###### ..##.. ..##.. ..##.. ..##.. ..##.. ######",
    "J": "...### ....## ....## ....## ##..## ##..## .####.",
    "K": "##..## ##.##. ####.. ###... ####.. ##.##. ##..##",
    "L": "##.... ##.... ##.... ##.... ##.... ##.... ######",
    "M": "##...## ###.### ####### ##.#.## ##...## ##...## ##...##",
    "N": "##...## ###..## ####.## ##.#### ##..### ##...## ##...##",
    "O": ".####. ##..## ##..## ##..## ##..## ##..## .####.",
    "P": "#####. ##..## ##..## #####. ##.... ##.... ##....",
    "Q": ".####. ##..## ##..## ##..## ##.### ##..## .###.#",
    "R": "#####. ##..## ##..## #####. ####.. ##.##. ##..##",
    "S": ".####. ##..## ##.... .####. ....## ##..## .####.",
    "T": "###### ..##.. ..##.. ..##.. ..##.. ..##.. ..##..",
    "U": "##..## ##..## ##..## ##..## ##..## ##..## .####.",
    "V": "##..## ##..## ##..## ##..## ##..## .####. ..##..",
    "W": "##...## ##...## ##...## ##.#.## ####### ###.### ##...##",
    "X": "##..## ##..## .####. ..##.. .####. ##..## ##..##",
    "Y": "##..## ##..## ##..## .####. ..##.. ..##.. ..##..",
    "Z": "###### ....## ...##. ..##.. .##... ##.... ######",
    "0": ".####. ##..## ##.### ###.## ##..## ##..## .####.",
    "1": "..##.. .###.. ..##.. ..##.. ..##.. ..##.. ######",
    "2": ".####. ##..## ....## ...##. ..##.. .##... ######",
    "3": ".####. ##..## ....## ..###. ....## ##..## .####.",
    "4": "...### ..#### .##.## ##..## ###### ....## ....##",
    "5": "###### ##.... #####. ....## ....## ##..## .####.",
    "6": ".####. ##.... ##.... #####. ##..## ##..## .####.",
    "7": "###### ....## ...##. ..##.. ..##.. ..##.. ..##..",
    "8": ".####. ##..## ##..## .####. ##..## ##..## .####.",
    "9": ".####. ##..## ##..## .##### ....## ....## .####.",
    ":": ".. ## ## .. ## ## ..",
    "!": "## ## ## ## ## .. ##",
    "?": ".####. ##..## ....## ...##. ..##.. ...... ..##..",
    ".": ".. .. .. .. .. ## ##",
    ",": "... ... ... ... .## .## ##.",
    "-": "..... ..... ..... ##### ..... ..... .....",
    "/": "....## ....## ...##. ..##.. .##... ##.... ##....",
    "%": "##..## ##..## ...##. ..##.. .##... ##..## ##..##",
}
# Duas linhas em cima da letra, com uma vazia no meio. A cedilha fica embaixo.
ACENTOS = {
    "agudo": "...##. ..##..",
    "grave": ".##... ..##..",
    "chapeu": "..##.. .#..#.",
    "til": ".##..# #..##.",
}
ACENTUADAS = {
    "Á": ("A", "agudo"), "À": ("A", "grave"), "Â": ("A", "chapeu"), "Ã": ("A", "til"),
    "É": ("E", "agudo"), "Ê": ("E", "chapeu"), "Í": ("I", "agudo"),
    "Ó": ("O", "agudo"), "Ô": ("O", "chapeu"), "Õ": ("O", "til"), "Ú": ("U", "agudo"),
}
CEDILHA = "...##. ..##.."


def desenhos():
    """Letra -> (linhas, quantas linhas ela sobe acima das outras)."""
    todas = {letra: (desenho.split(), 0) for letra, desenho in LETRAS.items()}
    for letra, (base, acento) in ACENTUADAS.items():
        todas[letra] = (ACENTOS[acento].split() + ["......"] + LETRAS[base].split(), 3)
    todas["Ç"] = (LETRAS["C"].split() + CEDILHA.split(), 0)
    return todas


def fonte():
    """Folha de letras e a descrição no formato BMFont, que a Godot importa sozinha."""
    im, _ = nova(256, 64)
    linhas, x, y = [], 0, 0
    for letra, (pontos, sobe) in desenhos().items():
        largura = len(pontos[0])
        if x + largura > 256:
            x, y = 0, y + 12
        for j, linha in enumerate(pontos):
            for i, ponto in enumerate(linha):
                if ponto == "#":
                    im.putpixel((x + i, y + j), (255, 255, 255, 255))
        linhas.append("char id=%d x=%d y=%d width=%d height=%d xoffset=0 yoffset=%d xadvance=%d page=0 chnl=15"
                      % (ord(letra), x, y, largura, len(pontos), -sobe, largura + 1))
        x += largura + 1
    linhas.append("char id=32 x=0 y=0 width=0 height=0 xoffset=0 yoffset=0 xadvance=5 page=0 chnl=15")
    im.save(os.path.join(PASTA, "fonte.png"))
    with open(os.path.join(PASTA, "fonte.fnt"), "w", newline="\n") as f:
        f.write('info face="On Air" size=7 bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 '
                "padding=0,0,0,0 spacing=1,1\n"
                "common lineHeight=9 base=7 scaleW=256 scaleH=64 pages=1 packed=0\n"
                'page id=0 file="fonte.png"\n'
                "chars count=%d\n%s\n" % (len(linhas), "\n".join(linhas)))


if __name__ == "__main__":
    panela().save(os.path.join(PASTA, "panela.png"))
    bolo().save(os.path.join(PASTA, "bolo.png"))
    fogao().save(os.path.join(PASTA, "fogao.png"))
    fonte()
