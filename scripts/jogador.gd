class_name Jogador
extends CharacterBody3D
## Movimento e animação do rapaz. Pegar e soltar fica em carregador.gd.

## Velocidades em que o pé não desliza (ver CLAUDE.md).
const PASSO_ANDANDO := 1.5
const PASSO_CARREGANDO := 1.0

@export var velocidade_andando := 1.5
@export var velocidade_carregando := 1.0
@export var aceleracao := 9.0
@export var rapidez_do_giro := 10.0

var _angulo_alvo := 0.0

@onready var _animacao: AnimationPlayer = $Modelo/AnimationPlayer
@onready var _carregador: Carregador = $Carregador


func _ready() -> void:
	_angulo_alvo = rotation.y


func _physics_process(delta: float) -> void:
	var direcao := _direcao_pela_camera()
	var carregando := _carregador.esta_carregando()
	var maxima := velocidade_carregando if carregando else velocidade_andando

	var plana := Vector3(velocity.x, 0.0, velocity.z)
	plana = plana.move_toward(direcao * maxima, aceleracao * delta)
	velocity.x = plana.x
	velocity.z = plana.z
	if not is_on_floor():
		velocity += get_gravity() * delta

	if direcao != Vector3.ZERO:
		_virar_para(direcao)
	rotation.y = lerp_angle(rotation.y, _angulo_alvo, 1.0 - exp(-rapidez_do_giro * delta))

	move_and_slide()
	_animar(carregando)


## Faz o rapaz se virar para um ponto do mundo.
func olhar_para(ponto: Vector3) -> void:
	var direcao := ponto - global_position
	direcao.y = 0.0
	if direcao.length() > 0.01:
		_virar_para(direcao)


func _virar_para(direcao: Vector3) -> void:
	# A frente dos modelos é +Z.
	_angulo_alvo = atan2(direcao.x, direcao.z)


func _direcao_pela_camera() -> Vector3:
	var entrada := Input.get_vector("andar_esquerda", "andar_direita", "andar_cima", "andar_baixo")
	var camera := get_viewport().get_camera_3d()
	if entrada == Vector2.ZERO or camera == null:
		return Vector3.ZERO
	var direita := camera.global_basis.x
	direita.y = 0.0
	direita = direita.normalized()
	var para_tras := direita.cross(Vector3.UP)
	return direita * entrada.x + para_tras * entrada.y


func _animar(carregando: bool) -> void:
	# Usa a velocidade real: se uma pedra o segura, ele para de andar no lugar.
	var real := get_real_velocity()
	var rapidez := Vector2(real.x, real.z).length()
	var andando := rapidez > 0.15
	var nome := "andar" if andando else "parado"
	if carregando:
		nome = "carregar_" + nome
	if _animacao.current_animation != nome:
		_animacao.play(nome, 0.2)
	var passo := PASSO_CARREGANDO if carregando else PASSO_ANDANDO
	_animacao.speed_scale = maxf(rapidez / passo, 0.4) if andando else 1.0
