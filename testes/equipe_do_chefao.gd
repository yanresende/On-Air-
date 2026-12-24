extends "res://testes/equipe_simulada.gd"
## Uma equipe que joga o chefão inteiro sem errar, para medir o ritmo dele. Usa o prédio, as caixas, as
## máquinas, os pedidos, a câmera e a quebra de verdade, mas não a simulação: cada pedido é uma
## caminhada pelas caixas e máquinas, com as esperas delas. Cada pessoa faz um pedido inteiro por vez.

const Pedidos: GDScript = preload("res://tv/pedidos.gd")
const Quebra: GDScript = preload("res://tv/quebra.gd")
const Chefao: GDScript = preload("res://dados/chefao.gd")
const Layout: GDScript = preload("res://dados/layout.gd")
const PASSO_DO_CHEFAO: float = 0.1
## A barra do conserto: segura até o meio da faixa verde e solta.
const PARTE_DO_CONSERTO: float = 0.5


class Tarefa:
	var marca: int
	var item: int


## Por pedido que a câmera visitou: se ele estava servido.
var servidos_a_tempo: Array[bool] = []
## Por pedido servido a tempo: quantos segundos antes da câmera ele ficou pronto.
var folgas: Array[float] = []
## Por pessoa e partida, a maior espera sem nada para fazer com a câmera ligada.
var esperas_no_ar: Array[float] = []
## Por partida, quantos segundos antes de entrar no ar os móveis ficaram montados. Negativo se atrasou.
var sobras_da_montagem: Array[float] = []
## Por partida, quantas vezes a máquina quebrou e quanto tempo ficou quebrada, somado.
var quebras: Array[int] = []
var segundos_quebrada: Array[float] = []

var _pedidos: Pedidos
var _camera: Camera
var _quebra: Quebra
var _fila: Array[Tarefa] = []
## Marca -> os itens que já estão em cima do móvel dela.
var _no_palco: Dictionary[int, Array] = {}
## Marca -> quando ficou pronta: só conta a última entrega.
var _pronta_em: Dictionary[int, float] = {}
## Marca -> quando o móvel dela fica montado.
var _montada_em: Dictionary[int, float] = {}
## Pessoa -> o que ela está fazendo, ou null.
var _fazendo: Dictionary[Pessoa, Tarefa] = {}
## Quando a máquina do balcão quebrou, ou INF.
var _quebrou_em: float = INF
var _consertando: Pessoa = null
var _maquinas: Dictionary[String, Producao.Maquina] = {}
var _caixas: Dictionary[int, Vector2] = {}


func _init(equipe: int) -> void:
	super(Fases.todas.keys().filter(func(fase: int) -> bool: return Fases.chefao(fase))[0], equipe)
	for maquina: Producao.Maquina in _producao.maquinas().values():
		for receita: Producao.Receita in maquina.receitas:
			_maquinas[DadosDaProducao.nome_do_tipo(receita.saida)] = maquina
	for posto: Producao.Posto in _producao.postos.values():
		if posto is Producao.Caixa:
			_caixas[(posto as Producao.Caixa).item] = posto.lugar


