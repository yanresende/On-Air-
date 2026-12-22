extends Logger
## Guarda os erros que a Godot registra. Sem isto, um erro de script
## interromperia o teste no meio e ele pareceria ter passado.

var _erros: Array[String] = []
var _trava: Mutex = Mutex.new()


func _log_error(_funcao: String, arquivo: String, linha: int, codigo: String,
		motivo: String, _avisar_editor: bool, tipo: int, _pilhas: Array[ScriptBacktrace]) -> void:
	if tipo == ERROR_TYPE_WARNING:
		return
	_trava.lock()
	_erros.append("%s (%s:%d)" % [motivo if motivo != "" else codigo, arquivo, linha])
	_trava.unlock()


## Devolve os erros guardados e esvazia a lista.
func retirar() -> Array[String]:
	_trava.lock()
	var erros: Array[String] = _erros
	_erros = []
	_trava.unlock()
	return erros
