extends SceneTree
## Roda todos os testes/teste_*.gd. Termina com 0 se tudo passou e 1 se algo falhou.
## godot --headless --path . --script res://testes/rodar_testes.gd

const PASTA: String = "res://testes"
const CasoDeTeste: GDScript = preload("res://testes/caso_de_teste.gd")
const ColetorDeErros: GDScript = preload("res://testes/coletor_de_erros.gd")

var _coletor: ColetorDeErros = ColetorDeErros.new()
var _total: int = 0
var _falharam: int = 0


func _initialize() -> void:
	# Só depois do primeiro quadro uma cena aberta em um teste recebe _ready.
	await process_frame
	OS.add_logger(_coletor)
	for arquivo: String in DirAccess.get_files_at(PASTA):
		if arquivo.begins_with("teste_") and arquivo.ends_with(".gd"):
			_rodar_arquivo(arquivo)
	OS.remove_logger(_coletor)

	if _total == 0:
		print("Nenhum teste encontrado.")
	print("\n%d testes, %d falharam." % [_total, _falharam])
	quit(0 if _total > 0 and _falharam == 0 else 1)


func _rodar_arquivo(arquivo: String) -> void:
	var script: GDScript = load(PASTA.path_join(arquivo)) as GDScript
	var erros: Array[String] = _coletor.retirar()
	if script == null or not script.can_instantiate() or not erros.is_empty():
		_registrar(arquivo, ["o arquivo não carregou"] + erros)
		return

	var encontrados: int = 0
	for metodo: Dictionary in script.get_script_method_list():
		var nome: String = metodo["name"]
		if nome.begins_with("teste_"):
			encontrados += 1
			_rodar_teste(script, arquivo, nome)
	if encontrados == 0:
		_registrar(arquivo, ["nenhum método teste_* no arquivo"])


func _rodar_teste(script: GDScript, arquivo: String, nome: String) -> void:
	var caso: CasoDeTeste = script.new() as CasoDeTeste
	if caso == null:
		_registrar("%s: %s" % [arquivo, nome], ["o arquivo não estende caso_de_teste.gd"])
		return
	caso.call(nome)
	var falhas: Array[String] = caso.falhas + _coletor.retirar()
	if caso.verificacoes == 0:
		falhas.append("o teste não verificou nada")
	_registrar("%s: %s" % [arquivo, nome], falhas)


func _registrar(titulo: String, falhas: Array) -> void:
	_total += 1
	if falhas.is_empty():
		print("[ok]    ", titulo)
		return
	_falharam += 1
	print("[FALHA] ", titulo)
	for falha: String in falhas:
		print("        - ", falha)
