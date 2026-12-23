"""Desenha o que ainda falta na pasta arte/: a panela, o bolo, o fogão sem panela, as peças dos
objetos que se montam, dois ícones do painel do topo e a fonte.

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


def da_arte(nome):
    return Image.open(os.path.join(PASTA, "../../arte/sprites/cenario/%s.png" % nome)).convert("RGBA")


def contornar(im):
    """Uma linha escura em volta de tudo que não é transparente, um pixel maior de cada lado."""
    maior, _ = nova(im.width + 2, im.height + 2)
    for x in range(im.width):
        for y in range(im.height):
            if im.getpixel((x, y))[3]:
                for dx, dy in ((0, 1), (2, 1), (1, 0), (1, 2)):
                    maior.paste(CONTORNO, (x + dx, y + dy, x + dx + 1, y + dy + 1))
    maior.alpha_composite(im, (1, 1))
    return maior


def massa():
    im, d = nova(28, 20)
    d.ellipse((0, 11, 27, 19), fill=CONTORNO)
    d.ellipse((1, 12, 26, 18), fill="#fff8ea")
    d.rounded_rectangle((3, 2, 24, 16), 4, fill=CONTORNO)
    d.rounded_rectangle((4, 3, 23, 15), 3, fill="#d98a4e")
    d.ellipse((4, 2, 23, 8), fill="#eba868")
    return im


def cobertura():
    im, d = nova(26, 24)
    d.line((17, 8, 22, 0), fill=CONTORNO, width=4)
    d.line((17, 8, 22, 1), fill="#c98b4a", width=2)
    d.pieslice((0, -2, 25, 23), 0, 180, fill=CONTORNO)
    d.pieslice((1, -2, 24, 22), 0, 180, fill="#8fc4f0")
    d.ellipse((0, 6, 25, 14), fill=CONTORNO)
    d.ellipse((1, 7, 24, 13), fill="#ff9ec4")
    d.ellipse((6, 8, 16, 11), fill="#ffc4dc")
    return im


def painel():
    """O mapa do tempo com a tela apagada e mais estreito."""
    mapa = da_arte("mapa_tempo")
    ImageDraw.Draw(mapa).rectangle((4, 4, 63, 43), fill="#8d95ad")
    im, d = nova(44, 60)
    im.paste(mapa.crop((0, 0, 22, 60)), (0, 0))
    im.paste(mapa.crop((46, 0, 68, 60)), (22, 0))
    d.line((8, 30, 26, 10), fill="#b4bbcf", width=3)
    return im


def desenhos():
    """Uma folha com o sol e a nuvem do mapa do tempo."""
    mapa = da_arte("mapa_tempo")
    ceu = mapa.getpixel((5, 5))
    mapa.putdata([(127, 208, 106, 255) if ponto == ceu else ponto for ponto in mapa.getdata()])
    im, d = nova(36, 30)
    d.rectangle((0, 0, 35, 29), fill=CONTORNO)
    d.rectangle((1, 1, 34, 28), fill="#7fd06a")
    im.paste(mapa.crop((17, 10, 28, 21)), (3, 4))
    im.paste(mapa.crop((37, 10, 51, 26)), (18, 9))
    return im


def traves():
    """O gol sem a rede e mais baixo."""
    gol = da_arte("gol")
    for x in range(5, 34):
        for y in range(6, 74):
            gol.putpixel((x, y), (0, 0, 0, 0))
    im, _ = nova(42, 56)
    im.paste(gol.crop((0, 0, 42, 28)), (0, 0))
    im.paste(gol.crop((0, 52, 42, 80)), (0, 28))
    return im


def rede():
    im, d = nova(32, 24)
    d.ellipse((1, 1, 30, 27), fill="#5b6480")
    for x in range(1, 31, 5):
        d.line((x, 0, x + 4, 23), fill="#eef1fa")
    for y in range(3, 24, 5):
        d.line((0, y, 31, y), fill="#eef1fa")
    fora, f = nova(32, 24)
    f.ellipse((1, 1, 30, 27), fill="#ffffff")
    return contornar(Image.composite(im, nova(32, 24)[0], fora.getchannel("A")))


def pe():
    return contornar(da_arte("abajur").crop((3, 19, 23, 58)))


def cupula():
    return contornar(da_arte("abajur").crop((0, 0, 26, 19)))


def tambores():
    return contornar(da_arte("bateria").crop((17, 19, 59, 54)))


def pratos():
    prato = da_arte("bateria").crop((0, 0, 17, 12))
    ImageDraw.Draw(prato).rectangle((12, 9, 16, 11), fill=(0, 0, 0, 0))
    im, d = nova(30, 36)
    for x, y in ((0, 6), (12, 0)):
        d.rectangle((x + 6, y + 8, x + 10, 34), fill=CONTORNO)
        d.rectangle((x + 7, y + 8, x + 9, 33), fill="#a5aec4")
        d.rectangle((x + 3, 33, x + 13, 35), fill=CONTORNO)
        im.alpha_composite(prato, (x, y))
    return im


def panela_vazia():
    im = panela()
    ImageDraw.Draw(im).ellipse((7, 2, 22, 7), fill="#3a62ac")
    return im


def molho():
    im, d = nova(22, 24)
    d.rounded_rectangle((2, 4, 19, 23), 4, fill=CONTORNO)
    d.rounded_rectangle((3, 5, 18, 22), 3, fill="#dd3b46")
    d.rectangle((3, 11, 18, 17), fill="#fff8ea")
    d.rectangle((9, 13, 12, 15), fill="#7fd06a")
    d.rounded_rectangle((4, 0, 17, 5), 1, fill=CONTORNO)
    d.rectangle((5, 1, 16, 4), fill="#ffc05a")
    return im


def pedestal():
    return contornar(da_arte("microfone").crop((0, 13, 16, 48)))


def cabeca():
    im = da_arte("microfone").crop((0, 0, 16, 13)).resize((32, 26), Image.NEAREST).crop((4, 0, 28, 26))
    return contornar(im)


def tampo():
    return contornar(da_arte("mesinha").crop((0, 0, 42, 19)))


def icone_mesinha():
    im, d = nova(16, 16)
    for x in (3, 7, 11):
        d.rectangle((x, 8, x + 2, 14), fill=CONTORNO)
        d.rectangle((x + 1, 8, x + 1, 13), fill="#a86a3a")
    d.ellipse((0, 2, 15, 10), fill=CONTORNO)
    d.ellipse((1, 3, 14, 9), fill="#eeb678")
    d.rectangle((4, 5, 6, 6), fill="#ffffff")
    d.rectangle((9, 4, 11, 6), fill="#e8483c")
    return im


def icone_tecladista():
    im, d = nova(16, 16)
    d.polygon(((4, 1), (11, 1), (15, 4), (13, 8), (12, 7), (12, 14), (3, 14), (3, 7), (2, 8), (0, 4)), fill=CONTORNO)
    d.polygon(((5, 2), (10, 2), (13, 4), (12, 6), (11, 5), (11, 13), (4, 13), (4, 5), (3, 6), (2, 4)), fill="#4a5478")
    d.rectangle((5, 8, 10, 11), fill="#ffffff")
    for x in (6, 9):
        d.rectangle((x, 8, x, 9), fill=CONTORNO)
    return im


def pes():
    im, d = nova(32, 20)
    for x, cor in ((0, "#a86a3a"), (12, "#8a5a3c"), (24, "#a86a3a")):
        d.rectangle((x, 0, x + 7, 19), fill=CONTORNO)
        d.rectangle((x + 1, 1, x + 6, 18), fill=cor)
    return im


def caixa_vazia():
    """A caixa de som com os dois buracos, e mais baixa."""
    caixa = da_arte("caixa_som")
    d = ImageDraw.Draw(caixa)
    d.ellipse((10, 8, 21, 19), fill="#14101c")
    d.ellipse((4, 24, 27, 47), fill="#14101c")
    im, _ = nova(32, 54)
    im.paste(caixa.crop((0, 0, 32, 49)), (0, 0))
    im.paste(caixa.crop((0, 55, 32, 60)), (0, 49))
    return im


def alto_falantes():
    caixa = da_arte("caixa_som")
    im, _ = nova(38, 26)
    for area, lugar in (((4, 24, 28, 48), (0, 1)), ((10, 8, 22, 20), (25, 12))):
        cone = caixa.crop(area)
        forma, f = nova(*cone.size)
        f.ellipse((0, 0, cone.width - 1, cone.height - 1), fill="#ffffff")
        im.paste(cone, lugar, forma)
    return contornar(im)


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


# Para frases: letras de 4 x 7, com linhas de 1 pixel.
LETRAS_PEQUENAS = {
    "A": ".##. #..# #..# #### #..# #..# #..#",
    "B": "###. #..# #..# ###. #..# #..# ###.",
    "C": ".##. #..# #... #... #... #..# .##.",
    "D": "###. #..# #..# #..# #..# #..# ###.",
    "E": "#### #... #... ###. #... #... ####",
    "F": "#### #... #... ###. #... #... #...",
    "G": ".##. #..# #... #.## #..# #..# .###",
    "H": "#..# #..# #..# #### #..# #..# #..#",
    "I": "### .#. .#. .#. .#. .#. ###",
    "J": "..## ...# ...# ...# ...# #..# .##.",
    "K": "#..# #.#. ##.. #... ##.. #.#. #..#",
    "L": "#... #... #... #... #... #... ####",
    "M": "#...# ##.## #.#.# #.#.# #...# #...# #...#",
    "N": "#..# ##.# ##.# #.## #.## #..# #..#",
    "O": ".##. #..# #..# #..# #..# #..# .##.",
    "P": "###. #..# #..# ###. #... #... #...",
    "Q": ".##. #..# #..# #..# #..# #.#. .#.#",
    "R": "###. #..# #..# ###. ##.. #.#. #..#",
    "S": ".### #... #... .##. ...# ...# ###.",
    "T": "##### ..#.. ..#.. ..#.. ..#.. ..#.. ..#..",
    "U": "#..# #..# #..# #..# #..# #..# .##.",
    "V": "#...# #...# #...# #...# .#.#. .#.#. ..#..",
    "W": "#...# #...# #...# #.#.# #.#.# ##.## #...#",
    "X": "#..# #..# .##. .##. .##. #..# #..#",
    "Y": "#...# #...# .#.#. ..#.. ..#.. ..#.. ..#..",
    "Z": "#### ...# ..#. .#.. .#.. #... ####",
    "0": ".##. #..# #.## ##.# #..# #..# .##.",
    "1": ".#. ##. .#. .#. .#. .#. ###",
    "2": ".##. #..# ...# ..#. .#.. #... ####",
    "3": "###. ...# ...# .##. ...# ...# ###.",
    "4": "..## .#.# #..# #### ...# ...# ...#",
    "5": "#### #... ###. ...# ...# #..# .##.",
    "6": ".##. #... #... ###. #..# #..# .##.",
    "7": "#### ...# ..#. ..#. .#.. .#.. .#..",
    "8": ".##. #..# #..# .##. #..# #..# .##.",
    "9": ".##. #..# #..# .### ...# ...# .##.",
    ":": ". # . . . # .",
    ";": ".. .# .. .. .. .# #.",
    "!": "# # # # # . #",
    "?": ".##. #..# ...# ..#. .#.. .... .#..",
    ".": ". . . . . . #",
    ",": ".. .. .. .. .. .# #.",
    "-": "... ... ... ### ... ... ...",
    "–": ".... .... .... #### .... .... ....",
    "+": "..... ..#.. ..#.. ##### ..#.. ..#.. .....",
    "=": ".... .... #### .... #### .... ....",
    "/": "...# ...# ..#. ..#. .#.. #... #...",
    "|": "# # # # # # #",
    "(": ".# #. #. #. #. #. .#",
    ")": "#. .# .# .# .# .# #.",
    "%": "#..# ...# ..#. ..#. .#.. #... #..#",
    '"': "#.# #.# ... ... ... ... ...",
}
ACENTOS_PEQUENOS = {"agudo": "..#. .#..", "grave": ".#.. ..#.", "chapeu": ".##. #..#", "til": ".#.# #.#."}


def desenho_das_letras_pequenas():
    todas = {letra: (desenho.split(), 0) for letra, desenho in LETRAS_PEQUENAS.items()}
    for letra, (base, acento) in ACENTUADAS.items():
        todas[letra] = (ACENTOS_PEQUENOS[acento].split() + ["...."] + LETRAS_PEQUENAS[base].split(), 3)
    todas["Ç"] = (LETRAS_PEQUENAS["C"].split() + "..#. .#..".split(), 0)
    return todas


def desenho_das_letras():
    """Letra -> (linhas, quantas linhas ela sobe acima das outras)."""
    todas = {letra: (desenho.split(), 0) for letra, desenho in LETRAS.items()}
    for letra, (base, acento) in ACENTUADAS.items():
        todas[letra] = (ACENTOS[acento].split() + ["......"] + LETRAS[base].split(), 3)
    todas["Ç"] = (LETRAS["C"].split() + CEDILHA.split(), 0)
    return todas


def fonte(nome, letras, espaco):
    """Folha de letras e a descrição no formato BMFont, que a Godot importa sozinha."""
    im, _ = nova(256, 64)
    linhas, x, y = [], 0, 0
    for letra, (pontos, sobe) in letras.items():
        largura = max(len(linha) for linha in pontos)
        if x + largura > 256:
            x, y = 0, y + 12
        for j, linha in enumerate(pontos):
            for i, ponto in enumerate(linha):
                if ponto == "#":
                    im.putpixel((x + i, y + j), (255, 255, 255, 255))
        linhas.append("char id=%d x=%d y=%d width=%d height=%d xoffset=0 yoffset=%d xadvance=%d page=0 chnl=15"
                      % (ord(letra), x, y, largura, len(pontos), -sobe, largura + 1))
        x += largura + 1
    linhas.append("char id=32 x=0 y=0 width=0 height=0 xoffset=0 yoffset=0 xadvance=%d page=0 chnl=15" % espaco)
    im.save(os.path.join(PASTA, nome + ".png"))
    with open(os.path.join(PASTA, nome + ".fnt"), "w", newline="\n") as f:
        f.write('info face="On Air" size=7 bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 '
                "padding=0,0,0,0 spacing=1,1\n"
                "common lineHeight=9 base=7 scaleW=256 scaleH=64 pages=1 packed=0\n"
                'page id=0 file="%s.png"\n'
                "chars count=%d\n%s\n" % (nome, len(linhas), "\n".join(linhas)))



def tela_reino():
    """A telinha da mesa do diretor: o meio do cenário, bem menor."""
    cenario = Image.open(os.path.join(PASTA, "../../arte/medieval/estudio/painel_tochas_acesas.png")).convert("RGBA")
    return cenario.crop((82, 0, 206, 80)).resize((25, 16), Image.Resampling.BOX)


def atalho(area, de_para, borda):
    """Um pedaço do fundo da praia com as cores trocadas: o fundo só mostra um atalho aberto e o outro fechado."""
    fundo = Image.open(os.path.join(PASTA, "../../arte/plantas/fundos/praia.png")).convert("RGBA").crop(area)
    im, _ = nova(*fundo.size)
    for y in range(fundo.height):
        for x in range(fundo.width):
            cor = fundo.getpixel((x, y))[:3]
            if cor in de_para:
                im.putpixel((x, y), de_para[cor] + (255,))
            elif cor == (255, 255, 255) and borda and (y < 9 or y > fundo.height - 9) and 2 < x < fundo.width - 4:
                im.putpixel((x, y), borda + (255,))
    return im


def atalho_esquerdo_fechado():
    return atalho((318, 215, 368, 299), {(207, 174, 114): (124, 201, 236), (220, 188, 128): (159, 220, 243)}, (142, 220, 242))


def atalho_direito_aberto():
    return atalho((592, 215, 645, 299), {(124, 201, 236): (207, 174, 114), (159, 220, 243): (220, 188, 128), (200, 243, 251): (207, 174, 114)}, None)


def rampa_recolhida(x, y, chao_de_y):
    """O vão entre dois caminhões sem a rampa: a estrada de outra altura do fundo e uma ponta dela em cada lado."""
    fundo = Image.open(os.path.join(PASTA, "../../arte/plantas/fundos/estrada.png")).convert("RGBA")
    im = fundo.crop((x, chao_de_y, x + 60, chao_de_y + 60))
    im.paste(fundo.crop((x, y, x + 9, y + 60)), (0, 0))
    im.paste(fundo.crop((x + 45, y, x + 60, y + 60)), (45, 0))
    return im


def rampa_esquerda_recolhida():
    return rampa_recolhida(313, 259, 329)


def rampa_direita_recolhida():
    return rampa_recolhida(593, 327, 257)


PLANTAS = os.path.join(PASTA, "../../arte/plantas/sprites")
VERDE = {(255, 216, 77): (94, 173, 74)}
VERMELHO = {(255, 216, 77): (232, 69, 60)}
AZUL = {(255, 216, 77): (74, 134, 207)}


def da_planta(nome, cores=None):
    """Um sprite das plantas, com o amarelo trocado pela cor do portão ou da placa."""
    im = Image.open(os.path.join(PLANTAS, nome + ".png")).convert("RGBA")
    for y in range(im.height if cores else 0):
        for x in range(im.width):
            r, g, b, a = im.getpixel((x, y))
            # Os três amarelos do sprite: o claro, o do meio e o escuro.
            if a and r > 150 and g > 120 and b < 120:
                base = list(cores.values())[0]
                fator = r / 255 if r < 240 else (1.15 if g > 225 else 1.0)
                im.putpixel((x, y), tuple(min(255, int(c * fator)) for c in base) + (255,))
    return im


def castelo_muros():
    """Os muros, os dois portões que não fecham e o alvo, por cima do fundo do castelo."""
    im, _ = nova(960, 540)
    deitado, em_pe = da_planta("muro_horizontal"), da_planta("muro_vertical")

    def muro(peca, x, y, largura, altura):
        # Repete o miolo do sprite e guarda as pontas dele.
        for j in range(altura):
            for i in range(largura):
                a = i if i < 9 else (peca.width - (largura - i) if largura - i <= 9 else 9 + (i - 9) % (peca.width - 18))
                b = j if j < 9 else (peca.height - (altura - j) if altura - j <= 9 else 9 + (j - 9) % (peca.height - 18))
                if peca.height > 100:
                    a = i
                else:
                    b = j
                im.putpixel((x + i, y + j), peca.getpixel((a, b)))

    muro(em_pe, 0, 80, 18, 460)
    muro(em_pe, 945, 0, 15, 540)
    muro(em_pe, 299, 80, 18, 460)
    muro(em_pe, 643, 0, 18, 540)
    muro(deitado, 0, 79, 652, 33)
    muro(deitado, 14, 296, 288, 33)
    muro(deitado, 659, 267, 290, 33)
    for nome, cores, x, y, vao in (("portao_aberto", AZUL, 88, 287, (100, 296, 64, 33)), ("portao_aberto", None, 746, 259, (758, 267, 64, 33))):
        im.paste((0, 0, 0, 0), (vao[0], vao[1], vao[0] + vao[2], vao[1] + vao[3]))
        portao = da_planta(nome, cores)
        im.alpha_composite(portao, (x, y))
    for y, altura, x in ((198, 48, 299), (212, 48, 643)):
        im.paste((0, 0, 0, 0), (x, y, x + 18, y + altura))
    alvo = Image.open(os.path.join(PASTA, "../../arte/mapas/sprites/castelo/alvo.png")).convert("RGBA")
    im.alpha_composite(alvo, (560 - alvo.width // 2, 250 - alvo.height // 2))
    return im


def placa(cores, pisada):
    im = da_planta("placa_de_pressao", cores)
    if not pisada:
        return im
    # Afundada: sem o brilho e dois pixels mais baixa.
    baixa, _ = nova(*im.size)
    baixa.paste(im.crop((0, 0, im.width, im.height - 2)), (0, 2))
    return Image.eval(baixa, lambda v: v).convert("RGBA").point([int(v * 0.8) for v in range(256)] * 3 + list(range(256)))


def castelo():
    for nome, cores in (("verde", VERDE), ("vermelho", VERMELHO)):
        for estado in ("aberto", "fechado"):
            da_planta("portao_lateral_" + estado, cores).save(os.path.join(PASTA, "portao_%s_%s.png" % (nome, estado)))
        placa(cores, False).save(os.path.join(PASTA, "placa_%s.png" % nome))
        placa(cores, True).save(os.path.join(PASTA, "placa_%s_pisada.png" % nome))
    castelo_muros().save(os.path.join(PASTA, "castelo_muros.png"))


def emissora():
    """O vão da parede de vidro por onde cada esteira passa, e a porta dela."""
    vao, _ = nova(46, 13)
    for y in range(13):
        for x in range(46):
            borda = x in (0, 45) or y in (0, 12)
            vao.putpixel((x, y), (43, 30, 52, 255) if borda or (x // 5) % 2 else (255, 216, 77, 255))
    vao.save(os.path.join(PASTA, "vao_da_esteira.png"))
    for nome, fechada in (("aberta", False), ("fechada", True)):
        porta, _ = nova(44, 64)
        for y in range(64):
            for x in range(44):
                batente = y < 8 or y >= 56
                if batente:
                    borda = x in (0, 43) or y in (0, 7, 56, 63)
                    cor = (43, 30, 52, 255) if borda else ((255, 216, 77, 255) if y < 3 or 58 >= y else (164, 155, 187, 255))
                elif 3 <= x < 41:
                    if fechada:
                        vidro = (155, 220, 240, 255) if (x + y) % 24 < 7 else (120, 190, 225, 255)
                        cor = (43, 30, 52, 255) if x in (3, 40) else ((110, 86, 160, 255) if x < 8 or x > 35 or 31 <= y <= 32 else vidro)
                    else:
                        cor = (97, 80, 128, 255) if (y - 8) % 12 else (86, 70, 116, 255)
                else:
                    cor = (0, 0, 0, 0)
                porta.putpixel((x, y), cor)
        porta.save(os.path.join(PASTA, "porta_de_vidro_%s.png" % nome))


def disco():
    """O palco giratório, recortado do fundo. O que passa da tela, em cima e embaixo, vem dos lados."""
    fundo = Image.open(os.path.join(PASTA, "..", "..", "arte", "plantas", "fundos", "giratorio.png")).convert("RGBA")
    raio = 283
    lado = raio * 2
    pronto = Image.new("RGBA", (lado, lado), (0, 0, 0, 0))
    for y in range(lado):
        for x in range(lado):
            dx, dy = x - raio, y - raio
            if dx * dx + dy * dy >= raio * raio:
                continue
            if not 0 <= 266 + dy < fundo.height or (abs(dx) > 262 and abs(dy) < 40):
                # As pontes também não giram.
                dx, dy = (dy, dx) if abs(dy) > abs(dx) else (int(dx * 0.9), int(abs(dx) * 0.43))
                if abs(dx) > 262 and abs(dy) < 40:
                    longe = (dx * dx + dy * dy) ** 0.5
                    dx, dy = int(longe * 0.9 * (1 if dx > 0 else -1)), int(longe * 0.43)
            pronto.putpixel((x, y), fundo.getpixel((480 + dx, 266 + dy)))
    pronto.save(os.path.join(PASTA, "disco.png"))


if __name__ == "__main__":
    disco()
    castelo()
    emissora()
    panela().save(os.path.join(PASTA, "panela.png"))
    bolo().save(os.path.join(PASTA, "bolo.png"))
    fogao().save(os.path.join(PASTA, "fogao.png"))
    for peca in (massa, cobertura, painel, desenhos, traves, rede, pe, cupula, tambores, pratos,
                 panela_vazia, molho, pedestal, cabeca, tampo, pes, caixa_vazia, alto_falantes,
                 icone_mesinha, icone_tecladista, tela_reino,
                 atalho_esquerdo_fechado, atalho_direito_aberto,
                 rampa_esquerda_recolhida, rampa_direita_recolhida):
        peca().save(os.path.join(PASTA, peca.__name__ + ".png"))
    fonte("fonte", desenho_das_letras(), 5)
    fonte("fonte_pequena", desenho_das_letras_pequenas(), 4)
