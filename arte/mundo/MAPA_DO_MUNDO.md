# Mapa do mundo

Troca só o visual do mapa de seleção de fases. A lógica atual (quem dirige, buzina, estrelas, bloqueio) continua igual.

- `referencia/`: como as duas telas devem ficar.
- `chao/`: fundo de 960 x 540 com terreno, água, ruas e pontes. Um para a fase 4 bloqueada, outro para liberada.
- `sprites/`: prédios, árvores, placas e van, com fundo transparente.
- `interface/`: estrelas, painéis e tecla. Os painéis servem como 9-slice com margem de 6 px.
- `mundo.json`: posição de cada fase, rua e objeto.

## Regras

1. Filtro Nearest e ampliação só por números inteiros.
2. Origem no centro da base. Objetos e van no mesmo Y-sort, para a van passar atrás das placas e árvores.
3. As posições em `mundo.json` foram medidas em um print do jogo. Se diferirem alguns pixels do código, ajuste a lógica às ruas do fundo novo.
4. A van usa 4 sprites, um por direção. Não gire o sprite: rotação borra o pixel art. Na diagonal, mantenha a última direção.
5. Sombra: elipse `#2B1E34` com 27% de opacidade na base de cada objeto.
6. O painel da fase fica embaixo e não pode cobrir ruas nem fases.
7. As estrelas ganhas são desenhadas sobre a placa. As posições estão em `estrelas_na_placa`.
8. Nuvens e dirigível ficam acima de tudo, menos da interface. Podem se mover devagar. Pare o movimento se houver opção de reduzir animações.

## Ao liberar a fase 4

Troque o fundo, remova barreira, cones, caixa e guindaste, acenda o palco e troque a placa bloqueada pela placa 4.
