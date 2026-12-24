extends RefCounted
## Números de balanceamento.

## Pixels por segundo.
const VELOCIDADE_DO_JOGADOR: float = 240.0
## Quanto da velocidade sobra ao carregar um objeto grande.
const VELOCIDADE_COM_OBJETO_GRANDE: float = 0.6
## O que a câmera vê de um jogador, a partir do meio dos pés dele.
const CORPO_DO_JOGADOR: Rect2 = Rect2(-14, -41, 28, 41)
## Quanto um móvel barra além do desenho, para os lados, e quanto do chão atrás e na frente da base.
const FOLGA_DO_CORPO: float = 6.0
const ATRAS_DA_BASE: float = 12.0
const NA_FRENTE_DA_BASE: float = 5.0
## Distância máxima, dos pés do jogador à base do objeto, para pegar. Esta e a do encaixe são
## curtas para não dar para mexer na marca que está no ar sem aparecer no quadro.
const ALCANCE: float = 44.0
## Soltar a até esta distância de uma marca livre encaixa o objeto nela.
const RAIO_DO_ENCAIXE: float = 44.0

## Cabe uma marca por vez.
const QUADRO_DA_CAMERA: Vector2 = Vector2(100, 86)
## Velocidade média, em pixels por segundo. No meio do caminho é mais rápida.
const VELOCIDADE_DA_CAMERA: float = 85.0
## Segundos parada em cada marca, sorteados entre os dois.
const CAMERA_PARADA_MINIMA: float = 5.0
const CAMERA_PARADA_MAXIMA: float = 8.0
## Quantos segundos antes de sair o trajeto é enviado. Precisa cobrir o atraso da rede,
## mas ser curto: só o diretor pode saber cedo para onde a câmera vai.
const ANTECEDENCIA_DO_TRAJETO: float = 0.5

const BLOCOS_POR_TURNO: int = 4
## Quanto duram o primeiro e o último bloco, comparados aos outros. No primeiro, a preparação já adiantou
## o trabalho, ainda mais se nada vem em peças. A duração dos outros está em fases.gd.
const PARTE_DO_PRIMEIRO_BLOCO: float = 0.85
const PARTE_DO_PRIMEIRO_SEM_PECAS: float = 0.75
const PARTE_DO_ULTIMO_BLOCO: float = 0.75
## Entre dois programas, quanto a equipe tem para alguém cortar na mesa do diretor. fases.gd pode pedir mais.
const SEGUNDOS_DO_INTERVALO: float = 10.0
const SEGUNDOS_DO_INTERVALO_SOZINHO: float = 15.0
## Depois disso vem a tela preta, até alguém cortar ou o programa entrar sozinho.
const SEGUNDOS_DE_TELA_PRETA: float = 10.0
## Pontos por segundo, e o mínimo: a tela preta sozinha não tira o programa do ar.
const AUDIENCIA_CAI_NA_TELA_PRETA: float = 2.0
const AUDIENCIA_MINIMA_NA_TELA_PRETA: float = 1.0
## Quanto antes de entrar no ar o próximo estúdio mostra a contagem para todos.
const SEGUNDOS_A_SEGUIR: float = 15.0
## Os últimos segundos do bloco, com um toque em cada um.
const SEGUNDOS_DA_CONTAGEM: int = 5
## Audiência média para ganhar uma, duas e três estrelas. Abaixo da primeira, a partida acaba sem estrela.
const MEDIA_PARA_UMA_ESTRELA: float = 20.0
const MEDIA_PARA_DUAS_ESTRELAS: float = 40.0
const MEDIA_PARA_TRES_ESTRELAS: float = 65.0
## As mesmas, para quem joga sozinho.
const MEDIA_PARA_UMA_SOZINHO: float = 15.0
const MEDIA_PARA_DUAS_SOZINHO: float = 30.0
const MEDIA_PARA_TRES_SOZINHO: float = 55.0
## Por quanto tempo um sinal fica na tela, e a pausa mínima entre dois do mesmo jogador.
const SEGUNDOS_DO_SINAL: float = 3.0
const SEGUNDOS_ENTRE_SINAIS: float = 0.5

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

## Segurar o botão 1 por mais que isto prepara um arremesso; menos, só solta o objeto.
const SEGUNDOS_ATE_MIRAR: float = 0.2
## Quanto tempo de mira leva do arremesso mais curto ao mais longo, em pixels.
const SEGUNDOS_DE_MIRA: float = 0.8
const ARREMESSO_MINIMO: float = 90.0
const ARREMESSO_MAXIMO: float = 315.0
const VELOCIDADE_DO_ARREMESSO: float = 450.0
## Quem está de mãos livres a esta distância do objeto no ar o agarra.
const RAIO_DE_CAPTURA: float = 37.5
## De 0 a 1, a cada vez que um arremesso cai no chão.
const CHANCE_DE_QUEBRAR: float = 0.5
## Quanto tempo o marcador da oficina leva para cruzar a barra, e a parte dela que conserta.
const SEGUNDOS_DO_CONSERTO: float = 1.6
const ZONA_DO_CONSERTO: Vector2 = Vector2(0.6, 0.8)
## Quanto tempo uma pessoa segura o botão para montar um objeto. Duas juntas levam a metade.
const SEGUNDOS_DA_MONTAGEM: float = 3.0

## A van da cidade: pixels por segundo, e por segundo ao quadrado ao arrancar e frear.
const VELOCIDADE_DA_VAN: float = 200.0
const ACELERACAO_DA_VAN: float = 700.0
## Quanto a van pode sair do meio da rua.
const FOLGA_DA_VAN: float = 13.0
## A que distância da parada, ou da obra, a placa da fase aparece.
const ALCANCE_DA_FASE: float = 46.0
