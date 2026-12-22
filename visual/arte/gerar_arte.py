"""Desenha a pixel art do jogo e salva os PNGs nesta pasta.

python visual/arte/gerar_arte.py   (precisa do Pillow)

Um pixel daqui vale 4 na tela de 1280 x 720, que tem portanto 320 x 180 pixels de arte.
A luz vem de cima, e todo sprite tem contorno escuro e quente, nunca preto puro.
"""
import os
import random
from PIL import Image, ImageDraw

PASTA = os.path.dirname(os.path.abspath(__file__))

# A paleta inteira. Uma letra por cor, para os sprites desenhados em texto.
PALETA = {
    "K": "#3b2031",  # contorno
    "S": "#ffd2a6", "s": "#eda67e", "P": "#f58a7c",  # pele, sombra, bochecha
    "E": "#33202f",  # olhos
    "H": "#7a3f2c", "h": "#582a26",  # cabelo
    "W": "#fff8ea", "w": "#d9cfd6", "v": "#aea3b8",  # branco e sombras
    "L": "#ffc05a", "O": "#fb8b24", "o": "#cf5a1e",  # laranja do jogador
    "R": "#dd3b46", "r": "#a3283f", "Y": "#ffd84d",  # vermelho e amarelo
    "G": "#5b6480", "g": "#3e4462", "l": "#8f9bb5",  # metal
    "N": "#574a68", "D": "#443752",  # sapatos
}


def cor(c):
    c = PALETA.get(c, c).lstrip("#")
    return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def nova(w, h):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def espelhar(meias):
    """Cada linha é a metade esquerda do sprite."""
    return [m + m[::-1] for m in meias]


def de_texto(linhas):
    im, _ = nova(max(len(x) for x in linhas), len(linhas))
    for y, linha in enumerate(linhas):
        for x, c in enumerate(linha):
            if c != ".":
                im.putpixel((x, y), cor(c))
    return im


def caixa(d, x, y, w, h, c):
    d.rectangle((x, y, x + w - 1, y + h - 1), fill=cor(c))


def jogador():
    im = de_texto(espelhar([
        "......KKKK",
        "....KKLLLL",
        "...KLLLOOO",
        "..KLLOOOOO",
        "..KLOOOOOO",
        "..KOOOOOOO",
        ".KoooooOOO",
        ".KKKKooooo",
        ".KHHHKKKKK",
        "gKHHssssss",
        "GGHSSSSSSS",
        "GGSSSEESSS",
        "GGSSSEESSS",
        "gKSSSEESSS",
        ".KSPPSSSSS",
        "..KsSSSSSs",
        "...KKsSSSS",
        "....KKKKKK",
        "...KOOOWWW",
        "..KLOOOOOO",
        "..KOKOOOOO",
        "..KSKOOOoo",
        "...KKooooo",
        "....KNNNKK",
        "....KNNK..",
        "....KKKK..",
    ]))
    # O brilho nos olhos, a boca e o microfone do fone quebram a simetria.
    for x in (5, 13):
        im.putpixel((x, 11), cor("W"))
    for x in (9, 10):
        im.putpixel((x, 15), cor("K"))
    for x, y in ((1, 14), (2, 15), (3, 16), (4, 16)):
        im.putpixel((x, y), cor("g"))
    im.putpixel((5, 16), cor("K"))
    return im


def apresentador():
    im = de_texto(espelhar([
        "....KKKKKK",
        "..KKWWWWWW",
        ".KWWWWWWWW",
        ".KWWWWWwWW",
        ".KWWWWWwWW",
        ".KwwWWWwWW",
        "..KwwWWwWW",
        "...KWWWWWW",
        "...KwwwwWW",
        "...KKwwwww",
        "..KHHKKKKK",
        ".KHHHHHHHH",
        ".KHHhsssss",
        ".KHSShhSSS",
        ".KSSSSSSSS",
        ".KSSSEESSS",
        ".KSSSEESSS",
        ".KSPPEESSS",
        ".KSPPSSSSs",
        "..KsSSKWWW",
        "..KKsSSKKK",
        "....KKKKKK",
        "...KRRRRYY",
        "..KRRWWWRY",
        "..KRKWWWWW",
        "..KRKWWWWW",
        "..KSKWwwww",
        "...KKWWWWW",
        "....KwwwKK",
        "....KNNK..",
        "....KKKK..",
    ]))
    for x in (5, 13):
        im.putpixel((x, 15), cor("W"))
    maior, _ = nova(26, 31)
    maior.paste(im, (2, 0))
    # A mão direita levanta o microfone.
    d = ImageDraw.Draw(maior)
    caixa(d, 19, 21, 5, 5, "K")
    caixa(d, 20, 22, 3, 3, "S")
    caixa(d, 20, 17, 3, 5, "K")
    caixa(d, 21, 18, 1, 4, "G")
    caixa(d, 19, 13, 5, 5, "K")
    caixa(d, 20, 14, 3, 3, "l")
    maior.putpixel((20, 14), cor("W"))
    return maior


