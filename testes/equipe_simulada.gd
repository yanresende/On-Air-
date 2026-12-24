extends RefCounted
## Uma equipe que trabalha sem parar, para medir o ritmo de uma fase. Usa o prédio, o roteiro, a
## câmera e os números de verdade, mas não a simulação: cada tarefa é só uma caminhada e uma espera.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Esteira: GDScript = preload("res://base/sim/esteira.gd")
const Disco: GDScript = preload("res://base/sim/disco.gd")
const Camera: GDScript = preload("res://tv/camera.gd")
const Roteiro: GDScript = preload("res://tv/roteiro.gd")
const Estudio: GDScript = preload("res://dados/estudio.gd")
const Lancador: GDScript = preload("res://base/sim/lancador.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const Producao: GDScript = preload("res://base/sim/producao.gd")
const DadosDaProducao: GDScript = preload("res://dados/producao.gd")
const PASSO: float = 0.25
const CELULA: float = 16.0
const CASAS_EM_VOLTA: int = 3
## Ninguém anda em linha perfeita nem decide na hora.
const DESVIO: float = 1.25
const SEGUNDOS_PENSANDO: float = 1.5
## Dar a volta até uma jangada, com alguém às vezes nela.
const SEGUNDOS_ATE_A_JANGADA: float = 3.0
## Desviar até a placa de um portão, e esperar que alguém o abra.
const SEGUNDOS_NA_PLACA: float = 1.5
const SEGUNDOS_NO_PORTAO: float = 3.0
## Pegar embalo e frear, para quem cruza um chão que escorrega.
const SEGUNDOS_NO_GELO: float = 0.8
## Com menos que isto de passagem aberta, ninguém começa a cruzar.
const SEGUNDOS_PARA_CRUZAR: float = 1.0


class Pessoa:
	var lugar: Vector2
	var livre_em: float = 0.0
	var parada: float = 0.0
	var ao_acabar: Callable = Callable()
	## O palco girou enquanto ela fazia isto.
	var girou: bool = false


## Por bloco: quantos segundos antes do fim o próximo cenário ficou pronto. Negativo se não ficou.
var sobras: Array[float] = []
## Por bloco, a maior espera sem nada para fazer.
var esperas: Array[float] = []
## Quantos dos 4 pedidos do primeiro programa (3 objetos e a roupa) estavam prontos ao entrar no ar.
var prontos_no_ar: Array[int] = []
## Quantos segundos depois de entrar no ar tudo ficou pronto. Negativo se foi antes.
var atrasos: Array[float] = []

## Por intervalo, quantos segundos de tela preta até alguém chegar à mesa.
var telas_pretas: Array[float] = []

## Para medir o pior caso: todas as passagens fechadas o tempo todo.
var _fechar_passagens: bool = false
var _fase: int
var _equipe: int
var _predio: Estudio
var _lancadores: Array[Lancador] = []
var _passagens: Array[Passagem] = []
var _grade: AStarGrid2D
var _caminhos: Dictionary[Vector4i, float] = {}
var _sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
## Objeto ou peça -> onde está. Os objetos que estão em peças não aparecem.
var _onde: Dictionary[int, Vector2] = {}
var _encaixes: Dictionary[int, Vector2]
## Objeto -> o móvel que precisa estar embaixo dele.
var _moveis: Dictionary[int, int] = {}
var _gastos: Dictionary[int, bool] = {}
## O que voltou sujo ao depósito e precisa passar no tanque antes do palco.
var _sujos: Dictionary[int, bool] = {}
var _ocupados: Dictionary[int, bool] = {}
## As caixas e as máquinas da fase, ou null.
var _producao: Producao
## O que está a caminho de cada máquina, ou já entrou nela.
var _reservas: Dictionary[int, Array] = {}
var _roupa: int = 0
var _trocando: bool = false
## Um vidro separa a equipe: ninguém cruza, e as coisas passam pelas esteiras.
var _divide: bool = false
## O que vai pela esteira: [a hora em que chega, objeto, onde].
var _na_esteira: Array[Array] = []
## Alguém já está indo cortar.
var _cortando: bool = false
var _pronto_antes: bool = false
## O programa entrou no ar.
var _cortado: bool = true


const SEGUNDOS_POR_BATIDA: float = 0.25


func _init(fase: int, equipe: int, fechar_passagens: bool = false) -> void:
	_fechar_passagens = fechar_passagens
	_fase = fase
	_equipe = equipe
	_predio = Fases.mapa(fase)
	_lancadores = _predio.novos_lancadores()
	_divide = equipe > 1 and not _predio.vidros.is_empty()
	_passagens = _predio.novas_passagens()
	_encaixes = Fases.encaixes(fase)
	_producao = Fases.producao(fase, equipe == 1)
	_grade = AStarGrid2D.new()
	_grade.region = Rect2i(0, 0, ceili(_predio.chao.end.x / CELULA) + 1, ceili(_predio.chao.end.y / CELULA) + 1)
	_grade.cell_size = Vector2(CELULA, CELULA)
	_grade.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grade.update()
	var solidos: Array[Rect2] = Fases.moveis(fase) + _predio.volta_dos_balcoes
	for x: int in _grade.region.size.x:
		for y: int in _grade.region.size.y:
			var lugar: Vector2 = Vector2(x, y) * CELULA
			_grade.set_point_solid(Vector2i(x, y), not _predio.chao.has_point(lugar)
					or (not _predio.jangadas.any(func(jangada: Rect2) -> bool: return jangada.has_point(lugar))
					and not _passagens.any(func(passagem: Passagem) -> bool: return passagem.segura(lugar))
					and (_passagens.any(func(passagem: Passagem) -> bool: return passagem.barra(lugar)) or (_predio.paredes + _predio.aguas + _fechadas() + solidos).any(func(parede: Rect2) -> bool: return parede.has_point(lugar)))))


func _fechadas() -> Array[Rect2]:
	var lista: Array[Rect2] = []
	if _fechar_passagens:
		for passagem: Passagem in _predio.novas_passagens():
			lista.append(passagem.cobre)
	return lista


func jogar(semente: int) -> void:
	_sorteio.seed = semente
	_gastos.clear()
	_sujos.clear()
	_ocupados.clear()
	_reservas.clear()
	_na_esteira.clear()
	if _producao != null:
		_producao.esvaziar()
	_onde = _predio.lugares_no_deposito(Fases.no_deposito(_fase, _equipe), {} as Dictionary[int, Vector2], _sorteio)
	_roupa = 0
	_trocando = false
	_predio = Fases.mapa(_fase)
	_lancadores = _predio.novos_lancadores()
	_encaixes = Fases.encaixes(_fase)
	_montar_moveis()
	var blocos: Array[Roteiro.Bloco] = Roteiro.criar(Fases.programas(_fase), Estudio.MARCAS_DO_PALCO,
			Fases.blocos(_fase), _sorteio, Fases.ordem(_fase))
	_trocar_tema(blocos)
	var camera: Camera = Camera.new(_predio.quadros, Ajustes.QUADRO_DA_CAMERA, Estudio.MARCA_INICIAL_DA_CAMERA)
	camera.dirigir(semente, Ajustes.VELOCIDADE_DA_CAMERA, Ajustes.CAMERA_PARADA_MINIMA,
			Ajustes.CAMERA_PARADA_MAXIMA, Ajustes.ANTECEDENCIA_DO_TRAJETO)
	var pessoas: Array[Pessoa] = []
	for i: int in _equipe:
		pessoas.append(Pessoa.new())
		pessoas[-1].lugar = _predio.pontos_de_entrada[i]
	var comeco: float = Fases.preparo(_fase, _equipe, blocos[0].programa)
	for numero: int in range(1, blocos.size() + 1):
		var agora: Roteiro.Bloco = blocos[numero - 1]
		var proximo: Roteiro.Bloco = blocos[numero] if numero < blocos.size() else null
		var programa: Dictionary = Programas.TODOS[agora.programa]
		var ritmo: Dictionary = programa.get("camera", {})
		var duracao: float = Fases.segundos(_fase, _equipe, numero)
		var estudio: int = Fases.estudio_de(_fase, agora.programa)
		camera.mudar_ritmo(ritmo.get("velocidade", Ajustes.VELOCIDADE_DA_CAMERA),
				ritmo.get("parada_minima", Ajustes.CAMERA_PARADA_MINIMA),
				ritmo.get("parada_maxima", Ajustes.CAMERA_PARADA_MAXIMA))
		if numero == 1:
			camera.cortar(comeco, Estudio.id_da_marca(estudio, Estudio.MARCA_DO_MEIO), Estudio.marcas_do_estudio(estudio))
		if numero > 1 and not _predio.palco_unico:
			_guardar(blocos[numero - 2], numero)
			if Fases.programas(_fase)[blocos[numero - 2].programa].has("temas"):
				_trocar_tema(blocos.slice(numero - 1))
		if numero > 1:
			_girar_o_palco(estudio, comeco, pessoas, camera)
		for pessoa: Pessoa in pessoas:
			pessoa.parada = 0.0
		var que_gastam: Array[int] = Fases.que_se_gastam(_fase, _equipe, numero)
		var marca_antes: int = 0
		var pronto_em: float = -1.0
		var maior_espera: float = 0.0
		var tempo: float = comeco if numero > 1 else 0.0
		var limite: float = comeco
		if numero > 1:
			comeco = INF
			limite = tempo + Fases.intervalo(_fase, _equipe)
			_cortado = false
			_cortando = false
		var contou: bool = numero > 1
		var atraso: float = INF
		var contou_o_anterior: bool = numero == 1 or _pronto_antes
		while tempo < comeco + duracao:
			if not _cortado and tempo >= limite + Ajustes.SEGUNDOS_DE_TELA_PRETA:
				_cortado = true
			if _cortado and comeco == INF:
				comeco = tempo
				telas_pretas.append(maxf(tempo - limite, 0.0))
				camera.cortar(comeco, Estudio.id_da_marca(estudio, Estudio.MARCA_DO_MEIO), Estudio.marcas_do_estudio(estudio))
			var virou: bool = not agora.depois.is_empty() and tempo > comeco + duracao * float(programa.get("reviravolta", 1.0))
			var certos: Dictionary[int, Vector2] = _lugares(agora.programa, agora.depois if virou else agora.objetos)
			var roupa: int = agora.figurino
			if agora.figurino_depois != 0 and tempo > comeco + duracao - Programas.falta_na_troca(agora.programa, duracao):
				roupa = agora.figurino_depois
			if tempo >= comeco:
				camera.passo(tempo)
			var no_lugar: int = int(_roupa == roupa)
			for id: int in agora.objetos.values():
				no_lugar += int(_onde.get(id, Vector2.INF) == certos[id])
			if numero == 1 and no_lugar == 4:
				atraso = minf(atraso, tempo - comeco)
			if not contou and tempo >= comeco:
				contou = true
				prontos_no_ar.append(no_lugar)
			for vai: Array in _na_esteira.duplicate():
				if tempo >= vai[0]:
					_na_esteira.erase(vai)
					_ocupados.erase(vai[1])
					_onde[vai[1]] = vai[2]
			var marca: int = camera.marca_parada(tempo) if tempo >= comeco else 0
			if marca != marca_antes:
				if marca_antes != 0:
					_gastar(_encaixes[marca_antes + (Estudio.EM_CIMA if programa.has("moveis") else 0)], que_gastam, certos, camera, marca_antes, tempo, numero)
				marca_antes = marca
			var seguintes: Dictionary[int, Vector2] = {}
			if proximo != null:
				seguintes = _lugares(proximo.programa, proximo.objetos)
				if _predio.palco_unico:
					# O palco ainda está ocupado: as peças esperam ao lado dele.
					for id: int in seguintes:
						seguintes[id] = _ao_lado_do_palco(id)
			for pessoa: Pessoa in pessoas:
				if tempo < pessoa.livre_em:
					continue
				if pessoa.ao_acabar.is_valid():
					var antes: Dictionary[int, Vector2] = _onde.duplicate()
					pessoa.ao_acabar.call()
					pessoa.ao_acabar = Callable()
					if pessoa.girou:
						for id: int in _onde:
							if antes.get(id, Vector2.INF) != _onde[id]:
								_onde[id] = (_passagens[0] as Disco).girado(_onde[id], 1.0)
				pessoa.girou = false
				if comeco == INF and not _cortando and _vai_cortar(pessoa, pessoas, tempo, limite, _tudo_no_lugar(certos) and _roupa == roupa):
					_cortando = true
					_ocupar(pessoa, _chegar(tempo, pessoa.lugar, _predio.mesa.get_center(), 1.0), _predio.mesa.get_center(), _cortar)
					pessoa.parada = 0.0
				elif _dar_tarefa(pessoa, tempo, certos, seguintes, roupa):
					pessoa.parada = 0.0
				else:
					pessoa.parada += PASSO
					maior_espera = maxf(maior_espera, pessoa.parada)
			if not _predio.palco_unico and pronto_em < 0.0 and proximo != null and _tudo_no_lugar(seguintes):
				pronto_em = tempo
			tempo += PASSO
			if _producao != null:
				_producao.passo(PASSO)
			# O intervalo ainda serve para acabar o cenário que vai entrar.
			if not contou_o_anterior and (comeco < INF or _tudo_no_lugar(certos)):
				contou_o_anterior = true
				sobras.append(limite - tempo if _tudo_no_lugar(certos) else -1.0)
		if pronto_em >= 0.0:
			sobras.append(comeco + duracao + Fases.intervalo(_fase, _equipe) - pronto_em)
		_pronto_antes = pronto_em >= 0.0
		esperas.append(maior_espera)
		if numero == 1:
			atrasos.append(minf(atraso, 99.0))
		comeco += duracao


## Na troca de programa, o que vai entrar no ar vem para a frente, com tudo e todos que estão no disco.
func _girar_o_palco(estudio: int, tempo: float, pessoas: Array[Pessoa], camera: Camera) -> void:
	if _passagens.is_empty() or not _passagens[0] is Disco or _predio.estudio_da_frente() == estudio:
		return
	var disco: Disco = _passagens[0]
	var virado: bool = _predio == Fases.mapa(_fase)
	_predio = Fases.mapa(_fase, virado)
	_encaixes = Fases.encaixes(_fase, virado)
	camera.mover_marcas(_predio.quadros)
	for id: int in _onde:
		_onde[id] = disco.girado(_onde[id], 1.0)
	for pessoa: Pessoa in pessoas:
		pessoa.lugar = disco.girado(pessoa.lugar, 1.0)
		pessoa.livre_em = maxf(pessoa.livre_em, tempo) + disco.segundos[Passagem.Estado.FECHADA]
		pessoa.girou = pessoa.ao_acabar.is_valid()


func _lugares(programa: int, objetos: Dictionary[int, int]) -> Dictionary[int, Vector2]:
	var lugares: Dictionary[int, Vector2] = {}
	for marca: int in objetos:
		var id: int = Estudio.id_da_marca(Fases.estudio_de(_fase, programa), marca)
		if Programas.TODOS[programa].has("moveis"):
			var movel: int = Programas.TODOS[programa]["moveis"][marca]
			lugares[movel] = _encaixes[id]
			_moveis[objetos[marca]] = movel
			id = Estudio.em_cima_da_marca(id)
		lugares[objetos[marca]] = _encaixes[id]
	return lugares


func _ao_lado_do_palco(id: int) -> Vector2:
	return Vector2(368 + id % 8 * 32, 368)


## O que ocupa o lugar deste objeto, ou zero.
func _no_lugar_de(id: int, lugar: Vector2) -> int:
	if _predio.palco_unico:
		for outro: int in _onde:
			if outro != id and _onde[outro] == lugar:
				return outro
	return 0


func _tudo_no_lugar(certos: Dictionary[int, Vector2]) -> bool:
	return certos.keys().all(func(id: int) -> bool: return _onde.get(id, Vector2.INF) == certos[id])


func _guardar(saiu: Roteiro.Bloco, numero: int) -> void:
	for id: int in saiu.objetos.values() + Programas.TODOS[saiu.programa].get("moveis", {}).values():
		if not _ocupados.has(id) and _onde.has(id):
			_ao_deposito(id, numero)
			if _predio.suja_ao_sair_do_ar and _onde.has(id):
				_sujos[id] = true
	_montar_moveis()


## Como no turno: ficam os objetos do tema da próxima cozinha e alguns de outros.
func _trocar_tema(seguintes: Array[Roteiro.Bloco]) -> void:
	for bloco: Roteiro.Bloco in seguintes:
		if not Fases.programas(_fase)[bloco.programa].has("temas"):
			continue
		var novos: Array[int] = []
		for id: int in Fases.dos_temas(_fase):
			if not _ocupados.has(id):
				_onde.erase(id)
				_gastos.erase(id)
		for id: int in Fases.presentes(_fase, bloco.objetos.values(), _sorteio):
			if not _ocupados.has(id):
				novos.append(id)
		_onde.merge(_predio.lugares_no_deposito(novos, {} as Dictionary[int, Vector2], _sorteio), true)
		return


func _montar_moveis() -> void:
	var montados: Dictionary[int, int] = Fases.moveis_montados(_fase, _equipe)
	for id: int in montados:
		if not _ocupados.has(id):
			_onde[id] = _encaixes[montados[id]]


func _ao_deposito(id: int, numero: int) -> void:
	var voltam: Array[int] = [id]
	_onde.erase(id)
	if id in Fases.produzidos(_fase):
		return
	if id in Fases.em_pecas(_fase, _equipe):
		voltam.assign(Objetos.TODOS[id]["pecas"])
		_gastos.erase(id)
	_onde.merge(_predio.lugares_no_deposito(voltam, {} as Dictionary[int, Vector2], _sorteio), true)


func _gastar(lugar: Vector2, quais: Array[int], certos: Dictionary[int, Vector2], camera: Camera, marca: int,
		tempo: float, numero: int) -> void:
	for id: int in quais:
		if certos.get(id, Vector2.INF) != lugar or _onde.get(id, Vector2.ZERO) != lugar or _gastos.has(id) or _ocupados.has(id):
			continue
		camera.evitar(marca, tempo + float(Objetos.TODOS[id]["gasta"]["volta"]))
		if Objetos.TODOS[id]["gasta"].get("some", false):
			_ao_deposito(id, numero)
		else:
			_gastos[id] = true


func _cortar() -> void:
	_cortado = true


## Vai quem chega antes, e só quando está tudo pronto ou já é hora de sair.
func _vai_cortar(pessoa: Pessoa, pessoas: Array[Pessoa], tempo: float, limite: float, pronto: bool) -> bool:
	if not _do_mesmo_lado(pessoa.lugar, _predio.mesa.get_center()):
		return false
	var chega: float = _chegar(tempo, pessoa.lugar, _predio.mesa.get_center(), 1.0)
	if not pronto and chega + SEGUNDOS_PENSANDO + PASSO < limite:
		return false
	for outra: Pessoa in pessoas:
		if outra.livre_em <= tempo and _do_mesmo_lado(pessoa.lugar, outra.lugar) and _chegar(tempo, outra.lugar, _predio.mesa.get_center(), 1.0) < chega:
			return false
	return true


## Primeiro o que está no ar, depois o próximo programa.
func _dar_tarefa(pessoa: Pessoa, tempo: float, certos: Dictionary[int, Vector2],
		seguintes: Dictionary[int, Vector2], roupa: int) -> bool:
	var ate_a_roupa: float = _chegar(tempo, pessoa.lugar, _predio.camarim.get_center(), 1.0)
	if _roupa != roupa and not _trocando and _do_mesmo_lado(pessoa.lugar, _predio.camarim.get_center()):
		_trocando = true
		var ate: float = ate_a_roupa + Ajustes.SEGUNDOS_PARA_TROCAR_FIGURINO
		_ocupar(pessoa, ate, _predio.camarim.get_center(), func() -> void:
			_roupa = roupa
			_trocando = false)
		return true
	for lugares: Dictionary[int, Vector2] in [certos, seguintes]:
		var melhor: int = 0
		var menor: float = INF
		for id: int in lugares:
			var velho: int = _no_lugar_de(id, lugares[id])
			if velho != 0:
				if not _ocupados.has(velho):
					_mandar(pessoa, tempo, velho, _chegar(tempo, pessoa.lugar, _onde[velho], 1.0) - tempo,
							{ velho: _ao_lado_do_palco(velho) } as Dictionary[int, Vector2])
					return true
				continue
			if _moveis.has(id) and _onde.get(_moveis[id], Vector2.INF) != lugares[_moveis[id]]:
				if _produzir(pessoa, tempo, id):
					return true
				continue
			if not _onde.has(id) and _produzir(pessoa, tempo, id):
				return true
			var precisa: Array = [id] if _onde.has(id) else Objetos.TODOS[id].get("pecas", [])
			for parte: int in precisa:
				if _ocupados.has(parte) or not _onde.has(parte) or not _do_mesmo_lado(pessoa.lugar, _onde[parte]) or (parte == id and _onde[id] == lugares[id] and not _gastos.has(id)):
					continue
				if parte != id and _na_bancada(parte):
					# A última peça leva à montagem; a primeira só espera.
					if not precisa.all(func(peca: int) -> bool: return _na_bancada(peca) and not _ocupados.has(peca)):
						continue
				var distancia: float = _chegar(tempo, pessoa.lugar, _onde[parte], 1.0) - tempo
				if distancia < menor:
					menor = distancia
					melhor = parte
		if melhor != 0:
			_mandar(pessoa, tempo, melhor, menor, lugares)
			return true
	return false


## Dá o próximo passo da receita deste objeto que ninguém está fazendo, começando pelo fim.
func _produzir(pessoa: Pessoa, tempo: float, id: int) -> bool:
	if _producao == null or _onde.has(id) or _ocupados.has(id):
		return false
	var maquinas: Dictionary[int, Producao.Maquina] = _producao.maquinas()
	for posto: int in maquinas:
		var maquina: Producao.Maquina = maquinas[posto]
		var qual: int = maquina.receitas.find_custom(func(receita: Producao.Receita) -> bool: return receita.saida == id)
		if qual < 0:
			continue
		var daqui: bool = _do_mesmo_lado(pessoa.lugar, maquina.lugar)
		if not daqui and maquina.decorrido != Producao.PARADA:
			return false
		if maquina.estado() == Producao.Estado.QUEIMADA:
			_ocupados[id] = true
			_ocupar(pessoa, _chegar(tempo + SEGUNDOS_PENSANDO, pessoa.lugar, maquina.lugar, 1.0), maquina.lugar, func() -> void:
				_ocupados.erase(id)
				_soltar_a_maquina(posto, maquina))
			return true
		if maquina.espera_alguem() and not daqui:
			return false
		if maquina.espera_alguem():
			var trabalho: float = maquina.segundos * (SEGUNDOS_POR_BATIDA if maquina.modo == Producao.Modo.BATER else 1.0)
			_ocupados[id] = true
			_ocupar(pessoa, _chegar(tempo + SEGUNDOS_PENSANDO, pessoa.lugar, maquina.lugar, 1.0) + trabalho, maquina.lugar, func() -> void:
				_ocupados.erase(id)
				_soltar_a_maquina(posto, maquina)
				_onde[id] = maquina.lugar)
			return true
		if maquina.decorrido != Producao.PARADA:
			# Quem chega cedo espera, em vez de ir e voltar.
			var falta: float = maquina.segundos - maquina.decorrido
			var chega: float = _chegar(tempo + SEGUNDOS_PENSANDO, pessoa.lugar, maquina.lugar, 1.0)
			if chega < tempo + falta:
				return false
			_ocupados[id] = true
			_ocupar(pessoa, chega, maquina.lugar, func() -> void:
				_ocupados.erase(id)
				if maquina.estado() != Producao.Estado.QUEIMADA:
					_soltar_a_maquina(posto, maquina)
					_onde[id] = maquina.lugar)
			return true
		for entrada: int in maquina.receitas[qual].entradas:
			if entrada in _reservas.get(posto, []) or (_divide and _ocupados.has(entrada)):
				continue
			var de: Vector2 = _onde.get(entrada, Vector2.INF)
			for caixa: Producao.Posto in _producao.postos.values():
				if caixa is Producao.Caixa and caixa.item == entrada and not (_divide and _onde.has(entrada)):
					de = caixa.lugar
			if de == Vector2.INF:
				if _produzir(pessoa, tempo, entrada):
					return true
				continue
			if not _do_mesmo_lado(pessoa.lugar, de):
				continue
			if not daqui:
				_mandar_pela_esteira(pessoa, _chegar(tempo + SEGUNDOS_PENSANDO, pessoa.lugar, de, 1.0), de, entrada, 1.0)
				return true
			_reservas.get_or_add(posto, []).append(entrada)
			_ocupados[entrada] = true
			_ocupar(pessoa, _chegar(_chegar(tempo + SEGUNDOS_PENSANDO, pessoa.lugar, de, 1.0), de, maquina.lugar, 1.0), maquina.lugar, func() -> void:
				_ocupados.erase(entrada)
				_onde.erase(entrada)
				maquina.por(entrada))
			return true
	return false


func _soltar_a_maquina(posto: int, maquina: Producao.Maquina) -> void:
	maquina.esvaziar()
	_reservas.erase(posto)


func _na_bancada(id: int) -> bool:
	return _onde.get(id, Vector2.INF) == _predio.oficina.get_center()


func _mandar(pessoa: Pessoa, tempo: float, id: int, ida: float, lugares: Dictionary[int, Vector2]) -> void:
	var bancada: Vector2 = _predio.oficina.get_center()
	var ate: float = tempo + SEGUNDOS_PENSANDO + ida
	if lugares.has(id):
		var fator: float = Ajustes.VELOCIDADE_COM_OBJETO_GRANDE if Objetos.TODOS[id]["grande"] else 1.0
		var de: Vector2 = _onde[id]
		if _divide:
			if _gastos.has(id) and _do_mesmo_lado(pessoa.lugar, bancada):
				ate = _chegar(ate, de, bancada, fator) + Ajustes.SEGUNDOS_DO_CONSERTO
				de = bancada
				_gastos.erase(id)
			if _gastos.has(id) or not _do_mesmo_lado(pessoa.lugar, lugares[id]):
				_mandar_pela_esteira(pessoa, ate, de, id, fator)
				return
		if _sujos.has(id):
			var tanque: Vector2 = _tanque_perto(de)
			ate = _chegar(ate, de, tanque, fator) + _predio.segundos_de_lavar
			de = tanque
		if _gastos.has(id):
			ate = _chegar(ate, de, bancada, fator) + Ajustes.SEGUNDOS_DO_CONSERTO
			ate = _chegar(ate, bancada, lugares[id], fator)
		else:
			ate = _chegar(ate, de, lugares[id], fator)
		_ocupados[id] = true
		_ocupar(pessoa, ate, lugares[id], func() -> void:
			_ocupados.erase(id)
			_gastos.erase(id)
			_sujos.erase(id)
			_onde[id] = lugares[id])
		return
	@warning_ignore("integer_division")
	var inteiro: int = id / 10
	var pecas: Array = Objetos.TODOS[inteiro]["pecas"]
	if _na_bancada(id):
		for peca: int in pecas:
			_ocupados[peca] = true
		_ocupar(pessoa, ate + Ajustes.SEGUNDOS_DA_MONTAGEM, bancada, func() -> void:
			for peca: int in pecas:
				_ocupados.erase(peca)
				_onde.erase(peca)
			_onde[inteiro] = bancada)
		return
	_ocupados[id] = true
	_ocupar(pessoa, _chegar(ate, _onde[id], bancada, 1.0), bancada, func() -> void:
		_ocupados.erase(id)
		_onde[id] = bancada)


## Para passar de um lado a outro de um canhão ou escorregador, vai até ele, é levado e anda do
## destino em diante. Sem lançador que sirva, anda direto.
func _pelos_lancadores(de: Vector2, para: Vector2, fator: float) -> float:
	var melhor: float = INF
	var atravessa: bool = false
	for lancador: Lancador in _lancadores:
		var meio: float = (lancador.zona.get_center().y + lancador.destino.y) / 2.0
		var sobe: bool = lancador.destino.y < meio
		if (de.y < meio) == (para.y < meio):
			continue
		atravessa = true
		if (para.y < meio) == sobe:
			melhor = minf(melhor, _andar(de, lancador.zona.get_center(), fator) + lancador.segundos
					+ _andar(lancador.destino, para, fator))
	if atravessa and melhor < INF:
		return melhor
	return _andar(de, para, fator)


func _sala_do_portal(lugar: Vector2) -> int:
	for i: int in _predio.salas_dos_portais.size():
		if _predio.salas_dos_portais[i].has_point(lugar):
			return i
	return -1


func _tanque_perto(de: Vector2) -> Vector2:
	var melhor: Vector2 = de
	var menor: float = INF
	for uso: int in _predio.tanques:
		var lugar: Vector2 = _predio.areas_de_uso[uso].get_center()
		if de.distance_to(lugar) < menor:
			menor = de.distance_to(lugar)
			melhor = lugar
	return melhor


## Sempre há uma esteira em cada sentido. A pessoa larga em uma ponta, e a coisa espera na outra.
func _mandar_pela_esteira(pessoa: Pessoa, quando: float, de: Vector2, id: int, fator: float) -> void:
	var esteira: Esteira = _passagens[0]
	var para_a_direita: bool = de.x < _predio.vidros[0].position.x
	var ciclo: float = esteira.segundos.values().reduce(func(soma: float, parte: float) -> float: return soma + parte, 0.0)
	esteira.voltas = int(quando / ciclo)
	var melhor: Rect2 = Rect2()
	for i: int in esteira.faixas.size():
		if (esteira.sentido(i) > 0.0) == para_a_direita and (not melhor.has_area()
				or absf(esteira.faixas[i].get_center().y - de.y) < absf(melhor.get_center().y - de.y)):
			melhor = esteira.faixas[i]
	var entra: Vector2 = Vector2(melhor.position.x if para_a_direita else melhor.end.x, melhor.get_center().y)
	var sai: Vector2 = Vector2(melhor.end.x if para_a_direita else melhor.position.x, melhor.get_center().y)
	var larga: float = _chegar(quando, de, entra, fator)
	_ocupados[id] = true
	_ocupar(pessoa, larga, entra, func() -> void: _na_esteira.append([larga + melhor.size.x / esteira.velocidade, id, sai]))


func _do_mesmo_lado(um: Vector2, outro: Vector2) -> bool:
	if not _divide:
		return true
	var vidro: float = _predio.vidros[0].get_center().x
	return (um.x < vidro) == (outro.x < vidro)


func _ocupar(pessoa: Pessoa, ate: float, lugar: Vector2, ao_acabar: Callable) -> void:
	pessoa.livre_em = ate
	pessoa.lugar = lugar
	pessoa.ao_acabar = ao_acabar


## A hora em que chega quem sai agora. Se só dá para cruzar com a passagem aberta, espera por ela.
func _chegar(agora: float, de: Vector2, para: Vector2, fator: float) -> float:
	var leva: float = _pelos_lancadores(de, para, fator)
	if _predio.avenida.has_area() and (de.y < _predio.avenida.get_center().y) != (para.y < _predio.avenida.get_center().y):
		leva += _predio.espera_para_atravessar
	if _sala_do_portal(de) != _sala_do_portal(para):
		leva += _predio.espera_no_portal
	for passagem: Passagem in _passagens:
		if passagem is Disco:
			continue
		var eixo: int = Vector2.AXIS_X if passagem.horizontal else Vector2.AXIS_Y
		var meio: float = passagem.cobre.get_center()[eixo]
		if (de[eixo] < meio) == (para[eixo] < meio):
			continue
		if passagem is Esteira or (passagem.e_portao() and not passagem.placa.has_area()):
			continue
		if passagem.e_portao():
			# Quem sai da sala das placas abre para si. Quem entra espera alguém pisar; sozinho, está sempre aberto.
			if _predio.sala_das_placas.has_point(de):
				leva += SEGUNDOS_NA_PLACA
			elif _equipe > 1:
				leva += SEGUNDOS_NO_PORTAO
			continue
		var ate_a_porta: float = agora + leva * absf(meio - de[eixo]) / absf(para[eixo] - de[eixo])
		var aberta: float = passagem.segundos[Passagem.Estado.ABERTA] + passagem.segundos[Passagem.Estado.AVISANDO]
		var ciclo: float = aberta + passagem.segundos[Passagem.Estado.FECHADA]
		if passagem.comeca == Passagem.Estado.FECHADA:
			ate_a_porta += aberta
		var na_volta: float = fmod(ate_a_porta, ciclo)
		if na_volta > aberta - SEGUNDOS_PARA_CRUZAR:
			var espera: float = ciclo - na_volta
			for jangada: Rect2 in _predio.jangadas:
				if passagem.zona.position[eixo] < jangada.end[eixo] and jangada.position[eixo] < passagem.zona.end[eixo]:
					espera = minf(espera, SEGUNDOS_ATE_A_JANGADA)
			leva += espera
	return agora + leva


## A casa livre mais perto: ninguém sobe em um móvel para usar o que está nele.
func _ao_lado(lugar: Vector2) -> Vector2i:
	var meio: Vector2i = Vector2i((lugar / CELULA).round())
	var melhor: Vector2i = meio
	var menor: float = INF
	for x: int in range(meio.x - CASAS_EM_VOLTA, meio.x + CASAS_EM_VOLTA + 1):
		for y: int in range(meio.y - CASAS_EM_VOLTA, meio.y + CASAS_EM_VOLTA + 1):
			var casa: Vector2i = Vector2i(x, y)
			var distancia: float = (Vector2(casa) * CELULA).distance_to(lugar)
			if _grade.region.has_point(casa) and not _grade.is_point_solid(casa) and distancia < menor:
				menor = distancia
				melhor = casa
	return melhor


func _andar(de: Vector2, para: Vector2, fator: float) -> float:
	var a: Vector2i = _ao_lado(de)
	var b: Vector2i = _ao_lado(para)
	var chave: Vector4i = Vector4i(a.x, a.y, b.x, b.y)
	if not _caminhos.has(chave):
		var pontos: PackedVector2Array = _grade.get_point_path(a, b, true)
		var soma: float = 0.0
		for i: int in range(1, pontos.size()):
			soma += pontos[i].distance_to(pontos[i - 1])
		if _predio.gelo != null and Array(pontos).any(_predio.gelo.tem):
			soma += SEGUNDOS_NO_GELO * Ajustes.VELOCIDADE_DO_JOGADOR / DESVIO
		_caminhos[chave] = soma
	return _caminhos[chave] * DESVIO / (Ajustes.VELOCIDADE_DO_JOGADOR * fator)
