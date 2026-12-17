class_name Humano
extends CharacterBody3D
## Corpo padrão de toda pessoa da vila: anda, corre, pula, acena, carrega, senta e interage.
## O tamanho do corpo é igual para todos, seja qual for a aparência, para portas e móveis servirem a qualquer um.
## Não decide nada. Quem decide é outro nó, que muda "direcao" e "correndo" e chama as ações.
## Hoje é o ControleJogador. Um NPC usa este mesmo corpo com outro nó decidindo.
## O visual fica em Aparencia, e nada aqui depende dele.

const TEMPO_PARA_SENTAR := 0.35
const TEMPO_DE_FALA := 2.5

@export_group("Velocidade", "velocidade_")
@export var velocidade_andando := 1.5
@export var velocidade_correndo := 3.4
@export var velocidade_carregando := 1.0

@export_group("Movimento")
@export var aceleracao := 9.0
## No ar quase não dá para mudar de direção.
@export var aceleracao_no_ar := 2.5
@export var rapidez_do_giro := 10.0
## O bastante para subir no assento de um banco (0,44 m), mas não em um muro.
@export var altura_do_pulo := 0.6
## Quanto o corpo deita para dentro da curva, em graus.
@export var inclinacao_na_curva := 9.0

## Para onde quer ir, no plano do chão. Zero para ficar parado.
var direcao := Vector3.ZERO
var correndo := false

var _angulo_alvo := 0.0
var _pulou := false
var _curva := 0.0
var _assento: Assento
## Movimento de sentar ou levantar. Enquanto dura, a pessoa não faz outra coisa.
var _transicao: Tween
## Quem chegou andando ao banco precisa soltar a direção antes de poder levantar com ela.
var _soltou_direcao := false

@onready var aparencia: Aparencia = $Aparencia
@onready var carregador: Carregador = $Carregador
@onready var interator: Interator = $Interator
@onready var _animador: AnimadorHumano = $Animador
@onready var _corpo: CollisionShape3D = $Corpo
@onready var _fala: Label3D = $Fala


func _ready() -> void:
	_angulo_alvo = rotation.y


func _physics_process(delta: float) -> void:
	if _em_transicao():
		return
	if _assento != null:
		_esperar_sentado()
		return
	_acelerar(delta)
	_girar(delta)
	move_and_slide()
	if _pulou and is_on_floor() and velocity.y <= 0.0:
		_pulou = false
		_animador.pousar()
	# Usa a velocidade real: se uma pedra o segura, ele para de andar no lugar.
	var real := get_real_velocity()
	_animador.mover(Vector2(real.x, real.z).length(), carregador.esta_carregando())


func _process(delta: float) -> void:
	var alvo := _curva * deg_to_rad(inclinacao_na_curva)
	aparencia.rotation.z = lerpf(aparencia.rotation.z, alvo, 1.0 - exp(-8.0 * delta))


# ---------- ações

func pular() -> void:
	if not pode_interagir() or carregador.esta_carregando():
		return
	var gravidade := get_gravity().length()
	velocity.y = sqrt(2.0 * altura_do_pulo * gravidade)
	_pulou = true
	_animador.pular(2.0 * velocity.y / gravidade)


func acenar() -> void:
	if not carregador.esta_carregando():
		_animador.acenar()


## Pega o que está ao alcance. Com algo nas mãos, sempre solta.
func pegar_ou_soltar() -> void:
	if carregador.esta_carregando():
		carregador.soltar()
	elif pode_interagir():
		interator.interagir(Interagivel.Modo.PEGAR)


## Usa o que está ao alcance: senta, enche o balde, fala. Sentado, levanta.
func usar() -> void:
	if _assento != null and not _em_transicao():
		levantar()
	elif pode_interagir():
		interator.interagir(Interagivel.Modo.USAR)


func sentar(assento: Assento) -> void:
	_assento = assento
	assento.ocupante = self
	_soltou_direcao = false
	_animador.sentar()
	_deslizar_para(assento.global_position, assento.global_rotation.y)


func levantar() -> void:
	var saida: Variant = _saida_do_assento()
	if saida == null:
		dizer("Não tenho espaço para levantar")
		return
	var giro := _assento.global_rotation.y
	_liberar_assento()
	_animador.levantar()
	_deslizar_para(saida, giro)


