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
- Só o estúdio 1 funciona. Os móveis passaram a bloquear a passagem na M9.
- Cores dos jogadores: vermelho, azul, amarelo e verde. A bancada fica sempre na marca 2.
- Objetos quebrados têm desenho provisório.

**Yan confere:** uma partida, vendo se as distâncias cansam e se dá para achar tudo rápido.

### [x] E4. Um estúdio ao vivo por vez
- O anfitrião decide qual estúdio está ao vivo. A cada bloco, o ao vivo troca, e a equipe já pode montar o próximo.
- O roteiro dos dois estúdios e as silhuetas vão só ao diretor.
- Se o próximo não estiver pronto, entra no ar assim mesmo.

**Yan confere:** 4 blocos em duas janelas, sem nunca haver dois ao vivo. Depois, uma partida com outras pessoas para sentir o ritmo, antes de investir em animação e som.

### [x] E5. Grade de programação
- No topo: audiência, tempo e programas em ordem, com número, cor e tempo até entrar.
- O progresso da montagem aparece só para o diretor.

**Yan confere:** saber qual é o próximo programa sem perguntar.

### [x] F4. Personagens
- Animação de andar, carregar, atuar e usar estação para os 4 jogadores.
- Apresentador com avental e terno.

**Yan confere:** saber quem é quem e o que cada um está fazendo, sem ler nada.

### [x] F5. Interface
- Menu, espera, roteiro e resultado no estilo aprovado.
- Volume e tela cheia no menu. O F11 já existe desde a E2.

**Yan confere:** uma pessoa nova cria a sala, convida e começa sem ajuda.

### [x] F6. Som e música
- Sons finais no lugar dos bipes, e uma música que acompanha a pressa do bloco.

**Yan confere:** de olhos fechados, dá para distinguir erro, troca de câmera e fim de bloco.

### [x] F7. Jogo exportado
- Um executável de verdade para Windows, sem a pasta do projeto dentro.

**Yan confere:** um amigo abre o jogo em outro PC e joga uma partida.

### PARE: aprovação da fatia vertical
- [ ] O estilo visual está fechado
- [ ] Sabemos quanto tempo custou a arte e o som desta fase
- [ ] Duplas e grupos de 3 ou 4 terminam uma partida e querem outra

O Yan aprovou a fatia vertical em 22/12/2026. Os itens acima ficam desmarcados até haver anotações de cada grupo.

## Parte 4: demo

Quatro fases na Steam, para 2 a 4 jogadores. Cada fase nova traz uma novidade só. A arte dos 3 programas novos e do mapa de 3 estúdios já está em `arte/`.

| Fase | Mapa | Programas | Novidade |
| --- | --- | --- | --- |
| 1. Estreia | 2 estúdios | Telejornal e culinária | O jogo de hoje |
| 2. Dia de jogo | 2 estúdios | Telejornal e esporte | No esporte, a câmera é mais rápida e para menos tempo |
| 3. Reviravolta | 2 estúdios | Culinária e novela | Na novela, o roteiro muda no meio do bloco |
| 4. Horário nobre | 3 estúdios | Show, novela e culinária | Um estúdio a mais e, no show, uma troca de figurino no meio do bloco |

### [x] D1. Escolher a fase
- As fases ficam em `dados/fases.gd`: programas, em que estúdio fica cada um e onde começam os objetos. O mapa por fase entrou na D4.
- O anfitrião escolhe na sala de espera, e todos veem a escolha. Todas as fases ficam abertas.
- O jogo atual vira a fase 1, sem mudar nenhuma regra.

**Yan confere:** a fase 1 igual à de antes, escolhida na sala com outra pessoa vendo.

### [x] D2. Esporte e fase 2
- Gol (grande), bandeirinha e bola, com o uniforme no camarim.
- A câmera do esporte tem velocidade e paradas próprias, nos dados do programa.

**Yan confere:** uma partida da fase 2. O esporte parece diferente do telejornal, sem parecer injusto.

### [x] D3. Novela e fase 3
- Sofá (grande), abajur e mesinha, com o figurino da novela.
- No meio do bloco, dois objetos trocam de marca. Só o diretor recebe a mudança, com um aviso claro.

