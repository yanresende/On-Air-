extends RefCounted
## As roupas do apresentador, na ordem em que o camarim troca.
## "sprite" é o apresentador vestido, e "icone", a roupa no painel do topo.

const TODOS: Dictionary[int, Dictionary] = {
	1: { "nome": "Avental", "sprite": "res://arte/sprites/personagens/chef.png", "icone": "res://arte/partida/icones/roupa_avental.png" },
	2: { "nome": "Terno", "sprite": "res://arte/sprites/personagens/ancora_a.png", "icone": "res://arte/partida/icones/roupa_terno.png" },
	3: { "nome": "Uniforme", "sprite": "res://arte/sprites/personagens/atacante_amarelo.png", "icone": "res://arte/partida/icones/roupa_uniforme.png" },
	4: { "nome": "Vestido", "sprite": "res://arte/sprites/personagens/atriz.png", "icone": "res://arte/partida/icones/roupa_gala.png" },
	5: { "nome": "Cantora", "sprite": "res://arte/sprites/personagens/cantora.png", "icone": "res://arte/partida/icones/roupa_show.png" },
	6: { "nome": "Tecladista", "sprite": "res://arte/sprites/personagens/tecladista.png", "icone": "res://arte/final/icone_tecladista.png" },
	7: { "nome": "Manto", "sprite": "res://arte/medieval/personagens/rei.png", "icone": "res://arte/medieval/icones/roupa_manto.png" },
	8: { "nome": "Avental da barista", "sprite": "res://arte/cafeteria/personagens/barista.png", "icone": "res://arte/cafeteria/icones/roupa_barista.png" },
}