## Mostra uma fala curta em cima da cabeça.
func dizer(texto: String) -> void:
	_fala.text = texto
	_fala.show()
	$Fala/Tempo.start(TEMPO_DE_FALA)


## Vira para um ponto do mundo.
func olhar_para(ponto: Vector3) -> void:
	if _assento == null:
		_virar_para(ponto - global_position)


# ---------- quando algo de fora muda a pessoa

## Solta o que carrega e sai do assento na hora, sem animação.
func parar_tudo() -> void:
	carregador.soltar()
	if _assento != null:
		var saida: Variant = _saida_do_assento()
		sair_do_assento()
		if saida != null:
			global_position = saida
			reset_physics_interpolation()


## Chamada quando o assento deixa de existir.
func sair_do_assento() -> void:
	if _transicao != null:
		_transicao.kill()
	_liberar_assento()
	_angulo_alvo = rotation.y


## Chamada quando o Modo Editor ou o mapa salvo muda a pessoa de lugar.
func ao_ser_posicionado() -> void:
	velocity = Vector3.ZERO
	sair_do_assento()


# ---------- por dentro

func _em_transicao() -> bool:
	return _transicao != null and _transicao.is_running()


## De pé, no chão e sem estar sentando ou levantando.
func pode_interagir() -> bool:
	return _assento == null and not _em_transicao() and is_on_floor()


func _esperar_sentado() -> void:
	if direcao == Vector3.ZERO:
		_soltou_direcao = true
	elif _soltou_direcao:
		_soltou_direcao = false
		levantar()


func _liberar_assento() -> void:
	if _assento != null:
		_assento.ocupante = null
		_assento = null


func _deslizar_para(lugar: Vector3, giro: float) -> void:
	velocity = Vector3.ZERO
	_curva = 0.0
	# O giro mais curto, para não dar a volta inteira.
	_angulo_alvo = rotation.y + angle_difference(rotation.y, giro)
	_transicao = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
	_transicao.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_transicao.tween_property(self, "global_position", lugar, TEMPO_PARA_SENTAR)
	_transicao.tween_property(self, "rotation:y", _angulo_alvo, TEMPO_PARA_SENTAR)


## Primeiro lugar livre na frente do assento, ou null.
func _saida_do_assento() -> Variant:
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = _corpo.shape
	consulta.exclude = [get_rid()]
	for lado: float in [0.0, 0.4, -0.4, 0.8, -0.8]:
		var lugar := _assento.to_global(Vector3(lado, 0.02, 0.62))
		consulta.transform = Transform3D(Basis.IDENTITY, lugar + _corpo.position + Vector3.UP * 0.06)
		if get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty():
			return lugar
	return null


func _acelerar(delta: float) -> void:
	var maxima := velocidade_andando
	if carregador.esta_carregando():
		maxima = velocidade_carregando # carregando não dá para correr
	elif correndo:
		maxima = velocidade_correndo
	var plana := Vector3(velocity.x, 0.0, velocity.z)
	plana = plana.move_toward(direcao * maxima, (aceleracao if is_on_floor() else aceleracao_no_ar) * delta)
	velocity.x = plana.x
	velocity.z = plana.z
	if not is_on_floor():
		velocity += get_gravity() * delta


func _girar(delta: float) -> void:
	_virar_para(direcao)
	var antes := rotation.y
	rotation.y = lerp_angle(rotation.y, _angulo_alvo, 1.0 - exp(-rapidez_do_giro * delta))
	# Só deita na curva quando está rápido.
	var rapidez := Vector2(velocity.x, velocity.z).length()
	var embalo := clampf((rapidez - velocidade_andando) / velocidade_andando, 0.0, 1.0)
	_curva = -clampf(angle_difference(antes, rotation.y) / delta / 4.0, -1.0, 1.0) * embalo


func _virar_para(para_onde: Vector3) -> void:
	# A frente dos modelos é +Z.
	if Vector2(para_onde.x, para_onde.z).length() > 0.01:
		_angulo_alvo = atan2(para_onde.x, para_onde.z)
