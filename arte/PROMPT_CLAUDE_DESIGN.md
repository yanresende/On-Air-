# Prompt para o Claude Design

Cole tudo abaixo da linha no Claude Design. Junte as imagens indicadas em "Anexe".

**Anexe:** `arte/REFERENCIA_VISUAL.md`, `arte/plantas/PLANTAS.md`, `arte/final/referencia_cidade.png`, `arte/plantas/fundos/neve.png`, `arte/plantas/fundos/emissora.png`, um print de uma partida e as plantas provisórias de `visual/provisorio/plantas/` que existirem.

---

Você vai desenhar a arte de 6 mapas novos de um jogo co-op 2D em pixel art, "On Air!", sobre a equipe de bastidores de um programa de TV ao vivo. A equipe troca cenário, figurino e objetos nos estúdios sem ser pega pela câmera. A programação já está sendo feita em paralelo, com desenhos provisórios: a sua arte substitui esses desenhos, então siga **as posições abaixo** à risca.

## Estilo (igual ao que já existe)

- Tela nativa de 960 × 540, pixel art, tile de 32 × 32, sem antisserrilhado, sem rotação nem escala quebrada.
- Objetos e móveis com contorno de 1 px em `#2B1E34`. Piso e parede sem contorno.
- Origem de cada sprite: o centro da base. Visão de cima, levemente inclinada, como nos fundos anexados.
- PNG com transparência. Sem animação: um quadro por estado.
- Os estúdios, o depósito, o camarim, a oficina e a mesa do diretor **já existem** como sprites: não desenhe nos fundos. O fundo traz só chão, água, paredes fixas e o cenário que não muda.

## Medidas que valem para todos os mapas

- Estúdio: painel de 288 × 82 com palco de 288 × 96 logo abaixo. A posição dada é o canto de cima à esquerda do painel.
- Depósito: retângulo x, y, largura, altura.
- Camarim, oficina e mesa do diretor: o centro da base do sprite.
- Deixe chão livre e liso nos retângulos do depósito e na frente de cada estúdio (até 60 px abaixo do palco).

## Os mapas

Para cada um entregue: `fundos/<mapa>.png` (960 × 540), os sprites listados em `sprites/<mapa>/` e uma imagem de referência `referencia/<mapa>.png` com tudo montado, inclusive estúdios e móveis, para conferência.

### 1. `navio` — Cruzeiro

Um navio de cruzeiro em alto-mar. O convés ocupa quase a tela inteira e **inclina para os lados**: a arte deve deixar claro que é um convés (tábuas, amurada nas bordas, mar nas faixas de cima e de baixo).

- Estúdios: 1 em (24, 14) e 2 em (648, 14).
- Depósito: (392, 360, 176, 140). Camarim (100, 470). Oficina (860, 470). Mesa do diretor (480, 250).
- Chão onde se anda: (16, 14, 928, 500). A amurada fica em volta dele.
- Sprites: `boia` (enfeite, 24 × 24), `mastro` (enfeite, base 32 de largura, em 480, 330), `seta_inclina_esquerda` e `seta_inclina_direita` (placas de 48 × 32 que acendem no aviso), `bote_salva_vidas` (enfeite, 64 × 32).
- Uma versão do fundo levemente puxada para cada lado não é necessária: o jogo inclina só os objetos.

### 2. `gincana` — Gincana na lama

Uma gincana ao ar livre, num campo de terra e grama. Programas: esporte e novela.

- Estúdios: 1 em (24, 14) e 2 em (648, 14).
- Depósito: (392, 372, 176, 140). Camarim (90, 470). Oficina (870, 470). Mesa do diretor (480, 330).
- Poça de lama no meio: (360, 210, 240, 70), desenhada no fundo.
- Sprites: `tanque` (pia de lavar ao ar livre, 48 × 40, dois deles em 230, 430 e 730, 430), `tanque_lavando` (com espuma), `lama` (mancha de 20 × 12 para pôr por cima de um objeto sujo), `respingo` (efeito de 24 × 16).

