extends RefCounted
## Procura em base/ qualquer uso de tv/, dados/ ou visual/:
## por caminho, por uid, por class_name ou por autoload.

const PROIBIDAS: Array[String] = ["tv", "dados", "visual"]
const EXTENSOES: Array[String] = ["gd", "tscn", "tres", "gdshader", "gdshaderinc", "json", "cfg"]


## Uma linha por problema encontrado na pasta. Lista vazia = tudo certo.
static func problemas_na_pasta(pasta: String) -> Array[String]:
	var nomes: Array[String] = nomes_globais_proibidos()
	var problemas: Array[String] = []
	for arquivo: String in arquivos_de_texto(pasta):
		for uso: String in usos_proibidos(FileAccess.get_file_as_string(arquivo), nomes):
			problemas.append("%s usa %s" % [arquivo, uso])
	return problemas


static func usos_proibidos(texto: String, nomes: Array[String]) -> Array[String]:
	var codigo: String = _sem_linhas_de_comentario(texto)
	var usos: Array[String] = []

	# res://tv/..., ../tv/... e também "res://tv" sem barra no fim.
	var caminho: RegEx = RegEx.create_from_string(
			"(?:res://|\\.\\./)(?:\\.{1,2}/)*(?:%s)(?![\\w.-])[^\"'\\s]*" % "|".join(PROIBIDAS))
	for achado: RegExMatch in caminho.search_all(codigo):
		usos.append(achado.get_string())

	for achado: RegExMatch in RegEx.create_from_string("uid://\\w+").search_all(codigo):
		var id: int = ResourceUID.text_to_id(achado.get_string())
		if ResourceUID.has_id(id) and _em_pasta_proibida(ResourceUID.get_id_path(id)):
			usos.append(ResourceUID.get_id_path(id))

	for nome: String in nomes:
		if RegEx.create_from_string("\\b%s\\b" % nome).search(codigo) != null:
			usos.append(nome)
	return usos


## class_name e autoloads das pastas proibidas: podem ser usados sem escrever o caminho.
static func nomes_globais_proibidos() -> Array[String]:
	var nomes: Array[String] = []
	for pasta: String in PROIBIDAS:
		for arquivo: String in arquivos_de_texto("res://" + pasta):
			if arquivo.get_extension() == "gd":
				var nome: String = nome_da_classe(FileAccess.get_file_as_string(arquivo))
				if nome != "":
					nomes.append(nome)
	for propriedade: Dictionary in ProjectSettings.get_property_list():
		var chave: String = propriedade["name"]
		if chave.begins_with("autoload/"):
			var alvo: String = str(ProjectSettings.get_setting(chave)).trim_prefix("*")
			if _em_pasta_proibida(ResourceUID.ensure_path(alvo)):
				nomes.append(chave.trim_prefix("autoload/"))
	return nomes


static func nome_da_classe(codigo: String) -> String:
	var achado: RegExMatch = RegEx.create_from_string(
			"(?m)^[^#\"\\n]*\\bclass_name\\s+(\\w+)").search(codigo)
	return achado.get_string(1) if achado != null else ""


static func arquivos_de_texto(pasta: String) -> Array[String]:
	var arquivos: Array[String] = []
	for nome: String in DirAccess.get_files_at(pasta):
		if nome.get_extension() in EXTENSOES:
			arquivos.append(pasta.path_join(nome))
	for subpasta: String in DirAccess.get_directories_at(pasta):
		arquivos.append_array(arquivos_de_texto(pasta.path_join(subpasta)))
	return arquivos


static func _em_pasta_proibida(caminho: String) -> bool:
	return caminho.trim_prefix("res://").get_slice("/", 0) in PROIBIDAS


static func _sem_linhas_de_comentario(texto: String) -> String:
	var linhas: PackedStringArray = []
	for linha: String in texto.split("\n"):
		if not linha.strip_edges().begins_with("#"):
			linhas.append(linha)
	return "\n".join(linhas)