**Yan confere:** a reviravolta faz o diretor falar na hora, e dá tempo de corrigir.

### [x] D4. Mapa de 3 estúdios
- O mapa montado a partir de `arte/layout.json`, com o ao vivo passando pelos 3 estúdios.
- Testado só com programas que já existem.

**Yan confere:** uma partida com 3 ou 4 pessoas. As distâncias não cansam, e ninguém se perde.

### [x] D5. Show e fase 4
- Bateria (grande), teclado e caixa de som, com o figurino do show.
- No meio do bloco, o show pede outro figurino. Só o diretor sabe qual e quando.

**Yan confere:** uma partida da fase 4 com 3 ou 4 pessoas. É a mais difícil, mas dá para ganhar 3 estrelas.

### PARE: as 4 fases
- [ ] Cada fase parece diferente da anterior
- [ ] Um grupo joga as 4 e quer repetir alguma
- [ ] Ninguém fica parado por mais de 10 segundos sem ter o que fazer

L1 a L3 vêm antes do equilíbrio, para a D6 já ajustar todos os modos.

### [x] L1. Jogar sozinho
- Botão "Jogar sozinho" no menu, sem Steam e sem sala. Todas as fases ficam abertas.
- O jogador é sempre o diretor e vê o roteiro inteiro. A câmera e a audiência seguem as mesmas regras.
- Metas de estrelas próprias, com números iniciais que a D6 ajusta.

**Yan confere:** uma partida sozinho em cada fase. Dá trabalho, mas dá para ganhar 2 estrelas nas duas primeiras.

### [x] L2. Controle completo
- As dicas na tela mostram o botão do controle ou a tecla, conforme o que a pessoa usou por último.
- Menus, opções e convite de amigos funcionam só com o controle.

**Yan confere:** com um controle de verdade, do menu ao resultado, sem encostar no teclado nem no mouse.

### [x] L3. Co-op no mesmo PC
- De 2 a 4 pessoas na mesma tela, sem dividir a tela: cada uma com um controle, uma no teclado ou duas dividindo o teclado.
- Na espera, cada pessoa aperta um botão para entrar e ganha a cor dela.
- O roteiro aparece para todos, porque a tela é uma só. O papel de diretor não existe nesse modo.
- Só no mesmo PC: não mistura com jogadores online.

**Yan confere:** uma partida com 2 pessoas e outra com 3 ou 4 no mesmo PC. Ninguém confunde o próprio personagem.

**Ritmo: R1 a R4 vêm antes da D6.** O Yan achou a fase 1 fácil: dá para montar tudo e ficar esperando o bloco acabar. O alvo é a equipe terminar a montagem nos últimos segundos, sempre com algo a fazer.

### [x] R1. Cada bloco começa do zero
- Quando um estúdio sai do ar, os objetos dele voltam ao depósito, em lugares sorteados. Hoje eles ficam no palco, e na segunda vez de cada programa quase não há trabalho.
- O começo da partida também sorteia os lugares. Ninguém decora onde está cada coisa.
- O que alguém estiver carregando continua na mão. O que está quebrado continua quebrado.
- Um teste mede quanto tempo uma pessoa e uma dupla levam, no mínimo, para montar cada programa. As próximas tarefas usam essa medida.

**Yan confere:** do primeiro ao último bloco, sempre há o que buscar.

### [x] R2. Objetos que se constroem
- Um objeto por programa não vem pronto: são duas peças no depósito. A equipe leva as duas a uma das bancadas e segura o botão de usar para montar.
- Fase 1: o bolo (massa e cobertura) e o mapa do tempo (painel e desenhos). Depois, um em cada programa das outras fases.
- Duas pessoas podem dividir: uma traz as peças, a outra monta. No fim do bloco, o objeto se desmonta, e as peças voltam ao depósito.
- Desenhos provisórios até o Yan aprovar a mecânica.

**Yan confere:** a equipe divide o trabalho falando, e montar é divertido, não uma obrigação.

