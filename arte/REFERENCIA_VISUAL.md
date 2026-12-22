# Referência visual do jogo de TV ao vivo

Guia de arte para a Godot. As imagens em `referencia/` mostram como o jogo deve ficar. Os sprites em `sprites/` são para importar. As posições e medidas estão em `layout.json`.

Em caso de conflito, as regras do jogo em `docs/GDD.md` valem mais do que as imagens.

## O que tem aqui

| Pasta ou arquivo | Uso |
|---|---|
| `referencia/mapa_*_estudios.png` | Fases com 2, 3, 4 e 6 estúdios |
| `referencia/cena_*.png` | Cenas de um estúdio só e as etapas de montagem |
| `sprites/cenario/` | Objetos que os jogadores levam ao palco |
| `sprites/bastidor/` | Móveis e equipamentos fora do palco |
| `sprites/estudio/` | Painel de fundo e piso de cada programa |
| `sprites/personagens/` | Jogadores em 4 direções, com e sem carga, e o elenco |
| `layout.json` | Medidas, posições dos objetos e posições dos estúdios por fase |

## Configuração de pixel art

- Viewport de 960 × 540, ampliada só por números inteiros (2× em Full HD, 4× em 4K).
- Filtro de textura Nearest. Sem rotação nem escala quebrada nos sprites.
- Tile de 32 × 32.
- O ponto de origem de objetos e personagens é o centro da base. A ordem de desenho segue esse Y (Y-sort).
- Todo objeto e personagem tem contorno de 1 px em `#2B1E34`. Piso e parede não têm.
- As cenas de um estúdio foram desenhadas em 640 × 360 com um palco maior. Use-as pelo estilo. As medidas válidas são as dos mapas com vários estúdios.

## Estúdio

Todo estúdio é a mesma cena reutilizável, configurada por número, programa e estado. As fases só posicionam estúdios e móveis.

- Painel de 288 × 82 e, logo abaixo, palco de 288 × 96 (9 × 3 tiles).
- Três marcas de câmera no palco, numeradas 1, 2 e 3. A câmera corre no trilho em frente.
- Cada estúdio tem número e cor. A cor aparece na placa, na borda do palco, na faixa do chão e na grade.

| Estado | Placa | Luz | Sinais |
|---|---|---|---|
| Ao vivo | Vermelha | Acesa | Moldura vermelha na marca da câmera |
| A seguir | Amarela | Um pouco baixa | Contagem até entrar no ar |
| Montando | Laranja | Baixa | Barra de progresso e silhuetas do que falta |
| Livre | Roxa apagada | Apagada | Palco vazio |

**Só um estúdio pode estar ao vivo por vez.** Esse estado deve ser decidido em um lugar só, no servidor.

A silhueta de um objeto que falta é o próprio sprite em azul claro translúcido (`#7EF0FF`), com fita amarela marcando a base. Ela some quando o objeto certo encaixa. Faça isso com shader, sem criar outro sprite.

## Interface

No topo, ao centro: audiência, combo, tempo da fase e a grade. A grade mostra os programas em ordem, com número, cor, tempo até entrar e progresso.

## Ainda não decidido

Pergunte ao Yan antes de programar:

1. Em fases com 5 ou mais estúdios, se a câmera do jogo segue cada jogador. O mapa de 6 tem 1280 × 720 e não cabe na viewport.
2. O que acontece se o próximo estúdio não estiver pronto quando o tempo acabar.

## Ainda não existe

- Animação. Cada pose tem um quadro só.
- Sprites da interface, das placas e do trilho. Monte seguindo as imagens de `referencia/`.
- Mesa do diretor com telas dinâmicas. Os sprites `mesa_diretor_N` (N = programas na grade) têm as telas pintadas, como exemplo.
