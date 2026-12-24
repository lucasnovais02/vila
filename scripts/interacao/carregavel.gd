class_name Carregavel
extends RigidBody3D
## Objeto com física que uma pessoa pode carregar: caixa, balde.

## Nome usado por quem exige este objeto, como o poço exige "balde".
@export var tipo := "caixa"

const GRUPO := "carregaveis"
const TEMPO_PARA_POUSAR := 0.4
const TEMPO_PARA_SUBIR := 0.25
## Ao soltar, o objeto vai um pouco à frente para não cair no pé de quem solta.
const AVANCO_AO_SOLTAR := 0.17
## A partir desta distância o objeto volta a bater em quem o soltou.
const DISTANCIA_LIVRE := 0.46
## Espremido entre uma pessoa e um banco, a física arremessaria o objeto longe. Isto segura.
## Mais largo que isto, o objeto vira de lado para caber entre as mãos.
const LARGURA_ENTRE_AS_MAOS := 0.5
## No ponto de carga cabe algo desta fundura sem encostar na pessoa. O que for mais fundo vai mais para a frente.
const FUNDURA_DO_PONTO := 0.26
## Do ponto de carga até as mãos, para cima.
const ALTURA_DAS_MAOS := 0.1
const VELOCIDADE_MAXIMA := 4.5
const GIRO_MAXIMO := 8.0

## Quem está carregando. É o objeto que sabe, para duas pessoas nunca ficarem com ele.
var dono: CharacterBody3D

var _pai_original: Node
var _quem_soltou: CharacterBody3D
var _movimento: Tween
## Alguém está com a mão a caminho: já é dessa pessoa, mas ainda não saiu do lugar. Ver Pega.
var _reservado := false
## Só enquanto voa, jogado por alguém.
var _voo: Voo

@onready var _forma: CollisionShape3D = $Forma
## A interação que deixa alguém pegar este objeto.
@onready var pegar: Interagivel = $Pegar
## Faz os NPCs desviarem do objeto. Desligado nas mãos, senão quem carrega desviaria dele mesmo.
@onready var _desviar: NavigationObstacle3D = $Desviar


func _enter_tree() -> void:
	add_to_group(GRUPO)


func _ready() -> void:
	set_physics_process(false)


## Devolve falso se já está nas mãos de alguém.
func ser_pego(por_quem: CharacterBody3D, ponto: Node3D, encaixe := Transform3D.IDENTITY, espera := 0.0) -> bool:
	if not _ficar_de(por_quem):
		return false
	mudar_de_ponto(ponto, encaixe, espera)
	return true


## Passa a ser desta pessoa, e ninguém mais o pega nem esbarra nele, mas fica onde está até "ir_para_as_maos".
func ser_reservado(por_quem: CharacterBody3D) -> void:
	_reservado = _ficar_de(por_quem)


func reservado() -> bool:
	return _reservado


## A mão chegou: vai junto com ela, sem sair de onde está. "encaixe" é onde ele fica visto pelo ponto: um ponto recém-criado ainda não sabe onde está, e a conta pelo mundo erraria.
func ir_para_as_maos(ponto: Node3D, encaixe: Transform3D) -> void:
	_reservado = false
	reparent(ponto, false)
	transform = encaixe


## Quem ia pegar desistiu.
func deixar_onde_esta() -> void:
	_reservado = false
	_voltar_a_fisica(Vector3.ZERO)


## Sai das mãos já no lugar, parado.
func ser_posto(onde: Transform3D) -> void:
	_sair_das_maos()
	global_transform = onde
	_voltar_a_fisica(Vector3.ZERO)


## Se ele cabe aqui sem encostar em nada.
func cabe_em(onde: Transform3D, fora: Array[RID]) -> bool:
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = _forma.shape
	consulta.transform = onde * _forma.transform
	consulta.collision_mask = collision_mask
	consulta.exclude = fora + ([get_rid()] as Array[RID])
	return get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty()


func _ficar_de(por_quem: CharacterBody3D) -> bool:
	if dono != null:
		return false
	parar_de_voar()
	dono = por_quem
	_esquecer_quem_soltou()
	_pai_original = get_parent()
	freeze = true
	_forma.disabled = true
	pegar.set_deferred("monitorable", false)
	_desviar.avoidance_enabled = false
	return true


## Se quem o leva fica com os dois braços ocupados: anda devagar, não corre, não pula e não faz gestos.
func ocupa_os_bracos(_de_quem: Aparencia) -> bool:
	return true


## O lugar da pessoa em que ele vai.
func onde_fica(de_quem: Aparencia) -> Node3D:
	return de_quem.ponto_carga


## Como o objeto fica nas mãos, conforme o tamanho dele: mais à frente se for fundo, e mais baixo se for alto.
func encaixe_nas_maos(_de_quem: Aparencia) -> Transform3D:
	var caixa := Formas.caixa(self)
	var giro := Basis(Vector3.UP, PI / 2.0 if caixa.size.x > LARGURA_ENTRE_AS_MAOS and caixa.size.z < caixa.size.x else 0.0)
	caixa = Transform3D(giro) * caixa
	var meio := caixa.get_center()
	var frente := maxf(0.0, (caixa.size.z - FUNDURA_DO_PONTO) / 2.0)
	return Transform3D(giro, Vector3(-meio.x, ALTURA_DAS_MAOS - caixa.position.y - caixa.size.y * Maos.ALTURA_DA_PEGADA, frente - meio.z))