### [x] R3. Objetos que se gastam
- Depois que a câmera mostra um desses objetos, ele se gasta: o bolo é comido, a pilha do microfone acaba. Se a câmera voltar àquela marca, conta como objeto errado.
- A equipe faz outro ou recarrega enquanto a câmera está longe. Assim, o programa no ar também dá trabalho, e não só o próximo.
- Fase 1: só o bolo. As outras fases têm mais.

**Yan confere:** a equipe precisa escolher entre cuidar do programa no ar e montar o próximo.

### [x] R4. Ritmo de cada fase
- Quantas peças, objetos que se gastam e segundos por bloco cada fase tem, conforme o número de jogadores. Sozinho tem menos trabalho; 4 pessoas têm mais.
- A fase 1 apresenta uma novidade por bloco, para quem nunca jogou também acompanhar.

**Yan confere:** nas 4 fases, ninguém fica parado por mais de 10 segundos, e a montagem termina no sufoco.

### [ ] D6. Equilíbrio
- Velocidade, tempos e metas de estrelas por fase, a partir das anotações dos testes.
- Ajuste para 2, 3 e 4 jogadores, se os testes mostrarem diferença.

- [x] Registro das partidas: ao fim de cada uma, o PC do anfitrião guarda os números em `partidas.txt`
- [x] Primeiro acerto, só com a equipe simulada: Metrô (1 e 2 pessoas), Castelo (3 e 4) e Palco giratório
- [ ] Ajuste dos números com as partidas registradas

**Yan confere:** uma dupla e um grupo de 4 conseguem 2 estrelas nas fases 1 e 2 sem conhecer o jogo.

M1 a M3 vêm depois da D6, porque ela muda quantas estrelas as pessoas ganham.

### [x] M1. Estrelas guardadas e fases liberadas
- O melhor resultado de cada fase fica guardado no PC, separado por modo: online, sozinho e no mesmo PC.
- A fase 1 começa aberta. As outras abrem com a soma das melhores estrelas de cada fase, em qualquer modo: 2 para a fase 2, 4 para a 3 e 6 para a 4. Os números ficam em `dados/`.
- No online valem as fases e as estrelas do anfitrião. O convidado também guarda o resultado dele, mas isso não abre fases na sala dos outros.
- Nas opções, "Liberar todas as fases", para testar e para quem só quer jogar com os amigos.
- O resultado mostra se foi recorde e se uma fase abriu.

**Yan confere:** ganhar estrelas na fase 1, ver a fase 2 abrir, fechar o jogo e abrir de novo. Nada se perde.

### [x] M2. Mapa da cidade
- No lugar da troca com T ou RB: uma cidade vista de cima, em que a equipe dirige a van da emissora por ruas até cada fase. Referência do Yan: o mapa do Overcooked 2, sem copiar o desenho dele.
- Cada fase é um lugar com uma antena de TV: a emissora (1), o estádio (2), o casarão da novela (3) e o teatro do show (4).
- Perto de uma antena, uma placa mostra o número e o nome da fase, os programas e as melhores estrelas do modo. O total de estrelas fica no canto da tela.
- Fase trancada: antena apagada, rua em obras e quantas estrelas faltam. Ao abrir, a antena acende e a rua é liberada na frente de todos.
- O anfitrião dirige e entra com o botão de pegar. Os outros vão na van, veem tudo e podem buzinar com o botão de sinalizar. No mesmo PC, qualquer um dirige.
- Depois do resultado, a equipe volta à cidade. Para repetir a fase, é só entrar de novo.
- Primeiro com formas simples, para aprovar o jeito de andar.

**Yan confere:** nos três modos, dirigir até uma fase, jogar e voltar. Ninguém pergunta aonde ir.

### [x] M3. Arte da cidade
- A arte do Yan está em `arte/mundo/`, com o guia `MAPA_DO_MUNDO.md`. Muda só o visual: dirigir, buzinar, estrelas, bloqueio e rede continuam iguais.
- Em 3 etapas, e o Yan testa cada uma:
  - [x] 1. Fundo, prédios, árvores e placas, com Y-sort.
  - [x] 2. Van com 4 direções, sem girar o sprite.
  - [x] 3. Interface: estrelas, jogadores, painel da fase e teclas.

**Yan confere:** o mapa parece do mesmo jogo que os estúdios e dá vontade de passear.

