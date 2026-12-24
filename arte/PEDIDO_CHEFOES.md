# Pedido: fases de chefão

Fases especiais, mais difíceis, com um palco só e uma regra própria. O primeiro chefão é a cafeteria.

## Leia antes

1. `CLAUDE.md`, `TAREFAS.md` e `docs/GDD.md`.
2. `arte/cafeteria/CAFETERIA.md`: as regras do chefão.
3. `arte/cafeteria/chefao.json` e `arte/cafeteria/cafeteria.json`: números e posições.
4. As imagens de `arte/cafeteria/referencia/`.

Se dois guias se contradisserem, vale esta ordem: este pedido, `cafeteria`, `producao`, `plantas`.

`arte/pizzaria/` e `arte/cafeteria_azul/` são versões descartadas. Não use.

## Onde os chefões entram

**Um chefão a cada 5 fases normais.** Hoje há 11 fases normais.

| Depois da fase | Chefão | Situação |
|---|---|---|
| 5. Praia | Cafeteria | Este pedido |
| 10. Lago gelado | A definir. Ideia: noite de premiação | Não comece |
| 15 | A definir. Ideia: maratona com todos os programas | Não comece. Faltam 4 fases normais, da 12 à 15 |

- **Não renumere as fases.** O progresso salvo usa o número da fase (`fase_%d`, em `tv/progresso.gd`). Dê aos chefões ids próprios, a partir de 101, e ponha cada um no lugar certo da ordem em `dados/fases.gd`.
- O chefão dura uns 5 minutos no total, com preparação e intervalos. É mais longo que uma fase comum.
- As estrelas dele entram na soma, como as das outras.

**Pergunte ao Yan antes da etapa 4:** vencer o chefão é obrigatório para abrir as fases seguintes, ou ele é opcional? A sugestão é obrigatório, com 2 estrelas. Se for, quem já jogou uma fase posterior não pode perder o acesso a ela.

## Etapa 0: plano

Diga em poucas linhas o que vai criar, o que vai mudar e qualquer dúvida que impeça de começar. Anote as etapas em `TAREFAS.md`. O chefão ainda não está no GDD: acrescente as regras dele no commit da etapa 1.

Pontos do código que o chefão contraria, vistos na leitura do projeto. Confira cada um antes de decidir:

- **Programas alternados.** `fases.gd` espera dois ou mais programas, em estúdios diferentes, e o fim do bloco devolve tudo ao depósito. Aqui é um programa só, no mesmo palco, e nada volta entre os atos. O `palco_unico` da fase 10 é o mais próximo.
- **Roteiro fixo por bloco.** O turno sabe no começo o que cada marca pede. Aqui, o que é certo em cada marca muda durante o ato. A reviravolta da novela já faz uma troca no meio do bloco e avisa só o diretor.
- **Repor o que a câmera mostrou.** `_gastar_o_mostrado()`, em `tv/turno.gd`, já tira o objeto quando a câmera sai, e `Camera.evitar()` já segura a volta dela. O pedido novo pode partir daí.
- **Objeto preso a uma marca.** Em `moveis.gd` e `fases.gd`, cada objeto só cabe em uma marca e tem um encaixe só. Aqui, qualquer item vai em qualquer marca, e o encaixe depende do móvel.
- **Dois itens no crítico.** Cada móvel tem um encaixe só em cima dele. O sofá precisa de dois no terceiro ato.
- **Esfriar.** `_esfriar()`, em `base/sim/mundo.gd`, também conta o tempo de quem está no encaixe. Servido, o café não pode esfriar.
- **Botão de usar no palco.** Hoje ele atua. No balcão, com a máquina quebrada, ele conserta.
- **Testes que valem para todas as fases.** Vários percorrem `Fases.todas`, e `teste_ritmo.gd` exige menos tempo com mais gente. No chefão, a duração é a mesma, e o que muda é a quantidade de pedidos. Adapte os testes sem afrouxar os das fases normais.

O que é genérico fica em `base/`, e o que é regra do programa, em `tv/`. Os números saem de `chefao.json`.

## Etapa 1: a versão de teste

O objetivo é responder uma pergunta: **servir antes de a câmera chegar é divertido?**

Entra:

- só o segundo ato, com 100 s;
- os 3 móveis já montados;
- espresso, latte e croissant. O espresso é base e também pode ser pedido;
- pedidos secretos do diretor, balão com "?" para os outros e a câmera respeitando o prazo;
- máquina de café, mesa de bebidas, forno que queima, caixas e lixeira;
- um mapa de bastidores simples, com formas coloridas.

Fica de fora: café que esfria, quebra, cachorro, mocha, café gelado, crítico, intervalo comercial e cidade.

O mapa:

- 960 x 540, com um estúdio só no alto e ao centro, e os bastidores embaixo e dos lados;
- dá para chegar a cada marca por fora do quadro da câmera nas outras;
- das máquinas até qualquer marca, no máximo uns 300 px;
- mostre a planta ao Yan antes de programar em cima dela.

Uma opção de linha de comando ou da lista de fases abre o teste direto, sem passar pela cidade.

**PARE.** Diga como testar sozinho e com dois jogadores. O Yan confere:

- ninguém fica mais de 10 s sem ter o que fazer;
- na maioria das vezes, o item chega pouco antes da câmera, nem impossível nem folgado;
- a equipe fala o tempo todo para saber o que o diretor vê.

Se não estiver divertido, mude os números e as regras aqui. Não siga para a etapa 2.

## Etapa 2: o que atrapalha

- Café que esfria.
- A máquina de espresso quebra e precisa de conserto no palco.
- Bebida que cai se perde, e o cachorro rouba croissant.
- Café gelado e mocha.

**PARE.** O Yan confere: a quebra assusta sem travar a partida, e nunca há duas coisas quebradas ao mesmo tempo.

## Etapa 3: a fase inteira

- Os três atos, com intervalo comercial e mesa do diretor.
- Montagem dos móveis na preparação.
- O crítico no terceiro ato.
- Tela de resultado que diz se o chefão foi vencido.
- Ritmo medido com a equipe simulada, de 1 a 4 jogadores.

**PARE.** O Yan joga a fase inteira, sozinho e em grupo.

## Etapa 4: o chefão na cidade

- A parada do chefão depois da fase 5, com placa e rua próprias. A cidade está cheia: proponha o lugar ao Yan antes de desenhar a rua.
- A regra de abertura que o Yan escolher.

**PARE.** O Yan confere o caminho da fase 5 ao chefão e dele à fase 6, com um progresso novo e com um antigo.

## Regras do trabalho

- O anfitrião decide pedidos, quebra, conserto e o que o cliente comeu. O jogador só pede.
- O conteúdo de um pedido nunca é enviado a quem não é o diretor.
- Um commit local por etapa aprovada. Não envie para o repositório remoto.
- Atualize `TAREFAS.md` no fim de cada etapa, para poder continuar em outra conversa.

## No final

Liste o que ficou pronto, o que ficou de fora e os números que você acha que o Yan deve ajustar.
