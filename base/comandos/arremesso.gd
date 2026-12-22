extends RefCounted
## Decide o que o botão de pegar significa: apertar pega; com um objeto pequeno na mão,
## um toque solta e segurar mira um arremesso, que sai ao largar o botão.

## O resultado do último passo.
var pegar_ou_soltar: bool = false
## Para onde arremessar, a partir do jogador. Zero se não arremessou.
var arremesso: Vector2 = Vector2.ZERO

const PARADO: float = -1.0

var _ate_mirar: float
var _tempo_de_mira: float
var _minimo: float
var _maximo: float
var _frente: Vector2 = Vector2.UP
## Há quanto tempo o botão está apertado com um objeto na mão.
var _carga: float = PARADO


func _init(ate_mirar: float, tempo_de_mira: float, minimo: float, maximo: float) -> void:
	_ate_mirar = ate_mirar
	_tempo_de_mira = tempo_de_mira
	_minimo = minimo
	_maximo = maximo


func passo(delta: float, direcao: Vector2, apertou: bool, segurando: bool, leva_pequeno: bool) -> void:
	pegar_ou_soltar = false
	arremesso = Vector2.ZERO
	if direcao != Vector2.ZERO:
		_frente = direcao.normalized()
	if apertou:
		_carga = 0.0 if leva_pequeno else PARADO
		pegar_ou_soltar = not leva_pequeno
	elif _carga != PARADO:
		if not leva_pequeno:
			_carga = PARADO
		elif segurando:
			_carga += delta
		else:
			arremesso = mira()
			pegar_ou_soltar = arremesso == Vector2.ZERO
			_carga = PARADO


## Onde o objeto cairia se o botão fosse largado agora. Zero se não está mirando.
func mira() -> Vector2:
	if _carga < _ate_mirar:
		return Vector2.ZERO
	return _frente * lerpf(_minimo, _maximo, minf((_carga - _ate_mirar) / _tempo_de_mira, 1.0))
