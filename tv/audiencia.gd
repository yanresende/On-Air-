extends RefCounted
## A pontuação do programa. Só roda no anfitrião.

## Um jogador ficou no quadro além da margem e derrubou a audiência.
signal flagrante(jogador: int)

## Por que a audiência está mudando agora. CAMERA_EM_MOVIMENTO não muda nada.
enum Situacao { CAMERA_EM_MOVIMENTO, OBJETO_CERTO, MARCA_VAZIA, OBJETO_ERRADO, JOGADOR_NO_QUADRO, FORA_DO_AR }

const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const MAXIMO: float = 100.0
## Evita que a soma de muitos passos pequenos atrase um limite em um passo.
const FOLGA: float = 0.0001

var valor: float = Ajustes.AUDIENCIA_INICIAL
var situacao: Situacao = Situacao.CAMERA_EM_MOVIMENTO

var _falta_para_voltar: float = 0.0
## Há quantos segundos seguidos cada jogador está no quadro.
var _tempo_no_quadro: Dictionary[int, float] = {}
var _proxima_queda: Dictionary[int, float] = {}


## "na_marca" diz o que a câmera vê na marca: em movimento, certo, vazia ou errado.
func passo(delta: float, na_marca: Situacao, no_quadro: Array[int]) -> void:
	if situacao == Situacao.FORA_DO_AR:
		_falta_para_voltar -= delta
		if _falta_para_voltar > FOLGA:
			return
		valor = Ajustes.AUDIENCIA_NA_VOLTA
		_tempo_no_quadro.clear()
		_proxima_queda.clear()

	# Com alguém no quadro, o objeto certo deixa de contar.
	situacao = Situacao.JOGADOR_NO_QUADRO if _punir(delta, no_quadro) else na_marca
	match situacao:
		Situacao.OBJETO_CERTO:
			valor += Ajustes.AUDIENCIA_SOBE * delta
		Situacao.MARCA_VAZIA, Situacao.OBJETO_ERRADO:
			valor -= Ajustes.AUDIENCIA_CAI * delta
	valor = clampf(valor, 0.0, MAXIMO)
	if valor <= 0.0:
		situacao = Situacao.FORA_DO_AR
		_falta_para_voltar = Ajustes.SEGUNDOS_FORA_DO_AR


## Verdadeiro se alguém passou da margem.
func _punir(delta: float, no_quadro: Array[int]) -> bool:
	for id: int in _tempo_no_quadro.keys():
		if id not in no_quadro:
			_tempo_no_quadro.erase(id)
			_proxima_queda.erase(id)
	var alguem: bool = false
	for id: int in no_quadro:
		_tempo_no_quadro[id] = _tempo_no_quadro.get(id, 0.0) + delta
		if _tempo_no_quadro[id] <= Ajustes.MARGEM_NO_QUADRO + FOLGA:
			continue
		alguem = true
		if _tempo_no_quadro[id] >= _proxima_queda.get(id, 0.0) - FOLGA:
			_proxima_queda[id] = _tempo_no_quadro[id] + Ajustes.REPETICAO_DA_QUEDA
			valor -= Ajustes.QUEDA_POR_JOGADOR
			flagrante.emit(id)
	return alguem
