# Arte final da D8

Resposta ao `arte/PEDIDO_D8.md`. Os nomes e tamanhos são os do pedido.

- **Cidade:** o chão tem as 11 ruas, com as paradas nos pontos pedidos. As posições de placas, prédios e enfeites estão em `cidade.json`. `referencia_cidade.png` mostra tudo montado.
- **`cidade.json` > `objetos`** substitui a lista `fase4_liberada` de `arte/mundo/mundo.json`. Tirei e movi enfeites que ficariam em cima das ruas, das placas e dos prédios novos. Com ela, as ruas coladas e as áreas `limpa` de `dados/mundo.gd` deixam de ser necessárias.
- **Há um chão só.** A fase 4 fechada usa barreira, cones e guindaste por cima, como as outras.
- **Placas 6 e 11** andaram alguns pixels para sair de cima da calçada. As outras estão no lugar de hoje.
- **Portões e placas do castelo:** trevo no verde, coroa no vermelho.
- **Ícone:** `icone.png` foi desenhado em uma grade de 64 e ampliado 4 vezes, para manter a cara de pixel art.
- **Música:** `visual/sons/musica.ogg` e `visual/sons/musica_pressa.ogg`. Os `.wav` antigos deixam de ser usados.

Não refeitos, porque já combinam: `castelo_muros`, `disco`, `atalho_esquerdo_fechado`, `atalho_direito_aberto`, `rampa_esquerda_recolhida` e `rampa_direita_recolhida`. Continue usando os de `visual/provisorio/`.
