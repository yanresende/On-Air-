# Tarefas

Uma por vez, na ordem. Cada tarefa só é marcada depois que o Yan conferir jogando.

## Parte 1: teste de rede

Uma sala vazia, dois quadrados e um item. Nada de TV ainda.

### [x] T1. Projeto e testes
- Projeto na Godot 4.8 com as pastas do `CLAUDE.md`, `.gitignore` e uma sala vazia.
- `testes/rodar_testes.gd` funcionando, com um teste simples.
- Um teste que falha se algo em `base/` usar `tv/`, `dados/` ou `visual/`.

**Yan confere:** o projeto abre e mostra a sala. O comando de testes passa.

### [x] T2. Criar e entrar em sala
- Tela com "Criar sala", campo de endereço e "Entrar".
- Opções `--anfitriao` e `--entrar=` para abrir direto.
- Conexão ENet, isolada em `base/rede/`.
- Mensagem clara quando não conseguir conectar.

**Yan confere:** duas janelas no mesmo PC mostram 2 jogadores conectados.

### [x] T3. Andar
- Teclado e controle.
- O próprio quadrado responde na hora. O do outro se move sem saltos.
- O anfitrião corrige posições inválidas.

**Yan confere:** andar nas duas janelas parece imediato, e as posições batem.

### [x] T4. Pegar, soltar e passar o item
- O jogador pede, e o anfitrião decide.
- Testes automáticos: dois pedidos no mesmo passo, pedido de longe, pedido com a mão ocupada.

**Yan confere:** tentar pegar o item nas duas janelas ao mesmo tempo. Ele nunca duplica nem some.

### [x] T5. Queda de conexão
- Se o convidado sair, o item que ele segurava cai no chão, e o anfitrião recebe um aviso.
- Se o anfitrião sair, o convidado volta ao menu com um aviso.

**Yan confere:** fechar uma janela de cada vez, segurando o item.

### [x] T6. Rede ruim simulada
- Opções `--atraso` e `--perda` dentro de `base/rede/`.
- Teste automático de 10 minutos simulados com ações aleatórias: no fim, os dois lados têm o mesmo estado.

**Yan confere:** com `--atraso=150 --perda=2`, andar e pegar ainda parecem imediatos.

### [x] T7. Convite pela Steam
- GodotSteam com criar sala, convidar amigo e entrar pelo convite.
- AppID de teste 480. Se as salas não aparecerem, avisar o Yan e registrar o que foi tentado.
- Nenhuma mudança no código de movimento nem no do item.

**Conferido pelo Yan em 22/12/2026:** um amigo entrou pelo convite da Steam, com a própria conta.

**Yan confere:** jogar 10 minutos com outra pessoa, em outra casa, com outra conta Steam.

### PARE: aprovação da rede
A T7 foi conferida em 22/12/2026. Os itens desmarcados ainda esperam a confirmação do Yan.

- [ ] As duas telas mostram o item no mesmo lugar depois de 10 minutos
- [ ] 20 tentativas de pegar juntos, sem duplicar nem sumir
- [x] ENet e Steam funcionam com o mesmo código de jogo
- [ ] Uma pessoa de fora entrou pelo convite sem ajuda

## Parte 2: protótipo

Formas coloridas, 1 estúdio, 2 jogadores, 2 programas.

### [x] P1. Estúdio e objetos
- Mapa de uma tela com palco (3 marcas), depósito, camarim e oficina.
- Os 6 objetos do GDD, lidos de `dados/`. Objeto grande deixa o jogador mais lento.
- Soltar sobre uma marca encaixa o objeto nela.

**Yan confere:** montar as 3 marcas a dois. O caminho do depósito ao palco não é longo demais.

### [x] P2. Câmera
- O quadro cobre uma marca por vez e se move com suavidade.
- O anfitrião envia o trajeto antes, e as duas telas o mostram juntas.
- Ainda sem pontos: só destacar quem está no quadro.

**Yan confere:** as duas janelas mostram a câmera no mesmo lugar. Dá para entender quando se está no quadro.

### [x] P3. Roteiro e diretor
- 4 blocos de 1 minuto, com o que deve estar em cada marca e o figurino.
- Só o diretor recebe o roteiro e a próxima posição da câmera. O papel troca a cada bloco.
- Teste automático: a mensagem do roteiro nunca chega a quem não é diretor.

**Yan confere:** jogar com alguém em chamada. A conversa é necessária para montar o palco.

### [x] P4. Audiência
- Sobe com tudo certo. Cai aos poucos com marca vazia ou errada. Cai de uma vez com jogador no quadro.
- Margem de 0,2 segundo a favor do jogador.
- Em zero, o programa sai do ar por 5 segundos e volta.
- Testes automáticos para cada caso.

**Yan confere:** cada mudança na audiência tem um motivo visível na tela.

### [x] P5. Atuar
- Segurar o botão 2 no palco segura a audiência por até 3 segundos.

**Yan confere:** em algum momento valeu a pena entrar em cena, e em outro não valeu.

### [x] P6. Camarim
- Segurar o botão troca o figurino do apresentador. Soltar antes perde o progresso.

**Yan confere:** errar o figurino acontece e dá para corrigir.

### [x] P7. Arremessar e consertar
- Arremesso de objetos pequenos, com trajetória calculada pelo anfitrião.
- Objeto que cai pode quebrar. A oficina conserta com acerto de tempo.

**Yan confere:** arremessar é útil e arriscado. Com atraso de 150 ms, o acerto na oficina parece justo.

