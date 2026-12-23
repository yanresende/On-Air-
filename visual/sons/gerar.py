"""Cria todos os sons e a música do jogo, em WAV mono de 16 bits.

python visual/sons/gerar.py   (precisa do numpy)

Para trocar um efeito, basta pôr outro arquivo com o mesmo nome e tirar a linha dele daqui.
A música é provisória. Para trocar, ponha musica.mp3 ou musica.ogg nesta pasta e, se houver, a
versão acelerada como musica_pressa.mp3 ou musica_pressa.ogg. Os arquivos .wav deixam de ser usados.
"""
import os
import wave
import numpy as np

PASTA = os.path.dirname(os.path.abspath(__file__))
TAXA = 22050
ACASO = np.random.default_rng(7)
# À parte, para um som novo não mudar os antigos.
ACASO_DA_NEVE = np.random.default_rng(10)
ACASO_DA_PRODUCAO = np.random.default_rng(11)
BATIDA = 0.5  # Segundos. Muda para a versão acelerada.


def tempo(s):
    return np.arange(int(s * TAXA)) / TAXA


def fase(freq, s):
    """Aceita uma frequência ou (começo, fim), para deslizar."""
    t = tempo(s)
    if isinstance(freq, tuple):
        f = np.geomspace(freq[0], freq[1], len(t))
    else:
        f = np.full(len(t), float(freq))
    return np.cumsum(f) / TAXA


def quadrada(freq, s, largura=0.5):
    # Soma de harmônicos, para não chiar nas notas agudas.
    p = fase(freq, s)
    maior = max(freq) if isinstance(freq, tuple) else freq
    soma = np.zeros(len(p))
    for n in range(1, max(2, min(24, int(9000 / maior) + 1))):
        soma += np.sin(np.pi * n * largura) / n * np.cos(2 * np.pi * n * p)
    return soma


def triangular(freq, s):
    p = fase(freq, s) % 1.0
    return 4 * np.abs(p - 0.5) - 1


def seno(freq, s):
    return np.sin(2 * np.pi * fase(freq, s))


def ruido(s, grave=0.0, acaso=ACASO):
    """"grave" de 0 a 1: quanto mais perto de 1, mais abafado."""
    r = acaso.uniform(-1, 1, int(s * TAXA))
    if grave:
        n = max(1, int(grave * 40))
        r = np.convolve(r, np.ones(n) / n, "same") * np.sqrt(n)
    return r


def cai(som, rapidez, ataque=0.003):
    """Volume que sobe depressa e cai, terminando em silêncio para não estalar."""
    t = np.arange(len(som)) / TAXA
    volta = np.minimum((len(som) - np.arange(len(som))) / (0.006 * TAXA), 1)
    return som * np.exp(-rapidez * t) * np.minimum(t / ataque, 1) * volta


def juntar(total, *partes):
    som = np.zeros(int(total * TAXA))
    for inicio, parte in partes:
        i = int(inicio * TAXA)
        parte = parte[: len(som) - i]
        som[i:i + len(parte)] += parte
    return som


def nota(meio_tom):
    """Meio tom 0 é o lá de 440 Hz."""
    return 440.0 * 2 ** (meio_tom / 12)


def sino(freq, s, forca=1.0):
    return forca * cai(seno(freq, s) + 0.5 * seno(freq * 2.0, s) + 0.25 * seno(freq * 3.01, s), 4.5 / s)


