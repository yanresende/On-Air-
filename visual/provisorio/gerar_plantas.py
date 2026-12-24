"""Fundos provisórios dos mapas novos, em formas simples, até a arte do Claude Design chegar.

Cada fundo tem 960 x 540, só chão, água e paredes fixas, como os de arte/plantas/fundos/.
Rode da raiz do projeto: python visual/provisorio/gerar_plantas.py
"""
from PIL import Image, ImageDraw

SAIDA = "visual/provisorio/plantas/"
TELA = (960, 540)


def tabuas(desenho, area, cor, linha, altura=16):
    x0, y0, x1, y1 = area
    desenho.rectangle(area, fill=cor)
    for y in range(y0, y1, altura):
        desenho.line([(x0, y), (x1, y)], fill=linha)
        deslocado = (y // altura) % 2 * 48
        for x in range(x0 + deslocado, x1, 96):
            desenho.line([(x, y), (x, min(y + altura, y1))], fill=linha)


def ondas(desenho, area, cor, crista):
    x0, y0, x1, y1 = area
    desenho.rectangle(area, fill=cor)
    for y in range(y0 + 4, y1, 12):
        for x in range(x0 + (y // 12) % 2 * 16, x1, 32):
            desenho.line([(x, y), (x + 6, y - 2), (x + 12, y)], fill=crista)


def navio():
    imagem = Image.new("RGB", TELA)
    desenho = ImageDraw.Draw(imagem)
    ondas(desenho, (0, 0, 960, 540), (47, 111, 176), (120, 180, 230))
    # Amurada em volta do convés.
    desenho.rectangle((8, 6, 952, 522), fill=(92, 54, 34))
    desenho.rectangle((10, 8, 950, 520), fill=(240, 236, 226))
    tabuas(desenho, (16, 14, 944, 514), (176, 118, 70), (140, 90, 52))
    imagem.save(SAIDA + "navio.png")


def cobertura():
    imagem = Image.new("RGB", TELA, (150, 196, 232))
    desenho = ImageDraw.Draw(imagem)
    # O céu, com prédios lá embaixo, e o terraço de concreto, sem parede em volta.
    for x, altura in [(0, 120), (60, 200), (900, 160), (950, 90)]:
        desenho.rectangle((x - 30, 540 - altura, x + 30, 540), fill=(110, 130, 160))
    desenho.rectangle((20, 14, 940, 500), fill=(168, 164, 156))
    for y in range(14, 500, 32):
        desenho.line([(20, y), (940, y)], fill=(150, 146, 138))
    for x in range(20, 940, 32):
        desenho.line([(x, 14), (x, 500)], fill=(150, 146, 138))
    # Faixa amarela na beira, onde o chão acaba.
    for x0, x1 in [(20, 26), (934, 940)]:
        desenho.rectangle((x0, 14, x1, 500), fill=(232, 196, 40))
    desenho.rectangle((20, 494, 940, 500), fill=(232, 196, 40))
    imagem.save(SAIDA + "cobertura.png")


def gincana():
    imagem = Image.new("RGB", TELA, (104, 168, 72))
    desenho = ImageDraw.Draw(imagem)
    # Grama em faixas, como um campo cortado.
    for x in range(0, 960, 64):
        desenho.rectangle((x, 0, x + 31, 540), fill=(96, 158, 66))
    # Terra batida embaixo dos estúdios e no caminho do bastidor.
    desenho.rectangle((0, 0, 960, 200), fill=(176, 140, 96))
    desenho.rectangle((0, 196, 960, 200), fill=(150, 116, 78))
    # A poça de lama.
    desenho.rounded_rectangle((360, 210, 600, 280), radius=24, fill=(110, 72, 44))
    for x, y in [(390, 230), (450, 250), (520, 228), (565, 258), (420, 262)]:
        desenho.ellipse((x, y, x + 14, y + 6), fill=(86, 54, 32))
    imagem.save(SAIDA + "gincana.png")


def contorno(desenho, area, cor, borda=(43, 30, 52)):
    desenho.rectangle(area, fill=borda)
    x0, y0, x1, y1 = area
    desenho.rectangle((x0 + 1, y0 + 1, x1 - 1, y1 - 1), fill=cor)


def tanque():
    imagem = Image.new("RGBA", (48, 40), (0, 0, 0, 0))
    desenho = ImageDraw.Draw(imagem)
    # Pés, cuba de pedra e a água.
    contorno(desenho, (6, 26, 11, 39), (120, 120, 132))
    contorno(desenho, (36, 26, 41, 39), (120, 120, 132))
    contorno(desenho, (0, 10, 47, 28), (176, 176, 190))
    desenho.rectangle((4, 13, 43, 22), fill=(90, 160, 220))
    desenho.line([(8, 16), (16, 16)], fill=(200, 230, 255))
    # A torneira.
    contorno(desenho, (21, 0, 26, 12), (150, 150, 162))
    imagem.save(SAIDA + "sprites/tanque.png")


def avenida():
    imagem = Image.new("RGB", TELA, (184, 180, 172))
    desenho = ImageDraw.Draw(imagem)
    # Calçadas em lajotas.
    for y in range(0, 540, 32):
        desenho.line([(0, y), (960, y)], fill=(166, 162, 154))
    for x in range(0, 960, 32):
        desenho.line([(x, 0), (x, 540)], fill=(166, 162, 154))
    # Meio-fio e asfalto, com a faixa do meio tracejada.
    desenho.rectangle((0, 244, 960, 356), fill=(120, 116, 110))
    desenho.rectangle((0, 250, 960, 350), fill=(64, 64, 72))
    for x in range(8, 960, 48):
        desenho.rectangle((x, 298, x + 24, 301), fill=(236, 200, 64))
    imagem.save(SAIDA + "avenida.png")


def estacao():
    import random
    sorteio = random.Random(15)
    imagem = Image.new("RGB", TELA, (14, 16, 40))
    desenho = ImageDraw.Draw(imagem)
    for _ in range(160):
        x, y = sorteio.randrange(960), sorteio.randrange(540)
        desenho.point((x, y), fill=(220, 220, 255))
    # Os quatro módulos, de piso de metal, com o espaço entre eles.
    for x0, y0, x1, y1 in [(0, 0, 470, 260), (490, 0, 960, 260), (0, 280, 470, 540), (490, 280, 960, 540)]:
        desenho.rectangle((x0, y0, x1 - 1, y1 - 1), fill=(43, 30, 52))
        desenho.rectangle((x0 + 3, y0 + 3, x1 - 4, y1 - 4), fill=(150, 156, 170))
        for y in range(y0 + 3, y1 - 3, 32):
            desenho.line([(x0 + 3, y), (x1 - 4, y)], fill=(132, 138, 152))
        for x in range(x0 + 3, x1 - 3, 32):
            desenho.line([(x, y0 + 3), (x, y1 - 4)], fill=(132, 138, 152))
    imagem.save(SAIDA + "estacao.png")


def circo():
    imagem = Image.new("RGB", TELA, (196, 60, 58))
    desenho = ImageDraw.Draw(imagem)
    # Lona em faixas vermelhas e brancas.
    for x in range(0, 960, 64):
        desenho.rectangle((x, 0, x + 31, 540), fill=(214, 84, 80))
    # Arquibancada: a grade entre o bastidor e a plataforma, com os corredores das pontas livres.
    for x0, x1 in [(90, 372), (588, 870)]:
        desenho.rectangle((x0, 300, x1 - 1, 323), fill=(43, 30, 52))
        desenho.rectangle((x0 + 2, 302, x1 - 3, 321), fill=(150, 98, 54))
        for x in range(x0 + 6, x1 - 6, 16):
            desenho.line([(x, 304), (x, 319)], fill=(110, 70, 38))
    # O picadeiro: areia dentro de um anel.
    desenho.ellipse((372, 170, 588, 384), fill=(43, 30, 52))
    desenho.ellipse((376, 174, 584, 380), fill=(236, 200, 64))
    desenho.ellipse((386, 184, 574, 370), fill=(226, 196, 140))
    imagem.save(SAIDA + "circo.png")


def meia_noite():
    imagem = Image.new("RGB", TELA, (120, 96, 84))
    desenho = ImageDraw.Draw(imagem)
    # Tábuas velhas de um bastidor antigo.
    for y in range(0, 540, 24):
        desenho.line([(0, y), (960, y)], fill=(100, 78, 68))
    for y in range(0, 540, 24):
        for x in range((y // 24) % 2 * 48, 960, 96):
            desenho.line([(x, y), (x, y + 23)], fill=(100, 78, 68))
    imagem.save(SAIDA + "meia_noite.png")


def lanterna():
    imagem = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    desenho = ImageDraw.Draw(imagem)
    contorno(desenho, (1, 5, 10, 11), (70, 74, 92))
    contorno(desenho, (9, 3, 15, 13), (230, 200, 60))
    desenho.rectangle((11, 5, 13, 11), fill=(255, 250, 200))
    imagem.save(SAIDA + "sprites/lanterna.png")


def chamas():
    imagem = Image.new("RGB", TELA, (176, 170, 160))
    desenho = ImageDraw.Draw(imagem)
    # Ladrilhos de cozinha, com os fios velhos correndo pelo chão.
    for y in range(0, 540, 24):
        desenho.line([(0, y), (960, y)], fill=(156, 150, 142))
    for x in range(0, 960, 24):
        desenho.line([(x, 0), (x, 540)], fill=(156, 150, 142))
    for (x0, y0), (x1, y1) in [((220, 290), (220, 230)), ((740, 290), (740, 230)), ((300, 460), (300, 530)), ((660, 460), (660, 530))]:
        desenho.line([(x0, y0), (x1, y1)], fill=(60, 54, 70), width=3)
    imagem.save(SAIDA + "chamas.png")


def extintor():
    imagem = Image.new("RGBA", (16, 24), (0, 0, 0, 0))
    desenho = ImageDraw.Draw(imagem)
    contorno(desenho, (3, 6, 12, 23), (214, 52, 44))
    contorno(desenho, (5, 1, 10, 6), (40, 40, 48))
    desenho.line([(10, 3), (15, 8)], fill=(40, 40, 48), width=2)
    desenho.rectangle((5, 12, 10, 16), fill=(240, 236, 228))
    imagem.save(SAIDA + "sprites/extintor.png")


navio()
gincana()
tanque()
avenida()
estacao()
circo()
meia_noite()
lanterna()
chamas()
extintor()
cobertura()
