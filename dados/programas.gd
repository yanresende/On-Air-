extends RefCounted
## Os programas de TV. "objetos" usa os ids de objetos.gd, um para cada marca do palco.
## "figurino" usa os ids de figurinos.gd.

const TODOS: Dictionary[int, Dictionary] = {
	1: { "nome": "Culinária", "objetos": [1, 2, 3], "figurino": 1 },
	2: { "nome": "Telejornal", "objetos": [4, 5, 6], "figurino": 2 },
}
