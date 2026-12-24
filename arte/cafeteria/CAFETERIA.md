# Cafeteria: o primeiro chefão

Um reality ao vivo em uma cafeteria. É uma fase de um palco só, que nunca troca de programa.

A ordem de trabalho e as pausas estão em `arte/PEDIDO_CHEFOES.md`. Os números estão em `chefao.json`, e as posições no palco, em `cafeteria.json`.

## A ideia em uma frase

**Fazer os cafés e pôr em cena antes de a câmera chegar.** Montar e consertar são apoio: atrapalham esse trabalho, mas não competem com ele.

| Tarefa | Peso | Quando |
|---|---|---|
| Fazer e servir pedidos | Principal | O tempo todo |
| Consertar a máquina de espresso | Interrupção | Do segundo ato em diante, uma vez por vez |
| Montar os 3 móveis | Começo | Só na preparação e no primeiro ato |

Teste para qualquer regra nova: se a fase funcionar igual sem a câmera, ela fugiu da proposta do jogo.

## O ciclo do pedido

Cada marca tem um cliente: balcão (1), sofá (2) e mesa (3). Cada marca está sempre em um destes estados:

1. **Sem pedido.** Se a câmera estiver nela, a audiência não sobe nem cai.
2. **Pedido aberto.** Um balão com "?" aparece para todos. Só o diretor vê o que é. A câmera só pode chegar a esta marca depois de `camera_so_volta_depois_de`.
3. **Servido.** Alguém pôs o item certo. O balão some para todos.
4. **Mostrado.** A câmera chega e a audiência sobe. Quando ela sai, o cliente come, o item some, e depois de `novo_pedido_apos` vem outro pedido.

Regras:

- **Não há paciência nem relógio de cliente.** O prazo é a câmera chegar.
- Se a câmera chega com o pedido aberto, a audiência cai enquanto ela estiver ali, como em uma marca vazia. O pedido continua o mesmo até ser servido.
- Item errado não encaixa e continua na mão, com aviso, como na cozinha.
- Qualquer item do cardápio pode ser pedido em qualquer marca. No máximo dois pedidos abertos podem ser iguais, e uma marca não repete o último pedido dela.
- Aparecer no quadro, atuar e a queda de audiência são as regras de sempre.
- Quantos pedidos ficam abertos ao mesmo tempo muda com o ato e com o número de jogadores.

**Quem sabe o quê:** o pedido vai só ao diretor, como o roteiro. Os outros recebem que há um pedido naquela marca, sem o conteúdo. Jogando sozinho ou no mesmo PC, aparece na tela.

## Receitas

| Item | Como se faz |
|---|---|
| Espresso | Grãos na máquina de café, 4 s |
| Latte | Espresso + leite na mesa de bebidas, segurar 2 s |
| Mocha | Espresso + chocolate na mesa de bebidas, segurar 2 s |
| Café gelado | Espresso + gelo na mesa de bebidas, segurar 2 s |
| Croissant | Croissant cru no forno, 8 s. Queima 8 s depois |

- O espresso é a base de tudo: a equipe adianta alguns e termina quando o diretor diz o pedido.
- **O mocha não leva leite de propósito.** A máquina começa assim que uma receita fica completa. Com espresso + leite + chocolate, ela faria um latte antes de o chocolate entrar.
- **O café esfria:** espresso, latte e mocha viram `cafe_frio` na mão, no chão ou em cima de um móvel dos bastidores. Café frio só serve para a lixeira. **Servido na marca, não esfria**, para não punir quem entregou cedo. Café gelado e croissant não esfriam.
- As caixas (grãos, leite, chocolate, gelo e croissant cru), as máquinas e a lixeira ficam **nos bastidores**, nunca no palco.

## Quando algo quebra

**A máquina de espresso pifa.** Ela é a que está em cima do balcão, na marca 1.

- Avisa por 3 s com faísca e som. Quebrada, solta fumaça, e todos veem.
- Enquanto isso, as máquinas de café dos bastidores param. O café que já estava em uma delas espera e não se perde.
- Para consertar, alguém vai ao balcão de mãos livres e acerta o ponto certo da barra, como na oficina. Errar deixa tentar de novo.
- Quem conserta está no palco: se a câmera chegar, é pego. Dá para largar o conserto e atuar.
- No balcão, com a máquina quebrada, o botão de usar conserta. Nos outros casos, ele atua, como sempre.
- A quebra não estraga o item servido no balcão nem o pedido de lá.

