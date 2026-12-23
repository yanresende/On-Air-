# Pedido: produção de objetos e mapas novos

Este é um pedido único, dividido em etapas. Trabalhe nelas em ordem.

## Leia antes

1. `CLAUDE.md`, `TAREFAS.md` e `docs/GDD.md` do projeto.
2. `arte/producao/PRODUCAO.md` e `arte/producao/producao.json`: caixas, máquinas e receitas.
3. `arte/plantas/PLANTAS.md` e `arte/plantas/plantas.json`: posições dos sete mapas.
4. `arte/mapas/MAPAS.md`: sprites, avisos e regras de segurança das passagens. As posições de lá não valem mais.
5. `arte/cozinha/COZINHA.md` e `arte/medieval/MEDIEVAL.md`: móveis, objetos e temas.
6. As imagens das pastas `referencia/`.

Se dois guias se contradisserem, vale esta ordem: este pedido, `producao`, `plantas`, `mapas`, `cozinha` e `medieval`.

## Etapa 0: plano

Veja o que já existe no projeto e me diga, em poucas linhas:

- o que já está pronto (cozinha com 3 móveis, reino, passagens, mapas) e o que falta;
- quais arquivos vai criar e quais vai mudar;
- qualquer dúvida que impeça de começar.

Não refaça o que já funciona. Anote as etapas em `TAREFAS.md` e siga para a etapa 1, a menos que exista uma dúvida que impeça.

## Etapa 1: o bolo, no mapa atual

- Se a cozinha ainda não usa os 3 móveis, faça isso primeiro.
- Crie os componentes de caixa e de máquina, lendo tudo de `producao.json`.
- Faça a receita do bolo inteira: caixas de farinha e ovos, batedeira, forno, bolo queimado e lixeira.
- Use as posições de `mapas.atual`, no JSON, como guia. Adapte ao mapa que existe. Referência: `arte/producao/referencia/mapa_atual.png`.
- Tire o bolo do depósito. A TV do tempo continua lá por enquanto: as caixas dela, que aparecem na imagem, entram na etapa 2.

**Pare aqui para eu jogar.** Diga como testar, sozinho e com dois jogadores. Esta é a única pausa obrigatória. Depois do meu "pode seguir", faça as etapas 2 a 4 sem parar.

## Etapa 2: as outras receitas

- Mesa de preparo, oficina, fornalha, bigorna e caldeirão, com o mesmo componente de máquina.
- Peça quente que esfria.
- As dez receitas. No mapa atual, troque a TV do tempo pronta pelas caixas de tela e pés. A coroa ainda não aparece em nenhum mapa: deixe a receita nos dados. Receita nova deve exigir só dados e sprites, sem código novo.
- Se o programa Reino ainda não existe, crie com o mesmo sistema da cozinha. Deixe as tochas de fora.

## Etapa 3: base dos mapas

- O mapa lê de dados a posição dos estúdios, depósito, camarim, oficina, mesa do diretor, painel do topo, caixas, máquinas e lixeira. O código não pode supor nenhuma delas.
- Crie o componente de passagem com três estados: aberta, avisando e fechada.

## Etapa 4: os sete mapas

Nesta ordem:

1. Metrô
2. Praia
3. Estrada
4. Neve
5. Castelo
6. Emissora
7. Palco giratório

Em cada mapa, confira antes de passar ao próximo:

- dá para fazer os dois programas do começo ao fim, com 1 e com 2 jogadores;
- toda caixa, máquina e lixeira pode ser alcançada, a pé ou pela esteira;
- ninguém fica preso quando a passagem fecha;
- a tela parece a imagem em `arte/plantas/referencia/`.

## Regras do trabalho

- O servidor decide estado de máquina, passagem e objeto. O jogador só pede.
- Todos os tempos ficam em dados, fáceis de mudar.
- Pixel art com filtro Nearest e escala em números inteiros. Origem do sprite no centro da base.
- Se o projeto usa git, faça um commit local por etapa e por mapa. Não envie para o repositório remoto.
- Atualize `TAREFAS.md` ao terminar cada etapa e cada mapa, para poder continuar em outra conversa.
- Se um mapa travar, anote o problema em `TAREFAS.md`, siga para o próximo e me avise no final.

## No final

Liste o que ficou pronto, o que ficou de fora e os tempos que você acha que eu devo ajustar.
