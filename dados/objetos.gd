extends RefCounted
## Os objetos dos programas. O número é o id do objeto na partida.
## "pecas" é opcional: nas fases que pedem isso, o objeto não vem pronto, e a equipe monta essas peças
## na bancada da oficina.
## "gasta" é opcional: o que acontece depois que a câmera mostra o objeto, nas fases que pedem isso.
## "aviso" aparece no palco na hora, e "estado", ao lado do nome. "some" quer dizer que ele volta a
## ser peças no depósito; sem isso, basta recarregar na oficina. "volta" é o mínimo de segundos até
## a câmera chegar de novo àquela marca: o tempo de repor.
## O id de uma peça é o do objeto com mais um algarismo.

const TODOS: Dictionary[int, Dictionary] = {
	# Culinária
	1: { "nome": "Fogão", "sprite": "res://visual/provisorio/fogao.png", "icone": "res://arte/partida/icones/fogao.png", "grande": true },
	2: { "nome": "Panela", "sprite": "res://visual/provisorio/panela.png", "icone": "res://arte/partida/icones/panela.png", "grande": false, "pecas": [21, 22],
			"gasta": { "aviso": "A panela esvaziou!", "estado": "vazia", "volta": 12.0 } },
	3: { "nome": "Bolo", "sprite": "res://visual/provisorio/bolo.png", "icone": "res://arte/partida/icones/bolo.png", "grande": false, "pecas": [31, 32],
			"gasta": { "aviso": "Comeram o bolo!", "some": true, "volta": 18.0 } },
	# Telejornal
	4: { "nome": "Bancada", "sprite": "res://arte/sprites/cenario/bancada_jornal.png", "icone": "res://arte/partida/icones/bancada_jornal.png", "grande": true },
	5: { "nome": "Microfone", "sprite": "res://arte/sprites/cenario/microfone.png", "icone": "res://arte/partida/icones/microfone.png", "grande": false, "pecas": [51, 52],
			"gasta": { "aviso": "Acabou a pilha!", "estado": "sem pilha", "volta": 12.0 } },
	6: { "nome": "Mapa do tempo", "sprite": "res://arte/sprites/cenario/mapa_tempo.png", "icone": "res://arte/partida/icones/mapa_tempo.png", "grande": false, "pecas": [61, 62],
			"gasta": { "aviso": "A tela apagou!", "estado": "apagado", "volta": 12.0 } },
	# Esporte
	7: { "nome": "Gol", "sprite": "res://arte/sprites/cenario/gol.png", "icone": "res://arte/partida/icones/gol.png", "grande": true, "pecas": [71, 72] },
	8: { "nome": "Bandeirinha", "sprite": "res://arte/sprites/cenario/bandeirinha.png", "icone": "res://arte/partida/icones/bandeirinha.png", "grande": false,
			"gasta": { "aviso": "A bandeirinha rasgou!", "estado": "rasgada", "volta": 12.0 } },
	9: { "nome": "Bola", "sprite": "res://arte/sprites/cenario/bola.png", "icone": "res://arte/partida/icones/bola.png", "grande": false,
			"gasta": { "aviso": "A bola murchou!", "estado": "murcha", "volta": 12.0 } },
	# Novela
	10: { "nome": "Sofá", "sprite": "res://arte/sprites/cenario/sofa.png", "icone": "res://arte/partida/icones/sofa.png", "grande": true },
	11: { "nome": "Abajur", "sprite": "res://arte/sprites/cenario/abajur.png", "icone": "res://arte/partida/icones/abajur.png", "grande": false, "pecas": [111, 112],
			"gasta": { "aviso": "A lâmpada queimou!", "estado": "queimado", "volta": 12.0 } },
	12: { "nome": "Mesinha", "sprite": "res://arte/sprites/cenario/mesinha.png", "icone": "res://visual/provisorio/icone_mesinha.png", "grande": false, "pecas": [121, 122],
			"gasta": { "aviso": "O pé da mesinha soltou!", "estado": "bamba", "volta": 12.0 } },
	# Show
	13: { "nome": "Bateria", "sprite": "res://arte/sprites/cenario/bateria.png", "icone": "res://arte/partida/icones/bateria.png", "grande": true, "pecas": [131, 132] },
	14: { "nome": "Teclado", "sprite": "res://arte/sprites/cenario/teclado.png", "icone": "res://arte/partida/icones/teclado.png", "grande": false,
			"gasta": { "aviso": "Acabou a pilha!", "estado": "sem pilha", "volta": 12.0 } },
	15: { "nome": "Caixa de som", "sprite": "res://arte/sprites/cenario/caixa_som.png", "icone": "res://arte/partida/icones/caixa_som.png", "grande": false, "pecas": [151, 152],
			"gasta": { "aviso": "A caixa de som pifou!", "estado": "pifada", "volta": 12.0 } },
	# Peças
	21: { "nome": "Panela vazia", "sprite": "res://visual/provisorio/panela_vazia.png", "grande": false },
	22: { "nome": "Molho da panela", "sprite": "res://visual/provisorio/molho.png", "grande": false },
	31: { "nome": "Massa do bolo", "sprite": "res://visual/provisorio/massa.png", "grande": false },
	32: { "nome": "Cobertura do bolo", "sprite": "res://visual/provisorio/cobertura.png", "grande": false },
	51: { "nome": "Pedestal do microfone", "sprite": "res://visual/provisorio/pedestal.png", "grande": false },
	52: { "nome": "Cabeça do microfone", "sprite": "res://visual/provisorio/cabeca.png", "grande": false },
	61: { "nome": "Painel do mapa", "sprite": "res://visual/provisorio/painel.png", "grande": false },
	62: { "nome": "Desenhos do mapa", "sprite": "res://visual/provisorio/desenhos.png", "grande": false },
	71: { "nome": "Traves do gol", "sprite": "res://visual/provisorio/traves.png", "grande": false },
	72: { "nome": "Rede do gol", "sprite": "res://visual/provisorio/rede.png", "grande": false },
	111: { "nome": "Pé do abajur", "sprite": "res://visual/provisorio/pe.png", "grande": false },
	112: { "nome": "Cúpula do abajur", "sprite": "res://visual/provisorio/cupula.png", "grande": false },
	121: { "nome": "Tampo da mesinha", "sprite": "res://visual/provisorio/tampo.png", "grande": false },
	122: { "nome": "Pés da mesinha", "sprite": "res://visual/provisorio/pes.png", "grande": false },
	131: { "nome": "Tambores da bateria", "sprite": "res://visual/provisorio/tambores.png", "grande": false },
	132: { "nome": "Pratos da bateria", "sprite": "res://visual/provisorio/pratos.png", "grande": false },
	151: { "nome": "Caixa vazia", "sprite": "res://visual/provisorio/caixa_vazia.png", "grande": false },
	152: { "nome": "Alto-falantes", "sprite": "res://visual/provisorio/alto_falantes.png", "grande": false },
}


## Objeto -> as peças dele, só para os que se montam.
static func receitas() -> Dictionary[int, Array]:
	var lista: Dictionary[int, Array] = {}
	for id: int in TODOS:
		if TODOS[id].has("pecas"):
			lista[id] = TODOS[id]["pecas"]
	return lista
