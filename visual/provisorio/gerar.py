"""Desenha o que não está na pasta arte/: as peças de alguns objetos que se montam, partes de mapas
recortadas dos fundos e as fontes.

python visual/provisorio/gerar.py   (precisa do Pillow)
"""
import os
from PIL import Image, ImageDraw

PASTA = os.path.dirname(os.path.abspath(__file__))
CONTORNO = "#2B1E34"


def nova(w, h):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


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


def pedestal():
    return contornar(da_arte("microfone").crop((0, 13, 16, 48)))


def cabeca():
    im = da_arte("microfone").crop((0, 0, 16, 13)).resize((32, 26), Image.NEAREST).crop((4, 0, 28, 26))
    return contornar(im)


def tampo():
    return contornar(da_arte("mesinha").crop((0, 0, 42, 19)))


def pes():
    im, d = nova(32, 20)
    for x, cor in ((0, "#a86a3a"), (12, "#8a5a3c"), (24, "#a86a3a")):
        d.rectangle((x, 0, x + 7, 19), fill=CONTORNO)
        d.rectangle((x + 1, 1, x + 6, 18), fill=cor)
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
    return pronto


if __name__ == "__main__":
    disco().save(os.path.join(PASTA, "disco.png"))
    for peca in (painel, desenhos, traves, rede, pe, cupula, pedestal, cabeca, tampo, pes, castelo_muros,
                 atalho_esquerdo_fechado, atalho_direito_aberto,
                 rampa_esquerda_recolhida, rampa_direita_recolhida):
        peca().save(os.path.join(PASTA, peca.__name__ + ".png"))
    fonte("fonte", desenho_das_letras(), 5)
    fonte("fonte_pequena", desenho_das_letras_pequenas(), 4)
