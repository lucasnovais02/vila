class_name Estatura
extends Node
## A altura do corpo que esbarra nas coisas: em pé, agachado ou encolhido para rolar. E se ele cabe em um lugar.

## Altura do corpo agachado, para passar por baixo das coisas.
const ALTURA_AGACHADO := 1.2
## Até onde vão um soco e um passo largo, e a altura a partir da qual algo é parede e não chão. Em metros.
const AO_ALCANCE := 1.0
const ACIMA_DO_CHAO := 0.1

@export var humano: Humano
@export var _corpo: CollisionShape3D

var agachado := false

@onready var _forma_em_pe: CapsuleShape3D = _corpo.shape


## Agachada, a pessoa é mais baixa e mais lenta.
func agachar() -> void:
	if agachado or not humano.pode_interagir() or humano.carregador.esta_carregando():
		return
	humano.luta.sair_da_guarda()
	humano.carregador.soltar_mao()
	agachado = true
	_mudar_altura_do_corpo(ALTURA_AGACHADO)
	humano.animador.mudar_postura("agachado")
	humano.carregador.acertar()


## Fica em pé, se estava agachada. Devolve falso se algo em cima não deixa.
func em_pe() -> bool:
	if agachado and cabe_em(humano.global_position):
		agachado = false
		_mudar_altura_do_corpo(_forma_em_pe.height)
		humano.animador.mudar_postura("")
		humano.carregador.acertar()
	return not agachado


## Se o corpo cabe de pé neste ponto do chão.
func cabe_em(lugar: Vector3) -> bool:
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = _forma_em_pe
	consulta.exclude = [humano.get_rid()]
	consulta.transform.origin = lugar + Vector3.UP * (_forma_em_pe.height / 2.0 + 0.06)
	return humano.get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty()


## Se há alguma coisa parada ao alcance dos braços ou das pernas, fora o chão.
func perto_de_parede() -> bool:
	var volta := CylinderShape3D.new()
	volta.radius = AO_ALCANCE
	volta.height = _forma_em_pe.height - ACIMA_DO_CHAO
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = volta
	consulta.collision_mask = 1
	consulta.exclude = [humano.get_rid()]
	consulta.transform.origin = humano.global_position + Vector3.UP * (ACIMA_DO_CHAO + volta.height / 2.0)
	return humano.get_world_3d().direct_space_state.intersect_shape(consulta, 4).any(func(achado: Dictionary) -> bool: return achado.collider is StaticBody3D)


## Só o volume, sem mudar a postura: para rolar por baixo das coisas. Sem espaço para voltar, fica agachada.
func encolher(sim: bool) -> void:
	humano.passo.esquecer_queda()
	if sim:
		_mudar_altura_do_corpo(ALTURA_AGACHADO)
	elif not agachado and cabe_em(humano.global_position):
		_mudar_altura_do_corpo(_forma_em_pe.height)
	elif not agachado:
		agachado = true
		humano.animador.mudar_postura("agachado")
		humano.carregador.acertar()


func _mudar_altura_do_corpo(altura: float) -> void:
	var forma := _forma_em_pe
	if altura != _forma_em_pe.height:
		forma = _forma_em_pe.duplicate() # a de pé é a mesma para todas as pessoas
		forma.height = altura
	_corpo.shape = forma
	_corpo.position.y = altura / 2.0