func jogar(semente: int) -> void:
	_sorteio.seed = semente
	_fila.clear()
	_no_palco.clear()
	_pronta_em.clear()
	_montada_em.clear()
	_fazendo.clear()
	_quebrou_em = INF
	_consertando = null
	var marcas: Array[int] = Estudio.marcas_do_estudio(1)
	for marca: int in marcas:
		_no_palco[marca] = []
	_pedidos = Pedidos.new(marcas, Fases.cardapio_do_ato(_fase, 1), Chefao.pedidos_abertos(_equipe, 1),
			Chefao.prazo(_equipe), Chefao.novo_pedido_apos(), _sorteio.randi())
	_camera = Camera.new(_predio.quadros, Ajustes.QUADRO_DA_CAMERA, Estudio.id_da_marca(1, Estudio.MARCA_DO_MEIO))
	var ritmo: Dictionary = Programas.TODOS[Fases.todas[_fase]["programas"].keys()[0]].get("camera", {})
	_camera.dirigir(_sorteio.randi(), ritmo.get("velocidade", Ajustes.VELOCIDADE_DA_CAMERA),
			ritmo.get("parada_minima", Ajustes.CAMERA_PARADA_MINIMA), ritmo.get("parada_maxima", Ajustes.CAMERA_PARADA_MAXIMA),
			Ajustes.ANTECEDENCIA_DO_TRAJETO)
	_camera.espera_o_prazo = true
	var pessoas: Array[Pessoa] = []
	var entradas: Array = Layout.da_fase(_predio.mapa)["entradas"]
	for i: int in _equipe:
		var pessoa: Pessoa = Pessoa.new()
		pessoa.lugar = Vector2(entradas[i % entradas.size()][0], entradas[i % entradas.size()][1])
		pessoas.append(pessoa)
	var maior_espera: Dictionary[Pessoa, float] = {}
	var livre_desde: Dictionary[Pessoa, float] = {}
	var tempo: float = 0.0
	var no_ar: float = Fases.preparo(_fase, _equipe, 0)
	var quebras_aqui: int = 0
	var quebrada_por: float = 0.0
	_montar(pessoas, tempo, no_ar)
	for ato: int in range(1, Chefao.atos() + 1):
		var fim_do_ato: float = no_ar + Chefao.segundos(_equipe, ato)
		var critico: int = Fases.marca_do_critico(_fase) if Chefao.tem_critico(ato) else Pedidos.NENHUM
		_pedidos.mudar_ato(Fases.cardapio_do_ato(_fase, ato), Chefao.pedidos_abertos(_equipe, ato), critico,
				DadosDaProducao.tipo(Chefao.COMIDA))
		_camera.preferir(critico, Chefao.paradas_antes_do_critico())
		_camera.cortar(no_ar, Estudio.id_da_marca(1, Estudio.MARCA_DO_MEIO), marcas)
		if Chefao.tem_quebra(ato):
			if _quebra == null or ato == 1:
				_quebra = Quebra.new(Chefao.quebra(_equipe), no_ar, fim_do_ato, Ajustes.SEGUNDOS_DO_CONSERTO,
						Ajustes.ZONA_DO_CONSERTO, _sorteio.randi())
			else:
				_quebra.novo_ato(no_ar, fim_do_ato)
		var parada: int = Pedidos.NENHUM
		while tempo < fim_do_ato:
			var ligada: bool = tempo >= no_ar
			# Abre e confere os pedidos, como o turno.
			var proibidas: Array[int] = [_camera.marca_parada(tempo) if ligada else Pedidos.NENHUM]
			if ligada:
				proibidas.append(_camera.proxima_marca())
			for marca: int in _pedidos.abrir(tempo, proibidas):
				_pedir(marca)
			_pedidos.conferir(_no_palco)
			for marca: int in marcas:
				_camera.evitar(marca, _pedidos.liberada_em(marca, tempo))
			if ligada:
				_camera.passo(tempo)
				var agora: int = _camera.marca_parada(tempo)
				if agora != parada:
					if parada != Pedidos.NENHUM and _pedidos.camera_saiu(parada, tempo) != Pedidos.NENHUM:
						_no_palco[parada] = []
					if agora != Pedidos.NENHUM and _pedidos.estados[agora] != Pedidos.Estado.SEM_PEDIDO:
						var a_tempo: bool = _pedidos.estados[agora] == Pedidos.Estado.SERVIDO
						servidos_a_tempo.append(a_tempo)
						if a_tempo:
							folgas.append(tempo - _pronta_em[agora])
						_pedidos.camera_chegou(agora)
					parada = agora
			quebrada_por += _cuidar_da_quebra(tempo, pessoas)
			if _quebra != null and _quebra.estado == Quebra.Estado.AVISANDO and _quebrou_em == INF:
				quebras_aqui += 1
				_quebrou_em = tempo
			for pessoa: Pessoa in pessoas:
				if tempo < pessoa.livre_em:
					continue
				if pessoa.ao_acabar.is_valid():
					var acabou: Callable = pessoa.ao_acabar
					pessoa.ao_acabar = Callable()
					acabou.call(tempo)
				if tempo < pessoa.livre_em:
					continue
				if _pegar_pedido(pessoa, tempo):
					if livre_desde.has(pessoa):
						maior_espera[pessoa] = maxf(maior_espera.get(pessoa, 0.0), tempo - livre_desde[pessoa])
						livre_desde.erase(pessoa)
				elif ligada and not livre_desde.has(pessoa):
					livre_desde[pessoa] = tempo
			tempo += PASSO_DO_CHEFAO
		# O intervalo comercial: a câmera desliga e ninguém conta como parado.
		livre_desde.clear()
		no_ar = fim_do_ato + Chefao.intervalo(_equipe) if ato < Chefao.atos() else INF
	for pessoa: Pessoa in pessoas:
		if livre_desde.has(pessoa):
			maior_espera[pessoa] = maxf(maior_espera.get(pessoa, 0.0), tempo - livre_desde[pessoa])
		esperas_no_ar.append(maior_espera.get(pessoa, 0.0))
	quebras.append(quebras_aqui)
	segundos_quebrada.append(quebrada_por)
	_quebra = null