### [x] M4. Tela da partida

Os ajustes do Yan estão em `arte/partida/AJUSTES.md`. Muda só a interface, sem mexer nas regras. O Yan testa cada etapa.

- [x] Etapa 1: painel do topo
- [x] Etapa 2: quem vê o roteiro
- [x] Etapa 3: o que dá para pegar
- [x] Etapa 4: palco e apresentador
- [x] Etapa 5: acabamento

### [x] M5. Cozinha com móveis e temas

O guia do Yan está em `arte/cozinha/COZINHA.md`. Muda só a cozinha. O Yan testa cada etapa.

- [x] Etapa 1: um móvel por marca e um objeto em cima, só com o tema de aniversário
- [x] Etapa 2: cartão do topo com a próxima peça, barra de 6 partes e o enfeite do tema com tudo pronto
- [x] Etapa 3: tema sorteado pelo anfitrião, com objetos de outros temas no depósito

### [x] M6. Mapas com desafio próprio

O guia do Yan está em `arte/mapas/MAPAS.md`. Um mapa por vez: o próximo só começa depois de o Yan jogar e aprovar.

- [x] Praia: a maré fecha o atalho, a passarela nunca fecha, e o caranguejo leva o que fica na areia. Traz a passagem reutilizável
- [x] Metrô: só se cruza com o trem parado, e quem fica no vagão volta na próxima parada
- [x] Estrada: as rampas recolhem, e o caminhão de baixo se afasta com tudo o que está nele
- [x] Castelo: a ponte sobe, as alavancas a baixam antes da hora, e a catapulta lança por cima do fosso
- [x] Palco giratório: o disco gira, leva quem está em cima e muda quais cantos se ligam
- [x] Neve: o lago escorrega, dá para contorná-lo, e a nevasca esconde o que está longe

### [x] M7. Mesa do diretor

Ideia do Yan: a equipe também precisa cuidar da troca de programa. Muda a regra do GDD em que o próximo programa entra sozinho no ar.

- Quando um programa acaba, começa um intervalo de 10 segundos. A câmera desliga, a audiência não muda, e a equipe continua montando.
- Alguém vai até a mesa do diretor e aperta o botão de usar. O próximo programa entra no ar na hora. Qualquer jogador pode, mesmo carregando algo.
- Passados os 10 segundos sem ninguém apertar, entra no ar uma tela preta, e a audiência cai aos poucos, 2 pontos por segundo, até alguém apertar.
- Depois de 10 segundos de tela preta, o programa entra sozinho. Assim, a partida nunca trava.
- O tempo do bloco só começa a contar quando o programa entra no ar.
- O primeiro programa continua entrando sozinho, no fim da preparação. Na fase 1, a mesa é a novidade do bloco 2, com uma dica.
- O intervalo é de 15 segundos para quem joga sozinho e no metrô e no castelo, em que a passagem fecha por muito tempo, e de 20 no palco giratório, em que o disco pode demorar até 21 para abrir o caminho da mesa.
- Na tela: contagem do intervalo no topo, listras amarelas em volta da mesa, o botão do próximo estúdio piscando e um som de alerta na tela preta.
- O ritmo de todas as fases é medido de novo, porque o intervalo dá mais tempo para montar.

**Yan confere:** alguém sempre corre para a mesa, a tela preta assusta sem estragar a partida, e quem joga sozinho dá conta.

### [x] M8. Produção, reino e plantas novas

O pedido do Yan está em `arte/PEDIDO.md`, com os guias em `arte/producao/`, `arte/medieval/` e `arte/plantas/`. Um commit local por etapa e por mapa.

