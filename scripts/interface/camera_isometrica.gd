class_name CameraIsometrica
extends Camera3D
## Câmera isométrica que segue o alvo com suavidade. Zoom na roda do mouse.
## O ângulo é o que estiver definido na cena.
## Segurando o botão direito, ou a roda, e arrastando, gira em volta de quem segue. As teclas andam em relação à tela.
## Tem um segundo modo, para examinar de perto: em terceira pessoa, com perspectiva.

@export var altura_do_foco := 0.9
@export var distancia := 25.0
@export var suavidade := 5.0
@export_group("Zoom", "zoom_")
## Altura, em metros, do que aparece na tela.
@export var zoom_perto := 3.5
@export var zoom_longe := 16.0
## Quanto cada clique da roda muda o zoom.
@export var zoom_passo := 1.12
@export_group("Terceira pessoa", "perto_")
## Abertura da lente, em graus. Mais aberta, deforma quem está nos cantos.
@export var perto_lente := 45.0
@export var perto_altura_do_foco := 1.2
@export var perto_zoom_perto := 0.6
@export var perto_zoom_longe := 8.0
## Zoom ao entrar no modo: a pessoa inteira e um pouco em volta.
@export var perto_zoom_inicial := 2.8
## Graus que a câmera gira a cada ponto que o mouse anda. Vale nos dois modos.
@export var perto_giro := 0.3
## Até onde olha de baixo e de cima, em graus.
@export var perto_inclinacao := Vector2(-75.0, 25.0)

## Ligada pelo Modo Editor: a câmera deixa o alvo e anda com WASD.
var livre := false

## Ligada pelo Observador: o jogo está parado, mas a câmera ainda gira e aproxima.
var congelada := false

## Para trocar de modo, usar "trocar_de_modo".
var terceira_pessoa := false

var alvo: Node3D

## Metros à frente de quem ela segue, para caber na tela o lugar em que se mira. Zero é o normal.
var adiante := Vector3.ZERO

var _foco: Vector3
var _zoom_alvo: float
## O ângulo da cena e o último zoom, para voltar ao modo normal.
var _angulo_normal: Basis
var _zoom_normal: float
## Para onde a terceira pessoa olha, em graus: inclinação e giro.
var _olhar := Vector2.ZERO
## Quanto a câmera normal girou em volta do foco, em graus.
var _giro := 0.0
## O botão que gira está segurado. Quem o usou para outra coisa, como a defesa, fica com ele.
var _girando := false


func _ready() -> void:
	_zoom_alvo = size
	_angulo_normal = global_basis
	_posicionar()


## Passa a seguir outra pessoa ou objeto. O primeiro alvo já aparece no centro da tela.
func seguir(novo: Node3D) -> void:
	if alvo == null:
		centralizar(novo)
	alvo = novo


func centralizar(o_que: Node3D) -> void:
	_foco = o_que.global_position + Vector3.UP * _altura_do_foco()


## Vai e volta entre a isométrica e a terceira pessoa. Começa olhando do mesmo lado.
func trocar_de_modo() -> void:
	terceira_pessoa = not terceira_pessoa
	_foco.y += _altura_do_foco() - (altura_do_foco if terceira_pessoa else perto_altura_do_foco)
	if terceira_pessoa:
		_zoom_normal = _zoom_alvo
		_zoom_alvo = perto_zoom_inicial
		_olhar = Vector2(-15.0, rad_to_deg(_angulo_normal.get_euler().y) + _giro)
		projection = PROJECTION_PERSPECTIVE
		fov = perto_lente
	else:
		_zoom_alvo = _zoom_normal
		global_basis = _base_normal()
		projection = PROJECTION_ORTHOGONAL
	size = _zoom_alvo
	_posicionar()


## Altura, em metros, do que cabe na tela na distância em que o ponto está. Serve para um texto ter sempre o mesmo tamanho.
func altura_visivel(ponto: Vector3) -> float:
	if not terceira_pessoa:
		return size
	return 2.0 * tan(deg_to_rad(fov) / 2.0) * maxf(-to_local(ponto).z, near)