def fogao():
    im, d = nova(24, 27)
    caixa(d, 0, 1, 24, 25, "K")
    caixa(d, 1, 0, 22, 27, "K")
    # Tampo, visto de cima.
    caixa(d, 1, 1, 22, 13, "W")
    caixa(d, 1, 13, 22, 1, "v")
    for cx, cy in ((6, 4), (17, 4), (6, 10), (17, 10)):
        caixa(d, cx - 2, cy - 2, 5, 5, "g")
        caixa(d, cx - 3, cy - 1, 7, 3, "g")
        caixa(d, cx - 2, cy - 1, 5, 3, "G")
        caixa(d, cx - 1, cy, 3, 1, "g")
    # Frente: botões e forno aceso.
    caixa(d, 1, 14, 22, 12, "w")
    for x in (3, 7, 11, 15, 19):
        caixa(d, x, 15, 2, 2, "R")
    caixa(d, 4, 18, 16, 7, "K")
    caixa(d, 5, 19, 14, 5, "r")
    caixa(d, 6, 21, 12, 3, "O")
    caixa(d, 8, 22, 8, 2, "Y")
    caixa(d, 5, 18, 14, 1, "l")
    return im


def panela():
    im, d = nova(22, 14)
    caixa(d, 0, 4, 22, 4, "K")
    caixa(d, 1, 5, 20, 2, "G")
    d.ellipse((3, 0, 18, 8), fill=cor("K"))
    caixa(d, 3, 4, 16, 7, "K")
    d.ellipse((3, 6, 18, 13), fill=cor("K"))
    caixa(d, 4, 4, 14, 6, "l")
    d.ellipse((4, 6, 17, 12), fill=cor("l"))
    caixa(d, 13, 7, 4, 4, "G")
    caixa(d, 5, 7, 1, 3, "W")
    d.ellipse((4, 1, 17, 7), fill=cor("W"))
    d.ellipse((5, 2, 16, 6), fill=cor("r"))
    d.ellipse((6, 3, 15, 6), fill=cor("R"))
    for x, y in ((8, 4), (12, 3), (11, 5)):
        caixa(d, x, y, 2, 1, "L")
    return im


def maos():
    """As duas mãos de quem carrega algo, por cima do objeto."""
    im, d = nova(24, 5)
    for x in (0, 19):
        caixa(d, x + 1, 0, 3, 5, "K")
        caixa(d, x, 1, 5, 3, "K")
        caixa(d, x + 1, 1, 3, 3, "S")
        caixa(d, x + 1, 3, 3, 1, "s")
    return im


def tabuas(im, area, tons, altura, semente):
    """Assoalho de tábuas horizontais, com emendas e veios."""
    r = random.Random(semente)
    d = ImageDraw.Draw(im)
    x0, y0, x1, y1 = area
    for n, y in enumerate(range(y0, y1, altura)):
        baixo = min(y + altura, y1) - 1
        d.rectangle((x0, y, x1 - 1, baixo), fill=cor(tons[0]))
        d.line((x0, y, x1 - 1, y), fill=cor(tons[1]))
        d.line((x0, baixo, x1 - 1, baixo), fill=cor(tons[2]))
        x = x0 - r.randint(0, 40)
        while x < x1:
            largura = r.randint(34, 58)
            if r.random() < 0.35:
                d.rectangle((max(x, x0), y + 1, min(x + largura, x1) - 1, baixo - 1), fill=cor(tons[3]))
            for _ in range(2):
                vx, vy = x + r.randint(4, 28), y + r.randint(2, max(altura - 3, 2))
                if x0 <= vx and vx + 5 < x1:
                    d.line((vx, vy, vx + r.randint(2, 5), vy), fill=cor(tons[2]))
            x += largura
            if x0 <= x < x1:
                d.line((x, y, x, baixo), fill=cor(tons[2]))