### 3. `avenida` — Externa na avenida

Uma gravação externa na rua. Programas: jornal e novela. Calçada embaixo com o bastidor, avenida de duas mãos no meio, calçada em cima com os estúdios.

- Estúdios: 1 em (24, 14) e 2 em (648, 14).
- Avenida: de y = 250 a y = 350, a tela toda de largura. Mão de cima (250 a 300) vai para a direita, mão de baixo (300 a 350) para a esquerda.
- Passarela de pedestres por cima da avenida, na ponta direita: (860, 236, 72, 128). Ela é segura e os carros passam por baixo; desenhe-a como sprite separado (`passarela`), para ficar por cima dos carros.
- Calçada de cima: de y = 200 a 250. Calçada de baixo: de y = 350 em diante, com o bastidor.
- Depósito: (392, 368, 176, 140). Arara (50, 480), camarim (130, 480). Oficina (860, 480). Mesa do diretor (250, 420).
- Entre os dois estúdios, na calçada de cima, ficam as quatro caixas (380, 200), (440, 200), (520, 200) e (580, 200): desenhe ali uma calçada larga, de y = 120 a 250, e não parede.
- Sprites: `carro_direita` e `carro_esquerda` (96 × 44, de cores diferentes: faça 3 cores de cada), `onibus_direita` e `onibus_esquerda` (160 × 48), `passarela`, `seta_carro` (aviso na calçada, 32 × 16, uma para cada sentido), `estrelinhas_tonto` (efeito em cima da cabeça, 24 × 12).

### 4. `estacao` — Estação espacial

Quatro módulos de uma estação espacial, com o espaço e as estrelas entre eles. Não há corredor ligando os módulos: só portais.

- Módulo A, em cima à esquerda (0, 0, 470, 260): estúdio 1 em (24, 14).
- Módulo B, em cima à direita (490, 0, 470, 260): estúdio 2 em (648, 14).
- Módulo C, embaixo à esquerda (0, 280, 470, 260): depósito (20, 300, 280, 200).
- Módulo D, embaixo à direita (490, 280, 470, 260): camarim (600, 470), oficina (880, 470), mesa do diretor (740, 380).
- Portais: dois por módulo, 40 × 48, em A (360, 210) e (60, 210); B (560, 210) e (880, 210); C (360, 310) e (380, 470); D (520, 310) e (520, 470).
- Sprites: `portal_apagado` e `portal_<cor>` para 4 cores (azul, laranja, verde, roxo), cada um 40 × 48; `faisca_portal` (efeito de 32 × 32).
- Programas: jornal e culinária. Caixas da tela (420, 120) e do pé (540, 120), uma em cada módulo de cima. Camarim (720, 480), arara (640, 480), oficina (870, 480), mesa do diretor (760, 370). Depósito (20, 300, 284, 200). O último portal do módulo D fica em (520, 460).

### 5. `circo` — Circo

Uma lona de circo vista de cima. O picadeiro redondo no meio separa o bastidor (embaixo) da plataforma dos estúdios (em cima). Em volta, a arquibancada: dá para andar por ela, mas é um caminho longo.

- Estúdios: 1 em (24, 14) e 2 em (648, 14).
- Programas: esporte e culinária.
- Picadeiro: círculo com centro (480, 277) e raio 108, onde ninguém pisa.
- Grade da arquibancada de (90, 300) a (372, 324) e de (588, 300) a (870, 324); os corredores das pontas (x 8 a 90 e 870 a 944) ficam livres.
- Depósito: (392, 388, 176, 140). Camarim (130, 480). Oficina (830, 480). Mesa do diretor (320, 470). Caixas do pano (150, 370) e da haste (810, 370).
- Canhões no bastidor, ocupando (222, 372, 56, 48) e (682, 372, 56, 48); redes de pouso centradas em (250, 262) e (710, 262).
- Dois escorregadores da plataforma ao bastidor: de (320, 258) a (320, 352) e de (640, 258) a (640, 352).
- Sprites: `canhao` (56 × 48, apontando para cima) e `canhao_disparo` (com fumaça), `rede` (64 × 32), `rede_ocupada`, `escorregador` (pode vir no fundo), `jogador_voando` (silhueta genérica de 24 × 24 para o voo).

