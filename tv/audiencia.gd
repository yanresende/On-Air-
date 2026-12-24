extends RefCounted
## A pontuação do programa. Só roda no anfitrião.

## Um jogador ficou no quadro além da margem e derrubou a audiência.
signal flagrante(jogador: int)

## Por que a audiência está mudando agora. CAMERA_EM_MOVIMENTO e SEM_PEDIDO não mudam nada.
## SEM_PEDIDO e PEDIDO_ABERTO são do chefão: o cliente da marca não pediu nada, ou ainda espera o pedido.
enum Situacao { CAMERA_EM_MOVIMENTO, OBJETO_CERTO, MARCA_VAZIA, OBJETO_ERRADO, JOGADOR_NO_QUADRO, FORA_DO_AR, ATUACAO, FIGURINO_ERRADO,
		OBJETO_QUEBRADO, OBJETO_GASTO, SO_O_MOVEL, SEM_PEDIDO, PEDIDO_ABERTO, OBJETO_SUJO }

const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const MAXIMO: float = 100.0
const MAXIMO_DE_ESTRELAS: int = 3
## Evita que a soma de muitos passos pequenos atrase um limite em um passo.
const FOLGA: float = 0.0001

var valor: float = Ajustes.AUDIENCIA_INICIAL
var situacao: Situacao = Situacao.CAMERA_EM_MOVIMENTO

var _falta_para_voltar: float = 0.0
## Há quantos segundos seguidos cada jogador está no quadro.
var _tempo_no_quadro: Dictionary[int, float] = {}
var _proxima_queda: Dictionary[int, float] = {}
## Só quem já gastou fôlego está aqui.
var _folego: Dictionary[int, float] = {}


## "na_marca" diz o que a câmera vê: em movimento, tudo certo ou o que está errado.
func passo(delta: float, na_marca: Situacao, no_quadro: Array[int], atuando: Array[int] = []) -> void:
	if situacao == Situacao.FORA_DO_AR:
		_falta_para_voltar -= delta
		if _falta_para_voltar > FOLGA:
			return
		valor = Ajustes.AUDIENCIA_NA_VOLTA
		_tempo_no_quadro.clear()
		_proxima_queda.clear()
		_folego.clear()

	# Com alguém no quadro, o objeto certo deixa de contar. Com alguém atuando, nada muda.
	var seguros: Array[int] = _gastar_folego(delta, no_quadro, atuando)
	situacao = na_marca
	if _punir(delta, no_quadro, seguros):
		situacao = Situacao.JOGADOR_NO_QUADRO
	elif not seguros.is_empty():
		situacao = Situacao.ATUACAO
	match situacao:
		Situacao.OBJETO_CERTO:
			valor += Ajustes.AUDIENCIA_SOBE * delta
		Situacao.MARCA_VAZIA, Situacao.SO_O_MOVEL, Situacao.OBJETO_ERRADO, Situacao.OBJETO_QUEBRADO, Situacao.OBJETO_GASTO, \
				Situacao.FIGURINO_ERRADO, Situacao.PEDIDO_ABERTO, Situacao.OBJETO_SUJO:
			valor -= Ajustes.AUDIENCIA_CAI * delta
	valor = clampf(valor, 0.0, MAXIMO)
	if valor <= 0.0:
		situacao = Situacao.FORA_DO_AR
		_falta_para_voltar = Ajustes.SEGUNDOS_FORA_DO_AR


## Entre dois programas a câmera está desligada: ninguém é pego, e o fôlego volta. A audiência só muda
## com a tela preta. Quem estava fora do ar volta no próximo programa.
func passo_sem_camera(delta: float, tela_preta: bool) -> void:
	if situacao == Situacao.FORA_DO_AR:
		valor = Ajustes.AUDIENCIA_NA_VOLTA
	situacao = Situacao.CAMERA_EM_MOVIMENTO
	_tempo_no_quadro.clear()
	_proxima_queda.clear()
	_gastar_folego(delta, [], [])
	if tela_preta:
		valor = maxf(valor - Ajustes.AUDIENCIA_CAI_NA_TELA_PRETA * delta, minf(valor, Ajustes.AUDIENCIA_MINIMA_NA_TELA_PRETA))


## De 0 a 3. Nenhuma é garantida: a primeira também precisa de audiência.
static func estrelas(media_do_turno: float, sozinho: bool = false) -> int:
	for quantas: int in range(MAXIMO_DE_ESTRELAS, 0, -1):
		if media_do_turno >= media_para(quantas, sozinho):
			return quantas
	return 0


## A audiência média que dá uma, duas ou três estrelas.
static func media_para(quantas: int, sozinho: bool) -> float:
	if quantas == 1:
		return Ajustes.MEDIA_PARA_UMA_SOZINHO if sozinho else Ajustes.MEDIA_PARA_UMA_ESTRELA
	if quantas == 2:
		return Ajustes.MEDIA_PARA_DUAS_SOZINHO if sozinho else Ajustes.MEDIA_PARA_DUAS_ESTRELAS
	return Ajustes.MEDIA_PARA_TRES_SOZINHO if sozinho else Ajustes.MEDIA_PARA_TRES_ESTRELAS


## Quantos segundos o jogador ainda consegue segurar a audiência.
func folego(jogador: int) -> float:
	return _folego.get(jogador, Ajustes.FOLEGO_DA_ATUACAO)


## Devolve quem está no quadro protegido por uma atuação. O fôlego só volta fora do quadro.
func _gastar_folego(delta: float, no_quadro: Array[int], atuando: Array[int]) -> Array[int]:
	for id: int in _folego.keys():
		if id not in no_quadro:
			_folego[id] = minf(_folego[id] + Ajustes.RECUPERACAO_DO_FOLEGO * delta, Ajustes.FOLEGO_DA_ATUACAO)
	var seguros: Array[int] = []
	for id: int in no_quadro:
		if id in atuando and folego(id) > FOLGA:
			_folego[id] = maxf(folego(id) - delta, 0.0)
			seguros.append(id)
	return seguros


## Verdadeiro se alguém passou da margem. Atuar para a contagem, mas não a zera: apertar o
## botão rapidinho não pode dar uma margem nova.
func _punir(delta: float, no_quadro: Array[int], seguros: Array[int]) -> bool:
	for id: int in _tempo_no_quadro.keys():
		if id not in no_quadro:
			_tempo_no_quadro.erase(id)
			_proxima_queda.erase(id)
	var alguem: bool = false
	for id: int in no_quadro:
		if id in seguros:
			continue
		_tempo_no_quadro[id] = _tempo_no_quadro.get(id, 0.0) + delta
		if _tempo_no_quadro[id] <= Ajustes.MARGEM_NO_QUADRO + FOLGA:
			continue
		alguem = true
		if _tempo_no_quadro[id] >= _proxima_queda.get(id, 0.0) - FOLGA:
			_proxima_queda[id] = _tempo_no_quadro[id] + Ajustes.REPETICAO_DA_QUEDA
			valor -= Ajustes.QUEDA_POR_JOGADOR
			flagrante.emit(id)
	return alguem
