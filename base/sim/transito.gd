extends RefCounted
## Faixas por onde passam veículos, um atrás do outro. Os horários saem de uma semente: quem conduz
## conta a semente e a hora de início, e cada tela calcula os mesmos veículos. Quem um veículo pega
## vai para a calçada mais perto. Não sabe o que é rua nem carro: só faixas, retângulos e horários.

## Quanto tempo de veículos é calculado de uma vez, em segundos.
const HORIZONTE: float = 900.0
## Quanto além da faixa fica a calçada.
const FORA: float = 6.0


class Veiculo:
	var faixa: int
	## A hora em que a frente entra na faixa.
	var entra: float
	var tamanho: Vector2
	var velocidade: float
	## 0 para o comum, 1 para o comprido.
	var tipo: int
	## Um número para variar o desenho.
	var cor: int


## As faixas, de cima para baixo.
var faixas: Array[Rect2] = []
## Para onde cada faixa anda: 1 para a direita, -1 para a esquerda.
var sentidos: Array[float] = []
## Onde ninguém é pego, como uma passarela por cima.
var seguros: Array[Rect2] = []
## Segundos livres entre um veículo e o próximo na mesma faixa: o menor e o maior.
var intervalo: Vector2 = Vector2(2.0, 5.0)
var chance_do_comprido: float = 0.25
## Largura, altura e velocidade de cada tipo.
var comum: Vector3 = Vector3(96, 40, 260)
var comprido: Vector3 = Vector3(160, 44, 170)
## Quantos segundos antes de entrar o veículo é anunciado.
var aviso: float = 1.5
var semente: int = 0
var inicio: float = 0.0
var _veiculos: Array[Veiculo] = []


## Recalcula todos os veículos. Antes disso, não passa nenhum.
func recomecar(nova_semente: int, novo_inicio: float) -> void:
	semente = nova_semente
	inicio = novo_inicio
	_veiculos.clear()
	var sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
	sorteio.seed = semente
	for faixa: int in faixas.size():
		var largura: float = faixas[faixa].size.x
		var hora: float = inicio + sorteio.randf_range(0.0, intervalo.y)
		var anterior: Veiculo = null
		while hora < inicio + HORIZONTE:
			var veiculo: Veiculo = Veiculo.new()
			veiculo.faixa = faixa
			veiculo.tipo = int(sorteio.randf() < chance_do_comprido)
			var medidas: Vector3 = comprido if veiculo.tipo == 1 else comum
			veiculo.tamanho = Vector2(medidas.x, medidas.y)
			veiculo.velocidade = medidas.z
			veiculo.cor = sorteio.randi_range(0, 2)
			if anterior != null:
				# Mais rápido que o da frente, só entra quando não o alcança mais antes de ele sair.
				var sai: float = anterior.entra + (largura + anterior.tamanho.x) / anterior.velocidade
				hora = maxf(hora, sai - largura / veiculo.velocidade + intervalo.x)
			veiculo.entra = hora
			_veiculos.append(veiculo)
			anterior = veiculo
			# O próximo só entra depois que este saiu do começo da faixa, e mais um respiro.
			hora += veiculo.tamanho.x / veiculo.velocidade + sorteio.randf_range(intervalo.x, intervalo.y)


## Onde está o veículo nesta hora. Fora da faixa, o retângulo fica fora dela.
func retangulo(veiculo: Veiculo, tempo: float) -> Rect2:
	var faixa: Rect2 = faixas[veiculo.faixa]
	var andou: float = (tempo - veiculo.entra) * veiculo.velocidade
	var y: float = faixa.get_center().y - veiculo.tamanho.y / 2.0
	if sentidos[veiculo.faixa] > 0.0:
		return Rect2(faixa.position.x + andou - veiculo.tamanho.x, y, veiculo.tamanho.x, veiculo.tamanho.y)
	return Rect2(faixa.end.x - andou, y, veiculo.tamanho.x, veiculo.tamanho.y)


## Os que estão na faixa agora.
func na_faixa(tempo: float) -> Array[Veiculo]:
	var lista: Array[Veiculo] = []
	for veiculo: Veiculo in _veiculos:
		if veiculo.entra <= tempo and retangulo(veiculo, tempo).intersects(faixas[veiculo.faixa]):
			lista.append(veiculo)
	return lista


## Os que vão entrar logo, para o aviso.
func chegando(tempo: float) -> Array[Veiculo]:
	var lista: Array[Veiculo] = []
	for veiculo: Veiculo in _veiculos:
		if veiculo.entra > tempo and veiculo.entra - tempo <= aviso:
			lista.append(veiculo)
	return lista


## Se um veículo pega quem está neste lugar agora.
func pega(lugar: Vector2, tempo: float) -> bool:
	if seguros.any(func(area: Rect2) -> bool: return area.has_point(lugar)):
		return false
	for veiculo: Veiculo in na_faixa(tempo):
		if retangulo(veiculo, tempo).has_point(lugar):
			return true
	return false


func na_rua(lugar: Vector2) -> bool:
	return faixas.any(func(faixa: Rect2) -> bool: return faixa.has_point(lugar))


## O lugar mais perto fora de todas as faixas, subindo ou descendo.
func calcada(lugar: Vector2) -> Vector2:
	var cima: float = INF
	var baixo: float = -INF
	for faixa: Rect2 in faixas:
		cima = minf(cima, faixa.position.y)
		baixo = maxf(baixo, faixa.end.y)
	if lugar.y - cima < baixo - lugar.y:
		return Vector2(lugar.x, cima - FORA)
	return Vector2(lugar.x, baixo + FORA)