def efeitos():
    return {
        "pegar": (juntar(0.12, (0, cai(quadrada((330, 660), 0.1, 0.25), 18))), 0.45),
        "soltar": (juntar(0.14, (0, cai(triangular((300, 130), 0.12), 22)), (0, 0.4 * cai(ruido(0.05, 0.5), 60))), 0.5),
        "encaixar": (juntar(0.3, (0, 0.8 * cai(triangular((260, 130), 0.1), 25)), (0.05, cai(quadrada(nota(3), 0.1, 0.25), 20)),
                            (0.12, cai(quadrada(nota(10), 0.17, 0.25), 14))), 0.55),
        "arremessar": (juntar(0.3, (0, cai(ruido(0.28, 0.25), 9, 0.08)), (0, 0.5 * cai(seno((300, 900), 0.25), 9, 0.05))), 0.45),
        "quebrar": (juntar(0.55, (0, cai(ruido(0.3), 14)), *[(d, 0.6 * cai(seno(f, 0.2), 20))
                    for d, f in ((0.03, 2300), (0.09, 3100), (0.15, 1900), (0.23, 2700), (0.31, 2100))]), 0.7),
        "consertar": (juntar(0.5, (0, cai(ruido(0.04, 0.2), 70)), (0, cai(quadrada(900, 0.05), 60)),
                             (0.13, cai(ruido(0.04, 0.2), 70)), (0.13, cai(quadrada(900, 0.05), 60)),
                             (0.24, sino(nota(15), 0.25))), 0.6),
        "conserto_errado": (juntar(0.3, (0, cai(quadrada((220, 150), 0.12), 12)), (0.14, cai(quadrada((180, 110), 0.15), 10))), 0.45),
        "trocar_roupa": (juntar(0.55, (0, 0.5 * cai(ruido(0.3, 0.15), 8, 0.05)),
                                *[(0.08 + i * 0.06, 0.8 * sino(nota(n), 0.25)) for i, n in enumerate((7, 11, 14, 19))]), 0.55),
        # Mecânico e agudo, sem melodia: a câmera saiu do lugar.
        "camera": (juntar(0.32, (0, cai(ruido(0.03), 90)), (0.02, 0.5 * cai(quadrada((500, 1500), 0.22, 0.12), 7, 0.03)),
                          (0.25, 0.9 * cai(ruido(0.05, 0.1), 60))), 0.5),
        # Grave, áspero e descendo: alguém apareceu no quadro.
        "erro": (juntar(0.6, (0, cai(quadrada(147, 0.2) + quadrada(155, 0.2), 4)),
                        (0.22, cai(quadrada(98, 0.36) + quadrada(104, 0.36), 5))), 0.6),
        # A câmera achou algo errado: um só toque, mais discreto.
        "aviso": (juntar(0.22, (0, cai(quadrada(196, 0.2) + 0.7 * quadrada(207, 0.2), 9))), 0.4),
        # Sinos subindo: acabou o bloco.
        "fim_de_bloco": (juntar(1.3, *[(i * 0.13, sino(nota(n), 0.9 if i == 3 else 0.5)) for i, n in enumerate((3, 7, 10, 15))]), 0.6),
        "fora_do_ar": (juntar(1.7, (0, cai(quadrada((440, 55), 0.7), 2.5)), (0.45, 0.35 * cai(ruido(1.2), 2.2, 0.1))), 0.5),
        "sinal": (juntar(0.24, (0, cai(seno(1320, 0.08), 20)), (0.1, cai(seno(1760, 0.13), 16))), 0.55),
        # Dois bipes de alarme, repetidos enquanto ninguém corta.
        "tela_preta": (juntar(0.6, *[(d, cai(quadrada(620, 0.2, 0.5) + 0.7 * quadrada(440, 0.2, 0.5), 4)) for d in (0, 0.26)]), 0.5),
        "contagem": (juntar(0.1, (0, cai(quadrada(988, 0.08, 0.25), 30))), 0.4),
        "comeco": (juntar(1.1, *[(d, cai(quadrada(nota(n), s, 0.25) + 0.6 * triangular(nota(n - 12), s), 3 / s))
                   for d, n, s in ((0, 3, 0.14), (0.15, 3, 0.14), (0.3, 7, 0.14), (0.45, 10, 0.6))]), 0.55),
        "estrela": (juntar(0.6, (0, sino(nota(15), 0.3)), (0.09, sino(nota(19), 0.3)), (0.18, sino(nota(22), 0.4))), 0.65),
        "botao": (juntar(0.07, (0, cai(quadrada(660, 0.06, 0.25), 45))), 0.35),
        # Suspense de novela, só para o diretor: duas notas curtas e uma longa, mais grave.
        "reviravolta": (juntar(1.5, *[(d, sum(cai(quadrada(nota(n - k), s, 0.3), 2.5 / s) for k in (0, 6, 12)))
                        for d, n, s in ((0, -2, 0.2), (0.22, -2, 0.2), (0.44, -5, 1.0))]), 0.6),
        # Virada de show, só para o diretor: três notas subindo depressa, duas vezes.
        "outra_roupa": (juntar(1.2, *[(d, cai(quadrada(nota(n), s, 0.25), 4 / s))
                        for d, n, s in ((0, 3, 0.1), (0.1, 7, 0.1), (0.2, 10, 0.18),
                                        (0.42, 3, 0.1), (0.52, 7, 0.1), (0.62, 15, 0.5))]), 0.6),
        # A van: dois toques curtos.
        "buzina": (juntar(0.4, *[(d, cai(quadrada(392, s) + quadrada(494, s), 5, 0.01)) for d, s in ((0, 0.12), (0.16, 0.22))]), 0.45),
        # Um objeto se gastou: duas mordidas e uma nota que murcha. Sem ruído, para não mudar os sons seguintes.
        "gastou": (juntar(0.6, (0, cai(quadrada((420, 160), 0.07, 0.3), 25)), (0.1, cai(quadrada((420, 160), 0.07, 0.3), 25)),
                          (0.22, cai(triangular((520, 170), 0.34), 5))), 0.5),
        # A maré vai subir: três notas de sino que sobem, duas vezes.
        "mare": (juntar(1.3, *[(v + i * 0.13, sino(nota(n), 0.4)) for v in (0, 0.55) for i, n in enumerate((3, 7, 10))]), 0.55),
        # Algo caiu na água.
        "na_agua": (juntar(0.5, (0, cai(seno((700, 120), 0.16), 14)), (0.12, 0.6 * cai(seno((300, 900), 0.1), 18)),
                           (0.24, 0.4 * cai(seno((400, 1100), 0.1), 20))), 0.55),
        # As portas do trem abrem: duas notas de estação.
        "portas": (juntar(0.9, (0, sino(nota(10), 0.4)), (0.26, sino(nota(6), 0.6))), 0.5),
        # O trem parte: batidas nos trilhos cada vez mais juntas.
        "trem": (juntar(1.6, (0, 0.35 * cai(triangular((55, 130), 1.5), 1.2, 0.2)),
                        *[(t + d, cai(triangular((190, 80), 0.07), 35)) for t in (0.1, 0.5, 0.82, 1.08, 1.28) for d in (0, 0.09)]), 0.5),        # A buzina grave do caminhão, duas vezes.
        "caminhao": (juntar(1.1, *[(d, cai(quadrada(147, s) + quadrada(185, s), 3, 0.02)) for d, s in ((0, 0.3), (0.4, 0.6))]), 0.45),
        # A rampa bate no metal.
        "rampa": (juntar(0.7, (0, 0.5 * cai(triangular((90, 160), 0.25), 4, 0.02)), (0.25, sino(330, 0.4)), (0.25, cai(triangular((210, 60), 0.2), 14))), 0.5),        # A trombeta do castelo avisa.
        "trombeta": (juntar(1.0, *[(t, cai(quadrada(f, s, 0.3), 2.5 / s, 0.02)) for t, f, s in ((0, 294, 0.16), (0.18, 294, 0.14), (0.36, 392, 0.55))]), 0.4),
        # As correntes da ponte correm, e ela bate.
        "ponte": (juntar(0.9, *[(i * 0.055, 0.5 * cai(triangular((900 - i * 40, 500), 0.04), 50)) for i in range(9)],
                         (0.5, cai(triangular((140, 45), 0.35), 9))), 0.5),
        # A campainha do palco, e o motor que o gira.
        # O vento cresce no aviso, e a nevasca chega.
        "vento": (juntar(1.7, (0, ruido(1.6, 0.8, ACASO_DA_NEVE) * np.linspace(0.1, 1, len(tempo(1.6))) ** 2 * (1 + 0.4 * np.sin(9 * tempo(1.6))) * cai(np.ones(len(tempo(1.6))), 0.4))), 0.4),
        "nevasca": (juntar(1.95, (0, ruido(1.9, 0.8, ACASO_DA_NEVE) * (0.65 + 0.35 * np.sin(7 * tempo(1.9))) * np.linspace(1, 0, len(tempo(1.9)))),
                           (0, 0.25 * cai(seno((520, 340), 1.8), 1.4, 0.3))), 0.5),
        "disco_aviso": (juntar(1.2, *[(i * 0.2, sino(660 if i % 2 else 880, 0.3)) for i in range(5)]), 0.35),
        "disco": (juntar(1.95, *[(i * 0.12, 0.6 * cai(triangular((75 + 25 * np.sin(np.pi * i / 16), 60), 0.13), 6, 0.01)) for i in range(15)],
                         (1.75, cai(triangular((160, 50), 0.15), 14))), 0.5),
        # A máquina liga, apita quando acaba, avisa que vai queimar, e queima.
        "maquina": (juntar(0.7, (0, cai(triangular((70, 130), 0.6), 3, 0.05)), (0, 0.5 * cai(seno((140, 260), 0.6), 4, 0.05))), 0.3),
        "pronto": (juntar(0.7, (0, sino(1047, 0.35)), (0.14, sino(1319, 0.5))), 0.4),
        "perigo": (juntar(0.9, *[(i * 0.22, cai(quadrada(880, 0.12, 0.25), 9)) for i in range(4)]), 0.3),
        "queimou": (juntar(0.9, (0, ruido(0.85, 0.5, ACASO_DA_PRODUCAO) * np.linspace(1, 0, len(tempo(0.85))) ** 2),
                           (0, 0.6 * cai(triangular((220, 70), 0.6), 5))), 0.4),
        "batida": (juntar(0.3, (0, cai(ruido(0.03, 0.4, ACASO_DA_PRODUCAO), 80)), (0, sino(1760, 0.2)), (0, 0.5 * sino(2637, 0.15))), 0.4),
    }


