extends RefCounted
## Os programas de TV. "objetos" usa os ids de objetos.gd, um para cada marca do palco.
## "fixos" é opcional: a marca de cada objeto que não é sorteado. A bancada só cabe no meio.
## "estudio" é onde o programa acontece. Programas seguidos precisam de estúdios diferentes.
## "grade" é o nome curto da grade, só com as letras da fonte de pixels.
## "arte" é o nome do programa em arte/layout.json. "figurino" usa os ids de figurinos.gd.

const TODOS: Dictionary[int, Dictionary] = {
	1: { "nome": "Culinária", "grade": "COZINHA", "arte": "cozinha", "estudio": 2, "objetos": [1, 2, 3], "figurino": 1 },
	2: { "nome": "Telejornal", "grade": "JORNAL", "arte": "jornal", "estudio": 1, "objetos": [4, 5, 6], "fixos": { 2: 4 }, "figurino": 2 },
}


## O estúdio de um programa, ou zero se não há programa.
static func estudio_de(programa: int) -> int:
	return TODOS[programa]["estudio"] if TODOS.has(programa) else 0
