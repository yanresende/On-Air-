extends RefCounted
## Os objetos dos programas. O número é o id do objeto na partida.

const TODOS: Dictionary[int, Dictionary] = {
	# Culinária
	1: { "nome": "Fogão", "sprite": "res://visual/provisorio/fogao.png", "grande": true },
	2: { "nome": "Panela", "sprite": "res://visual/provisorio/panela.png", "grande": false },
	3: { "nome": "Bolo", "sprite": "res://visual/provisorio/bolo.png", "grande": false },
	# Telejornal
	4: { "nome": "Bancada", "sprite": "res://arte/sprites/cenario/bancada_jornal.png", "grande": true },
	5: { "nome": "Microfone", "sprite": "res://arte/sprites/cenario/microfone.png", "grande": false },
	6: { "nome": "Mapa do tempo", "sprite": "res://arte/sprites/cenario/mapa_tempo.png", "grande": false },
	# Esporte
	7: { "nome": "Gol", "sprite": "res://arte/sprites/cenario/gol.png", "grande": true },
	8: { "nome": "Bandeirinha", "sprite": "res://arte/sprites/cenario/bandeirinha.png", "grande": false },
	9: { "nome": "Bola", "sprite": "res://arte/sprites/cenario/bola.png", "grande": false },
	# Novela
	10: { "nome": "Sofá", "sprite": "res://arte/sprites/cenario/sofa.png", "grande": true },
	11: { "nome": "Abajur", "sprite": "res://arte/sprites/cenario/abajur.png", "grande": false },
	12: { "nome": "Mesinha", "sprite": "res://arte/sprites/cenario/mesinha.png", "grande": false },
	# Show
	13: { "nome": "Bateria", "sprite": "res://arte/sprites/cenario/bateria.png", "grande": true },
	14: { "nome": "Teclado", "sprite": "res://arte/sprites/cenario/teclado.png", "grande": false },
	15: { "nome": "Caixa de som", "sprite": "res://arte/sprites/cenario/caixa_som.png", "grande": false },
}