# Dois acordes por linha, um por compasso: lá menor, fá, dó, sol, lá menor, fá, ré menor, mi.
ACORDES = [(-12, (0, 3, 7)), (-16, (-4, 0, 3)), (-9, (-5, -2, 3)), (-14, (-2, 2, 5)),
           (-12, (0, 3, 7)), (-16, (-4, 0, 3)), (-7, (-4, 0, 5)), (-17, (-5, -1, 2))]


class Faixa:
    def __init__(self, compassos):
        self.som = np.zeros(int(compassos * 4 * BATIDA * TAXA))

    def por(self, batida, parte, volume):
        """O que passa do fim volta para o começo, para a repetição não ter emenda."""
        i = int(round(batida * BATIDA * TAXA))
        lugares = (i + np.arange(len(parte))) % len(self.som)
        np.add.at(self.som, lugares, parte * volume)


def bumbo():
    return cai(seno((140, 45), 0.2), 14)


def caixa():
    return cai(ruido(0.14, 0.05), 24) + 0.5 * cai(triangular(190, 0.14), 28)


def prato(s=0.04):
    r = ruido(s)
    return cai(np.diff(r, prepend=0.0), 70)


def musica_base():
    f = Faixa(8)
    for c, (baixo, acorde) in enumerate(ACORDES):
        b = c * 4
        for onde, quanto, oitava in ((0, 0.45, 0), (1.5, 0.3, 0), (2, 0.4, 12), (3, 0.25, 0), (3.5, 0.3, 7)):
            f.por(b + onde, cai(triangular(nota(baixo - 12 + oitava), quanto) + 0.3 * quadrada(nota(baixo - 12 + oitava), quanto), 5), 0.55)
        for onde in (0.5, 1.5, 2.5, 3.5):
            for n in acorde:
                f.por(b + onde, cai(quadrada(nota(n), 0.13, 0.25), 16), 0.13)
        for onde in (0, 2, 2.5):
            f.por(b + onde, bumbo(), 0.6)
        for onde in (1, 3):
            f.por(b + onde, caixa(), 0.22)
        for i in range(8):
            f.por(b + i / 2, prato(), 0.10)
    return f.som


