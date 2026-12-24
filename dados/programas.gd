extends RefCounted
## Os programas de TV. "objetos" usa os ids de objetos.gd, um para cada marca do palco.
## "fixos" é opcional: a marca de cada objeto que não é sorteado. A bancada só cabe no meio.
## "moveis" é opcional: marca -> o móvel que ela recebe antes do objeto, que encaixa em cima dele. Nessas
## marcas, nada mais encaixa.
## "vezes_o_preparo" é opcional: quanto cresce a preparação da partida quando este programa a abre.
## O estúdio de cada programa depende da fase e está em fases.gd.
## "no_lugar" é opcional: objeto que a equipe produz -> o que ele substitui nos mapas com a receita dele.
## "grade" é o nome curto da grade, só com as letras da fonte de pixels.
## "arte" é o nome do programa em arte/layout.json. Com "cenario", os desenhos do fundo e do piso são estes. "figurino" usa os ids de figurinos.gd.

## "camera" é opcional: o ritmo próprio da câmera neste programa. Velocidade em pixels por
## segundo e, em segundos, o mínimo e o máximo parada em cada marca. Sem ele, valem os ajustes.
## "chefao" é opcional: o programa de uma fase de chefão, em que cada marca tem um cliente que faz pedidos.
## "reviravolta" é opcional: em que parte do bloco, de 0 a 1, dois objetos trocam de marca.
## "troca_de_roupa" é opcional: no meio do bloco o programa pede outro figurino. "quando" é a parte
## do bloco, de 0 a 1, e "folga" é por quantos segundos o antigo ainda vale. Em um bloco curto, o
## pedido vem antes, para restarem pelo menos "sobra" segundos em que só o novo vale.

const Layout: GDScript = preload("res://dados/layout.gd")
const TODOS: Dictionary[int, Dictionary] = {
	1: { "nome": "Culinária", "grade": "COZINHA", "arte": "cozinha", "objetos": [201, 202, 203], "fixos": { 1: 201, 2: 202, 3: 203 },
			"moveis": { 1: 1, 2: 2, 3: 3 }, "vezes_o_preparo": 2.0, "figurino": 1 },
	2: { "nome": "Telejornal", "grade": "JORNAL", "arte": "jornal", "objetos": [4, 5, 6], "fixos": { 2: 4 }, "figurino": 2 },
	3: { "nome": "Esporte", "grade": "ESPORTE", "arte": "esporte", "objetos": [7, 8, 9], "figurino": 3,
			"camera": { "velocidade": 125.0, "parada_minima": 3.5, "parada_maxima": 5.5 } },
	4: { "nome": "Novela", "grade": "NOVELA", "arte": "novela", "objetos": [10, 11, 12], "figurino": 4,
			"reviravolta": 0.5 },
	5: { "nome": "Show", "grade": "SHOW", "arte": "show", "objetos": [13, 14, 15], "figurino": 5, "no_lugar": { 16: 14 },
			"troca_de_roupa": { "figurino": 6, "quando": 0.5, "folga": 12.0, "sobra": 3.0 } },
	6: { "nome": "Reino", "grade": "REINO", "arte": "reino", "objetos": [301, 302, 303], "fixos": { 1: 301, 2: 302, 3: 303 },
			"moveis": { 1: 21, 2: 22, 3: 23 }, "vezes_o_preparo": 2.0, "figurino": 7,
			"cenario": { "painel": "res://arte/medieval/estudio/painel_tochas_apagadas.png", "piso": "res://arte/medieval/estudio/piso.png" } },
	# O chefão: "objetos" só dá o encaixe de cada móvel. O que vai em cima é o pedido do cliente (tv/pedidos.gd).
	7: { "nome": "Cafeteria", "grade": "CAFE", "arte": "cafeteria", "objetos": [401, 402, 403], "fixos": { 1: 401, 2: 402, 3: 403 },
			"moveis": { 1: 41, 2: 42, 3: 43 }, "figurino": 8, "chefao": true,
			"cenario": { "painel": "res://arte/cafeteria/estudio/painel.png", "piso": "res://arte/cafeteria/estudio/piso.png" } },
}


## O desenho do fundo do programa. "parte" é "painel" ou "piso".
static func sprite(programa: int, parte: String) -> String:
	if TODOS[programa].has("cenario"):
		return TODOS[programa]["cenario"][parte]
	return Layout.sprite_do_programa(TODOS[programa]["arte"], parte)


## Quantos segundos antes do fim do bloco o programa pede a outra roupa.
static func falta_na_troca(programa: int, segundos_do_bloco: float) -> float:
	var troca: Dictionary = TODOS[programa]["troca_de_roupa"]
	return maxf(segundos_do_bloco * (1.0 - troca["quando"]), troca["folga"] + troca["sobra"])


## Quantas partes a montagem tem: um objeto por marca e, na cozinha e no reino, também um móvel.
static func partes(programa: int) -> int:
	return TODOS[programa]["objetos"].size() + TODOS[programa].get("moveis", {}).size()
