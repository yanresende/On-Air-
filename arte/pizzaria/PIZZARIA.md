# Pizzaria: palco novo

O desenho da pizzaria do Yan, refeito no estilo do jogo. Segue o mesmo sistema da cozinha e do reino: 3 móveis fixos, 1 objeto em cada.

| Marca | Móvel | Objeto |
|---|---|---|
| 1 | Balcão com caixa registradora | Pizza (já existe em `cozinha/objetos/pizza.png`) |
| 2 | Sofá laranja com mesa de centro | Caixa de pizza |
| 3 | Mesa xadrez com banqueta | Copo de refrigerante |

O apresentador é o chef que já existe, atrás do balcão.

## Arquivos

- `estudio/`: `painel.png` em 288 x 82 e `piso.png` em 288 x 96.
- `moveis/`, `objetos/`: o que a equipe leva ao palco. Fundo transparente, contorno de 1 px em `#2B1E34`, pé na borda de baixo.
- `extras/`: poltrona, sofá e mesa de centro separados, banqueta, cachorro e balões. São enfeite, sem função.
- `personagens/`: garçom, duas garçonetes e dois clientes, só de frente, em 32 x 50.
- `icones/`: 16 x 16, para o cartão do topo.
- `referencia/`: `vazio.png`, `pronto.png` (as 3 marcas montadas) e `cena_cheia.png` (com clientes).
- `pizzaria.json`: posições e encaixes.

Ainda não está ligado no código.