### [x] P8. Partida completa
- Início, 4 blocos alternando culinária e telejornal, resultado com 1 a 3 estrelas e "jogar de novo".
- Botão de sinalizar.
- Se alguém cair, avisar e encerrar a partida.
- Sons provisórios para troca de câmera, erro e fim de bloco.

**Yan confere:** 3 partidas seguidas, de casas diferentes, sem travar.

### PARE: teste de diversão
Chamar pelo menos 5 duplas que não viram o jogo. Explicar só os controles.

- [ ] 4 de 5 duplas pedem outra partida sem ninguém sugerir
- [ ] As duplas entendem o ciclo antes do fim do primeiro turno
- [ ] Alguém entra em cena de propósito em quase todo turno
- [ ] Os jogadores falam o tempo todo e riem dos erros
- [ ] Ninguém fica parado por mais de 10 segundos sem ter o que fazer

Se falhar, mudar regras e testar de novo, ainda com formas coloridas. Arte só depois de passar.

O Yan liberou a Parte 3 em 22/12/2026: quem jogou gostou. Os itens acima ficam desmarcados até haver anotações de cada dupla.

## Parte 3: fatia vertical

Um mapa com 2 estúdios e os mesmos 2 programas, com arte, som e interface finais, para 2 a 4 jogadores. Nenhum programa novo. O guia visual é `arte/REFERENCIA_VISUAL.md`, com a arte feita pelo Yan.

### [x] F1. De 2 a 4 jogadores
- Sala para até 4. A partida começa quando todos que estão na sala confirmam, a partir de 2.
- Uma cor por jogador. O diretor passa por todos em ordem.
- Se alguém sair, a partida acaba para todos, como hoje.
- Ainda com formas coloridas.

**Yan confere:** 4 janelas no mesmo PC, depois uma partida com 3 ou 4 pessoas de casas diferentes. Ninguém fica sem ter o que fazer.

### [x] F2. Teste de estilo
- Uma cena parada com um pedaço do palco, um jogador, o apresentador e 2 objetos, em pixel art.
- Define tamanho dos sprites, paleta e inclinação da câmera antes de produzir o resto.

**Yan confere:** olhar a cena em tela cheia e escolher o estilo. Dá para reconhecer cada coisa sem ler texto.

### PARE: aprovação do estilo
Refazer a arte depois custa caro. Só seguir com o estilo fechado.

### [x] E1. Cena de estúdio
- Uma cena reutilizável, configurada por número, programa e estado: livre, montando, a seguir e ao vivo.
- Silhuetas do que falta feitas por shader, a partir do sprite do objeto.
- Tira a cena e os desenhos da F2. Panela e bolo têm desenho provisório.

**Yan confere:** uma tela de teste com os quatro estados lado a lado, comparada com as imagens de `arte/referencia/`.

### [x] E2. Nova resolução
- O jogo atual em 960 x 540, ampliado só por números inteiros, com as medidas de `dados/` convertidas.
- Nenhuma mudança de regra ou de mapa.

**Yan confere:** uma partida igual à de antes.

### [x] E3. Mapa de 2 estúdios
- Mapa montado a partir de `arte/layout.json`, com os sprites dos jogadores e dos móveis.
- Só o estúdio 1 funciona. Os móveis ainda não bloqueiam a passagem.
- Cores dos jogadores: vermelho, azul, amarelo e verde. A bancada fica sempre na marca 2.
- Objetos quebrados têm desenho provisório.

**Yan confere:** uma partida, vendo se as distâncias cansam e se dá para achar tudo rápido.

### [ ] E4. Um estúdio ao vivo por vez
- O anfitrião decide qual estúdio está ao vivo. A cada bloco, o ao vivo troca, e a equipe já pode montar o próximo.
- O roteiro dos dois estúdios e as silhuetas vão só ao diretor.
- Se o próximo não estiver pronto, entra no ar assim mesmo.

**Yan confere:** 4 blocos em duas janelas, sem nunca haver dois ao vivo. Depois, uma partida com outras pessoas para sentir o ritmo, antes de investir em animação e som.

### [ ] E5. Grade de programação
- No topo: audiência, tempo e programas em ordem, com número, cor e tempo até entrar.
- O progresso da montagem aparece só para o diretor.

**Yan confere:** saber qual é o próximo programa sem perguntar.

### [ ] F4. Personagens
- Animação de andar, carregar, atuar e usar estação para os 4 jogadores.
- Apresentador com avental e terno.

**Yan confere:** saber quem é quem e o que cada um está fazendo, sem ler nada.

### [ ] F5. Interface
- Menu, espera, roteiro e resultado no estilo aprovado.
- Volume e tela cheia no menu. O F11 já existe desde a E2.

**Yan confere:** uma pessoa nova cria a sala, convida e começa sem ajuda.

### [ ] F6. Som e música
- Sons finais no lugar dos bipes, e uma música que acompanha a pressa do bloco.

**Yan confere:** de olhos fechados, dá para distinguir erro, troca de câmera e fim de bloco.

### [ ] F7. Jogo exportado
- Um executável de verdade para Windows, sem a pasta do projeto dentro.

**Yan confere:** um amigo abre o jogo em outro PC e joga uma partida.

### PARE: aprovação da fatia vertical
- [ ] O estilo visual está fechado
- [ ] Sabemos quanto tempo custou a arte e o som desta fase
- [ ] Duplas e grupos de 3 ou 4 terminam uma partida e querem outra

## Anotações dos testes

| Data | Quem jogou | O que funcionou | O que mudar |
| --- | --- | --- | --- |
| 22/12/2026 | A preencher pelo Yan | Gostaram do jogo | A preencher pelo Yan |