- [x] Etapa 0: plano. A arte nova apagou campos que o jogo lia em `cozinha.json` e `mapas.json`: agora eles ficam em `dados/`
- [x] Etapa 1: o bolo no mapa de 2 estúdios (fases 1 e 3), com caixas, batedeira, forno, queimado e lixeira
- **PARE:** o Yan joga sozinho e com dois jogadores, e diz se pode seguir
- [x] Etapa 2: as outras máquinas, a peça que esfria, as dez receitas, a TV do tempo por peças e o programa Reino
- [x] Etapa 3: tudo do mapa lido dos dados
- [x] Etapa 4: os mapas nas plantas novas, um de cada vez
  - [x] Metrô: os dois estúdios em cima, o bastidor embaixo e o trem no meio, com três portas. As portas seguem o desenho do fundo, 20 pixels à direita de `plantas.json`
  - [x] Praia: três ilhas, dois atalhos que se alternam e a jangada, em que só cabe uma pessoa
  - [x] Estrada: três caminhões lado a lado e duas rampas, que recolhem juntas. Os caminhões não se afastam mais
  - [x] Neve: um palco só, no meio do lago, para os dois programas. As peças do que saiu do ar ficam nele
  - [x] Castelo: cinco salas com muros. Duas placas abrem os portões do depósito e da torre, e o reino estreia no lugar da novela
  - [x] Emissora: fase nova, a 11, "Parede de vidro", com rua e placa provisórias na cidade. Três esteiras que invertem levam as coisas pelo vidro, e uma porta abre para quem está sozinho
  - [x] Palco giratório: o disco dá meia volta quando o programa muda, com reino e esporte

**Yan confere:** os sete mapas com uma e com mais pessoas, e o ritmo de cada um.

### [x] M9. Colisão e soltar encostado
- Móveis, caixas, máquinas, esteiras e objetos maiores barram quem anda.
- Encostado em uma esteira ou na bancada, o objeto fica em cima dela.
- O painel antes da partida cresce com o nome da fase.

**Yan confere:** ninguém atravessa nada, ninguém fica preso, e dá para sentir onde o objeto vai cair.

### [x] D7. Primeira partida
- Dicas curtas durante a fase 1, para quem nunca jogou: o que é o diretor, como montar e por que fugir da câmera.
- Aparecem só na primeira partida de cada PC e podem ser desligadas nas opções.

**Yan confere:** duas pessoas novas entendem o ciclo no primeiro bloco sem ninguém explicar.

### [x] D8. Arte e música finais
- Troca do que ainda é provisório: ícone do jogo, cidade das fases 5 a 11, peças da fase 4, partes de alguns mapas e música. A lista, com tamanhos e nomes, está em `arte/PEDIDO_D8.md`.
- A arte chegou em `arte/final/`. O pé e a cúpula do abajur continuam os recortados do abajur pronto: os de `arte/producao/itens/` são o pé da TV e uma cúpula menor.

**Yan confere:** nada na tela ou no som parece provisório.

### [x] C1. Chefão: a cafeteria

O pedido do Yan está em `arte/PEDIDO_CHEFOES.md`, com as regras em `arte/cafeteria/CAFETERIA.md` e os números em `arte/cafeteria/chefao.json`. Um palco só, que nunca troca de programa: a equipe faz os cafés e serve antes de a câmera chegar. Fica depois da fase 5, com o id 101, sem renumerar as fases. Um commit local por etapa aprovada.

- [x] Etapa 0: plano
- [x] Etapa 1: versão de teste, só o segundo ato, com espresso, latte e croissant. Antes de programar, mostrar a planta dos bastidores ao Yan. As regras do chefão entram no GDD neste commit. Abre com `--fase=101`. Ficaram para depois: o apoio de 2 vagas e o número de estrelas da fase (etapa 4)
- **PARE:** o Yan testa sozinho e com dois jogadores. Se não for divertido, ajustar aqui
- [x] Etapa 2: café que esfria, quebra da máquina, bebida que cai, cachorro, café gelado e mocha. O mocha já entra no cardápio do teste. Provisórios: mocha, café frio, caneca quebrada, balão de mocha, faísca e fumaça
- **PARE:** a quebra assusta sem travar, e nunca há duas coisas quebradas juntas
- [x] Etapa 3: os três atos, intervalo comercial, montagem dos móveis, crítico, resultado e ritmo de 1 a 4. Ritmo: prazo da câmera 34/22/17/15 s e mais pedidos abertos sozinho. A maior espera parada ficou em 15 a 18 s, não em 10. Provisório: mesa do diretor de 2 telas
- **PARE:** o Yan joga a fase inteira, sozinho e em grupo
- [x] Etapa 4: a parada do chefão na cidade e a regra de abertura. Ramal ao lado da 11, com ramal e placa provisórios por cima do chão. A 1ª estrela passou a pedir média 20 (15 sozinho) em todas as fases. As fases depois da cafeteria pedem 1 estrela nela, e o progresso antigo continua aberto
- **PARE:** o caminho da fase 5 ao chefão e dele à fase 6, com progresso novo e antigo

