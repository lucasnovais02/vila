class_name Carregavel
extends RigidBody3D
## Objeto com física que uma pessoa pode carregar: caixa, balde.

## Nome usado por quem exige este objeto, como o poço exige "balde".
@export var tipo := "caixa"

const TEMPO_PARA_SUBIR := 0.25
## Ao soltar, o objeto vai um pouco à frente para não cair no pé de quem solta.
const AVANCO_AO_SOLTAR := 0.17
## A partir desta distância o objeto volta a bater em quem o soltou.
const DISTANCIA_LIVRE := 0.46
## Espremido entre uma pessoa e um banco, a física arremessaria o objeto longe. Isto segura.
const VELOCIDADE_MAXIMA := 4.5
const GIRO_MAXIMO := 8.0

var _pai_original: Node
var _quem_soltou: CharacterBody3D
var _movimento: Tween

@onready var _forma: CollisionShape3D = $Forma
@onready var _pegar: Interagivel = $Pegar


func _ready() -> void:
	set_physics_process(false)


func ser_pego(ponto: Node3D) -> void:
	_esquecer_quem_soltou()
	_pai_original = get_parent()
	freeze = true
	_forma.disabled = true
	_pegar.set_deferred("monitorable", false)
	reparent(ponto)
	_movimento = create_tween()
	_movimento.tween_property(self, "transform", Transform3D.IDENTITY, TEMPO_PARA_SUBIR) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func ser_solto(quem: CharacterBody3D) -> void:
	if _movimento != null:
		_movimento.kill()
	reparent(_pai_original)
	_forma.disabled = false
	_pegar.set_deferred("monitorable", true)
	global_position += _avanco_possivel(quem)
	_quem_soltou = quem
	add_collision_exception_with(quem)
	set_physics_process(true)
	reset_physics_interpolation()
	freeze = false
	linear_velocity = quem.velocity
	angular_velocity = Vector3.ZERO


## Chamada quando o Modo Editor ou o mapa salvo muda o objeto de lugar.
func ao_ser_posicionado() -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	sleeping = false
	_esquecer_quem_soltou()


func _integrate_forces(estado: PhysicsDirectBodyState3D) -> void:
	estado.linear_velocity = estado.linear_velocity.limit_length(VELOCIDADE_MAXIMA)
	estado.angular_velocity = estado.angular_velocity.limit_length(GIRO_MAXIMO)


## Só ligado depois de soltar, até quem soltou se afastar.
func _physics_process(_delta: float) -> void:
	var afastamento := global_position - _quem_soltou.global_position
	if Vector2(afastamento.x, afastamento.z).length() > DISTANCIA_LIVRE:
		_esquecer_quem_soltou()


func _esquecer_quem_soltou() -> void:
	if _quem_soltou != null:
		remove_collision_exception_with(_quem_soltou)
		_quem_soltou = null
		set_physics_process(false)


## Quanto o objeto pode ir à frente sem entrar em pedra ou pessoa.
func _avanco_possivel(quem: CharacterBody3D) -> Vector3:
	var avanco := quem.global_basis.z * AVANCO_AO_SOLTAR
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = _forma.shape
	consulta.transform = _forma.global_transform
	consulta.motion = avanco
	consulta.exclude = [get_rid(), quem.get_rid()]
	return avanco * get_world_3d().direct_space_state.cast_motion(consulta)[0]