def cenario():
    im, d = nova(320, 180)
    # Bastidores: frios e escuros, para o palco saltar.
    tabuas(im, (0, 0, 320, 180), ("#4a4766", "#56537a", "#38355a", "#454262"), 9, 4)
    # Parede cenográfica da cozinha.
    caixa(d, 24, 10, 272, 44, "#6fc3b2")
    for y in range(10, 54, 8):
        d.line((24, y, 295, y), fill=cor("#5aab9f"))
        for x in range(24 + (y // 8 % 2) * 8, 296, 16):
            d.line((x, y, x, min(y + 7, 53)), fill=cor("#5aab9f"))
            d.line((x + 2, y + 2, x + 5, y + 2), fill=cor("#8fdac6"))
    caixa(d, 24, 46, 272, 8, "K")
    caixa(d, 24, 47, 272, 6, "#c9683c")
    caixa(d, 24, 47, 272, 2, "#e98b4f")
    # Janela com um céu pintado.
    caixa(d, 142, 13, 38, 29, "K")
    caixa(d, 143, 14, 36, 27, "W")
    caixa(d, 145, 16, 32, 23, "#7fd3f2")
    caixa(d, 145, 32, 32, 7, "#8fcf5f")
    d.ellipse((149, 28, 163, 40), fill=cor("#74b84e"))
    caixa(d, 145, 39, 32, 2, "w")
    for x, y, w in ((149, 20, 9), (151, 19, 5), (166, 24, 8), (168, 23, 4)):
        caixa(d, x, y, w, 2, "W")
    caixa(d, 160, 16, 2, 23, "W")
    for x in (138, 176):
        caixa(d, x, 11, 8, 30, "K")
        caixa(d, x + 1, 12, 6, 28, "R")
        caixa(d, x + 1, 12, 2, 28, "#f2666a")
        caixa(d, x + 5, 12, 1, 28, "r")
        caixa(d, x + 1, 29, 6, 2, "Y")
    # Prateleiras com pratos e potes.
    for x0 in (60, 206):
        caixa(d, x0, 30, 56, 5, "K")
        caixa(d, x0 + 1, 31, 54, 3, "#e98b4f")
        caixa(d, x0 + 1, 33, 54, 1, "#c9683c")
        for i, c in enumerate(("R", "W", "Y", "W", "#5f9fe0")):
            x = x0 + 4 + i * 10
            if c == "W":
                d.ellipse((x, 20, x + 9, 29), fill=cor("K"))
                d.ellipse((x + 1, 21, x + 8, 28), fill=cor("W"))
                d.ellipse((x + 3, 23, x + 6, 26), fill=cor("w"))
            else:
                caixa(d, x, 21, 8, 9, "K")
                caixa(d, x + 1, 22, 6, 7, c)
                caixa(d, x + 1, 22, 1, 7, "W")
                caixa(d, x, 19, 8, 3, "K")
                caixa(d, x + 1, 20, 6, 1, "w")
    # Assoalho do palco e a borda da frente.
    tabuas(im, (16, 54, 304, 126), ("#f0a562", "#f8b975", "#cf7d47", "#ea9b59"), 8, 9)
    caixa(d, 16, 54, 288, 2, "#a9603f")
    caixa(d, 16, 126, 288, 9, "K")
    caixa(d, 16, 126, 288, 1, "#ffd193")
    caixa(d, 16, 127, 288, 6, "#a9533a")
    caixa(d, 16, 131, 288, 2, "#823c37")
    for x in range(26, 300, 22):
        caixa(d, x, 126, 8, 5, "K")
        caixa(d, x + 1, 127, 6, 3, "Y")
        caixa(d, x + 2, 127, 4, 1, "W")
    # Cortinas nas laterais.
    for x0, sentido in ((0, 1), (296, -1)):
        caixa(d, x0, 0, 24, 128, "K")
        for i in range(0, 22, 4):
            x = x0 + 1 + i
            caixa(d, x, 0, 4, 126, "R")
            caixa(d, x, 0, 1, 126, "#f2666a")
            caixa(d, x + 3, 0, 1, 126, "r")
        caixa(d, x0 + 1, 120, 22, 4, "Y")
        for i in range(0, 22, 2):
            caixa(d, x0 + 1 + i, 124, 1, 2, "Y")
        # Dobra presa por um cordão.
        caixa(d, x0 + 1, 78, 22, 3, "#e0a52e")
        caixa(d, x0 + 1, 78, 22, 1, "Y")
    # Treliça com refletores.
    caixa(d, 0, 0, 320, 9, "K")
    caixa(d, 0, 1, 320, 2, "G")
    caixa(d, 0, 6, 320, 2, "G")
    for x in range(0, 320, 10):
        d.line((x, 6, x + 4, 2), fill=cor("G"))
        d.line((x + 5, 2, x + 9, 6), fill=cor("G"))
    for x in (46, 102, 212, 268):
        caixa(d, x, 5, 12, 10, "K")
        caixa(d, x + 1, 6, 10, 6, "g")
        caixa(d, x + 1, 6, 10, 1, "l")
        caixa(d, x + 1, 12, 10, 2, "Y")
        caixa(d, x + 3, 12, 6, 1, "W")
    # Marcas de fita no chão.
    for i, cx in enumerate((82, 160, 238)):
        d.ellipse((cx - 17, 80, cx + 17, 108), outline=cor("W"))
        d.ellipse((cx - 16, 81, cx + 16, 107), outline=cor("W"))
        escrever(im, cx + 22, 101, str(i + 1), "W", 1)
    caixotes(im)
    return im


def caixotes(im):
    d = ImageDraw.Draw(im)

    def caixote(x, y, w, h):
        caixa(d, x, y, w, h, "K")
        caixa(d, x + 1, y + 1, w - 2, 6, "#d99a5b")
        caixa(d, x + 1, y + 7, w - 2, h - 8, "#a86540")
        for ty in range(y + 7, y + h - 2, 5):
            d.line((x + 1, ty, x + w - 2, ty), fill=cor("#7d4636"))
        caixa(d, x + 1, y + 7, 2, h - 8, "#c37f4c")
        caixa(d, x + w - 3, y + 7, 2, h - 8, "#c37f4c")

    caixote(262, 142, 26, 24)
    caixote(286, 150, 28, 26)
    caixote(270, 132, 18, 17)
    # Cabo enrolado e solto.
    d.line((170, 176, 186, 173, 206, 175, 226, 170), fill=cor("K"), width=2)
    for i, c in enumerate(("K", "#7f79ad", "K", "#7f79ad", "K")):
        d.ellipse((220 + i, 158 + i * 0.6, 244 - i, 172 - i * 0.6), outline=cor(c))


LETRAS = {
    "A": ("010", "101", "111", "101", "101"), "O": ("111", "101", "101", "101", "111"),
    "V": ("101", "101", "101", "101", "010"), "I": ("111", "010", "010", "010", "111"),
    "0": ("111", "101", "101", "101", "111"), "1": ("010", "110", "010", "010", "111"),
    "2": ("111", "001", "111", "100", "111"), "3": ("111", "001", "111", "001", "111"),
    "4": ("101", "101", "111", "001", "001"), "5": ("111", "100", "111", "001", "111"),
    "6": ("111", "100", "111", "101", "111"), "7": ("111", "001", "010", "010", "010"),
    "8": ("111", "101", "111", "101", "111"), "9": ("111", "101", "111", "001", "111"),
    ":": ("0", "1", "0", "1", "0"), " ": ("00",) * 5,
}


def escrever(im, x, y, texto, c, escala):
    d = ImageDraw.Draw(im)
    for letra in texto:
        for j, linha in enumerate(LETRAS[letra]):
            for i, p in enumerate(linha):
                if p == "1":
                    caixa(d, x + i * escala, y + j * escala, escala, escala, c)
        x += (len(LETRAS[letra][0]) + 1) * escala


def quadro():
    """O quadro da câmera: 55 pixels de arte, os 220 da tela."""
    im, d = nova(55, 65)
    y0 = 10
    for x, y, sx, sy in ((0, y0, 1, 1), (54, y0, -1, 1), (0, 64, 1, -1), (54, 64, -1, -1)):
        for i in range(4):
            c = "K" if i in (0, 3) else "#ff3b4a"
            d.line((x + sx * i, y + sy * i, x + sx * 14, y + sy * i), fill=cor(c))
            d.line((x + sx * i, y + sy * i, x + sx * i, y + sy * 14), fill=cor(c))
        d.line((x + sx * 14, y, x + sx * 14, y + sy * 3), fill=cor("K"))
        d.line((x, y + sy * 14, x + sx * 3, y + sy * 14), fill=cor("K"))
    caixa(d, 8, 0, 39, 11, "K")
    caixa(d, 9, 1, 37, 9, "#ff3b4a")
    caixa(d, 9, 1, 37, 1, "#ff8a8a")
    caixa(d, 11, 4, 5, 3, "W")
    caixa(d, 12, 3, 3, 5, "W")
    escrever(im, 18, 3, "AO VIVO", "W", 1)
    return im


def sombra(w, h):
    im, d = nova(w, h)
    d.ellipse((0, 0, w - 1, h - 1), fill=(59, 32, 49, 90))
    return im


SPRITES = {
    "cenario": cenario, "jogador": jogador, "apresentador": apresentador, "fogao": fogao,
    "panela": panela, "maos": maos, "quadro": quadro, "sombra": lambda: sombra(20, 7),
    "sombra_grande": lambda: sombra(28, 8),
}

if __name__ == "__main__":
    for nome, desenhar in SPRITES.items():
        desenhar().save(os.path.join(PASTA, nome + ".png"))
        print(nome)