## Direção das teclas de andar, no plano do chão e em relação ao que aparece na tela.
func direcao_das_teclas() -> Vector3:
	var entrada := Input.get_vector("andar_esquerda", "andar_direita", "andar_cima", "andar_baixo")
	var direita := global_basis.x # a câmera não tomba, então isto já é horizontal
	return direita * entrada.x + direita.cross(Vector3.UP) * entrada.y


func _process(delta: float) -> void:
	# na câmera lenta e com o jogo congelado, quem olha não fica lento
	delta = delta / Engine.time_scale if Engine.time_scale > 0.0 else 1.0 / Engine.physics_ticks_per_second
	if livre:
		_mover_livre(delta)
	elif alvo != null:
		_foco = _foco.lerp(_ponto_do_alvo(), 1.0 - exp(-suavidade * delta))
	size = lerpf(size, _zoom_alvo, 1.0 - exp(-10.0 * delta))
	_posicionar()


func _unhandled_input(evento: InputEvent) -> void:
	_girar_com_o_mouse(evento)
	# Com o menu aberto a roda do mouse não mexe no zoom.
	if not _aceita_o_mouse():
		return
	if evento.is_action_pressed("zoom_aproximar"):
		_zoom_alvo = maxf(_zoom_alvo / zoom_passo, perto_zoom_perto if terceira_pessoa else zoom_perto)
	elif evento.is_action_pressed("zoom_afastar"):
		_zoom_alvo = minf(_zoom_alvo * zoom_passo, perto_zoom_longe if terceira_pessoa else zoom_longe)


## Segurar o botão direito, ou a roda, e arrastar. No Modo Editor o mouse fica solto, porque o clique direito sem arrastar abre a ficha.
func _girar_com_o_mouse(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.button_index in [MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_RIGHT]:
		_girando = evento.pressed and _aceita_o_mouse()
		if terceira_pessoa and not livre:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if _girando else Input.MOUSE_MODE_VISIBLE
	elif evento is InputEventMouseMotion and _girando and _aceita_o_mouse():
		var arrasto: Vector2 = evento.screen_relative
		if terceira_pessoa:
			_olhar.x = clampf(_olhar.x - arrasto.y * perto_giro, perto_inclinacao.x, perto_inclinacao.y)
			_olhar.y -= arrasto.x * perto_giro
		else:
			_giro -= arrasto.x * perto_giro
			global_basis = _base_normal()


func _base_normal() -> Basis:
	return Basis(Vector3.UP, deg_to_rad(_giro)) * _angulo_normal


func _aceita_o_mouse() -> bool:
	return livre or congelada or not get_tree().paused


func _altura_do_foco() -> float:
	return perto_altura_do_foco if terceira_pessoa else altura_do_foco


func _ponto_do_alvo() -> Vector3:
	return alvo.get_global_transform_interpolated().origin + adiante + Vector3.UP * _altura_do_foco()


func _mover_livre(delta: float) -> void:
	# Com Ctrl apertado é atalho (Ctrl+S, Ctrl+D), não movimento.
	if Input.is_key_pressed(KEY_CTRL):
		return
	# Com o zoom longe anda mais rápido, para a sensação ser a mesma.
	_foco += direcao_das_teclas() * size * 1.2 * delta
	_foco = Quadrados.prender(_foco)


func _posicionar() -> void:
	if not terceira_pessoa:
		global_position = _foco + global_basis.z * distancia
		return
	global_basis = Basis.from_euler(Vector3(deg_to_rad(_olhar.x), deg_to_rad(_olhar.y), 0.0))
	global_position = _foco + global_basis.z * _recuo()
	global_position.y = maxf(global_position.y, 0.15) # não entra no chão


## A distância em que cabe na tela a altura pedida pelo zoom.
func _recuo() -> float:
	return size / (2.0 * tan(deg_to_rad(fov) / 2.0))
