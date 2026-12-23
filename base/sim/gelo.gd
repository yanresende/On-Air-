extends RefCounted
## Um pedaço de chão que escorrega. Quem anda nele ganha e perde velocidade aos poucos.

## A borda, em pixels da sala.
var contorno: PackedVector2Array
## Quanto a velocidade muda por segundo quando a pessoa anda ou vira, e quando ela solta os botões.
var aceleracao: float
var freio: float


func _init(borda: PackedVector2Array, ao_andar: float, ao_soltar: float) -> void:
	contorno = borda
	aceleracao = ao_andar
	freio = ao_soltar


func tem(lugar: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(lugar, contorno)


## A velocidade depois deste passo, para quem quer chegar a "pedida".
func embalar(atual: Vector2, pedida: Vector2, delta: float) -> Vector2:
	return atual.move_toward(pedida, (freio if pedida == Vector2.ZERO else aceleracao) * delta)
