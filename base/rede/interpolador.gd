extends RefCounted
## Mostra o movimento de outro jogador um pouco no passado, para que
## mensagens atrasadas ou perdidas não virem saltos na tela.

const ATRASO: float = 0.1
## Diferença de relógio a partir da qual é melhor saltar do que alcançar aos poucos.
const DIFERENCA_MAXIMA: float = 0.3
const AJUSTE_POR_SEGUNDO: float = 2.0

var _tempos: Array[float] = []
var _posicoes: Array[Vector2] = []
var _relogio: float = 0.0


## "tempo" é o do jogador que se moveu, não o da chegada da mensagem.
func adicionar(tempo: float, posicao: Vector2) -> void:
	if _tempos.is_empty():
		_relogio = tempo - ATRASO
	elif tempo <= _tempos[-1]:
		return
	_tempos.append(tempo)
	_posicoes.append(posicao)


## Muda tudo que já foi guardado, quando o próprio chão mudou de lugar.
func mudar_posicoes(muda: Callable) -> void:
	for i: int in _posicoes.size():
		_posicoes[i] = muda.call(_posicoes[i])


func avancar(delta: float) -> void:
	if _tempos.is_empty():
		return
	_relogio += delta
	var diferenca: float = _tempos[-1] - ATRASO - _relogio
	if absf(diferenca) > DIFERENCA_MAXIMA:
		_relogio += diferenca
	else:
		_relogio += diferenca * minf(AJUSTE_POR_SEGUNDO * delta, 1.0)
	while _tempos.size() > 2 and _tempos[1] <= _relogio:
		_tempos.pop_front()
		_posicoes.pop_front()


func posicao() -> Vector2:
	if _tempos.size() == 1 or _relogio <= _tempos[0]:
		return _posicoes[0]
	return _posicoes[0].lerp(_posicoes[1],
			clampf(inverse_lerp(_tempos[0], _tempos[1], _relogio), 0.0, 1.0))