## Vai da mão para a cabeça, por exemplo, sem deixar de ser da mesma pessoa. Durante a espera, fica onde está.
func mudar_de_ponto(ponto: Node3D, encaixe := Transform3D.IDENTITY, espera := 0.0) -> void:
	if _movimento != null:
		_movimento.kill()
	_movimento = create_tween()
	if espera > 0.0:
		_movimento.tween_interval(espera)
		_movimento.tween_callback(reparent.bind(ponto))
	else:
		reparent(ponto)
	_movimento.tween_property(self, "transform", encaixe, TEMPO_PARA_SUBIR) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## O mesmo, sem movimento: para quando a pessoa troca de aparência.
func ir_ja_para(ponto: Node3D, encaixe: Transform3D) -> void:
	if _movimento != null:
		_movimento.kill()
	reparent(ponto)
	transform = encaixe


## Larga o objeto logo à frente, e ele cai.
func ser_solto() -> void:
	if _reservado:
		deixar_onde_esta()
		return
	_sair_das_maos()
	global_position += _avanco_possivel(dono)
	_voltar_a_fisica(dono.velocity)


## Coloca o objeto com cuidado em um ponto do chão. Até chegar lá, ainda é de quem o carregava.
func ser_pousado(ponto: Vector3) -> void:
	_sair_das_maos()
	_movimento = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_movimento.tween_property(self, "global_position", ponto + Vector3.UP * 0.01, TEMPO_PARA_POUSAR)
	_movimento.tween_property(self, "global_rotation", Vector3(0.0, global_rotation.y, 0.0), TEMPO_PARA_POUSAR)
	_movimento.chain().tween_callback(_voltar_a_fisica.bind(Vector3.ZERO))


## Sai voando das mãos de quem o jogou. Quem faz a conta é o Arremesso, e "numeros" é a tabela dele.
func ser_lancado(velocidade: Vector3, giro: Vector3, numeros: Dictionary) -> void:
	_sair_das_maos()
	_nao_nascer_na_parede()
	_voltar_a_fisica(velocidade)
	angular_velocity = giro
	pode_ser_pego(false) # no ar, ninguém o pega
	_voo = Voo.new()
	_voo.item = self
	_voo.quem_jogou = _quem_soltou
	_voo.tabela = numeros
	add_child(_voo)


func voando() -> bool:
	return _voo != null


func parar_de_voar() -> void:
	if _voo != null:
		_voo.acabar()
		_voo = null
		pode_ser_pego(true)


func pode_ser_pego(sim: bool) -> void:
	pegar.set_deferred("monitorable", sim)


## O meio do que colide, no mundo e visto por ele.
func meio() -> Vector3:
	return global_transform * meio_dele()


func meio_dele() -> Vector3:
	return _forma.position


## A altura do que ele tem de mais baixo, visto por ele: é onde apoia.
func base() -> float:
	return (_forma.transform * _forma.shape.get_debug_mesh().get_aabb()).position.y


## Metade do lado mais fino do que colide.
func meia_grossura() -> float:
	var lados := _lados()
	return lados[lados.min_axis_index()] / 2.0


## Para onde aponta o lado mais comprido do que colide, no mundo, pela ponta que está mais alta.
func comprimento() -> Vector3:
	var ponta := _forma.global_basis[_lados().max_axis_index()].normalized()
	return ponta if ponta.y >= 0.0 else -ponta


func _lados() -> Vector3:
	return _forma.shape.get_debug_mesh().get_aabb().size


func _sair_das_maos() -> void:
	if _movimento != null:
		_movimento.kill()
	reparent(_pai_original)
	global_transform = global_transform.orthonormalized() # na cabeça, o tamanho pode ser outro
	reset_physics_interpolation()


func _voltar_a_fisica(velocidade: Vector3) -> void:
	_quem_soltou = dono if is_instance_valid(dono) else null
	dono = null
	_forma.disabled = false
	pegar.set_deferred("monitorable", true)
	_desviar.avoidance_enabled = true
	if _quem_soltou != null:
		add_collision_exception_with(_quem_soltou)
		set_physics_process(true)
	reset_physics_interpolation()
	freeze = false
	linear_velocity = velocidade
	angular_velocity = Vector3.ZERO


## Chamada quando o Modo Editor ou o mapa salvo muda o objeto de lugar.
func ao_ser_posicionado() -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	sleeping = false
	parar_de_voar()
	_esquecer_quem_soltou()


func guardar() -> Dictionary:
	return {"lugar": Posicao.para_lista(global_transform)}


func restaurar(estado: Dictionary, mundo: Mundo) -> void:
	mundo.mostrar_em(self, Posicao.de_lista(estado.lugar))


func _integrate_forces(estado: PhysicsDirectBodyState3D) -> void:
	if not voando():
		estado.linear_velocity = estado.linear_velocity.limit_length(VELOCIDADE_MAXIMA)
	estado.angular_velocity = estado.angular_velocity.limit_length(_voo.giro_maximo() if voando() else GIRO_MAXIMO)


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


## Uma espada comprida jogada colada em um muro começaria com a ponta do outro lado: em pé, ela cabe.
func _nao_nascer_na_parede() -> void:
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = _forma.shape
	consulta.transform = _forma.global_transform
	consulta.collision_mask = collision_mask
	consulta.exclude = [get_rid(), dono.get_rid()]
	if not get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty():
		var centro := meio()
		global_basis = Basis(Vector3.UP, dono.global_rotation.y)
		global_position += centro - meio()


## Quanto o objeto pode ir à frente sem entrar em pedra ou pessoa.
func _avanco_possivel(quem: CharacterBody3D) -> Vector3:
	var avanco := quem.global_basis.z * AVANCO_AO_SOLTAR
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = _forma.shape
	consulta.transform = _forma.global_transform
	consulta.motion = avanco
	consulta.exclude = [get_rid(), quem.get_rid()]
	return avanco * get_world_3d().direct_space_state.cast_motion(consulta)[0]
