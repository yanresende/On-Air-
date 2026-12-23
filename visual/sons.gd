extends Node
## Os efeitos e a música. Os arquivos ficam em visual/sons. Os efeitos são criados por visual/sons/gerar.py.

## CALMA no menu e na sala, NO_AR durante o bloco, PRESSA no fim dele e MUDA com o programa fora do ar.
enum Musica { CALMA, NO_AR, PRESSA, MUDA }

const PASTA: String = "res://visual/sons/"
const EFEITOS: Array[StringName] = [&"pegar", &"soltar", &"encaixar", &"arremessar", &"quebrar", &"consertar",
		&"conserto_errado", &"trocar_roupa", &"camera", &"erro", &"aviso", &"fim_de_bloco", &"fora_do_ar", &"sinal",
		&"contagem", &"comeco", &"estrela", &"botao", &"reviravolta",
		&"outra_roupa", &"buzina", &"gastou",
		&"mare", &"na_agua", &"portas", &"trem", &"caminhao", &"rampa", &"trombeta", &"ponte", &"disco_aviso", &"disco", &"tela_preta", &"vento", &"nevasca",
		&"maquina", &"pronto", &"perigo", &"queimou", &"batida"]
## Os que tocam muito mudam um pouco de tom a cada vez, para não cansar.
const COM_VARIACAO: Array[StringName] = [&"pegar", &"soltar", &"encaixar", &"arremessar", &"camera", &"buzina", &"batida"]
const FORMATOS_DA_MUSICA: Array[String] = ["mp3", "ogg", "wav"]
## Baixos porque os arquivos são bem mais altos que os efeitos.
const VOLUMES_DA_MUSICA: Dictionary[int, float] = { Musica.CALMA: 0.12, Musica.NO_AR: 0.2, Musica.PRESSA: 0.23,
		Musica.MUDA: 0.0 }
## Quanto a música acelera se não houver uma versão própria para o fim do bloco.
const ACELERACAO: float = 1.12
const SEGUNDOS_DA_PASSAGEM: float = 0.6

var _tocadores: Dictionary[StringName, AudioStreamPlayer] = {}
var _musica: AudioStreamPlayer
## null se a música só tem uma versão.
var _pressa: AudioStreamPlayer
var _modo: int = Musica.CALMA


func _ready() -> void:
	for nome: StringName in EFEITOS:
		var tocador: AudioStreamPlayer = AudioStreamPlayer.new()
		tocador.stream = load(PASTA + nome + ".wav")
		tocador.max_polyphony = 3
		add_child(tocador)
		_tocadores[nome] = tocador
	var arquivos: Array[String] = arquivos_da_musica(ResourceLoader.exists)
	_musica = _criar_musica(arquivos[0])
	_musica.play()
	if arquivos[1] != "":
		_pressa = _criar_musica(arquivos[1])


func tocar(nome: StringName, volume_db: float = 0.0) -> void:
	_tocadores[nome].volume_db = volume_db
	_tocadores[nome].pitch_scale = randf_range(0.94, 1.06) if nome in COM_VARIACAO else 1.0
	_tocadores[nome].play()


func tocar_musica(modo: Musica) -> void:
	if modo == _modo:
		return
	_modo = modo
	if modo == Musica.PRESSA and _pressa != null:
		_pressa.play()


func _process(delta: float) -> void:
	var com_pressa: bool = _modo == Musica.PRESSA
	var volume: float = VOLUMES_DA_MUSICA[_modo]
	if _pressa == null:
		_musica.pitch_scale = ACELERACAO if com_pressa else 1.0
		_aproximar(_musica, volume, delta)
		return
	_aproximar(_musica, 0.0 if com_pressa else volume, delta)
	_aproximar(_pressa, volume if com_pressa else 0.0, delta)
	if not com_pressa and _pressa.playing and _pressa.volume_linear <= 0.0:
		_pressa.stop()


## O caminho da música normal e o da acelerada, ou vazio. "existe" diz se um arquivo está no jogo.
## A versão acelerada provisória não serve para uma música nova.
static func arquivos_da_musica(existe: Callable) -> Array[String]:
	var achados: Array[String] = ["", ""]
	var nomes: Array[String] = ["musica", "musica_pressa"]
	for i: int in 2:
		for formato: String in FORMATOS_DA_MUSICA:
			var caminho: String = "%s%s.%s" % [PASTA, nomes[i], formato]
			if existe.call(caminho):
				achados[i] = caminho
				break
	if not achados[0].ends_with(".wav") and achados[1].ends_with(".wav"):
		achados[1] = ""
	return achados


func _aproximar(tocador: AudioStreamPlayer, volume: float, delta: float) -> void:
	tocador.volume_linear = move_toward(tocador.volume_linear, volume, delta / SEGUNDOS_DA_PASSAGEM)


func _criar_musica(caminho: String) -> AudioStreamPlayer:
	var tocador: AudioStreamPlayer = AudioStreamPlayer.new()
	var som: AudioStream = load(caminho)
	if som is AudioStreamWAV:
		som.loop_mode = AudioStreamWAV.LOOP_FORWARD
		som.loop_end = roundi(som.get_length() * som.mix_rate)
	else:
		som.set("loop", true)
	tocador.stream = som
	tocador.bus = &"Musica"
	tocador.volume_linear = 0.0
	add_child(tocador)
	return tocador
