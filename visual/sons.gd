extends Node
## Sons provisórios, criados por código: apenas bipes, até existir arte e som de verdade.

const AMOSTRAS_POR_SEGUNDO: int = 22050

## Cada nota é [frequência em Hz, duração em segundos].
const CAMERA: Array[Array] = [[880.0, 0.05], [1175.0, 0.07]]
const ERRO: Array[Array] = [[196.0, 0.12], [147.0, 0.2]]
const FORA_DO_AR: Array[Array] = [[330.0, 0.15], [247.0, 0.15], [165.0, 0.4]]
const FIM_DE_BLOCO: Array[Array] = [[523.0, 0.12], [659.0, 0.12], [784.0, 0.25]]
const SINAL: Array[Array] = [[1320.0, 0.06], [0.0, 0.03], [1320.0, 0.06]]

var _tocadores: Dictionary[Array, AudioStreamPlayer] = {}


func _ready() -> void:
	for notas: Array in [CAMERA, ERRO, FORA_DO_AR, FIM_DE_BLOCO, SINAL]:
		var tocador: AudioStreamPlayer = AudioStreamPlayer.new()
		tocador.stream = _criar(notas)
		add_child(tocador)
		_tocadores[notas] = tocador


func tocar(notas: Array, volume_db: float = -8.0) -> void:
	_tocadores[notas].volume_db = volume_db
	_tocadores[notas].play()


static func _criar(notas: Array) -> AudioStreamWAV:
	var dados: PackedByteArray = []
	for nota: Array in notas:
		var quantas: int = roundi(nota[1] * AMOSTRAS_POR_SEGUNDO)
		var inicio: int = dados.size()
		dados.resize(inicio + quantas * 2)
		for i: int in quantas:
			var onda: float = sin(TAU * nota[0] * i / AMOSTRAS_POR_SEGUNDO)
			# Começa e termina em silêncio, para não estalar.
			var volume: float = minf(minf(i / 100.0, (quantas - i) / 400.0), 1.0)
			dados.encode_s16(inicio + i * 2, roundi(onda * volume * 12000.0))
	var som: AudioStreamWAV = AudioStreamWAV.new()
	som.format = AudioStreamWAV.FORMAT_16_BITS
	som.mix_rate = AMOSTRAS_POR_SEGUNDO
	som.data = dados
	return som
