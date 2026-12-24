extends RefCounted
## A cidade em que a equipe dirige entre as partidas. As medidas são em pixels da tela de 960 x 540.

## Onde cada fase de fases.gd fica. "parada" é o ponto da rua em que a van entra na fase.
const LUGARES: Dictionary[int, Dictionary] = {
	1: { "nome": "Emissora", "parada": Vector2(198, 413) },
	2: { "nome": "Estádio", "parada": Vector2(228, 236) },
	3: { "nome": "Casarão", "parada": Vector2(667, 236) },
	4: { "nome": "Teatro", "parada": Vector2(810, 413) },
	5: { "nome": "Praia", "parada": Vector2(735, 495) },
	6: { "nome": "Metrô", "parada": Vector2(885, 236) },
	7: { "nome": "Estrada", "parada": Vector2(75, 236) },
	8: { "nome": "Castelo", "parada": Vector2(422, 110) },
	9: { "nome": "Palco giratório", "parada": Vector2(842, 110) },
	10: { "nome": "Lago gelado", "parada": Vector2(500, 338) },
	11: { "nome": "Central de TV", "parada": Vector2(250, 484) },
	# O chefão: um ramal da rua da Emissora, ao lado do da 11, desenhado por cima do chão.
	101: { "nome": "Cafeteria", "parada": Vector2(345, 484) },
}
## As ruas são retas entre dois pontos. "fase" é a que precisa estar aberta para a rua ser liberada;
## até lá, há uma obra perto do começo ("de").
const RUAS: Array[Dictionary] = [
	{ "de": Vector2(198, 413), "ate": Vector2(422, 413) },
	{ "de": Vector2(422, 413), "ate": Vector2(422, 236) },
	{ "de": Vector2(422, 236), "ate": Vector2(228, 236), "fase": 2 },
	{ "de": Vector2(422, 236), "ate": Vector2(667, 236), "fase": 3 },
	{ "de": Vector2(422, 413), "ate": Vector2(810, 413), "fase": 4 },
	{ "de": Vector2(735, 413), "ate": Vector2(735, 495), "fase": 5 },
	{ "de": Vector2(667, 236), "ate": Vector2(765, 236), "fase": 3 },
	{ "de": Vector2(765, 236), "ate": Vector2(885, 236), "fase": 6 },
	{ "de": Vector2(228, 236), "ate": Vector2(170, 236), "fase": 2 },
	{ "de": Vector2(170, 236), "ate": Vector2(75, 236), "fase": 7 },
	{ "de": Vector2(422, 236), "ate": Vector2(422, 215) },
	{ "de": Vector2(422, 215), "ate": Vector2(422, 110), "fase": 8 },
	{ "de": Vector2(842, 236), "ate": Vector2(842, 205), "fase": 6 },
	{ "de": Vector2(842, 205), "ate": Vector2(842, 110), "fase": 9 },
	{ "de": Vector2(500, 236), "ate": Vector2(500, 266), "fase": 3 },
	{ "de": Vector2(500, 266), "ate": Vector2(500, 338), "fase": 10 },
	{ "de": Vector2(250, 413), "ate": Vector2(250, 484), "fase": 11 },
	{ "de": Vector2(345, 413), "ate": Vector2(345, 484), "fase": 101 },
]
## Do começo da rua até a obra, e até onde a van chega antes dela.
const DISTANCIA_DA_OBRA: float = 62.0
const ANTES_DA_OBRA: float = 6.0