## Os três móveis vão do depósito às marcas antes de a câmera ligar. Quem leva um móvel anda mais devagar.
func _montar(pessoas: Array[Pessoa], tempo: float, no_ar: float) -> void:
	var lugares: Dictionary[int, Vector2] = _predio.lugares_no_deposito(Fases.objetos(_fase), {} as Dictionary[int, Vector2], _sorteio)
	var falta: Array[int] = Estudio.marcas_do_estudio(1)
	var pronto: float = 0.0
	while not falta.is_empty():
		pessoas.sort_custom(func(a: Pessoa, b: Pessoa) -> bool: return a.livre_em < b.livre_em)
		var pessoa: Pessoa = pessoas[0]
		var marca: int = falta.pop_front()
		var movel: int = Fases.aceitos(_fase)[marca][0]
		var inicio: float = maxf(pessoa.livre_em, tempo) + SEGUNDOS_PENSANDO
		var pegou: float = _chegar(inicio, pessoa.lugar, lugares[movel], 1.0)
		var montou: float = _chegar(pegou, lugares[movel], _predio.marcas[marca], Ajustes.VELOCIDADE_COM_OBJETO_GRANDE)
		pessoa.livre_em = montou
		pessoa.lugar = _predio.marcas[marca]
		_montada_em[marca] = montou
		pronto = maxf(pronto, montou)
	sobras_da_montagem.append(no_ar - pronto)


func _pedir(marca: int) -> void:
	for item: int in [_pedidos.pedidos[marca], _pedidos.segundos[marca]]:
		if item != Pedidos.NENHUM:
			var tarefa: Tarefa = Tarefa.new()
			tarefa.marca = marca
			tarefa.item = item
			_fila.append(tarefa)


## Com a máquina quebrada, a pessoa livre mais perto vai ao balcão. Devolve quanto tempo passou quebrada neste passo.
func _cuidar_da_quebra(tempo: float, pessoas: Array[Pessoa]) -> float:
	if _quebra == null:
		return 0.0
	var quebrada: bool = _quebra.estado == Quebra.Estado.QUEBRADA
	var no_balcao: Array[int] = []
	if quebrada and _consertando != null and tempo >= _consertando.livre_em - Ajustes.SEGUNDOS_DO_CONSERTO * _meio_da_faixa():
		# Segurando o botão até o meio da faixa verde.
		no_balcao = [1]
		if tempo >= _consertando.livre_em:
			no_balcao = []
	if _quebra.passo(tempo, PASSO_DO_CHEFAO, no_balcao) and _quebra.estado == Quebra.Estado.FUNCIONANDO:
		# O café que estava nas máquinas esperou o conserto.
		var parada: float = tempo - _quebrou_em
		for pessoa: Pessoa in _fazendo:
			if _fazendo[pessoa] != null and _usa_a_maquina_de_cafe(_fazendo[pessoa].item):
				pessoa.livre_em += parada
		_quebrou_em = INF
		_consertando = null
	if _quebra.estado == Quebra.Estado.QUEBRADA and _consertando == null:
		var livres: Array[Pessoa] = pessoas.filter(func(pessoa: Pessoa) -> bool: return pessoa.livre_em <= tempo)
		if livres.is_empty():
			# Sem ninguém livre, quem acabar primeiro larga o que faz.
			livres = pessoas.duplicate()
			livres.sort_custom(func(a: Pessoa, b: Pessoa) -> bool: return a.livre_em < b.livre_em)
		var pessoa: Pessoa = livres[0]
		var balcao: Vector2 = _predio.marcas[Estudio.id_da_marca(1, Chefao.MARCA_DO_BALCAO)] + Vector2(0, 16)
		var chega: float = _chegar(maxf(pessoa.livre_em, tempo) + SEGUNDOS_PENSANDO, pessoa.lugar, balcao, 1.0)
		_consertando = pessoa
		_ocupar(pessoa, chega + Ajustes.SEGUNDOS_DO_CONSERTO * _meio_da_faixa() + PASSO_DO_CHEFAO, balcao, Callable())
	return PASSO_DO_CHEFAO if quebrada else 0.0


