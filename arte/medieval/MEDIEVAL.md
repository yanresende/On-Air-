# Reino: programa medieval

Usa o mesmo sistema da cozinha: 3 móveis fixos, 1 objeto em cada, objetos definidos pelo tema do episódio. As regras de encaixe, sorteio, cartão e tempo estão em `arte/cozinha/COZINHA.md`.

A ordem e as pausas estão em `arte/PEDIDO.md`. A espada, a coroa e a poção são produzidas: veja `arte/producao/PRODUCAO.md`. Não crie um segundo sistema de móveis só para este programa. As tochas ficam para depois.

| Tema | 1 Mesa | 2 Trono | 3 Baú | Reação quando tudo está pronto |
|---|---|---|---|---|
| Coroação do rei | Banquete | Coroa | Moedas | Guirlanda e confete |
| Caça ao dragão | Mapa | Espada | Ovo de dragão | O dragão aparece na janela |
| Feitiço do mago | Poção | Livro mágico | Bola de cristal | Tochas verdes, luas e estrelas |

- O baú fica fechado ao ser carregado e abre ao ser colocado na marca.
- O apresentador é o rei. A roupa certa é o manto.

## Mecânica própria: tochas (proposta, testar por último)

1. O cenário tem duas tochas no painel. Elas acendem quando os 3 móveis estão no lugar.
2. De tempos em tempos, o vento da janela apaga uma delas. Avise com um som e a chama tremendo por 2 segundos.
3. Para reacender, um jogador interage com a tocha apagada por cerca de 1 segundo.
4. Ao vivo, tocha apagada escurece o palco e a audiência cai devagar até alguém reacender.
5. Reacender ao vivo é arriscado, porque a câmera pode pegar o jogador em cena.
6. O servidor decide quando o vento sopra.

Deixe em variáveis: intervalo do vento, tempo para reacender e queda da audiência.

## Arquivos

- `estudio/`: painel em 4 versões e piso, em 288 x 82 e 288 x 96.
- `moveis/`, `objetos/`, `personagens/`: sprites com fundo transparente.
- `icones/`: 16 x 16 para o cartão do topo.
- `enfeites/`: faixa de 288 x 40 no topo do painel.
- `reino.json`: posições, encaixes e temas.
