# GDD do novo jogo (nome provisório)

Dec 22, 2026 · @Yan

## Visão geral

Um co-op online caótico para PC em que a equipe de bastidores troca cenário, figurino e objetos de um programa de TV ao vivo sem ser pega pela câmera. O que a câmera mostra precisa estar certo; fora dela, vale tudo.

| Item | Definição |
| --- | --- |
| Gênero | Co-op online caótico de tarefas |
| Plataforma | PC (Steam) |
| Jogadores | Online desde o protótipo: 2 no protótipo, até 4 no jogo completo. Também sozinho ou em até 4 no mesmo PC |
| Sessão | Partidas de 2 a 6 minutos, conforme a fase e o número de jogadores |
| Referências | Overcooked e General Practice |
| Equipe | Yan dirige e testa; Claude Code programa |

### O que pegar das referências

- **Overcooked:** tarefas simples que ficam difíceis pela pressa, pelo espaço apertado e pela coordenação.
- **General Practice:** equipamentos com interações próprias e humor quando algo dá errado.

General Practice já ocupa o tema médico: [a página na Steam](https://store.steampowered.com/app/3833730) lista até 4 jogadores, co-op local, online ou misto e mais de 50 mapas. O jogo ainda não saiu, mas tem demo grátis. Por isso este GDD usa outro tema e uma mecânica central própria.

O jogo mais parecido é [Stagehands!](https://www.indiedb.com/games/stagehands/presskit), co-op de bastidores de teatro para PC e Switch, em que os jogadores montam o palco, evitam os holofotes e até substituem atores. [Chaos on Set!](https://byubel.itch.io/chaos-on-set) faz algo próximo em um set de filmagem. O diferencial aqui precisa vir da câmera que se move e avalia o quadro, do roteiro que só o diretor vê e da troca de programas.

### Pilares

1. **Falar é obrigatório.** Toda mecânica deve dar motivo para um jogador avisar ou pedir algo ao outro.
2. **Errar é engraçado.** O erro cria uma situação nova, não uma tela de derrota.
3. **Escolha sob pressão.** Sempre há mais de uma saída, e nenhuma é perfeita.

### Temas de reserva

| Tema | Ideia | Mecânica central |
| --- | --- | --- |
| Museu depois da meia-noite | As obras fogem e precisam voltar ao lugar antes da ronda | Congelar quando a lanterna do vigia passa |
| Lacaios do vilão | Preparar o covil antes de o herói chegar | Armadilhas que reagem entre si |
| Humano de mentira | Alienígenas pilotam um corpo humano falso | Combinar estações ao mesmo tempo |

## Loop e mecânicas

Cada turno é uma transmissão ao vivo dividida em 4 blocos, ou 6 no mapa de 3 estúdios. Os programas se alternam a cada bloco. Cada palco tem 3 marcas no chão, e o roteiro diz o que deve estar em cada uma.

A partir da fatia vertical, o mapa tem 2 estúdios, e só um está ao vivo por vez. Enquanto um programa vai ao ar, a equipe monta o próximo no outro estúdio. Quando o bloco acaba, alguém corta para o próximo na mesa do diretor. Ele entra no ar mesmo sem estar pronto, e a audiência cai pelo que falta.

O alvo de ritmo é o do Overcooked: ninguém fica parado, e a montagem termina nos últimos segundos do bloco ou no intervalo. Quem monta deve torcer para o programa que está no ar não acabar.

- Antes do primeiro programa há uma preparação: todos veem quanto falta para entrar no ar, e o diretor já tem o roteiro. A câmera fica desligada e a audiência não muda. Quem estiver no quadro quando ela liga é pego.
- Entre dois programas há um intervalo: a câmera desliga, a audiência não muda, e a equipe continua montando. O próximo entra no ar quando qualquer jogador aperta o botão de usar na mesa do diretor, mesmo carregando algo. Quem já segurava o botão precisa apertar de novo.
- O intervalo dura 10 segundos, ou 15 para quem joga sozinho. Alguns mapas dão mais tempo, conforme o número de pessoas: o metrô, de 10 a 25 segundos; o castelo, 15 ou 20; o palco giratório, 13 ou 15; e o lago gelado, de 13 a 36.
- Se ninguém cortar a tempo, vem a tela preta, e a audiência cai 2 pontos por segundo, sem chegar a zero, até alguém cortar. Depois de 10 segundos de tela preta, o programa entra sozinho.
- O tempo do bloco só conta quando ele entra no ar. O primeiro entra sozinho, no fim da preparação.
- Cada programa tem um estúdio fixo: telejornal no 1 e culinária no 2. O que abre a partida é sorteado, menos na fase 1, que começa pela culinária.
- Nos últimos 15 segundos, o próximo estúdio mostra a contagem para todos. Quem ainda estiver no quadro quando ele entra no ar é pego.
- Quando um estúdio sai do ar, os objetos do palco dele voltam ao depósito, em lugares sorteados. Cada montagem começa do zero. O que alguém carrega continua na mão.
- Na cozinha, cada marca recebe primeiro um móvel, sempre o mesmo, e depois um objeto em cima dele: fogão, bancada e geladeira, nas marcas 1, 2 e 3. Só com os dois a marca vale. Com as 6 peças prontas, um enfeite aparece no alto do cenário, e some se algo se gasta.
- Cada episódio da cozinha tem um tema, que muda os 3 objetos e o enfeite, mas não os móveis: especial de aniversário, sopa da vovó ou noite da pizza. O anfitrião sorteia o tema de cada bloco no começo da partida, sem repetir o anterior. O depósito tem os objetos do tema da próxima cozinha e, na fase 4, mais 2 de outros temas, para confundir. Eles são trocados quando a cozinha sai do ar. Nas fases 1 e 3, em que a equipe faz o bolo, é sempre o aniversário, sem distração. Os temas ficam em `arte/cozinha/cozinha.json`; as distrações, em `dados/fases.gd`.
- Na fase 4, que ainda não tem caixas, alguns objetos vêm em duas peças no depósito, montadas na oficina. No fim do bloco, o que está no palco volta em peças, inteiras. Montado e deixado fora do palco, continua pronto.
- **Um objeto produzido por programa:** nos mapas com caixas, um dos três objetos de cada programa é feito pela equipe, e os outros dois continuam prontos no depósito, assim como os móveis. São dez receitas, todas em `arte/producao/producao.json`. Uma receita nova só pede dados e sprites. O tema da cozinha e do reino é fixo em cada um desses mapas.
- **Três tipos de máquina:** batedeira, forno, fornalha e caldeirão trabalham sozinhos. Na mesa de preparo e na oficina, alguém segura o botão de usar por 3 s; soltar pausa sem perder, e duas pessoas levam a metade. Na bigorna, são 6 batidas, uma por aperto.
- **Peça quente:** a lâmina e o ouro saem quentes da fornalha e esfriam em 10 s, na mão ou no chão (20 s no castelo; sozinho, o dobro). Piscam nos 3 finais. Frios, voltam à fornalha. Na bigorna, não esfriam.
- **Produção:** nas fases 1 e 3, o bolo não vem do depósito. A equipe pega farinha e ovos nas caixas, põe os dois na batedeira (4 s), leva a massa ao forno (8 s) e tira o bolo. As receitas, os tempos e as posições ficam em `arte/producao/producao.json`.
  - Tudo usa o botão de pegar ou soltar. A caixa nunca acaba e aceita o ingrediente de volta. De mãos livres, a máquina devolve o último ingrediente, se ainda não começou.
  - A máquina só aceita o que serve em uma receita. O que não serve continua na mão, com um aviso. A ordem não importa, e ela começa sozinha.
  - As caixas e os balões aparecem para todos: a equipe sabe como fazer, e só o diretor sabe o que o programa pede.
  - O bolo esquecido no forno queima 6 s depois de pronto, com aviso nos 3 finais. Sozinho, 12 s. Queimado, só serve para a lixeira. Na fase 1, não queima.
  - A lixeira aceita ingrediente, massa e queimado, mas não móvel nem objeto pronto. Ingredientes não quebram ao cair.
  - Quando a cozinha sai do ar, o bolo que está no palco some. O que está nas máquinas ou no chão continua lá. Dá para deixar um segundo bolo pronto.
- Alguns objetos se gastam depois que a câmera os mostra, se estavam certos e inteiros. O bolo é comido: a bancada fica vazia, e a equipe leva outro. Onde há produção, faz um novo; nas outras fases, ele aparece no depósito. Os outros objetos pequenos ficam na marca sem valer, até serem recarregados na oficina. A câmera espera um mínimo antes de voltar àquela marca: 18 s para o bolo e 12 s para os outros. Os objetos grandes nunca se gastam.
- O apresentador é um só e vai para o estúdio que está ao vivo. Trocar a roupa antes da hora prejudica o programa que está no ar.

### Ritmo por número de jogadores

O ritmo é decidido quando a partida começa e vale até ela acabar. Os números ficam em `dados/fases.gd`.

| Jogadores | Preparação | Bloco normal | Trabalho |
| --- | --- | --- | --- |
| 1 | 30 a 40 s | 43 a 78 s | Menos objetos em peças e menos que se gastam |
| 2 | 20 a 28 s | 26 a 38 s | Um objeto em peças por programa |
| 3 | 15 a 24 s | 21 a 28 s | Mais peças e mais objetos que se gastam |
| 4 | 12 a 22 s | 18 a 25 s | Como com 3, em menos tempo |

- A preparação dá para montar cerca de metade do primeiro cenário, e o resto fica pronto logo depois.
- Quando a cozinha abre a partida, a preparação dobra, porque são 6 peças no lugar de 3. O número é `vezes_o_preparo`, em `dados/programas.gd`. Os outros blocos não mudam. Com receita de duas etapas, somam-se 25 s; de uma, 15 s.
- Sozinho, na fase 1, a bancada da cozinha já começa na marca.
- O primeiro bloco dura 15% menos, porque a equipe já vem adiantada. Na fase 1, 25% menos.
- O último dura 40% menos, porque não há próximo programa, e nele mais objetos se gastam.
- A fase 1 apresenta as novidades em um aviso que todos veem: fazer o bolo; o microfone que perde a pilha; e, no último bloco, mais objetos que se gastam. Montar a TV do tempo aparece nas dicas.

### Onde cada ação funciona

Listras amarelas no chão cercam o depósito, a oficina e o camarim, cada um com o nome. Na oficina e no camarim, com os pés dentro delas, o botão de usar funciona. No depósito, cada objeto tem uma vaga marcada no chão, que continua lá quando ele sai. O objeto que seria pego agora ganha contorno amarelo e uma mão em cima. Enfeites nunca ganham. As peças também precisam ser soltas dentro das listras da oficina.

### Dicas da primeira partida

- Só na fase 1, um cartão mostra dicas curtas, uma por vez: o papel de cada um, pegar e levar, fugir da câmera, fazer o bolo, montar o próximo programa, trocar a roupa, montar peças e repor o que se gastou.
- Cada dica aparece quando faz sentido, uma vez por partida. As de pegar, levar, trocar a roupa e montar peças somem antes se a pessoa já fez o que elas pedem.
- A de montar a TV do tempo fica até alguém conseguir, com uma seta em cima da oficina, e dá a vez às outras.
- Elas desligam sozinhas quando a primeira partida com dicas termina naquele PC, e podem ser ligadas ou desligadas nas opções.

### Passo a passo do bloco

1. O diretor do bloco recebe o roteiro dele e o do bloco seguinte: quais objetos, em quais marcas, e com qual figurino. Os objetos são sorteados entre as marcas, menos a bancada do telejornal, que só cabe na marca 2, e tudo da cozinha, que tem marca fixa.
2. Ele conta aos outros o que buscar enquanto trabalha também.
3. A equipe pega os objetos no depósito e veste o apresentador no camarim.
4. Todos montam as marcas que a câmera não está mostrando.
5. A câmera chega a uma marca e avalia tudo que está no quadro.
6. A audiência sobe ou desce. No bloco seguinte, outro jogador vira diretor, em ordem. A ordem continua de uma partida para a outra.

### Ações do jogador

O controle usa movimento e três botões, para que qualquer pessoa jogue em menos de um minuto. Os menus também funcionam só com o controle, e as dicas na tela mostram a tecla ou o botão do último aparelho usado.

| Ação | Entrada | Regra |
| --- | --- | --- |
| Mover | Direcional | Carregar um objeto grande deixa o jogador mais lento |
| Pegar / soltar | Botão 1 | Um item por vez |
| Usar estação | Botão 2 | Segurar ou acertar o tempo, conforme a estação |
| Atuar | Segurar botão 2 no palco | O jogador finge ser parte do programa |
| Arremessar | Segurar botão 1 | Só objetos pequenos; se cair no chão, pode quebrar. Se acertar uma marca livre, encaixa e nunca quebra. Quem está de mãos livres agarra no ar, e aí não quebra |
| Sinalizar | Botão 3 | Destaca na tela de todos o objeto, lugar ou estação perto do jogador |

**Colisão:** ninguém atravessa móveis, caixas, máquinas, esteiras nem os objetos maiores soltos no chão, como sofá, bancada, mesinha e teclado. Os pequenos não barram, para o depósito não virar um muro. Quem está onde um objeto aparece consegue sair.

**Soltar encostado:** virado para uma esteira ou para a bancada da oficina, o objeto fica em cima dela, e quatro cantos amarelos mostram onde. A bancada só recebe os pequenos, dois por vez. Um objeto maior solto longe de tudo fica na frente de quem soltou; um pequeno, nos pés. O que é arremessado em um móvel cai na frente dele.

### Estações

| Estação | O que faz | Tipo de interação |
| --- | --- | --- |
| Depósito | Guarda os objetos de todos os programas, misturados | Pegar e devolver |
| Camarim | Troca o figurino do apresentador | Segurar o botão; soltar antes perde o progresso. Enquanto segura, esquerda e direita escolhem a roupa, e mudar recomeça a barra. Um jogador por vez |
| Oficina | Conserta objeto quebrado ou recarrega um gasto | Parar no ponto certo; errar deixa o objeto quebrado, e dá para tentar de novo. Ele continua quebrado nos blocos e turnos seguintes até ser consertado |
| Oficina | Monta um objeto a partir de duas peças | As duas peças inteiras no chão dela; segurar por 3 s de mãos livres. Duas pessoas juntas levam a metade, e parar no meio não perde o que foi feito |
| Palco | Recebe os objetos nas 3 marcas | Soltar o objeto sobre a marca. Na cozinha, só o móvel certo cabe na marca, e só o objeto certo, do tema do episódio, cabe nele: o errado continua na mão, com um aviso. Arremessado, cai no chão. O objeto que chega antes do móvel pode ficar no chão, mas não conta. Um móvel só sai depois do objeto que está em cima |

### Mecânica central: a câmera

O quadro da câmera cobre uma marca por vez e se move pelo palco. Todos veem onde ele está agora, mas só o diretor vê para onde ele vai. O apresentador acompanha a câmera, então o figurino dele está sempre no quadro.

O quadro é maior que o alcance dos jogadores: ninguém pega nem solta um objeto na marca que está no ar sem aparecer nele.

| No quadro | Efeito na audiência |
| --- | --- |
| Objeto e figurino certos | Sobe |
| Marca vazia ou só com o móvel, objeto errado, quebrado ou gasto, ou figurino errado | Cai aos poucos |
| Jogador parado, correndo ou carregando algo | Cai de uma vez, e de novo a cada 2 segundos se ele continuar; o objeto certo não conta enquanto isso |
| Jogador atuando | Segura a audiência por até 3 segundos; depois cai |

Atuar cria a escolha principal: um jogador entra em cena para cobrir uma marca vazia, mas a equipe perde duas mãos enquanto ele está lá.

- Para atuar, o jogador precisa estar no palco e de mãos livres. Atuando, ele não anda nem pega objetos.
- Os 3 segundos são um fôlego, que só volta fora do quadro: 1 segundo de descanso devolve 1 segundo.
- A atuação segura também a subida: com o objeto certo na marca, a audiência fica parada.
- Ela protege só quem atua. Outro jogador no quadro sem atuar derruba a audiência.

### O que o online permite

Cada jogador tem a própria tela, então o jogo pode mostrar informações diferentes a cada um. Isso não funciona no mesmo sofá e torna a conversa necessária.

- **Roteiro privado:** só o diretor vê o que montar, as silhuetas do que falta e a próxima posição da câmera. A equipe sabe só quantos dos 3 objetos estão prontos em cada cenário, ou quantas das 6 peças na cozinha, e o anfitrião não envia quais, nem o tema da cozinha. Ela descobre perguntando ao diretor ou quando um objeto não encaixa. No palco, ela vê o número de cada marca; o diretor vê também um visto no que está certo e, com a roupa errada, um balão com a certa em cima do apresentador. O programa do bloco e o próximo todos sabem, porque os cenários mostram. Ele também carrega objetos, e o papel troca a cada bloco.
- **Sinalização:** quem está sem microfone ainda consegue pedir um objeto ou apontar um lugar.
- **Voz:** o protótipo usa Discord; voz dentro do jogo fica para depois.

### Outros modos

O online é o modo principal. Os outros dois usam as mesmas fases e regras, e nenhum se mistura com o online.

- **Painel do topo:** um cartão por programa. O diretor vê nele os ícones dos 3 objetos e da roupa, com um ✓ no que já está certo. Na cozinha, o ícone de cada marca é o da próxima peça, antes o móvel e depois o objeto, e o ✓ só vem com os dois. Com 3 programas, só um cartão é grande: o do cenário que se monta agora.
- **Sozinho:** o jogador é sempre o diretor e vê o roteiro inteiro. Vira uma corrida contra o tempo, com metas de estrelas próprias. Abrir as opções pausa a partida.
- **No mesmo PC:** de 2 a 4 pessoas em uma tela só. O roteiro aparece para todos, e não há diretor. O desafio é dividir as tarefas e fugir da câmera. Cada pessoa usa um controle ou metade do teclado, e entra apertando o próprio botão de pegar. Qualquer um pausa, e a partida também para se um controle desligar.

### Mapa da cidade e progressão

Entre as partidas, a equipe dirige a van da emissora por uma cidade vista de cima. Cada fase é um lugar com uma placa em forma de TV: a emissora, o estádio, o casarão da novela e o palco do show.

- **Estrelas:** o melhor resultado de cada fase fica guardado no PC, separado por modo.
- **Fases:** a primeira começa aberta. As outras abrem com a soma das melhores estrelas de cada fase, em qualquer modo: 2, 4, 6, 8, 10, 12, 14, 16 e 18. Uma opção libera todas. Até abrir, a placa tem um cadeado e uma barreira fecha a rua; ao abrir, a barreira some na frente de todos.
- **Botões:** os de andar dirigem, o de pegar entra na fase e o de sinalizar buzina. T ou RB volta à cidade, na espera ou no resultado.
- **Depois do resultado:** quando todos confirmam, a equipe volta à cidade para escolher a próxima fase. A van fica parada na fase que acabou, então repetir é só entrar de novo.
- **Online:** valem as fases e as estrelas do anfitrião, que dirige. O convidado guarda as dele para quando criar a sala. Os outros vão na van e podem buzinar.
- **No mesmo PC:** todos dirigem juntos; a van segue a soma dos comandos.

### Pontuação e falha

- A audiência é a pontuação e fica sempre visível.
- Se ela chega a zero, o programa sai do ar por 5 segundos e volta com a audiência baixa. Se o bloco acabar antes, ele volta no próximo.
- O turno termina com 0 a 3 estrelas, conforme a audiência média: 1 a partir de 20, 2 a partir de 40 e 3 a partir de 65. Nenhuma é garantida. Sozinho, as metas são 15, 30 e 55. Não há game over no meio do programa.
- A partida só começa, ou recomeça, quando todos confirmam que estão prontos. No começo, os objetos vão para lugares sorteados do depósito; os quebrados continuam quebrados, e o figurino fica como estava.
- Se alguém sai no meio, a partida acaba para todos, e quem ficou pode começar outra. Quem chega no meio entra jogando.
- Para acertar o equilíbrio, o PC do anfitrião anota cada partida em um arquivo de texto: fase, modo, número de jogadores, média, estrelas e, por bloco, itens prontos, tela preta, flagrantes e o maior tempo parado. Não há nomes nem dados da Steam, e o jogo não o envia a ninguém.

## Protótipo de validação

O protótipo responde a uma pergunta: montar o palco fugindo da câmera é divertido com 2 pessoas jogando online, cada uma na sua casa? Tudo que não ajuda a responder isso fica de fora.

| Programa | Objetos | Figurino |
| --- | --- | --- |
| Culinária | Fogão (grande), panela, bolo | Avental |
| Telejornal | Bancada (grande), microfone, mapa do tempo | Terno |
| Reino | Mesa, trono e baú (grandes), com 3 objetos por tema: coroação, dragão ou feitiço | Manto |

| Entra | Fica para depois |
| --- | --- |
| 2 jogadores online, cada um no seu PC | 3 e 4 jogadores, co-op local |
| Criar sala e entrar por convite ou endereço | Busca de partidas e lista de salas |
| Aviso e fim de partida se alguém cair | Reconexão e troca de anfitrião |
| 1 estúdio de uma tela, com 3 marcas | Outros estúdios e eventos inesperados |
| 2 programas: culinária e telejornal | Novela, infantil, reality |
| 6 objetos e 2 figurinos | Objetos que exigem duas pessoas |
| Câmera, roteiro do diretor e atuação | Melhorias e progressão, voz no jogo |
| Audiência e tempo na tela | Menus, história, personalização |
| Formas coloridas e sons provisórios | Arte final, animação e música |

### Como saber se está divertido

Teste com pelo menos 5 duplas que não acompanharam o desenvolvimento, sem explicar nada além dos controles. Cada pessoa joga da própria casa, com chamada de voz. As metas abaixo são um ponto de partida para calibrar.

- [ ] 4 de 5 duplas pedem outra partida sem ninguém sugerir
- [ ] As duplas entendem o ciclo antes do fim do primeiro turno
- [ ] Alguém entra em cena de propósito em quase todo turno
- [ ] Os jogadores falam entre si o tempo todo e riem dos erros
- [ ] Ninguém fica parado por mais de 10 segundos sem ter o que fazer

O teste de diversão só vale se a rede não atrapalhar. Antes de chamar as duplas:

- [ ] Uma partida inteira termina sem queda nem diferença entre as duas telas
- [ ] Com 150 ms de atraso simulado, andar e pegar itens ainda parece imediato
- [ ] Dois jogadores pegando o mesmo objeto nunca duplicam nem somem com ele

Se as metas falharem, o próximo passo é mudar regras e testar de novo, ainda com formas coloridas. A arte só começa depois que o teste passar.

## Visual

O jogo será em pixel art 2D, com câmera de cima levemente inclinada. O protótipo usa formas coloridas no lugar da arte.

A alternativa era 2.5D, com personagens em sprite dentro de um cenário 3D. O 2D dá menos trabalho e deixa a tela mais fácil de ler.

| Critério | Pixel art 2D | 2.5D |
| --- | --- | --- |
| Leitura da tela com 4 jogadores | Muito boa, tudo no mesmo plano | Boa, mas paredes e móveis podem cobrir itens |
| Trabalho de arte | Sprites e tiles | Sprites, modelos, texturas e luz |
| Profundidade e iluminação | Simuladas à mão | Vêm da própria cena 3D |
| Destaque em vídeo e na loja | Depende muito do estilo | Mais fácil de chamar atenção |
| Risco para equipe pequena | Menor | Maior |

### Estilo aprovado

O guia é `arte/REFERENCIA_VISUAL.md`, com sprites, medidas e imagens de referência em `arte/`. Se ele contrariar as regras deste GDD, valem as regras.

### Regras para qualquer estilo

- O quadro da câmera é o elemento mais visível da tela, com borda clara e luz vermelha.
- Cada objeto é reconhecível pela silhueta, sem ler texto nem depender só da cor.
- Cada jogador tem uma cor forte que não aparece no cenário.
- O palco é colorido e arrumado; os bastidores são escuros e bagunçados.
- O apresentador é montado em camadas, para trocar o figurino sem redesenhar o personagem. Os personagens jogáveis têm visuais diferentes, mas o mesmo tamanho e os mesmos movimentos, para reaproveitar as animações.

## Engine e arquitetura

O jogo será feito em Godot, com GDScript. A engine é gratuita, forte em 2D e já traz um sistema de multiplayer. A versão estável mais recente é a [4.8, de 10 de dezembro de 2026](https://phoronix.com/news/Godot-4.8-Released).

| Critério | Godot | Unity |
| --- | --- | --- |
| Custo | Grátis, licença MIT, sem limite de receita | Grátis até US$ 200 mil por ano; depois, cerca de US$ 2.310 por pessoa ao ano |
| 2D | Recurso central da engine | Sólido, sobre uma base 3D |
| Online | Multiplayer embutido; Steam pelo [GodotSteam](https://codeberg.org/godotsteam/godotsteam) | Mais ferramentas e serviços de rede prontos |
| Linguagem | GDScript ou C# | C# |

Custos e comparação de 2D: [guia da Cubix, agosto de 2026](https://www.cubix.co/blog/unity-vs-godot-a-game-developers-guide/). GDScript entra no lugar de C# por ter mais exemplos de multiplayer e um ciclo de teste mais rápido.

O plugin GodotSteam é [publicado para Godot 4.4 ou superior](https://codeberg.org/godotsteam/godotsteam/releases). O projeto começa na 4.8, e o teste de rede confirma se os dois funcionam juntos. Se houver problema, a alternativa é a 4.7.

### Separar regras de apresentação

O jogo deve funcionar sem saber como é desenhado nem de onde vem o comando. Isso permite que o anfitrião rode as regras para todos e que a arte mude sem mexer na rede.

| Módulo | Responsabilidade | Não deve conhecer |
| --- | --- | --- |
| Comandos | Transformar teclado e controle em ações | Regras do jogo |
| Rede | Levar ações ao anfitrião e o estado de volta aos jogadores | Regras do jogo, sprites |
| Simulação | Objetos, estações, câmera, roteiro, audiência; roda no anfitrião | Sprites, sons, interface, tipo de conexão |
| Dados | Programas, objetos, figurinos e estúdios em arquivos | Código de cena |
| Apresentação | Sprites, animação, som, interface | Como as regras são calculadas |

A simulação avisa a apresentação por eventos, como “objeto colocado” ou “programa saiu do ar”.

### Base reaproveitável

A base não conhece câmera, roteiro nem audiência. Assim, uma troca de tema mantém a parte mais cara do código.

| Parte | Se o tema mudar |
| --- | --- |
| Salas, convite, sincronização e queda de jogador | Fica igual |
| Mover, pegar, soltar, arremessar e sinalizar | Fica igual |
| Estações de segurar e de acertar o tempo | Mudam nome, arte e resultado |
| Informação que só um jogador vê | Muda o conteúdo |
| Turno, relógio e estrelas | Mudam os números |
| Câmera, roteiro, audiência e atuação | Refaz; no Museu, a câmera vira a lanterna |
| Arte, sons e fases | Refaz |

### Online

Um dos jogadores é o anfitrião: o jogo dele decide tudo, e os outros enviam ações e recebem o resultado. Isso dispensa servidor pago e basta para um co-op, onde trapaça pesa pouco.

| Situação | Como tratar o atraso |
| --- | --- |
| Andar | O personagem responde na hora na tela do próprio jogador; o anfitrião corrige se preciso |
| Pegar e soltar | Mostra na hora e desfaz se o anfitrião recusar |
| Dois pegam o mesmo objeto | Vale o primeiro pedido que chegou ao anfitrião |
| Movimento da câmera | O anfitrião envia o trajeto antes, e todos o exibem pelo mesmo relógio |
| Ser pego no quadro | Margem de 0,2 segundo a favor do jogador |
| Acertar o ponto na oficina | Vale o tempo visto na tela de quem consertou |
| Arremesso | O anfitrião calcula a trajetória; os outros só a exibem |
| Audiência e relógio | Só o anfitrião calcula |
| Roteiro | Enviado só ao diretor do bloco |

### Conexão entre jogadores

A conexão fica atrás do módulo de rede para poder ser trocada sem mexer nas regras.

1. **No dia a dia:** duas janelas no mesmo PC, com atraso e perda de pacotes simulados.
2. **Testes entre casas:** convite pela Steam, usando o GodotSteam. O AppID público de teste (480) serve para começar, mas há [relatos de salas que não aparecem](https://forum.godotengine.org/t/godotsteam-lobbies-not-visible/127733).
3. **Plano B:** conexão direta por endereço, com uma porta aberta no roteador do anfitrião.

O convite pela Steam exige que todos usem a Steam. Uma versão no itch.io precisa de outra forma de conexão.

## Etapas até o jogo completo

Cada etapa só começa quando a anterior cumpre sua condição de saída.

Antes de tudo vem um **teste de rede**: dois quadrados que andam e passam um item entre si, em duas casas. Ele prova a parte técnica mais arriscada antes de existir jogo em cima dela.

1. **Protótipo:** um mapa, 2 jogadores online, formas coloridas. Sai quando as metas de rede e de diversão forem cumpridas.
2. **Fatia vertical:** uma fase com arte, som e interface finais, para 2 a 4 jogadores online. Sai quando o estilo visual estiver fechado e o custo de produzir uma fase for conhecido.
3. **Demo:** 4 fases, publicadas só na Steam, em português e inglês. Sai quando jogadores de fora terminarem a demo e pedirem mais.
4. **Produção:** restante dos programas e estúdios, e melhorias. Sai quando o conteúdo estiver completo.
5. **Polimento e lançamento:** balanceamento, acessibilidade, outros idiomas e correções.

### Fases da demo

O anfitrião escolhe a fase na sala de espera. Elas abrem com estrelas, como descrito em Mapa da cidade e progressão. Trocar de fase desfaz as confirmações, e não dá para trocar com o programa no ar. Cada fase traz uma novidade só.

| Fase | Mapa | Programas | Novidade |
| --- | --- | --- | --- |
| 1. Estreia | 2 estúdios | Telejornal e culinária | O ciclo básico |
| 2. Dia de jogo | 2 estúdios | Telejornal e esporte | No esporte, a câmera é mais rápida e para menos tempo |
| 3. Reviravolta | 2 estúdios | Culinária e novela | Na novela, dois objetos trocam de marca no meio do bloco, e só o diretor sabe |
| 4. Horário nobre | 3 estúdios | Show, novela e culinária | Um estúdio a mais e, no show, uma troca de figurino no meio do bloco |

| Programa novo | Objetos | Figurino |
| --- | --- | --- |
| Esporte | Gol (grande), bandeirinha, bola | Uniforme |
| Novela | Sofá (grande), abajur, mesinha | Vestido |
| Show | Bateria (grande), teclado, caixa de som | Cantora e tecladista |

**Reviravolta:** na metade do bloco da novela, dois objetos trocam de marca, e só o diretor é avisado. A marca que está no ar e a próxima da câmera ainda aceitam o objeto antigo até a câmera sair delas.

**Outra roupa:** na metade do bloco do show, ele pede o outro figurino, e só o diretor é avisado. O antigo ainda vale por 12 segundos. Em um bloco curto, o pedido vem antes da metade, para sobrarem pelo menos 3 segundos em que só o novo vale. Na segunda vez que o show entra, a ordem se inverte.

O camarim só oferece os figurinos dos programas da fase. Quem está nele vê todos em um quadro, com o escolhido em amarelo. Sem escolher, vale o próximo da lista.

**Mapa de 3 estúdios:** a partida tem 6 blocos, e cada programa entra duas vezes, sempre na mesma ordem. A grade mostra os três, mas o diretor só recebe o roteiro do que está no ar e do próximo. O terceiro estúdio fica livre até a vez dele. Quando a fase muda de mapa, todos voltam às entradas.

Ficam para depois da demo: eventos inesperados, objetos carregados por duas pessoas, mapas de 4 e 5 estúdios e melhorias compradas entre partidas.

### Chefões

Um chefão é uma fase de um palco só, que nunca troca de programa. Os ids começam em 101, para não mudar o número das fases no progresso salvo, e cada um fica no lugar certo da ordem. O guia completo do primeiro está em `arte/cafeteria/CAFETERIA.md`, e os números, em `arte/cafeteria/chefao.json`.

**Cafeteria (fase 101, depois da Praia):** um reality ao vivo. A equipe faz os pedidos dos clientes e os põe em cena antes de a câmera chegar. Na cidade, fica num ramal da rua da Emissora, ao lado da Central de TV, com 8 estrelas para abrir.

- **Ciclo do pedido:** cada marca (balcão, sofá e mesa) está sem pedido, com pedido aberto, servida ou mostrada. Sem pedido, a câmera ali não muda a audiência. Com o pedido aberto, a audiência cai. Servida, ela sobe. Quando a câmera sai de uma marca mostrada, o cliente come o item, e outro pedido vem depois de `novo_pedido_apos`.
- **O prazo é a câmera:** não há paciência de cliente. A câmera só volta a uma marca com pedido depois de `camera_so_volta_depois_de`. Se nenhuma marca estiver liberada, ela espera parada onde está. Um pedido nunca abre na marca em que a câmera está nem na próxima.
- **Quem sabe o quê:** o conteúdo do pedido vai só ao diretor, como o roteiro. Os outros veem um balão com "?". Jogando sozinho ou no mesmo PC, o balão mostra o item. Não há roteiro.
- **Cardápio:** qualquer item em qualquer marca. No máximo dois pedidos abertos iguais, e uma marca não repete o último pedido dela. Item errado não encaixa e continua na mão.
- **Receitas:** grãos na máquina de café viram espresso. Na mesa de bebidas, segurando, espresso e leite viram latte, espresso e gelo viram café gelado, e espresso e chocolate viram mocha. Croissant cru no forno vira croissant, que queima se ficar esquecido. Caixas, máquinas e lixeira ficam nos bastidores. Os itens não voltam ao depósito: o que sobra vai para a lixeira.
- **Café que esfria:** espresso, latte e mocha viram café frio depois de `esfria_em` na mão, no chão ou em cima de um móvel dos bastidores. Servido na marca, não esfria. Café frio só serve para a lixeira.
- **Bebida que cai:** bebida arremessada que ninguém agarra vira caneca quebrada, que só serve para a lixeira. O croissant não quebra.
- **A máquina do balcão quebra:** a de espresso, na marca 1. Ela avisa com faísca e som durante `aviso` segundos e depois solta fumaça. Nunca nos primeiros nem nos últimos segundos do ato, e há só uma coisa que quebra. Enquanto ela está quebrada, as máquinas de café dos bastidores param; o café que estava nelas espera. No balcão, de mãos livres, o botão de usar conserta em vez de atuar, com a barra da oficina: soltar no verde conserta, e errar deixa tentar de novo. Quem conserta está no palco e pode ser pego pela câmera. O anfitrião decide quando quebra e quando foi consertada.
- **O cachorro:** rouba o croissant largado no chão dos bastidores há mais de 3 s e passeia com ele perto da caminha. Encostar nele devolve. É a regra do caranguejo da Praia, só com o croissant.
- **Três atos:** abertura, casa cheia e o crítico, cada um com duração, cardápio e número de pedidos abertos próprios. Na preparação, a equipe leva os 3 móveis do canto dos bastidores às marcas. Entre os atos há um intervalo comercial, que acaba quando alguém aperta a mesa do diretor, como nas outras fases. Móveis, itens servidos e pedidos abertos ficam no palco. O diretor muda a cada ato. A quebra e o cachorro só começam no segundo ato. Dá para consertar a máquina também no intervalo.
- **O crítico:** no terceiro ato, o cliente do sofá pede uma bebida e um croissant de uma vez. O sofá tem duas vagas, e a marca só vale com os dois itens. A câmera volta a ele depois de, no máximo, 2 paradas em outras marcas, sem furar o prazo.
- **Vitória:** as estrelas saem da audiência média, como nas outras fases. Com `estrelas_para_vencer` (1) ou mais, o chefão está vencido. Com menos, confirmar no resultado joga de novo desde a abertura; a tecla da cidade continua voltando à cidade.
- **Abre o caminho:** as fases depois de um chefão, além das estrelas somadas, pedem ao menos 1 estrela nele, em qualquer modo. Quem já tinha estrela em uma fase depois dele, de antes de ele existir, não precisa jogá-lo.

### Mapas com desafio próprio

Cada mapa tem um caminho que abre e fecha. O guia está em `arte/mapas/MAPAS.md`, e os tempos e lugares, em `arte/mapas/mapas.json`.

Regras da passagem, iguais em todos:

- Tem três estados: aberta, avisando e fechada. O anfitrião decide cada mudança e conta a todos a hora da próxima. O ciclo recomeça a cada partida, e fora do ar a passagem fica aberta.
- O aviso de 4 segundos aparece em uma faixa no topo, com contagem, som e um sinal no cenário.
- Quem está na passagem quando ela fecha é levado à margem mais próxima em até 1 segundo, sem o objeto. O metrô é a exceção.
- O que cai na água ou nos trilhos volta ao depósito 3 segundos depois. Dá para arremessar por cima.
- Um móvel grande não pode ser largado em uma passagem.

**Fase 5, Praia:** três ilhas, com o show à esquerda, o bastidor no meio e a cozinha à direita, e 8 estrelas para abrir. Dois atalhos de areia se alternam: quando um fecha, o outro abre. Cada um fica aberto por 12 segundos, avisa por 4 e some por 16. A jangada da direita nunca fecha, mas só leva uma pessoa por vez, e nenhum móvel pode ser largado nela. As caixas e a mesa de preparo ficam nas ilhas dos estúdios, e a oficina, no meio. A cozinha é sempre a sopa.

O caranguejo pega um objeto pequeno largado na areia há mais de 3 segundos e passeia com ele, sem trocar de ilha. Encostar nele devolve o objeto. Depósito, palcos, camarim e oficina são seguros.

**Fase 6, Metrô:** novela e jornal lado a lado em cima, e o bastidor inteiro embaixo, com 10 estrelas para abrir. Não há outro caminho: só se cruza por dentro do trem parado, que tem três portas de cada lado. Ele fica 12 segundos, avisa por 3 e demora 10 para voltar. A TV do tempo e o abajur são montados na oficina, com caixas dos dois lados dos trilhos.

Quem fica no vagão vai embora com o trem e volta na próxima parada, na mesma porta e com o que carregava. Até lá, não faz nada, e uma etiqueta mostra a todos quem está no trem e quanto falta. O que ficou no chão do vagão cai nos trilhos. Objetos pequenos podem ser arremessados de uma plataforma à outra, mesmo sem trem.

**Fase 7, Estrada:** três caminhões lado a lado, com 12 estrelas para abrir. O da esquerda leva o depósito e o jornal; o do meio, a mesa do diretor, o forno e a mesa de preparo; o da direita, a cozinha, o camarim e a oficina. Uma rampa liga cada par, e as duas ficam abertas por 18 segundos, avisam por 3 e recolhem por 8. Não há outro caminho. A equipe começa espalhada: dois no meio e um em cada ponta. Quem está na rampa quando ela recolhe vai para o caminhão mais próximo, sem o objeto. A cozinha é sempre a pizza.

Objetos pequenos podem ser arremessados de um caminhão ao outro. O que cai na estrada volta ao depósito. Jogando sozinho, os três móveis da cozinha já começam montados; em dupla, a bancada e a geladeira.

**Fase 8, Castelo:** cozinha e reino em cinco salas com muros, com 14 estrelas para abrir. A sala do meio tem a cozinha, a mesa do diretor, a mesa de preparo e duas placas no chão. A placa verde abre o portão do depósito, e a vermelha, o da torre, onde fica o reino. O portão fica aberto enquanto alguém está na placa ou um móvel a segura. Depois, avisa e fecha em 2,5 segundos, em 3 com duas pessoas e em 8 para quem joga sozinho. Quem está na sala do meio consegue abrir para si; quem quer entrar nela depende de um colega.

Ninguém fica preso: o portão não fecha em cima de ninguém, e os dois ficam abertos enquanto não há ninguém na sala do meio. Os portões do pátio e do camarim nunca fecham. A equipe começa com dois no meio, um no depósito e um no camarim.

A espada é feita na fornalha, no pátio, e na bigorna, ao lado do camarim: a lâmina quente esfria em 20 segundos no caminho. A cozinha é sempre a sopa, e o reino, o dragão. Parte dos móveis já começa montada: todos com uma ou duas pessoas, dois com três e nenhum com quatro.

Na catapulta, no pátio, o botão de pegar ou soltar lança o objeto pequeno que está na mão até o alvo, na sala do meio. Ele sempre cai no alvo, nunca quebra, e só quem está perto do alvo o agarra no ar. Se o alvo está ocupado, cai ao lado. O arremesso comum por cima dos muros também vale, com o risco de quebrar.

**Fase 9, Palco giratório:** reino e esporte em um disco enorme, com 16 estrelas para abrir. Os dois estúdios ficam nele, um na frente e outro atrás. O programa no ar está sempre na frente, e a equipe monta o próximo atrás.

Quando o programa muda, o disco avisa por 4 segundos e dá meia volta em 2: o estúdio de trás vem para a frente. Estúdios, objetos e pessoas em cima dele vão juntos, sempre de pé. Enquanto gira, ninguém entra, anda, pega nem solta, e a mesa do diretor não corta. O painel mostra quanto falta para o giro.

O disco só se cruza por duas pontes: a da esquerda leva ao depósito e a da direita, ao camarim, à oficina e à mesa do diretor. As receitas usam os dois lados: a erva e o pano estão na esquerda, o cristal e a haste, na direita. Móveis podem ficar no disco, mas não nas pontes. O que se joga no vão para na beira. O painel do topo fica no canto esquerdo, porque o estúdio de trás ocupa o alto da tela. Parte dos móveis do reino já começa montada: dois para quem joga sozinho, um com duas pessoas e nenhum com três ou quatro.

**Fase 10, Lago gelado:** novela e jornal no mesmo palco, em uma ilha no meio do lago, com 18 estrelas para abrir. Quando um programa sai do ar, as peças dele ficam no palco: a equipe tira as velhas para pôr as novas, e nenhuma cabe em cima de outra. Durante o bloco, só dá para juntar as peças do próximo perto do palco. Por isso o intervalo é mais longo aqui: de 13 segundos, com quatro pessoas, a 36, jogando sozinho. O corte pode vir antes.

No gelo, o jogador demora a andar, a virar e a parar: quem solta os botões em velocidade máxima ainda desliza perto de 100 pixels. O caminho de neve ao sul leva ao palco sem escorregar. O depósito fica à esquerda, e o camarim, a mesa do diretor e a oficina, à direita. Nada cai nem se perde, e objetos podem ficar no gelo.

A cada 25 segundos, uma nevasca avisa por 3 e dura 10. Nela, cada um só vê bem em volta de si: online, em volta do próprio jogador; no mesmo PC, em volta de cada jogador daquela tela. O resto fica quase coberto. A grade, os avisos e os sinais dos colegas continuam visíveis. A câmera e a audiência não mudam.

Na cidade, as ruas e as placas das fases 5, 6, 7, 8, 9 e 10 são provisórias, porque a arte tem lugar para 4 fases.

**Fase 11, Parede de vidro:** jornal e novela em uma emissora dividida ao meio por um vidro, com 20 estrelas para abrir. O depósito, o camarim, a oficina e a mesa do diretor ficam na esquerda, e os dois estúdios, na direita. Metade da equipe começa de cada lado; com três pessoas, duas ficam na esquerda.

Ninguém cruza o vidro, nada voa por cima dele e ninguém pega nada através dele. As coisas passam por três esteiras, que levam o que está solto nelas, até os móveis, mas não levam gente. Na ponta, os objetos fazem fila. Há sempre pelo menos uma esteira em cada sentido. A cada 23 segundos, todas invertem, com aviso nos 8 segundos finais: o que ninguém pegou volta.

O abajur e o mapa do tempo cruzam o vidro duas vezes: a cúpula e a tela estão na esquerda, a base e os pés, na direita, e a oficina que os junta, na esquerda.

No vidro há uma porta. Ela fica aberta enquanto um dos lados está vazio, para quem joga sozinho e para quando alguém sai da partida. Com gente dos dois lados, avisa e fecha em 3 segundos, nunca em cima de alguém.

### Fases novas

Uma mecânica nova por fase, com os programas que já existem. O plano está em `arte/PEDIDO_FASES_NOVAS.md`, e o pedido de arte, em `arte/PROMPT_CLAUDE_DESIGN.md`. Até a arte chegar, os mapas usam desenhos provisórios e as posições ficam em `dados/mapas.json`. Elas abrem com `--fase=N` até o bairro novo da cidade.

**Fase 12, Cruzeiro:** jornal e esporte nas pontas do convés de um navio, com 22 estrelas para abrir. O depósito fica no meio, e a oficina, na ponta direita. As caixas da tela e do pano ficam na ponta esquerda; as do pé e da haste, na direita.

O navio fica reto 9 segundos, avisa por 3 e inclina por 6, sempre alternando o lado: primeiro para a esquerda, depois para a direita. Inclinado, o que está solto no convés escorrega para o lado baixo, a 160 pixels por segundo, até bater em algo ou na amurada. Encaixado na marca, na mão, no depósito, em uma vaga da bancada ou em cima de um balcão, nada escorrega. Quem está no convés é empurrado para o lado baixo a 70 pixels por segundo: subir fica mais lento, descer mais rápido, e quem para desliza devagar. Setas no chão piscam no aviso e andam para o lado baixo enquanto ele está inclinado. Quando o navio volta a ficar reto, todas as telas acertam onde cada objeto parou.

**Fase 13, Gincana na lama:** esporte e novela num campo de terra e grama, com 24 estrelas para abrir. O depósito fica embaixo, no meio, e a oficina, à direita. As caixas do pano e da cúpula ficam à esquerda; as da haste e da base do abajur, à direita.

Quando um programa sai do ar, o que volta ao depósito volta sujo. Sujo, o objeto encaixa, mas na câmera vale como quebrado: a audiência cai com "Objeto sujo". Lava-se em um dos dois tanques, nos cantos de baixo, longe do depósito: com o objeto sujo na mão, segurar o botão de usar por 3,5 segundos. Soltar no meio não perde o que já foi lavado, e com o objeto limpo o tanque não faz nada. O que a equipe faz na oficina some ao sair do ar, como sempre, e não volta sujo.

No meio há uma poça de lama: quem passa nela anda na metade da velocidade, e o que é largado ou cai nela fica sujo. Sujo, o objeto tem manchas de lama, e uma barra azul mostra quanto falta para ficar limpo.

**Fase 14, Externa na avenida:** jornal e novela gravados na rua, com 26 estrelas para abrir. Os estúdios ficam na calçada de cima, com as quatro caixas entre eles (tela e cúpula, pé e base do abajur). Embaixo, do outro lado da avenida, ficam o depósito, o camarim, a mesa do diretor e a oficina. Quase toda viagem atravessa a rua.

A avenida tem duas mãos: a de cima vai para a direita e a de baixo, para a esquerda. Carros e ônibus passam um atrás do outro, e os ônibus são mais compridos e mais lentos. Um pouco antes de cada veículo entrar, uma seta amarela pisca no começo da faixa. Quem um veículo pega larga o que carrega ali mesmo, no asfalto, vai para a calçada mais perto e fica tonto, parado, por 1 segundo. Na passarela, na ponta direita, ninguém é pego: os carros passam por baixo, mas ela fica longe.

O anfitrião sorteia os veículos no começo da partida e conta a todos a semente, então todas as telas veem os mesmos carros. Só o anfitrião decide quem foi pego, e avisa os outros.

**Fase 15, Estação espacial:** jornal e culinária em quatro módulos sem corredor entre eles, com 28 estrelas para abrir. Em cima ficam os dois estúdios, com as caixas da tela e do pé entre eles; embaixo à esquerda, o depósito; embaixo à direita, o camarim, a mesa do diretor e a oficina.

Só se passa de um módulo a outro pelos portais: oito, dois em cada módulo, em quatro pares. Os dois portais de um par têm a mesma cor, e quem pisa em um sai na frente do outro, com o que carrega. O que é largado em um portal também atravessa. A cada 18 segundos os pares trocam: durante 3 segundos os portais piscam entre a cor de agora e a do próximo par, e por 1 segundo ficam apagados e não levam a lugar nenhum. As quatro combinações sempre ligam os quatro módulos.

**Fase 16, Circo:** esporte e culinária sob a lona, com 30 estrelas para abrir. O picadeiro, no meio, e a grade da arquibancada separam a plataforma dos estúdios, em cima, do bastidor, embaixo. A pé, só se passa pelos corredores das pontas, que são longos.

Dois canhões no bastidor lançam quem pisa neles, com o que carrega, até uma rede na plataforma, em 1 segundo; no ar, não se anda. Quem cai numa rede onde já há alguém derruba essa pessoa: os dois largam o que levam ali e ficam tontos por 1 segundo. Para descer, dois escorregadores levam da plataforma ao bastidor em 0,6 segundo, sem derrubar ninguém. As caixas do pano e da haste ficam nas pontas do bastidor.

**Fase 17, Sessão da meia-noite:** novela e reino, com 32 estrelas para abrir. Os dois estúdios ficam empilhados no meio, e o bastidor, em volta: o depósito à esquerda; o camarim, a mesa do diretor e a oficina à direita. O painel fica no canto de cima à esquerda. No reino, os móveis começam montados com 1 jogador, só o trono com 2, e nenhum com 3 ou 4.

O bastidor está no escuro; os estúdios e o painel têm luz. Cada um enxerga só um pouco em volta de si. Duas lâmpadas fracas marcam o depósito e o camarim. A **lanterna** é um objeto pequeno que não é de programa nenhum: quem a leva ilumina longe, mas fica com a mão ocupada; largada, ela ilumina um círculo menor em volta dela. A lanterna começa entre o depósito e os estúdios, e é para lá que ela volta no começo da partida e quando um programa sai do ar com ela no palco. Ela não encaixa em marca nenhuma. O escuro é só da tela: as regras não mudam, e todos veem a mesma luz.

**Fase 18, Cozinha em chamas:** culinária e novela, com 34 estrelas para abrir. Os estúdios ficam no alto, um em cada canto, e o depósito, embaixo, no meio. Quatro tomadas velhas no bastidor pegam fogo de tempos em tempos (uma a cada 12 a 20 s, nunca mais de duas acesas ao mesmo tempo); o anfitrião sorteia qual. Uma tomada acesa há 5 s passa o fogo para o que está solto a até 60 px, e um objeto em chamas há 5 s passa para os vizinhos. Objeto em chamas não se pega; se queimar 7 s, fica quebrado e precisa ir à oficina. O **extintor** é um objeto fora do roteiro, como a lanterna: com ele na mão a até 70 px do fogo, segurar o botão de usar 0,8 s apaga tudo o que estiver nesse raio. O extintor nunca pega fogo. O fogo só corre durante a partida, e cada programa novo começa com ele como estava.

**Fase 19, Cobertura com ventania:** telejornal e esporte, com 36 estrelas para abrir. O terraço no alto de um prédio, sem parede em volta. A cada ciclo, 10 s de calma, 3 s de aviso dizendo de que lado vem o vento e 4 s de rajada. O lado não alterna: segue uma lista fixa do mapa (direita, direita, esquerda, direita, esquerda, esquerda, direita, esquerda, e de novo). Na rajada, quem anda é empurrado (55 px/s) e o que está solto no chão é arrastado (80 px/s), como no convés do Cruzeiro; o que está no depósito, encaixado, num balcão ou na mão não se mexe. O que passa da borda do terraço cai do prédio e volta ao depósito depois de um tempo, como o que cai na água; o que é feito nas caixas some, e a equipe faz outro. Ninguém cai: a borda segura quem anda. As caixas ficam nas beiradas, onde o vento é mais perigoso.

### Teste de rede em detalhe

O teste usa uma sala vazia, dois quadrados e um item. Não tem câmera, estações, audiência nem arte, então serve para qualquer tema.

1. Criar o projeto na Godot 4.8 e rodar duas janelas do jogo no mesmo PC.
2. Criar e entrar em uma sala por endereço, com a conexão ENet da própria Godot.
3. Mover os quadrados: o seu responde na hora, e o do outro jogador se move de forma suave.
4. Pegar, soltar e passar o item: o jogador pede, e o anfitrião decide.
5. Tratar a saída de um jogador: o item que ele segurava cai no chão e o outro recebe um aviso.
6. Repetir tudo com 150 ms de atraso e 2% de perda de pacotes simulados.
7. Trocar a ENet pelo convite da Steam e jogar entre duas casas, com duas contas.

O teste está aprovado quando:

- [ ] As duas telas mostram o item no mesmo lugar depois de 10 minutos de jogo
- [ ] Os dois tentam pegar o item juntos 20 vezes, e ele nunca duplica nem some
- [ ] Trocar ENet por Steam não exige mudar o código de movimento nem o do item
- [ ] Uma pessoa de fora consegue entrar pelo convite sem ajuda

## Escopo e forma de trabalho

O Claude Code faz a programação, então o tamanho do jogo depende mais de testar, ajustar e produzir arte do que de escrever código. O protótipo continua pequeno para mostrar rápido se a ideia diverte. Os números do jogo completo são uma meta, revista depois da fatia vertical.

| Item | Protótipo | Meta do jogo completo |
| --- | --- | --- |
| Estúdios | 1 | 4 |
| Programas | 2 | 10 |
| Objetos | 6 | 50 |
| Jogadores | 2 | 4 |

### Pode entrar depois do protótipo

- Modo solo e co-op no mesmo PC (aprovados para a demo)
- Busca de partidas com desconhecidos
- Voz dentro do jogo
- História e cenas animadas

### Quem faz o quê

| Trabalho | Claude Code | Yan |
| --- | --- | --- |
| Programação | Escreve o código e os testes automáticos | Define a tarefa e confere no jogo |
| Rede | Implementa e simula atraso em duas janelas | Joga com outra pessoa, de outra casa |
| Diversão | Ajusta regras e números | Joga, observa os testes e decide o que muda |
| Conteúdo | Cria programas e objetos como arquivos de dados | Escolhe as ideias e corta as fracas |
| Arte | Coloca no jogo, monta as animações e desenha provisórios do que falta | Define o estilo e faz os sprites |
| Som | Coloca os arquivos no jogo | Define o estilo e consegue ou aprova os arquivos |

### Regras para o Claude Code

1. O GDD é a referência. Se uma regra do jogo mudar, o GDD muda primeiro.
2. Uma tarefa pequena por vez, que dê para testar jogando.
3. A simulação tem testes automáticos que rodam sem abrir o jogo.
4. Toda mecânica nova é testada com dois jogadores e atraso simulado antes da próxima.
5. A base reaproveitável não pode usar nada das regras da TV.
6. Cada tarefa pronta vira um commit, para voltar atrás com facilidade.

## Riscos

| Risco | Como reduzir |
| --- | --- |
| O online atrasar o protótipo | Fazer o teste de rede primeiro e manter só 2 jogadores e 1 estúdio |
| Atraso de rede parecer jogo ruim | Cumprir as metas de rede antes de testar a diversão |
| Bugs que só aparecem com duas máquinas | Testar toda mecânica nova em duas janelas, com atraso simulado |
| Não ter com quem jogar | Convite fácil para amigos; decidir cedo se haverá modo solo ou busca de partidas |
| O diretor só falar e não jogar | Ele carrega objetos como os outros, e o papel troca a cada bloco |
| Ser pego pela câmera parecer injusto | Quadro sempre visível, trajeto suave e margem a favor do jogador |
| Atuar virar sempre a melhor opção | Limite de 3 segundos e perda de duas mãos; ajustar a cada teste |
| Os programas parecerem iguais | Cada programa novo muda uma regra, não só os objetos |
| Mudar de tema no meio do caminho | Manter a base separada das regras da TV |
| O código crescer mais rápido do que os testes com gente | Só começar uma mecânica nova depois de jogar e aprovar a anterior |

## Decisões em aberto

Antes do protótipo, vale jogar ou assistir a uma partida de Stagehands! para confirmar o que já foi feito.

- [ ] itch.io depois da demo, que exige outra forma de conexão
- [ ] O que mais entra depois da demo: busca de partidas, voz ou história
- [ ] Nome do jogo
