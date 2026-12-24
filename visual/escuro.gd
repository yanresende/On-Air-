extends ColorRect
## O escuro da Sessão da meia-noite, por cima da sala. Os estúdios ficam claros; acendem em volta de
## cada um, da lanterna (mais forte na mão) e das lâmpadas fixas. O visual só mostra: não muda nada.

const MAIS_LUZES: int = 16
## Acima de tudo o que a sala desenha (o mais alto é 5) e abaixo da sombra da pausa (10).
const CAMADA: int = 8
const SHADER: Shader = preload("res://visual/escuro.gdshader")


func _ready() -> void:
	material = ShaderMaterial.new()
	(material as ShaderMaterial).shader = SHADER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(960, 540)
	z_index = CAMADA
	visible = false


## "claros" são os estúdios. "luzes" são x, y e raio.
func mostrar(ligado: bool, claros: Array[Rect2], luzes: Array[Vector3]) -> void:
	visible = ligado
	if not ligado:
		return
	var areas: Array[Vector4] = []
	for area: Rect2 in claros.slice(0, 4):
		areas.append(Vector4(area.position.x, area.position.y, area.size.x, area.size.y))
	var shader: ShaderMaterial = material
	shader.set_shader_parameter("claros", areas)
	shader.set_shader_parameter("quantos_claros", areas.size())
	shader.set_shader_parameter("luzes", luzes.slice(0, MAIS_LUZES))
	shader.set_shader_parameter("quantas_luzes", mini(luzes.size(), MAIS_LUZES))
