extends RefCounted
## Os objetos do protótipo. O número é o id do objeto na partida.
## "forma" diz ao visual como desenhar.

const TODOS: Dictionary[int, Dictionary] = {
	# Culinária
	1: { "nome": "Fogão", "forma": "fogao", "grande": true },
	2: { "nome": "Panela", "forma": "panela", "grande": false },
	3: { "nome": "Bolo", "forma": "bolo", "grande": false },
	# Telejornal
	4: { "nome": "Bancada", "forma": "bancada", "grande": true },
	5: { "nome": "Microfone", "forma": "microfone", "grande": false },
	6: { "nome": "Mapa do tempo", "forma": "mapa", "grande": false },
}
