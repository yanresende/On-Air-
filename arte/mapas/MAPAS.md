# Mapas com desafio próprio

Seis lugares. Em cada um, **uma coisa se mexe** e muda o caminho da equipe. Tudo o mais (estúdios, móveis, câmera, grade) funciona igual aos outros mapas.

| Mapa | O que se mexe | O que a equipe precisa fazer | Dificuldade |
|---|---|---|---|
| Praia | A maré cobre o atalho | Decidir entre esperar e dar a volta pela passarela | 1 |
| Metrô | O trem é a ponte: só dá para cruzar com ele parado | Juntar várias peças para uma mesma parada | 2 |
| Neve | Gelo escorrega e a nevasca tapa a visão | Cruzar o lago ou contornar, e avisar onde está | 2 |
| Estrada | Os caminhões se afastam e as rampas recolhem | Ter gente dos dois lados na hora certa | 3 |
| Palco giratório | A parede do disco gira | Planejar a rota e aproveitar o giro | 3 |
| Castelo | A ponte sobe, mas a catapulta arremessa objetos | Dividir a equipe entre os dois lados | 4 |

## Regras para todos

1. O servidor controla o ciclo e envia o estado e o horário da próxima mudança. Nenhum jogador calcula isso sozinho.
2. Toda mudança tem aviso de 3 a 4 segundos: faixa no topo, som e um sinal no próprio cenário (régua, semáforo, alavanca, luzes do disco).
3. Ninguém fica preso nem perde a partida. Quem estiver na passagem quando ela fecha volta para a margem mais próxima, sem o objeto, em cerca de 1 segundo.
4. Objeto que cair na água, na vala ou na estrada reaparece no depósito depois de 3 segundos.
5. Móvel não pode ser largado em cima de uma passagem.
6. Tempos em variáveis, lidos de `mapas.json`.

## Detalhes por mapa

- **Praia:** a passarela está sempre aberta. O caranguejo pega um objeto pequeno largado na areia e anda devagar com ele. Encostar nele devolve o objeto.
- **Metrô:** quem fica no vagão quando a porta fecha sai na próxima parada, pela mesma porta.
- **Neve:** no gelo, o jogador demora a parar. Dá para contornar o lago pela neve. Na nevasca, cada um vê só perto de si; a interface continua visível.
- **Estrada:** a carroceria de baixo e tudo o que está nela se movem juntos. Trate como um nó só.
- **Palco giratório:** quem está no disco gira junto e continua do mesmo lado da parede. É a forma de trocar de canto. Parede vertical liga cima e baixo; horizontal liga os lados.
- **Castelo:** a alavanca de qualquer um dos lados abaixa a ponte antes da hora, com espera de 10 segundos entre usos. A catapulta lança só objetos pequenos, sempre no alvo. Móvel só passa pela ponte.

## Como fazer

Crie um componente de "passagem" com três estados: aberta, avisando e fechada. Praia, metrô, estrada, palco e castelo usam o mesmo. Neve usa um componente de piso e um de visão.

Ordem sugerida: praia, metrô, estrada, castelo, palco giratório, neve. A praia testa a passagem no caso mais simples, porque sempre existe outro caminho.

**Faça um mapa por vez. Só passe para o próximo depois de o Yan jogar e aprovar.**

## Arquivos

- `referencia/`: cada mapa nos dois momentos.
- `fundos/`: chão e parede, sem estúdio, móveis nem jogadores. Na estrada, os fundos já trazem os caminhões; as peças soltas estão em `sprites/estrada/`. No metrô com trem parado, o trem também já está no fundo. No palco giratório, o disco já está no fundo; a parede é um sprite à parte.
- `sprites/`: o que se mexe e a decoração de cada mapa.
- `mapas.json`: posições, passagens e tempos.

Ainda não há animação: o giro do disco, a descida da ponte e a subida da maré têm só os dois momentos.
