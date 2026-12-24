# Fases novas: uma mecânica nova por fase

Pedido do Yan: várias fases novas, cada uma com uma mecânica diferente, divertida, com o Overcooked como referência. O Claude Code programa sem parar até o Yan pedir para parar. A arte final vem do Claude Design, pelo prompt em `arte/PROMPT_CLAUDE_DESIGN.md`. Até ela chegar, cada fase usa desenhos provisórios gerados pelo código.

## O que vale para todas

- **Uma novidade por fase**, como manda o GDD. Os programas são os que já existem: a novidade é o mapa.
- **Teste de qualquer regra nova:** se a fase funcionar igual sem a câmera, ela fugiu da proposta do jogo. A mecânica deve atrapalhar o caminho até a marca antes de a câmera chegar.
- **Os três pilares:** falar é obrigatório, errar é engraçado, escolha sob pressão.
- **Fica de fora** o que o GDD deixa para depois da demo: eventos inesperados, objetos carregados por duas pessoas e mapas de 4 e 5 estúdios.
- O anfitrião decide tudo e conta a hora da próxima mudança a todos, como nas passagens.
- Números em `dados/`, regras genéricas em `base/sim/`, só o que é de TV em `tv/`.
- Cada fase: mapa nos dados, regra com testes, visual provisório, equipe simulada medindo o ritmo de 1 a 4 jogadores, GDD e `TAREFAS.md`. Um commit local por fase pronta, sem enviar ao remoto.
- **Na cidade:** as fases novas abrem com `--fase=N` até o bairro novo da cidade ficar pronto (item 7 do prompt do Claude Design).

## As fases

Os números de estrelas continuam a escada das fases atuais (a 11 pede 20).

| Fase | Nome | Programas | Mecânica | Referência no Overcooked |
|---|---|---|---|---|
| 12 | Cruzeiro | Jornal e esporte | O navio balança: o convés inclina para um lado e para o outro | Fases no navio |
| 13 | Gincana na lama | Esporte e novela | O que sai do ar volta sujo e precisa ser lavado | Lavar os pratos |
| 14 | Externa na avenida | Jornal e novela | Carros cruzam a avenida entre o bastidor e os estúdios | Fases na rua, com carros |
| 15 | Estação espacial | Jornal e culinária | Portais ligam salas fechadas e trocam de destino | Portais |
| 16 | Circo | Esporte e culinária | Canhão humano lança o jogador por cima do picadeiro | Fases com plataformas e saltos |
| 17 | Sessão da meia-noite | Novela e reino | Bastidor no escuro, com uma lanterna que passa de mão em mão | Fases escuras |
| 18 | Cozinha em chamas | Culinária e novela | Tomadas pegam fogo, o fogo passa para os objetos e o extintor apaga | O fogo na cozinha |
| 19 | Cobertura com ventania | Jornal e esporte | Rajadas de vento empurram e podem levar o que está solto para fora do prédio | Fases com vento |

### 12. Cruzeiro: o convés que balança

- O navio fica reto, avisa e inclina para um lado; depois reto de novo, avisa e inclina para o outro.
- Inclinado, **o que está solto no convés escorrega** para o lado baixo até bater em algo ou na amurada. Na mão, encaixado na marca, no depósito ou em cima de um móvel, não escorrega.
- **Quem anda é empurrado** para o lado baixo: subir fica lento e descer fica rápido. Parado, a pessoa desliza devagar.
- Os estúdios ficam nas pontas, o depósito no meio: na inclinação, um estúdio fica "morro abaixo" e o outro "morro acima".
- Conversa que provoca: "vai inclinar pra esquerda, segura o sofá!", "larga aí que escorrega até você".

### 13. Gincana na lama: lavar o que voltou

- No fim de cada bloco, os objetos que estavam no ar voltam ao depósito **enlameados**. Objeto sujo encaixa, mas na câmera vale como quebrado.
- Lava-se no **tanque**, segurando o botão de usar alguns segundos, como na mesa de bebidas da cafeteria. Dois tanques nos cantos de baixo, longe do depósito.
- Uma poça de lama no meio: quem passa por ela anda devagar, e o que cai nela suja.
- O próximo programa costuma precisar do que acabou de sair: a equipe divide quem lava e quem monta.
- Esporte e novela, e não show: a troca de roupa do show pede blocos longos demais para 4 pessoas.

