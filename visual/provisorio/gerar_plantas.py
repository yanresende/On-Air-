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


navio()
gincana()
