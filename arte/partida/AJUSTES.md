# Ajustes da tela da partida

Mudanças de interface e clareza. **Não altere regras do jogo nem rede**, a não ser onde está escrito.
A tela pronta está em `referencia/tela_partida.png`. Medidas e posições estão em `partida.json`.

## Etapa 1: painel do topo

1. Junte tudo em um painel de 352 x 67 px. Hoje ele passa de 130 px de altura.
2. Cada programa é um cartão com número, nome, tempo, 3 ícones de objeto, 1 ícone de roupa e a barra 0/3.
3. O ícone recebe `feito.png` quando o objeto está no lugar ou a roupa está certa.
4. Moldura do cartão: amarela para o próximo, vermelha para o que está ao vivo, bege para os outros.
5. Remova a faixa amarela "DIRETOR" e a faixa azul fixa.
6. O aviso azul só aparece em mudanças importantes, por cerca de 2 segundos, logo abaixo do painel.
7. Com 3 ou mais programas, só o primeiro cartão mostra ícones. Os outros ficam compactos (`hud_quatro.png`).

**Pronto quando:** nenhum móvel ou caminho fica escondido pelo painel, e o tempo do próximo programa aparece só no cartão e na placa do estúdio.

## Etapa 2: quem vê o roteiro

8. No online, só o diretor vê os ícones (`hud_diretor.png`). Os outros veem apenas quantos objetos estão prontos (`hud_equipe.png`).
9. O servidor não deve enviar a lista de objetos para quem não é diretor. Esconder só na tela não basta.
10. Jogando sozinho, o jogador vê os ícones.

As silhuetas no palco também revelam os objetos. **Pergunte ao Yan** se os outros jogadores devem ver a silhueta ou só o número da posição.

**Pronto quando:** com dois jogadores, a tela de quem não é diretor não mostra os ícones.

## Etapa 3: o que dá para pegar

11. Crie a zona "DEPÓSITO" com `faixa_zona.png` e deixe os objetos dentro dela, cada um em uma vaga marcada no chão.
12. O objeto mais próximo ao alcance ganha contorno amarelo de 2 px (`#FFD84A`, por shader) e o `balao_mao.png`. Só um por vez.
13. Tire bolas e cones soltos de perto do depósito. Decoração nunca recebe contorno.
14. Ponha os nomes "CAMARIM" e "OFICINA" nas zonas que já existem.

**Pronto quando:** alguém que nunca jogou aponta o que dá para pegar sem perguntar.

## Etapa 4: palco e apresentador

15. Durante a montagem, mostre só a silhueta e o número acima dela. Esconda círculos e cantos amarelos.
16. A silhueta tem contorno branco e interior azul claro translúcido, desenhada depois da penumbra do estúdio.
17. Objeto encaixado troca o número por `posicao_feita.png`.
18. Se a roupa do apresentador não é a do programa, mostre `balao_roupa.png` com o ícone da roupa certa sobre a cabeça dele.
19. O apresentador não pode ficar na frente dos números nem das silhuetas.
20. Na placa do estúdio, troque a barra branca por 3 blocos. O tempo fica ao lado de "A SEGUIR".

## Etapa 5: acabamento

21. Mesa do diretor: use `mesa_N_telas.png` e desenhe cada tela com o programa do estúdio. Borda vermelha e botão aceso só em quem está ao vivo. Na preparação, borda amarela no próximo.
22. Use só as fontes pixel do jogo, inclusive em "Jogando sozinho" e na roupa escolhida no camarim.
23. As faixas do chão começam na mesa do diretor.
24. Coloque o botão de opções no canto superior direito.
25. Ampliação em números inteiros (na Godot, `window/stretch/scale_mode = "integer"`). Pode sobrar borda em algumas telas. Mostre ao Yan antes de manter.

## Arquivos

- `icones/`: 16 x 16, objetos e roupas dos 5 programas.
- `interface/`: painéis e cartões servem como 9-slice com margem de 6 px. `faixa_zona.png` usa margem de 4 px, com as bordas em modo de repetição, em tamanhos de 12n + 8 px.
- `mesa_diretor/`: mesas com telas vazias e o conteúdo de cada tela.

Os sprites de panela e bolo que já estão no jogo continuam. Não há versão nova deles aqui.
