extends Camera3D
## Câmera isométrica que segue o alvo com suavidade. Zoom na roda do mouse.
## O ângulo é o que estiver definido na cena.

@export var alvo: Node3D
@export var altura_do_foco := 0.9
@export var distancia := 25.0
@export var suavidade := 5.0
@export_group("Zoom", "zoom_")
## Altura, em metros, do que aparece na tela.
@export var zoom_perto := 3.5
@export var zoom_longe := 16.0
## Quanto cada clique da roda muda o zoom.
@export var zoom_passo := 1.12

var _foco: Vector3
var _zoom_alvo: float


func _ready() -> void:
	_zoom_alvo = size
	_foco = _ponto_do_alvo()
	_posicionar()


func _process(delta: float) -> void:
	var peso := 1.0 - exp(-suavidade * delta)
	_foco = _foco.lerp(_ponto_do_alvo(), peso)
	size = lerpf(size, _zoom_alvo, 1.0 - exp(-10.0 * delta))
	_posicionar()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("zoom_aproximar"):
		_zoom_alvo = maxf(_zoom_alvo / zoom_passo, zoom_perto)
	elif evento.is_action_pressed("zoom_afastar"):
		_zoom_alvo = minf(_zoom_alvo * zoom_passo, zoom_longe)


func _ponto_do_alvo() -> Vector3:
	return alvo.get_global_transform_interpolated().origin + Vector3.UP * altura_do_foco


func _posicionar() -> void:
	global_position = _foco + global_basis.z * distancia
