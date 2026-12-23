# Cozinha: 3 móveis e temas por episódio

Substitui panela, bolo e fogão soltos no chão. A ordem e as pausas estão em `arte/PEDIDO.md`. O bolo, a pizza e a cesta de legumes são produzidos: veja `arte/producao/PRODUCAO.md`.

## Regra

1. Cada marca da câmera recebe um **móvel** fixo: 1 fogão, 2 bancada, 3 geladeira.
2. Cada móvel recebe um **objeto**, que depende do tema do episódio.
3. O objeto só encaixa se o móvel certo já estiver na marca.
4. Móvel não muda com o tema. Objeto muda.

| Tema | Fogão | Bancada | Geladeira |
|---|---|---|---|
| Especial de aniversário | Panela de brigadeiro | Bolo | Refrigerante |
| Sopa da vovó | Panela de sopa | Cesta de legumes | Leite |
| Noite da pizza | Frigideira com molho | Pizza | Queijo |

## Sorteio

- Nos mapas com tema fixo em `producao.json`, não há sorteio. Nos outros, o servidor sorteia o tema quando o programa entra na grade e envia a todos os sistemas que precisam dele.
- O tema não muda durante a montagem e não se repete duas vezes seguidas na mesma partida.
- O depósito tem os objetos do tema atual e 1 ou 2 de outros temas, como distração.
- Nas primeiras fases, fixe o tema de aniversário e não ponha distração.

## Encaixe e erros

- Objeto errado não encaixa. Continua na mão do jogador, com um aviso curto.
- Objeto levado antes do móvel pode ser deixado no chão, mas não conta como pronto.
- Tirar um móvel que já tem objeto leva os dois juntos. Se isso complicar o código, bloqueie a retirada e avise o Yan.

## Visual

- Silhueta do móvel primeiro. Depois que ele encaixa, silhueta do objeto em cima dele.
- Ao encaixar: o fogão acende e solta vapor, a geladeira abre e mostra o objeto, o bolo acende a vela.
- Com as 6 peças prontas, o enfeite do tema aparece no topo do painel.
- O apresentador fica atrás da bancada.

## Cartão do topo

Continua com 3 ícones. Cada ícone mostra a **próxima peça** daquela marca: primeiro o móvel, depois o objeto. O visto verde só aparece quando os dois estão prontos. A barra passa a ter 6 partes.

Quem não é diretor continua vendo só o progresso, agora de 0/6 a 6/6.

## Tempo

São 6 peças em vez de 3. Deixe o tempo de preparo da cozinha em uma variável fácil de mudar e comece com o dobro do atual. Para fases fáceis, permita começar com 1 ou 2 móveis já montados.

## Dados

Leia móveis, encaixes e temas de `cozinha.json`. Um tema novo deve exigir só 3 sprites, 3 ícones, 1 enfeite e uma entrada no arquivo, sem código novo.
