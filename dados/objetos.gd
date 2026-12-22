extends RefCounted
## Os objetos do protótipo. O número é o id do objeto na partida.
## "forma" diz ao visual como desenhar no mapa atual. "sprite" é a arte do mapa novo.

const TODOS: Dictionary[int, Dictionary] = {
	# Culinária
	1: { "nome": "Fogão", "forma": "fogao",
			"sprite": "res://arte/sprites/cenario/fogao.png", "grande": true },
	2: { "nome": "Panela", "forma": "panela",
			"sprite": "res://visual/provisorio/panela.png", "grande": false },
	3: { "nome": "Bolo", "forma": "bolo",
			"sprite": "res://visual/provisorio/bolo.png", "grande": false },
	# Telejornal
	4: { "nome": "Bancada", "forma": "bancada",
			"sprite": "res://arte/sprites/cenario/bancada_jornal.png", "grande": true },
	5: { "nome": "Microfone", "forma": "microfone",
			"sprite": "res://arte/sprites/cenario/microfone.png", "grande": false },
	6: { "nome": "Mapa do tempo", "forma": "mapa",
			"sprite": "res://arte/sprites/cenario/mapa_tempo.png", "grande": false },
}
