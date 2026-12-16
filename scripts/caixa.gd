class_name Caixa
extends RigidBody3D
## Caixa com física que pode ser carregada.

const TEMPO_PARA_SUBIR := 0.25
## Ao soltar, a caixa vai um pouco à frente para não cair no pé de quem solta.
const AVANCO_AO_SOLTAR := 0.17
## A partir desta distância a caixa volta a bater em quem a soltou.
const DISTANCIA_LIVRE := 0.46

var _pai_original: Node
var _quem_soltou: CharacterBody3D
var _movimento: Tween

@onready var _forma: CollisionShape3D = $Forma


func ser_pega(ponto: Node3D) -> void:
	_esquecer_quem_soltou()
	_pai_original = get_parent()
	freeze = true
	_forma.disabled = true
	reparent(ponto)
	_movimento = create_tween()
	_movimento.tween_property(self, "transform", Transform3D.IDENTITY, TEMPO_PARA_SUBIR) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func ser_solta(quem: CharacterBody3D) -> void:
	if _movimento != null:
		_movimento.kill()
	reparent(_pai_original)
	_forma.disabled = false
	global_position += _avanco_possivel(quem)
	_quem_soltou = quem
	add_collision_exception_with(quem)
	reset_physics_interpolation()
	freeze = false
	linear_velocity = quem.velocity
	angular_velocity = Vector3.ZERO


func _physics_process(_delta: float) -> void:
	if _quem_soltou == null:
		return
	var afastamento := global_position - _quem_soltou.global_position
	if Vector2(afastamento.x, afastamento.z).length() > DISTANCIA_LIVRE:
		_esquecer_quem_soltou()


func _esquecer_quem_soltou() -> void:
	if _quem_soltou != null:
		remove_collision_exception_with(_quem_soltou)
		_quem_soltou = null


## Quanto a caixa pode ir à frente sem entrar em pedra ou pessoa.
func _avanco_possivel(quem: CharacterBody3D) -> Vector3:
	var avanco := quem.global_basis.z * AVANCO_AO_SOLTAR
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = _forma.shape
	consulta.transform = _forma.global_transform
	consulta.motion = avanco
	consulta.exclude = [get_rid(), quem.get_rid()]
	return avanco * get_world_3d().direct_space_state.cast_motion(consulta)[0]
