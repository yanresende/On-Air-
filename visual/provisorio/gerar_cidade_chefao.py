"""Desenhos provisórios da parada do chefão na cidade, feitos a partir da arte final do Yan.

- rua_cafeteria.png: o ramal da fase 11 copiado, com uma xícara no lugar do número.
- placa_fase_101.png: a placa da fase 11 com uma xícara na tela.
Rode da raiz do projeto: python visual/provisorio/gerar_cidade_chefao.py
"""
from PIL import Image

CHAO = "arte/final/chao_cidade.png"
PLACA = "arte/final/placa_fase_11.png"
SAIDA = "visual/provisorio/cidade/"
# O ramal da 11: meio em x 250, do fim da avenida até a ponta.
MEIO_DA_11 = 250
CIMA, BAIXO = 433, 513
LARGURA = 35
CENTRO_DO_NUMERO = (250, 484)

# Uma xícara de 11 x 9: X é a cor, . é vazio.
XICARA = [
    "..X...X....",
    "...X...X...",
    "XXXXXXXX...",
    "XXXXXXXXXX.",
    "XXXXXXXX.X.",
    "XXXXXXXXXX.",
    ".XXXXXX....",
    "..XXXX.....",
    "XXXXXXXXX..",
]


def escuro(cor):
    return sum(cor[:3]) < 200


def desenhar_xicara(imagem, centro, cor):
    x0 = centro[0] - len(XICARA[0]) // 2
    y0 = centro[1] - len(XICARA) // 2
    for y, linha in enumerate(XICARA):
        for x, letra in enumerate(linha):
            if letra == "X":
                imagem.putpixel((x0 + x, y0 + y), cor)


def rua():
    chao = Image.open(CHAO).convert("RGBA")
    largura = LARGURA * 2 + 1
    rua = Image.new("RGBA", (largura, BAIXO - CIMA), (0, 0, 0, 0))
    for y in range(CIMA, BAIXO):
        escuros = [x for x in range(MEIO_DA_11 - LARGURA, MEIO_DA_11 + LARGURA + 1) if escuro(chao.getpixel((x, y)))]
        # A linha da avenida, que passa reto, não é do ramal.
        if not escuros or max(escuros) - min(escuros) > 55:
            continue
        for x in range(min(escuros), max(escuros) + 1):
            rua.putpixel((x - MEIO_DA_11 + LARGURA, y - CIMA), chao.getpixel((x, y)))
    # Apaga o número, deixa o anel amarelo e põe a xícara.
    asfalto = chao.getpixel((CENTRO_DO_NUMERO[0] - 6, CENTRO_DO_NUMERO[1] - 22))
    amarelo = next(chao.getpixel((CENTRO_DO_NUMERO[0], y)) for y in range(CENTRO_DO_NUMERO[1] - 20, CENTRO_DO_NUMERO[1])
            if chao.getpixel((CENTRO_DO_NUMERO[0], y))[0] > 200 and chao.getpixel((CENTRO_DO_NUMERO[0], y))[2] < 120)
    cx, cy = CENTRO_DO_NUMERO[0] - MEIO_DA_11 + LARGURA, CENTRO_DO_NUMERO[1] - CIMA
    for y in range(cy - 13, cy + 14):
        for x in range(cx - 13, cx + 14):
            if (x - cx) ** 2 + (y - cy) ** 2 <= 12 ** 2:
                rua.putpixel((x, y), asfalto)
    desenhar_xicara(rua, (cx, cy), amarelo)
    rua.save(SAIDA + "rua_cafeteria.png")


def placa():
    imagem = Image.open(PLACA).convert("RGBA")
    # A cor que mais aparece na tela, sem o branco do número.
    cores = [imagem.getpixel((x, y)) for y in range(15, 35) for x in range(9, 32)]
    cores = [cor for cor in cores if not escuro(cor) and min(cor[:3]) < 200]
    tela = max(set(cores), key=cores.count)
    # Tudo o que não é a moldura escura vira tela: some o número e a sombra dele.
    for y in range(15, 35):
        for x in range(9, 32):
            if not escuro(imagem.getpixel((x, y))):
                imagem.putpixel((x, y), tela)
    desenhar_xicara(imagem, (20, 24), (255, 255, 255, 255))
    imagem.save(SAIDA + "placa_fase_101.png")


rua()
placa()
