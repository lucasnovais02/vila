class_name CameraIsometrica
extends Camera3D
## Câmera isométrica que segue o alvo com suavidade. Zoom na roda do mouse.
## O ângulo é o que estiver definido na cena.

@export var altura_do_foco := 0.9
@export var distancia := 25.0
@export var suavidade := 5.0
## Até onde a câmera vai a partir do centro do mapa, no Modo Editor.
@export var limite_livre := 45.0
@export_group("Zoom", "zoom_")
## Altura, em metros, do que aparece na tela.
@export var zoom_perto := 3.5
@export var zoom_longe := 16.0
## Quanto cada clique da roda muda o zoom.
@export var zoom_passo := 1.12

## Ligada pelo Modo Editor: a câmera deixa o alvo e anda com WASD.
var livre := false

var alvo: Node3D

var _foco: Vector3
var _zoom_alvo: float


func _ready() -> void:
	_zoom_alvo = size
	_posicionar()


## Passa a seguir outra pessoa ou objeto. O primeiro alvo já aparece no centro da tela.
func seguir(novo: Node3D) -> void:
	if alvo == null:
		centralizar(novo)
	alvo = novo


func centralizar(o_que: Node3D) -> void:
	_foco = o_que.global_position + Vector3.UP * altura_do_foco


## Direção das teclas de andar, no plano do chão e em relação ao que aparece na tela.
func direcao_das_teclas() -> Vector3:
	var entrada := Input.get_vector("andar_esquerda", "andar_direita", "andar_cima", "andar_baixo")
	var direita := global_basis.x # a câmera não tomba, então isto já é horizontal
	return direita * entrada.x + direita.cross(Vector3.UP) * entrada.y


func _process(delta: float) -> void:
	if livre:
		_mover_livre(delta)
	elif alvo != null:
		_foco = _foco.lerp(_ponto_do_alvo(), 1.0 - exp(-suavidade * delta))
	size = lerpf(size, _zoom_alvo, 1.0 - exp(-10.0 * delta))
	_posicionar()


func _unhandled_input(evento: InputEvent) -> void:
	# Com o menu aberto a roda do mouse não mexe no zoom.
	if get_tree().paused and not livre:
		return
	if evento.is_action_pressed("zoom_aproximar"):
		_zoom_alvo = maxf(_zoom_alvo / zoom_passo, zoom_perto)
	elif evento.is_action_pressed("zoom_afastar"):
		_zoom_alvo = minf(_zoom_alvo * zoom_passo, zoom_longe)


func _ponto_do_alvo() -> Vector3:
	return alvo.get_global_transform_interpolated().origin + Vector3.UP * altura_do_foco


func _mover_livre(delta: float) -> void:
	# Com Ctrl apertado é atalho (Ctrl+S, Ctrl+D), não movimento.
	if Input.is_key_pressed(KEY_CTRL):
		return
	# Com o zoom longe anda mais rápido, para a sensação ser a mesma.
	_foco += direcao_das_teclas() * size * 1.2 * delta
	_foco.x = clampf(_foco.x, -limite_livre, limite_livre)
	_foco.z = clampf(_foco.z, -limite_livre, limite_livre)


func _posicionar() -> void:
	global_position = _foco + global_basis.z * distancia