def musica_melodia():
    f = Faixa(16)
    # (batida, meio tom, duração em batidas), quatro frases de quatro compassos.
    a = [(0, 12, .5), (.5, 15, .5), (1, 19, 1), (2.5, 17, .5), (3, 15, 1), (4, 12, .5), (4.5, 15, .5), (5, 20, 1), (6.5, 19, .5),
         (7, 15, 1), (8, 19, .5), (8.5, 15, .5), (9, 22, 1), (10.5, 19, .5), (11, 15, 1), (12, 14, 1), (13, 17, 1), (14, 22, 1.5)]
    b = [(0, 24, 1), (1.5, 22, .5), (2, 19, 1), (3, 15, .5), (4, 20, 1), (5.5, 19, .5), (6, 15, 1.5), (8, 17, 1), (9.5, 20, .5),
         (10, 17, 1), (11, 12, .5), (12, 11, 1), (13, 14, 1), (14, 16, .5), (14.5, 19, .5), (15, 23, 1)]
    for comeco, frase, oitava in ((0, a, 0), (16, b, 0), (32, a, 0), (48, b, 0)):
        for onde, n, dura in frase:
            s = dura * BATIDA * 0.95
            som = cai(quadrada(nota(n + oitava), s, 0.25), 2.2 / s, 0.008)
            f.por(comeco + onde, som, 0.3)
            f.por(comeco + onde + 0.75, som, 0.07)
            if comeco >= 32:
                f.por(comeco + onde, cai(triangular(nota(n - 12), s), 2.5 / s, 0.008), 0.18)
    return f.som