func _meio_da_faixa() -> float:
	return (Ajustes.ZONA_DO_CONSERTO.x + Ajustes.ZONA_DO_CONSERTO.y) * PARTE_DO_CONSERTO


func _usa_a_maquina_de_cafe(item: int) -> bool:
	return DadosDaProducao.nome_do_tipo(item) != Chefao.COMIDA


## A pessoa pega o primeiro pedido da fila e faz tudo: caixas, máquinas e a marca.
func _pegar_pedido(pessoa: Pessoa, tempo: float) -> bool:
	_fazendo.erase(pessoa)
	if pessoa == _consertando or _fila.is_empty():
		return false
	# Com a máquina quebrada, ninguém começa um café.
	var vale: int = _fila.find_custom(func(tarefa: Tarefa) -> bool:
		return _quebrou_em == INF or not _usa_a_maquina_de_cafe(tarefa.item))
	if vale < 0:
		return false
	var tarefa: Tarefa = _fila.pop_at(vale)
	var nome: String = DadosDaProducao.nome_do_tipo(tarefa.item)
	var ate: float = tempo + SEGUNDOS_PENSANDO
	var onde: Vector2 = pessoa.lugar
	if nome == Chefao.COMIDA:
		var forno: Producao.Maquina = _maquinas[nome]
		ate = _chegar(ate, onde, _caixas[forno.receitas[0].entradas[0]], 1.0)
		ate = _chegar(ate, _caixas[forno.receitas[0].entradas[0]], forno.lugar, 1.0) + forno.segundos
		onde = forno.lugar
	else:
		var cafe: Producao.Maquina = _maquinas["espresso"]
		var graos: Vector2 = _caixas[cafe.receitas[0].entradas[0]]
		ate = _chegar(_chegar(ate, onde, graos, 1.0), graos, cafe.lugar, 1.0)
		var pronto: float = ate + cafe.segundos
		onde = cafe.lugar
		if nome != "espresso":
			# Enquanto o café sai, leva o outro ingrediente à mesa e volta.
			var mesa: Producao.Maquina = _maquinas[nome]
			var receita: Producao.Receita = mesa.receitas[mesa.receitas.find_custom(
					func(outra: Producao.Receita) -> bool: return outra.saida == tarefa.item)]
			var outro: int = receita.entradas.filter(func(entrada: int) -> bool: return entrada != DadosDaProducao.tipo("espresso"))[0]
			ate = _chegar(_chegar(ate, onde, _caixas[outro], 1.0), _caixas[outro], mesa.lugar, 1.0)
			ate = _chegar(maxf(_chegar(ate, mesa.lugar, cafe.lugar, 1.0), pronto), cafe.lugar, mesa.lugar, 1.0) + mesa.segundos
			onde = mesa.lugar
		else:
			ate = maxf(ate, pronto)
	# Só serve com o móvel montado: quem chega antes espera com o item na mão.
	var marca: int = tarefa.marca
	ate = maxf(_chegar(ate, onde, _predio.marcas[marca] + Vector2(0, 16), 1.0), _montada_em[marca])
	_fazendo[pessoa] = tarefa
	_ocupar(pessoa, ate, _predio.marcas[marca] + Vector2(0, 16), func(quando: float) -> void:
		if _pedidos.estados[marca] == Pedidos.Estado.ABERTO:
			_no_palco[marca].append(tarefa.item)
			_pronta_em[marca] = quando)
	return true
