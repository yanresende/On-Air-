# Pedido de arte: D8, arte final

O que ainda é provisório no jogo "On Air!" e precisa de arte final. Este arquivo é para quem vai desenhar. O estilo é o da arte que já existe: pixel art vista de cima e um pouco de frente, colorida, com cara de programa de TV.

**Anexe junto:** `referencia/d8/cidade_atual.png`, `referencia/d8/pecas_atuais.png`, `mundo/chao/chao_fase4_liberada.png`, `mundo/sprites/placa_fase_1.png`, `sprites/cenario/bateria.png` e `sprites/cenario/caixa_som.png`. Para a parte 3, anexe também as imagens de `plantas/fundos/` dos mapas que for refazer.

## Regras para tudo

- PNG no tamanho exato pedido, em pixels nativos, sem ampliar. Fundo transparente, menos no chão da cidade.
- Sem borrão, sem degradê e sem borda meio transparente: cada pixel é cheio ou vazio.
- Objetos com contorno de 1 px em `#2B1E34`. Piso, rua e parede não têm contorno.
- Não desenhe sombra embaixo dos objetos: o jogo já faz isso.
- O pé do objeto encosta na borda de baixo da imagem, centralizado.
- Use os nomes de arquivo deste pedido, todos na pasta `arte/final/`.

## Parte 1: essencial

### Ícone do jogo

| Arquivo | Tamanho |
|---|---|
| `icone.png` | 256 x 256 |
| `icone_pequeno.png` | 32 x 32 |

Precisa ser reconhecido bem pequeno. Sugestão: uma TV antiga com antenas, como as placas das fases, e a luz vermelha de "no ar" acesa. Sem texto no menor.

### Cidade com as 11 fases

Hoje só as fases 1 a 4 têm lugar na arte. As ruas e placas das outras foram coladas por cima (veja `cidade_atual.png`).

| Arquivo | Tamanho | O que é |
|---|---|---|
| `chao_cidade.png` | 960 x 540 | O chão inteiro: terreno, água, pontes e todas as ruas |
| `placa_fase_5.png` a `placa_fase_11.png` | 48 x 66 cada | A TV com o número, igual às placas 1 a 4 |

- **Não mude os pontos abaixo:** a van anda por eles. Cada rua é reta, tem 40 px de largura e uma faixa tracejada amarela no meio.
- **O chão** traz todas as ruas liberadas, sem barreiras, cones nem prédios: o jogo põe isso por cima.
- **As placas** trazem 3 estrelas apagadas, em cinza, como as placas 1 a 4. O jogo desenha as ganhas por cima. O canto de cada estrela fica em x 7, 19 e 31 e y 44, a partir do canto da placa.

Centro da parada de cada fase:

| Fase | Nome | x, y | Prédio opcional |
|---|---|---|---|
| 1 | Estreia | 198, 413 | já existe |
| 2 | Dia de jogo | 228, 236 | já existe |
| 3 | Reviravolta | 667, 236 | já existe |
| 4 | Horário nobre | 810, 413 | já existe |
| 5 | Praia | 735, 495 | `predio_praia.png`: quiosque |
| 6 | Metrô | 885, 236 | `predio_metro.png`: entrada de estação |
| 7 | Estrada | 75, 236 | `predio_estrada.png`: posto de caminhões |
| 8 | Castelo | 422, 110 | `predio_castelo.png`: castelo pequeno |
| 9 | Palco giratório | 842, 110 | `predio_giratorio.png`: casa de shows redonda |
| 10 | Lago gelado | 500, 338 | `predio_neve.png`: cabana com neve |
| 11 | Parede de vidro | 250, 484 | `predio_emissora.png`: central de TV envidraçada |

Os prédios têm até 90 x 80. O espaço é apertado: eles não podem cobrir ruas, paradas nem placas. Se fizer, mande também a posição do pé de cada um.

Ruas, de um ponto ao outro:

| De | Até |
|---|---|
| 198, 413 | 810, 413 |
| 75, 236 | 885, 236 |
| 422, 413 | 422, 110 |
| 735, 413 | 735, 495 |
| 842, 236 | 842, 110 |
| 500, 236 | 500, 338 |
| 250, 413 | 250, 484 |

## Parte 2: peças e ícones

As peças são metades de um objeto pronto: juntas, têm de parecer o objeto montado.

| Arquivo | Tamanho | O que é |
|---|---|---|
| `tambores.png` | 44 x 37 | Os tambores da bateria, sem os pratos |
| `pratos.png` | 30 x 36 | Dois pratos dourados da bateria, com os pés |
| `caixa_vazia.png` | 32 x 54 | A caixa de som sem os alto-falantes, só com os furos |
| `alto_falantes.png` | 40 x 28 | Os dois alto-falantes soltos |
| `icone_mesinha.png` | 16 x 16 | Ícone da mesinha da novela, para o painel do topo |
| `icone_tecladista.png` | 16 x 16 | Ícone da roupa de tecladista, para o painel do topo |
| `tela_reino.png` | 25 x 16 | O programa medieval visto em uma tela da mesa do diretor, sem contorno |

## Parte 3: partes dos mapas (opcional)

Já combinam com a arte. Refaça só o que incomodar. O tamanho e o lugar de cada parte não podem mudar, porque a colisão depende deles. As versões de um par têm o mesmo tamanho e o mesmo encaixe.

| Mapa | Arquivo | Tamanho |
|---|---|---|
| Castelo | `portao_verde_aberto.png`, `portao_verde_fechado.png` | 24 x 80 |
| Castelo | `portao_vermelho_aberto.png`, `portao_vermelho_fechado.png` | 24 x 80 |
| Castelo | `placa_verde.png`, `placa_verde_pisada.png` | 36 x 24 |
| Castelo | `placa_vermelho.png`, `placa_vermelho_pisada.png` | 36 x 24 |
| Castelo | `castelo_muros.png`, com o fundo transparente e os muros no lugar de hoje | 960 x 540 |
| Emissora | `porta_de_vidro_aberta.png`, `porta_de_vidro_fechada.png` | 44 x 64 |
| Emissora | `vao_da_esteira.png`, a passagem da esteira pelo vidro | 46 x 13 |
| Palco giratório | `disco.png`, sem nada em cima | 566 x 566 |
| Praia | `atalho_esquerdo_fechado.png`, coberto pela água | 50 x 84 |
| Praia | `atalho_direito_aberto.png`, areia seca | 53 x 84 |
| Estrada | `rampa_esquerda_recolhida.png`, `rampa_direita_recolhida.png` | 60 x 60 |

Verde e vermelho não podem ser a única diferença entre os portões: use também um símbolo, igual no portão e na placa dele.

## Música

A música não vem do desenho. São dois arquivos em `visual/sons/`:

| Arquivo | O que é |
|---|---|
| `musica.ogg` ou `musica.mp3` | Durante a partida. Instrumental, animada, com cara de bastidor de TV. O fim emenda no começo |
| `musica_pressa.ogg` ou `musica_pressa.mp3` | A mesma ideia, mais rápida e tensa, para o fim de cada bloco |

## Já está pronto, não refaça

Panela, bolo e os outros objetos da cozinha. O pé e a cúpula do abajur também já têm desenho em `producao/itens/`.

## Quando a arte chegar

Ponha tudo em `arte/final/` e diga "Começar a D8". Pode mandar por partes: o que não vier continua como está.
