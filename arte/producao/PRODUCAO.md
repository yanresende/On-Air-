# Produção: caixas, máquinas e receitas

Um objeto de cada programa deixa de aparecer pronto no depósito. A equipe pega os ingredientes nas caixas e produz o objeto nas máquinas. Os outros dois objetos e todos os móveis continuam prontos no depósito.

| Programa | Tema | Objeto produzido | Como se faz |
|---|---|---|---|
| Cozinha | Aniversário | Bolo | farinha + ovos → batedeira → massa → forno |
| Cozinha | Pizza | Pizza | farinha + tomate → mesa de preparo → pizza crua → forno |
| Cozinha | Sopa | Cesta de legumes | cenoura + tomate → mesa de preparo |
| Reino | Dragão | Espada | lâmina → fornalha → lâmina quente + cabo → bigorna |
| Reino | Coroação | Coroa | ouro → fornalha → ouro quente + joia → bigorna |
| Reino | Feitiço | Poção | erva + cristal → caldeirão |
| Jornal | todos | TV do tempo | tela + pés → oficina |
| Novela | todos | Abajur | cúpula + base → oficina |
| Show | todos | Microfone | cápsula + pedestal → oficina |
| Esporte | todos | Bandeirinha | pano + haste → oficina |

Imagens: `referencia/receitas/`. Passo a passo: `referencia/bolo_1..6.png` e `referencia/espada_1..6.png`.

## Caixas

1. Interagir com a mão vazia dá 1 ingrediente. A caixa nunca acaba.
2. Com um ingrediente igual na mão, interagir devolve. Com outra coisa na mão, não acontece nada além de um aviso curto.
3. Cada jogador carrega uma coisa por vez.

## Máquinas

Todas usam o **mesmo componente**, com quatro estados: vazia, esperando ingrediente, trabalhando e pronta. O que muda é o modo:

- **automatico:** começa sozinha quando a receita está completa. O jogador pode sair.
- **segurar:** alguém segura o botão até a barra encher. Soltar pausa, não zera.
- **bater:** cada toque no botão é uma batida. Dois jogadores batem ao mesmo tempo e terminam antes.

Regras:

1. A máquina só aceita ingredientes de uma receita possível naquele mapa. Ingrediente errado fica na mão, com aviso curto.
2. A ordem dos ingredientes não importa.
3. O balão acima dela mostra uma vaga por ingrediente: colorida e com visto se já entrou, apagada se falta. Se mais de uma receita ainda for possível, mostre só o que já entrou.
4. Na máquina vazia, o balão aparece só para quem chega perto com um ingrediente que serve.
5. Quando fica pronta, mostra `avisos/pronto.png`. Interagir com a mão vazia pega o resultado.
6. Enquanto não começou, interagir com a mão vazia devolve o último ingrediente.

## O que pode dar errado

- **Forno:** se ninguém tira, queima `queima_apos` segundos depois de pronto. Nos 3 segundos finais, aviso de perigo e som. O resultado vira `queimado`, que só serve para a lixeira. A máquina não quebra e não pega fogo nesta versão.
- **Peça quente:** `lamina_quente` e `ouro_quente` esfriam na mão ou no chão. Fria, volta a ser a peça normal e precisa ir de novo à fornalha. Pisque a peça nos 3 segundos finais. Na bigorna ela não esfria.
- **Lixeira:** aceita ingrediente, peça pela metade e queimado. Não aceita móvel nem objeto pronto.
- **Perdeu o objeto pronto:** se ele cair na água, na vala ou na estrada, não volta ao depósito. A equipe faz outro. Avise na tela.

## Papel do diretor

O cartão do topo não muda: só o diretor vê qual objeto o programa pede. As caixas e os balões das máquinas aparecem para todos. Assim, a equipe sabe **como** fazer, mas o diretor diz **o que** fazer.

## Tempo e dificuldade

- Some `tempo_extra_de_preparo` ao tempo do programa, conforme o número de etapas.
- Na primeira fase com produção, o forno não queima.
- Fase mais difícil: dois objetos produzidos no mesmo programa. Não faça agora.
- Jogando sozinho, dobre `queima_apos` e o tempo para esfriar.

## Rede

O servidor é dono do estado de cada máquina: ingredientes, progresso e horário em que fica pronta. O jogador só pede para interagir. Se dois pedem no mesmo instante, o primeiro ganha e o outro continua com o que tinha na mão. Se alguém cai da partida, o que ele carregava fica no chão.

## Tema fixo por mapa

As caixas e máquinas são escolhidas para o tema de cada mapa. Por isso, o tema vem de `producao.json` (`mapas.<nome>.temas`) e **não é sorteado** nesses mapas. Isso substitui a regra de sorteio de `arte/cozinha/COZINHA.md`. Programa que não aparece em `temas` usa a receita dele com tema `null`.

## Arquivos

- `itens/`: ingredientes e peças. O mesmo sprite serve para a mão, o chão e o balão.
- `caixas/`: uma por ingrediente. A cor da lateral indica o programa.
- `maquinas/`: um sprite por estado.
- `prontos/`: TV do tempo, abajur, microfone e bandeirinha. Os da cozinha estão em `arte/cozinha/objetos/` e os do reino em `arte/medieval/objetos/`.
- `avisos/`: balão de 1 e 2 vagas, fundo da vaga, pronto e perigo.
- `producao.json`: tempos, receitas e posições em cada mapa.

O contorno amarelo de "ao alcance" vale também para caixas, máquinas e lixeira.

Não há animação. Dê vida com código: máquina ligada treme 1 px, fumaça e faíscas em partículas, item na mão balança ao andar.
