"""Desenhos provisórios do chefão da cafeteria, em formas simples, até o Yan mandar a arte.
Hoje só falta o balão de "?", que quem não é o diretor vê no lugar do pedido.

python visual/provisorio/gerar_cafeteria.py   (precisa do Pillow)
"""
import os
from PIL import Image, ImageDraw

PASTA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "cafeteria")
CONTORNO = "#2B1E34"
BRANCO = "#FFFAF0"


def main():
    os.makedirs(PASTA, exist_ok=True)
    # No tamanho dos balões de arte/cafeteria/extras: 26 x 27.
    im = Image.new("RGBA", (26, 27), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([1, 1, 24, 20], radius=5, fill=BRANCO, outline=CONTORNO)
    d.polygon([(9, 20), (13, 26), (16, 20)], fill=BRANCO, outline=CONTORNO)
    d.line([10, 20, 15, 20], fill=BRANCO)
    d.arc([8, 4, 17, 12], 180, 90, fill=CONTORNO, width=2)
    d.line([12, 12, 12, 14], fill=CONTORNO, width=2)
    d.rectangle([11, 16, 13, 17], fill=CONTORNO)
    im.save(os.path.join(PASTA, "balao_pergunta.png"))


if __name__ == "__main__":
    main()
