extends RefCounted
## Os objetos dos programas. O número é o id do objeto na partida.
## "pecas" é opcional: nas fases que pedem isso, o objeto não vem pronto, e a equipe monta essas peças
## na bancada da oficina.
## "gasta" é opcional: o que acontece depois que a câmera mostra o objeto, nas fases que pedem isso.
## "aviso" aparece no palco na hora, e "estado", ao lado do nome. "some" quer dizer que ele volta
## ao depósito, em peças se for o caso; sem isso, basta recarregar na oficina. "volta" é o mínimo de segundos até
## a câmera chegar de novo àquela marca: o tempo de repor.
## "barra" é opcional: um objeto que não é grande, mas em que as pessoas também esbarram.
## O id de uma peça é o do objeto com mais um algarismo.

const Moveis: GDScript = preload("res://dados/moveis.gd")
const Producao: GDScript = preload("res://dados/producao.gd")

## Os da cozinha e do reino vêm de moveis.gd, e os ingredientes, de producao.gd.
static var TODOS: Dictionary[int, Dictionary] = _com_copias(Moveis.todos().merged(Producao.itens()).merged({
	# Telejornal
	4: { "nome": "Bancada", "sprite": "res://arte/sprites/cenario/bancada_jornal.png", "icone": "res://arte/partida/icones/bancada_jornal.png", "grande": true },
	5: { "nome": "Microfone", "sprite": "res://arte/sprites/cenario/microfone.png", "icone": "res://arte/partida/icones/microfone.png", "grande": false, "pecas": [51, 52],
			"gasta": { "aviso": "Acabou a pilha!", "estado": "sem pilha", "volta": 12.0 } },
	6: { "nome": "Mapa do tempo", "sprite": "res://arte/sprites/cenario/mapa_tempo.png", "icone": "res://arte/partida/icones/mapa_tempo.png", "grande": false, "barra": true, "pecas": [61, 62],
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
	12: { "nome": "Mesinha", "sprite": "res://arte/sprites/cenario/mesinha.png", "icone": "res://arte/final/icone_mesinha.png", "grande": false, "barra": true, "pecas": [121, 122],
			"gasta": { "aviso": "O pé da mesinha soltou!", "estado": "bamba", "volta": 12.0 } },
	# Show
	13: { "nome": "Bateria", "sprite": "res://arte/sprites/cenario/bateria.png", "icone": "res://arte/partida/icones/bateria.png", "grande": true, "pecas": [131, 132] },
	14: { "nome": "Teclado", "sprite": "res://arte/sprites/cenario/teclado.png", "icone": "res://arte/partida/icones/teclado.png", "grande": false, "barra": true,
			"gasta": { "aviso": "Acabou a pilha!", "estado": "sem pilha", "volta": 12.0 } },
	15: { "nome": "Caixa de som", "sprite": "res://arte/sprites/cenario/caixa_som.png", "icone": "res://arte/partida/icones/caixa_som.png", "grande": false, "barra": true, "pecas": [151, 152],
			"gasta": { "aviso": "A caixa de som pifou!", "estado": "pifada", "volta": 12.0 } },
	16: { "nome": "Microfone do show", "sprite": "res://arte/producao/prontos/microfone.png", "icone": "res://arte/partida/icones/microfone.png", "grande": false,
			"gasta": { "aviso": "Acabou a pilha!", "estado": "sem pilha", "volta": 12.0 } },
	# Peças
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
	131: { "nome": "Tambores da bateria", "sprite": "res://arte/final/tambores.png", "grande": false },
	132: { "nome": "Pratos da bateria", "sprite": "res://arte/final/pratos.png", "grande": false },
	151: { "nome": "Caixa vazia", "sprite": "res://arte/final/caixa_vazia.png", "grande": false },
	152: { "nome": "Alto-falantes", "sprite": "res://arte/final/alto_falantes.png", "grande": false },
	# Não é de programa nenhum: ilumina o escuro na Sessão da meia-noite.
	91: { "nome": "Lanterna", "sprite": "res://visual/provisorio/plantas/sprites/lanterna.png", "grande": false },
	# Apaga o fogo na Cozinha em chamas.
	92: { "nome": "Extintor", "sprite": "res://visual/provisorio/plantas/sprites/extintor.png", "grande": false },
} as Dictionary[int, Dictionary]))


## Objeto -> as peças dele, só para os que se montam.
static func receitas() -> Dictionary[int, Array]:
	var lista: Dictionary[int, Array] = {}
	for id: int in TODOS:
		if TODOS[id].has("pecas"):
			lista[id] = TODOS[id]["pecas"]
	return lista


## Se, solto no chão, ninguém passa por ele. Os pequenos não barram, para o depósito não virar um muro.
static func barra(id: int) -> bool:
	return TODOS[id]["grande"] or TODOS[id].get("barra", false)


## Os outros exemplares de um objeto que se produz são iguais ao primeiro.
static func _com_copias(lista: Dictionary[int, Dictionary]) -> Dictionary[int, Dictionary]:
	var copias: Dictionary[int, Array] = Producao.copias()
	for id: int in copias:
		for copia: int in copias[id]:
			lista[copia] = lista[id]
	return lista