def musica_pressa():
    f = Faixa(8)
    for c, (baixo, acorde) in enumerate(ACORDES):
        b = c * 4
        notas = [n + 12 for n in acorde] + [acorde[0] + 24]
        for i in range(16):
            f.por(b + i / 4, cai(quadrada(nota(notas[(0, 1, 2, 3, 2, 1, 2, 3)[i % 8]]), 0.11, 0.12), 14), 0.26)
            f.por(b + i / 4, prato(0.03), 0.22 if i % 4 == 2 else 0.12)
        for i in range(4):
            f.por(b + i, bumbo(), 0.5)
            f.por(b + i + 0.5, cai(seno(1500 if i % 2 else 1900, 0.03), 80), 0.3)
    return f.som


def em_um(som):
    return som / np.max(np.abs(som))


def gravar(nome, som, pico):
    som = som - np.mean(som)
    som = np.round(som / np.max(np.abs(som)) * pico * 32767).astype("<i2")
    with wave.open(os.path.join(PASTA, nome + ".wav"), "wb") as arquivo:
        arquivo.setnchannels(1)
        arquivo.setsampwidth(2)
        arquivo.setframerate(TAXA)
        arquivo.writeframes(som.tobytes())


if __name__ == "__main__":
    for nome, (som, pico) in efeitos().items():
        gravar(nome, som, pico)
    base = musica_base()
    gravar("musica", np.tile(base, 2) / np.max(np.abs(base)) + 0.6 * em_um(musica_melodia()), 0.6)
    # A mesma música, mais rápida e com um arpejo por cima.
    BATIDA = 0.42
    partes = em_um(musica_base()) + 0.6 * em_um(musica_melodia())[: len(musica_base())] + 0.7 * em_um(musica_pressa())
    gravar("musica_pressa", partes, 0.65)