**Yan confere:** servir antes de a câmera chegar é divertido, e a equipe fala o tempo todo.

### [ ] F. Fases novas
Plano em `arte/PEDIDO_FASES_NOVAS.md`; arte pelo prompt de `arte/PROMPT_CLAUDE_DESIGN.md`. Uma mecânica nova por fase, com desenhos provisórios até a arte chegar. Abrem com `--fase=N` até o bairro novo da cidade.
- [x] F12. Cruzeiro: o convés que balança. Versão de teste, ainda sem o Yan jogar: fundo e caixas provisórios; equipe simulada de 1 a 4 sem falhas
- [x] F13. Gincana na lama: lavar o que voltou. Esporte e novela (a troca de roupa do show pedia blocos longos demais para 4). Tanque e fundo provisórios; equipe simulada aprende a lavar
- [x] F14. Externa na avenida: os carros. Carros, ônibus, setas, passarela e estrelinhas em formas simples; a equipe simulada perde 1,5 s a cada travessia
- [x] F15. Estação espacial: portais. Jornal e culinária (o reino pedia máquinas demais). Portais e fundo provisórios; a equipe simulada perde 2 s a cada troca de módulo
- [x] F16. Circo: o canhão humano. Esporte e culinária (com o show, 4 pessoas ficavam paradas). Canhões, redes, escorregadores e fundo provisórios; a equipe simulada usa canhão e escorregador
- [x] F17. Sessão da meia-noite: a lanterna. Novela e reino. Escuro desenhado por cima da sala; lanterna e fundo provisórios. A equipe simulada não sente o escuro: o ritmo dela não diz se ficou difícil demais
- [x] F18. Cozinha em chamas: o extintor. Culinária e novela. Tomadas, chamas e espuma desenhadas em formas simples; extintor provisório. A equipe simulada não apaga fogo: o ritmo dela não mede o fogo
- [x] F19. Cobertura com ventania: segurem tudo. Telejornal e esporte. Reaproveita o convés do Cruzeiro, com lados sorteados de uma lista e queda pela borda. Fundo provisório; setas do convés no chão
- [ ] Arte do Claude Design no lugar dos provisórios
- [ ] Bairro novo da cidade

**Yan confere:** cada fase nova parece diferente de todas as outras e dá vontade de jogar de novo.

### [ ] D9. Jogo em inglês
- Português e inglês, pelo idioma do PC ou pelas opções.

**Yan confere:** uma partida em inglês, sem texto cortado nem esquecido em português.

### [ ] D10. Página e AppID da Steam
- Yan: nome do jogo, conta no Steamworks, pagamento da taxa, textos e imagens da loja.
- O AppID próprio entra no lugar do 480, só em `base/rede/`. Nenhuma senha vai para o repositório.

**Yan confere:** a Steam mostra o nome do jogo, e o convite funciona entre duas casas.

### [ ] D11. Teste fechado
- A demo instalada pela Steam por pessoas de fora, com um formulário curto de opinião.
- Correção do que travar, cair ou confundir.

**Yan confere:** 5 grupos de fora terminam uma fase sem ajuda e sem queda.

### PARE: publicar a demo
- [ ] A loja foi revisada e aprovada pela Steam
- [ ] Jogadores de fora terminam a demo e pedem mais

**Fica fora da demo:** eventos inesperados (como o fogão pegando fogo), objetos carregados por duas pessoas, mapas de 4 e 5 estúdios, melhorias compradas entre partidas, busca de partidas e versão no itch.io.

## Anotações dos testes

| Data | Quem jogou | O que funcionou | O que mudar |
| --- | --- | --- | --- |
| 22/12/2026 | A preencher pelo Yan | Gostaram do jogo | A preencher pelo Yan |