### 6. `meia_noite` — Sessão da meia-noite

O bastidor de uma emissora antiga, à noite, durante um filme de terror ao vivo. Desenhe o fundo **iluminado normalmente**: o jogo escurece por cima.

- Estúdios: 1 em (336, 14) e 2 em (336, 316) no meio, com o bastidor em volta.
- Programas: novela e reino. O painel da partida fica no canto de cima à esquerda (5, 4, 186, 110): não ponha nada importante ali.
- Depósito: (14, 150, 200, 236). Arara (760, 200), camarim (880, 200). Oficina (870, 470). Mesa do diretor (880, 340). Caixas da cúpula (60, 460) e da base do abajur (140, 460). A lanterna começa em (250, 260).
- Lâmpadas fixas: (114, 130) e (880, 140).
- Sprites: `lanterna` (objeto que se carrega, 16 × 16), `lampada_fixa` (luminária pendurada, 24 × 32), `teia` e `vela` (enfeites), `cone_de_luz` não precisa: o jogo desenha.

### 8. `chamas` — Cozinha em chamas

O bastidor da cozinha de um programa de culinária, com fios velhos pelas paredes.

- Estúdios: 1 em (24, 14) e 2 em (648, 14).
- Depósito: (392, 372, 176, 140). Arara (50, 470), camarim (130, 470). Oficina (870, 470). Mesa do diretor (480, 320). Caixas da cúpula (40, 300) e da base do abajur (40, 380).
- Tomadas velhas em (220, 290), (740, 290), (300, 460) e (660, 460).
- O extintor começa em (330, 330). Não ponha extintor de enfeite no bastidor: o de verdade é o objeto.
- Sprites: `tomada` (24 × 16), `extintor` (objeto, 16 × 24), `fogo` (chama de 24 × 28, em 3 quadros para tremer), `fumaca` e `espuma` (efeitos de 16 × 16).

### 9. `cobertura` — Cobertura com ventania

O terraço no alto de um prédio, com o céu e outros prédios em volta. Não há parede em volta do terraço: a borda é o fim do chão.

- Estúdios: 1 em (24, 14) e 2 em (648, 14).
- Terraço (o chão): de (20, 14) a (940, 500).
- Depósito: (392, 348, 176, 140). Camarim (130, 450). Oficina (850, 450). Mesa do diretor (480, 290). Caixas da tela (60, 290), do pano (60, 370), do pé (900, 290) e da haste (900, 370).
- Programas: telejornal e esporte. O painel fica no alto, ao centro.
- Sprites: `seta_vento_esquerda` e `seta_vento_direita` (placas de 48 × 32), `folhas` (efeito de 16 × 16), `biruta` (enfeite que mostra o vento, 24 × 40).

### 7. O bairro novo da cidade

A tela da cidade (`referencia_cidade.png`) não tem mais lugar. Desenhe uma segunda tela de 960 × 540, **a ilha do porto**, ligada à primeira por uma ponte que sai pela borda esquerda. Ruas no mesmo estilo, com 6 paradas numeradas 12 a 17, e um prédio para cada fase acima (navio no cais, campo de gincana, avenida com prédios, base espacial com antena, lona de circo, cinema antigo). Entregue `chao_porto.png`, os prédios separados e as placas `placa_fase_12` a `placa_fase_17` no formato das placas atuais (48 × 66), mais um `porto.json` com o pé de cada placa, de cada prédio e o ponto de cada parada.

## Como entregar

Uma pasta por mapa, `arte/fases_novas/<mapa>/`, com `fundo.png`, `sprites/`, `referencia.png` e um `LEIA.md` curto listando cada sprite, tamanho e posição. Se mudar uma posição por motivo de arte, escreva no `LEIA.md` qual e por quê: o código acompanha.

Comece pelo `navio` e mande quando ele estiver pronto: a programação dele já está em andamento.
