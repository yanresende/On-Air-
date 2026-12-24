"""Desenhos provisórios do chefão da cafeteria, até o Yan mandar a arte.
O balão de "?" é desenhado em formas simples. Mocha, café frio, caneca quebrada e balão de mocha são
o espresso e o balão de espresso de arte/cafeteria/, com outras cores.

python visual/provisorio/gerar_cafeteria.py   (precisa do Pillow)
"""
import os
from PIL import Image, ImageDraw

AQUI = os.path.dirname(os.path.abspath(__file__))
PASTA = os.path.join(AQUI, "cafeteria")
RAIZ = os.path.normpath(os.path.join(AQUI, "..", ".."))
CONTORNO = "#2B1E34"
BRANCO = "#FFFAF0"


def arte(caminho):
    return Image.open(os.path.join(RAIZ, *caminho.split("/"))).convert("RGBA")


def recolorir(im, troca):
    """troca(r, g, b) -> cor nova ou None para manter. Só nos pixels visíveis."""
    im = im.copy()
    px = im.load()
    for x in range(im.width):
        for y in range(im.height):
            r, g, b, a = px[x, y]
            if a:
                nova = troca(r, g, b)
                if nova:
                    px[x, y] = nova + (a,)
    return im


def escuro(r, g, b):
    return r + g + b < 330 and r >= b


def mocha(r, g, b):
    # A xícara fica cor de chocolate; o contorno escuro continua.
    if r + g + b > 600:
        return (176, 112, 72)
    if r + g + b > 450:
        return (140, 86, 54)
    return None


def com_chantili(im, xicara):
    """O chantili em cima da xícara: um morrinho branco onde fica o café."""
    im = im.copy()
    d = ImageDraw.Draw(im)
    x0, y0, x1 = xicara
    d.ellipse([x0, y0 - 3, x1, y0 + 2], fill=BRANCO, outline=CONTORNO)
    d.point([((x0 + x1) // 2, y0 - 1)], fill=(92, 52, 34))
    return im


def frio(r, g, b):
    # Café frio: tudo acinzentado e azulado.
    cinza = (r + g + b) // 3
    return (cinza * 8 // 10, cinza * 9 // 10, min(255, cinza + 25))


def balao_pergunta():
    im = Image.new("RGBA", (26, 27), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([1, 1, 24, 20], radius=5, fill=BRANCO, outline=CONTORNO)
    d.polygon([(9, 20), (13, 26), (16, 20)], fill=BRANCO, outline=CONTORNO)
    d.line([10, 20, 15, 20], fill=BRANCO)
    d.arc([8, 4, 17, 12], 180, 90, fill=CONTORNO, width=2)
    d.line([12, 12, 12, 14], fill=CONTORNO, width=2)
    d.rectangle([11, 16, 13, 17], fill=CONTORNO)
    return im


def caneca_quebrada(espresso):
    # A xícara partida ao meio, com os cacos separados e uma poça.
    im = Image.new("RGBA", (espresso.width + 4, espresso.height), (0, 0, 0, 0))
    meio = espresso.width // 2
    im.paste(espresso.crop((0, 0, meio, espresso.height)).rotate(18, center=(meio, espresso.height)), (0, 1))
    im.paste(espresso.crop((meio, 0, espresso.width, espresso.height)).rotate(-18, center=(0, espresso.height)), (meio + 4, 1))
    d = ImageDraw.Draw(im)
    d.ellipse([3, im.height - 3, im.width - 3, im.height - 1], fill=(92, 60, 40, 200))
    return im


def main():
    os.makedirs(PASTA, exist_ok=True)
    espresso = arte("arte/cafeteria/producao/itens/espresso.png")
    balao = arte("arte/cafeteria/extras/balao_espresso.png")
    balao_pergunta().save(os.path.join(PASTA, "balao_pergunta.png"))
    com_chantili(recolorir(espresso, mocha), (3, 1, 10)).save(os.path.join(PASTA, "mocha.png"))
    # No balão, a xícara começa mais abaixo e à direita.
    balao_cheio = recolorir(balao, lambda r, g, b: None if (r, g, b) == (255, 250, 240) else mocha(r, g, b))
    com_chantili(balao_cheio, (9, 7, 16)).save(os.path.join(PASTA, "balao_mocha.png"))
    recolorir(espresso, frio).save(os.path.join(PASTA, "cafe_frio.png"))
    caneca_quebrada(espresso).save(os.path.join(PASTA, "caneca_quebrada.png"))


if __name__ == "__main__":
    main()
