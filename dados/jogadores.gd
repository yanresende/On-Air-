extends RefCounted
## A aparência de cada vaga da sala. O nome é como o jogo chama o jogador na tela, e "sprite" é
## o começo do nome dos arquivos em arte/sprites/personagens.

const TODOS: Array[Dictionary] = [
	{ "nome": "Vermelho", "cor": Color("#ff5a5a"), "sprite": "jogador1_vermelho" },
	{ "nome": "Azul", "cor": Color("#5aa5f0"), "sprite": "jogador2_azul" },
	{ "nome": "Amarelo", "cor": Color("#ffc93c"), "sprite": "jogador3_amarelo" },
	{ "nome": "Verde", "cor": Color("#6fd35f"), "sprite": "jogador4_verde" },
]
## Enquanto a vaga de quem acabou de chegar não é conhecida.
const SEM_VAGA: Dictionary = { "nome": "Outro jogador", "cor": Color(0.7, 0.7, 0.7), "sprite": "jogador1_vermelho" }


## "vaga" começa em zero, ou é negativa se não se sabe.
static func da_vaga(vaga: int) -> Dictionary:
	return TODOS[vaga] if vaga >= 0 and vaga < TODOS.size() else SEM_VAGA
