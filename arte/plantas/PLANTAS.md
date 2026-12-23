# Plantas dos mapas

Substitui as **posições** do pacote `arte/mapas/`. Lá, os seis mapas tinham a mesma planta. Os sprites, avisos e regras de segurança daquele pacote continuam valendo (`arte/mapas/MAPAS.md`).

| Mapa | Planta | O que a forma provoca |
|---|---|---|
| Praia | Bastidor na ilha do meio, um estúdio em cada ponta | Só um atalho abre por vez: a equipe se inclina para um lado e depois para o outro |
| Metrô | Dois estúdios em cima, bastidor inteiro embaixo | Tudo passa pelo trem, então cada parada vira uma corrida |
| Neve | Um estúdio só, no meio do lago | O mesmo palco troca de programa: desmontar e montar no mesmo lugar |
| Estrada | Três caminhões lado a lado | Quem está no do meio faz a ligação entre os outros dois |
| Palco giratório | Um estúdio na frente, outro nas costas | O disco gira e o de trás vira o da frente |
| Castelo | Cinco salas com paredes e portões | Alguém segura a placa para outro passar |
| Emissora | Parede de vidro divide a equipe em dois | Ninguém cruza: os objetos vão pela esteira |

## Regras novas

1. **Painel do topo:** a posição faz parte do mapa (`painel`). No palco giratório ele fica no canto, em versão vertical (`referencia/painel_de_canto.png`).
2. **Praia:** os dois atalhos se alternam, nunca abertos nem fechados ao mesmo tempo por mais de 3 segundos. A jangada leva 1 jogador e está sempre disponível.
3. **Neve, palco único:** quando o programa sai do ar, as peças dele ficam no palco. A equipe precisa tirar as velhas para pôr as novas.
4. **Giratório:** quando o programa muda, o disco gira meia volta em 2 segundos. Estúdios, objetos e jogadores em cima dele giram juntos. Na prática, troque os dois estúdios de lugar no fim da animação, sem girar sprites.
5. **Castelo:** o portão vermelho abre enquanto alguém está na placa vermelha. A verde funciona igual para o portão do depósito. Um objeto pesado em cima da placa também a segura.
6. **Emissora:** jogadores não passam pela parede. As esteiras invertem de tempos em tempos, com aviso. Cada lado começa com metade da equipe. Jogando sozinho, abra uma porta na parede.

## Regra para criar mapas novos

Antes de desenhar, compare com os que existem. Um mapa novo precisa mudar pelo menos **duas** destas coisas:

- onde ficam os estúdios
- a forma do chão
- quem consegue chegar em quê
- a distância entre o depósito e cada estúdio
- quantos estúdios existem

Trocar só o tema visual não conta como mapa novo.

## Como fazer

As caixas e máquinas de cada mapa estão em `arte/producao/producao.json` e já aparecem em `referencia/`.

As posições vêm de `plantas.json`. O código do mapa não deve supor onde ficam estúdios, depósito ou painel.

A ordem e as pausas estão em `arte/PEDIDO.md`.

## Limites

- `fundos/` traz chão e água, sem estúdios e móveis. Paredes, esteiras e trem podem aparecer no fundo; as peças soltas estão em `sprites/` e em `arte/mapas/sprites/`.
- Não há animação.