### 14. Externa na avenida: os carros

- Uma avenida de duas mãos cruza o mapa entre o bastidor (embaixo) e os estúdios (em cima).
- Os carros passam em intervalos que o anfitrião sorteia pela semente e conta a todos com antecedência; uma seta piscando na calçada avisa de onde vem o próximo.
- **Quem é atingido** larga o que leva ali mesmo, no asfalto, volta à calçada mais próxima e fica tonto 1 segundo. Ninguém morre nem sai da partida.
- Uma passarela por cima da avenida, na ponta direita: os carros passam por baixo. É segura, mas fica longe.
- Objeto pequeno pode ser arremessado por cima da avenida.

### 15. Estação espacial: portais

- Quatro salas fechadas. Não há corredor entre os estúdios e o bastidor: **só portais**.
- Quatro pares de portais (oito portais, dois por módulo). A cada ciclo, os pares trocam de destino, com aviso e a cor de cada portal mostrando o novo par.
- Pessoas e objetos arremessados atravessam. Móvel grande também, na mão.
- Conversa que provoca: "o azul agora vai pro camarim!".

### 16. Circo: o canhão humano

- O picadeiro, no meio, separa o bastidor dos estúdios. Dá para dar a volta pela arquibancada, que é longa.
- Dois canhões no bastidor lançam o jogador, com o que ele carrega, até uma rede do outro lado, em 1 segundo.
- **Rede ocupada:** quem chega derruba quem está lá, e os dois largam o que levam. Errar é engraçado.
- Para voltar, dois escorregadores da plataforma dos estúdios até o bastidor (só descem).

### 17. Sessão da meia-noite: a lanterna

- Os bastidores estão no escuro. Os estúdios têm luz.
- Uma **lanterna** é um objeto: quem a leva enxerga longe, mas ocupa a mão e não carrega mais nada. Largada, ilumina um pouco em volta. Quem não tem lanterna enxerga só em volta de si.
- Lâmpadas fracas fixas marcam o depósito e o camarim.
- Conversa que provoca: "traz a luz aqui!", "o sofá está à sua esquerda".

### 18. Cozinha em chamas: o extintor

- Quatro tomadas velhas no bastidor. De tempos em tempos, uma pega fogo; o anfitrião sorteia qual e quando.
- O fogo passa para o que está solto por perto depois de alguns segundos, e de um objeto em chamas para os vizinhos. O que queima tempo demais fica quebrado e vai para a oficina. Objeto em chamas não se pega.
- O **extintor** é um objeto, como a lanterna: com ele na mão, perto do fogo, segura-se o botão de usar um instante e apaga tudo em volta.
- Conversa que provoca: "fogo no depósito!", "cadê o extintor?".

### 19. Cobertura com ventania: segurem tudo

- Os estúdios ficam no alto de um prédio, sem parede em volta.
- A cada ciclo, um aviso mostra de que lado vem a próxima rajada. Durante a rajada, o vento empurra quem anda e arrasta o que está solto.
- O que passa da borda do prédio cai e volta ao depósito depois de um tempo, como o que cai na água na praia. Encaixado ou na mão, nada voa.
- Conversa que provoca: "segura a bola!", "vento da direita!".

## Ordem de trabalho

1. Plano e prompt do Claude Design (este arquivo e `arte/PROMPT_CLAUDE_DESIGN.md`).
2. Fase 12, com desenhos provisórios.
3. Fase 13, depois 14, 15, 16 e 17, na ordem.
4. Quando a arte do Claude Design chegar, troca-se o provisório pela arte, mapa a mapa.
5. O bairro novo da cidade, quando a arte dele chegar.

Não há PARE entre as fases: o Yan pediu para seguir até ele mandar parar. Cada fase termina com testes passando e um commit local.
