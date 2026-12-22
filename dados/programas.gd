extends RefCounted
## Os programas de TV. "objetos" usa os ids de objetos.gd, um para cada marca do palco.
## "fixos" é opcional: a marca de cada objeto que não é sorteado. A bancada só cabe no meio.
## "arte" é o nome do programa em arte/layout.json. "figurino" usa os ids de figurinos.gd.

const TODOS: Dictionary[int, Dictionary] = {
	1: { "nome": "Culinária", "arte": "cozinha", "objetos": [1, 2, 3], "figurino": 1 },
	2: { "nome": "Telejornal", "arte": "jornal", "objetos": [4, 5, 6], "fixos": { 2: 4 }, "figurino": 2 },
}
