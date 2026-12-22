extends RefCounted
## A cor de cada vaga da sala. O nome é como o jogo chama o jogador na tela.

const TODOS: Array[Dictionary] = [
	{ "nome": "Laranja", "cor": Color(1.0, 0.55, 0.15) },
	{ "nome": "Azul", "cor": Color(0.2, 0.85, 0.9) },
	{ "nome": "Rosa", "cor": Color(1.0, 0.4, 0.75) },
	{ "nome": "Verde", "cor": Color(0.65, 0.95, 0.25) },
]
## Enquanto a vaga de quem acabou de chegar não é conhecida.
const SEM_VAGA: Dictionary = { "nome": "Outro jogador", "cor": Color(0.7, 0.7, 0.7) }


## "vaga" começa em zero, ou é negativa se não se sabe.
static func da_vaga(vaga: int) -> Dictionary:
	return TODOS[vaga] if vaga >= 0 and vaga < TODOS.size() else SEM_VAGA
