extends RefCounted
## Números de balanceamento.

## Pixels por segundo.
const VELOCIDADE_DO_JOGADOR: float = 320.0
## Quanto da velocidade sobra ao carregar um objeto grande.
const VELOCIDADE_COM_OBJETO_GRANDE: float = 0.6
const TAMANHO_DO_JOGADOR: float = 48.0
## Distância máxima, do centro do jogador ao centro do objeto, para pegar.
const ALCANCE: float = 70.0
## Soltar a até esta distância de uma marca livre encaixa o objeto nela.
const RAIO_DO_ENCAIXE: float = 80.0

## Cabe uma marca por vez.
const QUADRO_DA_CAMERA: Vector2 = Vector2(220, 220)
## Velocidade média, em pixels por segundo. No meio do caminho é mais rápida.
const VELOCIDADE_DA_CAMERA: float = 200.0
## Segundos parada em cada marca, sorteados entre os dois.
const CAMERA_PARADA_MINIMA: float = 5.0
const CAMERA_PARADA_MAXIMA: float = 8.0
## Quantos segundos antes de sair o trajeto é enviado. Precisa cobrir o atraso da rede,
## mas ser curto: só o diretor pode saber cedo para onde a câmera vai.
const ANTECEDENCIA_DO_TRAJETO: float = 0.5

const BLOCOS_POR_TURNO: int = 4
const SEGUNDOS_POR_BLOCO: float = 60.0
## Pausa entre o fim de um turno e o começo do próximo.
const SEGUNDOS_DE_INTERVALO: float = 10.0

## A audiência vai de 0 a 100. Os valores abaixo são pontos, ou pontos por segundo.
const AUDIENCIA_INICIAL: float = 50.0
const AUDIENCIA_SOBE: float = 2.5
const AUDIENCIA_CAI: float = 2.0
const QUEDA_POR_JOGADOR: float = 12.0
## Segundos que um jogador pode ficar no quadro sem punição.
const MARGEM_NO_QUADRO: float = 0.2
## Quem continua no quadro é punido de novo a cada tantos segundos.
const REPETICAO_DA_QUEDA: float = 2.0
const SEGUNDOS_FORA_DO_AR: float = 5.0
const AUDIENCIA_NA_VOLTA: float = 25.0

## Quantos segundos uma atuação segura a audiência.
const FOLEGO_DA_ATUACAO: float = 3.0
## Segundos de fôlego recuperados por segundo fora do quadro.
const RECUPERACAO_DO_FOLEGO: float = 1.0

## Quanto tempo segurar o botão para trocar o figurino.
const SEGUNDOS_PARA_TROCAR_FIGURINO: float = 2.5