**Café que cai no chão se perde.** Bebida arremessada que ninguém agarra quebra sempre e só serve para a lixeira. O croissant não quebra.

**O cachorro** rouba o croissant largado no chão há mais de 3 s e passeia com ele. Encostar nele devolve. É a mesma regra do caranguejo da Praia, só nos bastidores.

## Os três atos

| Ato | O que acontece |
|---|---|
| 1. Abertura | A equipe monta os 3 móveis na preparação e serve pedidos simples |
| 2. Casa cheia | Três pedidos abertos, café gelado, quebra e cachorro |
| 3. O crítico | Mocha no cardápio, e o crítico senta no sofá |

- Entre os atos há um intervalo comercial. A câmera desliga, a audiência não muda, e alguém volta ao ar na mesa do diretor. Vale também a regra da tela preta.
- **No intervalo, os móveis, os itens servidos e os pedidos abertos ficam no palco.** Nada volta ao depósito.
- O diretor muda a cada ato.

**O crítico** pede dois itens de uma vez, uma bebida e um croissant. A marca só vale com os dois, e com um só ela conta como errada. A câmera volta a ele depois de, no máximo, 2 paradas em outras marcas, sem furar o prazo do pedido.

## Vitória

- As estrelas saem da audiência média, como nas outras fases.
- O chefão está vencido com 2 estrelas ou mais. Com 1, a equipe vê o resultado e pode tentar de novo na hora.

## Palco

| Marca | Móvel | Sprite |
|---|---|---|
| 1 | Balcão com máquina de espresso | `moveis/balcao.png` |
| 2 | Sofá laranja com mesa de centro | `moveis/sofa_com_mesa.png` |
| 3 | Mesa xadrez com banqueta | `moveis/mesa_xadrez.png` |

O apresentador é a barista, atrás do balcão. A roupa certa é o avental dela.

O visual segue o desenho original do Yan: tijolo, colunas verdes, janela em arco à noite, sofá laranja, poltrona verde, tapete e piso xadrez. Não mude essa estética.

## O que já está desenhado

- `estudio/`: `painel.png` (288 x 82) e `piso.png` (288 x 96).
- `moveis/`: os 3 móveis.
- `objetos/`: croissant, latte e café gelado.
- `extras/`: poltrona, sofá e mesa separados, banqueta, cachorro e balões de croissant, latte, café gelado e espresso.
- `personagens/`: barista, garçom, duas garçonetes, dois clientes e o crítico, só de frente, em 32 x 50.
- `icones/`: os 3 móveis, os 3 objetos e a roupa da barista, em 16 x 16.
- `producao/caixas/`: grãos, leite, croissant cru, chocolate e gelo. As duas últimas são para a etapa 2.
- `producao/itens/`: os mesmos cinco e o espresso.
- `producao/maquinas/`: máquina de café (vazia, trabalhando e pronta) e mesa de bebidas (vazia e em uso).
- `referencia/`: `vazio.png`, `pronto.png`, `cena_cheia.png` e `bastidores.png`, com a tela inteira do jogo.

Os bastidores ficam junto dos outros mapas:

- `arte/mapas/fundos/cafeteria_normal.png`: o chão e a parede, em 960 x 540, com as áreas Estoque, Cozinha e Padaria.
- `arte/mapas/sprites/cafeteria/`: prateleiras, freezer, sacos de café, pia, carrinho de pães, bicicleta e outros enfeites.
- As posições estão em `dados/mapas.json`, em `cafeteria`. As áreas são só desenho no chão: não mudam nenhuma regra.
- Ficaram livres os lugares da planta para as próximas etapas: chocolate (90, 496), gelo (210, 496), apoio (420, 470), mesa do diretor (700, 520) e o passeio do cachorro, no alto à direita, perto da caminha.

## O que ainda falta desenhar

Use formas simples no lugar até o Yan mandar a arte:

- mocha, café frio e caneca quebrada, com ícones;
- balão de mocha;
- balcão com a máquina quebrada e a fumaça;
- cachorro andando;
- placa do chefão na cidade.
