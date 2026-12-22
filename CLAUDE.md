# Jogo de TV ao vivo (nome provisório)

Co-op online caótico em 2D para PC. A equipe de bastidores troca cenário, figurino e objetos de um programa ao vivo sem ser pega pela câmera.

- **Regras do jogo:** `docs/GDD.md`
- **O que fazer agora:** `TAREFAS.md`
- **Guia visual:** `arte/REFERENCIA_VISUAL.md`

O Yan dirige e testa. Você programa. Responda em português.

## Como trabalhar

1. Faça uma tarefa do `TAREFAS.md` por vez, na ordem. Não adiante a próxima.
2. Antes de programar, diga em poucas linhas o que vai mudar e em quais arquivos.
3. Rode os testes antes de dizer que terminou. Se não conseguiu rodar algo, diga isso.
4. No fim, diga ao Yan exatamente como conferir jogando e espere a aprovação dele.
5. Depois da aprovação, marque a tarefa e faça um commit com o código dela (ex.: `T3: movimento com previsão`).
6. Se o pedido contrariar o GDD, pergunte. Se a regra mudar mesmo, atualize o `docs/GDD.md` no mesmo commit.
7. Nos pontos marcados com **PARE**, não continue sem o Yan pedir.

## Tecnologia

- Godot 4.8, versão padrão (sem .NET). Alternativa se o GodotSteam falhar: 4.7.
- GDScript com tipos em variáveis, parâmetros e retornos.
- ENet da própria Godot no desenvolvimento. Steam pelo GodotSteam (GDExtension) a partir da T7.
- Sem outros plugins sem perguntar antes.
- Sua lembrança da API da Godot pode estar desatualizada. Na dúvida, consulte a documentação da versão 4.8.

## Pastas

```
base/        reaproveitável em qualquer tema
  comandos/  teclado e controle -> ações
  rede/      salas, transporte, envio de ações e estado
  sim/       jogadores, objetos, estações genéricas, relógio
tv/          só deste jogo: câmera, roteiro, audiência, atuação
dados/       programas, objetos, figurinos e estúdios
visual/      cenas, sons, interface e desenhos provisórios
arte/        sprites, medidas e referências do Yan
testes/      testes automáticos
docs/        GDD
```

## Regras de arquitetura

- `base/` nunca usa nada de `tv/`, `dados/` ou `visual/`.
- `sim/` e as regras de `tv/` são classes `RefCounted`, sem `Node`, `Input`, cena ou RPC. Precisam rodar sem abrir o jogo.
- A simulação avança em passos fixos: `passo(delta, acoes)`. Sorteios usam uma semente recebida de fora.
- A simulação avisa o visual por eventos. O visual nunca altera a simulação.
- Números de balanceamento ficam em `dados/`, nunca soltos no código.
- Um programa novo de TV deve ser um arquivo de dados, mais uma regra especial se precisar.

## Regras de rede

- O anfitrião é também um jogador, e o jogo dele decide tudo.
- Os outros enviam **ações** ("quero pegar o objeto 4"), nunca resultados ("peguei o objeto 4").
- O anfitrião valida toda ação: quem mandou, se está perto, se a mão está livre, se o objeto está disponível. Identifique o jogador pelo remetente do RPC, nunca por um id enviado na mensagem.
- Posições vão por canal não confiável. Pegar, soltar, estações e eventos vão por canal confiável.
- O próprio jogador se move na hora e é corrigido se o anfitrião discordar. Os outros aparecem com interpolação.
- Pegar um objeto aparece na hora e é desfeito se o anfitrião recusar.
- O roteiro e a próxima posição da câmera são enviados **só ao diretor**. Não envie a todos para esconder na tela.
- O restante do código não sabe se a conexão é ENet ou Steam. Só `base/rede/` sabe.

## Comandos

Use o caminho do executável da Godot se `godot` não estiver no PATH.

```bash
godot --headless --path . --import                              # após clonar ou criar classes (*)
godot --headless --path . --script res://testes/rodar_testes.gd # testes
godot --path . -- --anfitriao                                   # janela 1
godot --path . -- --entrar=127.0.0.1                            # janela 2
godot --path . -- --entrar=127.0.0.1 --atraso=150 --perda=2     # com rede ruim
godot --headless --path . --export-release Windows "exportado/On Air/OnAir.exe"  # executável (precisa dos modelos de exportação)
```

(*) Na primeira importação depois de clonar, a Godot 4.8 trava ao fechar por causa do GodotSteam. É só importar de novo.

Os testes e as opções depois de `--` são criados nas tarefas T1, T2 e T6. `--atraso` é o tempo de ida e volta em ms. `--perda` é a porcentagem de mensagens não confiáveis descartadas.

`rodar_testes.gd` deve terminar com código 0 se tudo passou e 1 se algo falhou.

## Não faça

- Arte final, animação ou música antes de o protótipo ser aprovado. Use formas coloridas.
- Modo solo, co-op no mesmo PC, busca de partidas, voz ou história sem pedido do Yan.
- Sistemas genéricos "para o futuro" que nenhuma tarefa pede.
- Chaves, senhas ou dados de conta Steam no repositório.
