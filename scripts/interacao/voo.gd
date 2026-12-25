class_name Voo
extends Node
## O que um Carregavel ganha ao ser jogado, e perde quando para: rebate, machuca e não atravessa parede. O que é afiado crava na madeira.
## O dano vem do peso e da rapidez na hora da batida. Objeto parado, largado ou rolando devagar não machuca. Os números estão em dados/arremesso.json.

const CONTATOS := 4

static var _material: PhysicsMaterial

var item: Carregavel
var quem_jogou: CharacterBody3D
var tabela: Dictionary
## Em quantos segundos deve bater, para quem vai de ponta. Zero, segue o giro com que saiu.
var chega_em := 0.0

var _ha := 0.0
## A rapidez antes da batida: depois dela, a física já a mudou.
var _antes := Vector3.ZERO
var _tocou := false
var _ja_bateu: Array[Node] = []
var _material_dele: PhysicsMaterial
## Só o que é afiado tem: ver "crava", em dados/classes_de_item.json.
var _corte: Node3D
var _afiado: Dictionary = {}
## Como saiu da mão.
var _saiu: Quaternion
var _de_ponta := false


func _ready() -> void:
	name = "Voo"
	if _material == null:
		_material = PhysicsMaterial.new()
		_material.bounce = tabela.voo.quique
		_material.friction = tabela.voo.atrito
	_material_dele = item.physics_material_override
	item.physics_material_override = _material
	item.contact_monitor = true
	item.max_contacts_reported = CONTATOS
	item.continuous_cd = true
	_frear(0.0)
	_antes = item.linear_velocity
	_saiu = item.global_basis.get_rotation_quaternion()
	if afiado(item):
		_corte = (item as ObjetoDeMao).corte
		_afiado = (item as ObjetoDeMao).dados().crava
		_de_ponta = chega_em > 0.0
		chega_em -= item.meio().distance_to(_corte.global_position) / maxf(_antes.length(), 0.1)


static func afiado(qual: Carregavel) -> bool:
	return qual is ObjetoDeMao and qual.corte != null and qual.dados().has("crava")


## O limite do giro enquanto voa. O da rapidez é a força de quem joga.
func giro_maximo() -> float:
	return tabela.voo.giro_maximo


func acabar() -> void:
	item.physics_material_override = _material_dele
	item.contact_monitor = false
	item.max_contacts_reported = 0
	item.continuous_cd = false
	item.linear_damp_mode = RigidBody3D.DAMP_MODE_COMBINE
	item.angular_damp_mode = RigidBody3D.DAMP_MODE_COMBINE
	item.linear_damp = 0.0
	item.angular_damp = 0.0
	set_physics_process(false)
	queue_free()


func _physics_process(delta: float) -> void:
	_ha += delta
	if _corte != null and not _tocou:
		if _cravou(delta):
			return
		if _de_ponta:
			_apontar(delta)
	for corpo: Node in item.get_colliding_bodies():
		if not _tocou:
			_tocou = true
			_frear(tabela.voo.freio_no_chao)
			item.pode_ser_pego(true)
		if not corpo in _ja_bateu and corpo != quem_jogou:
			_ja_bateu.append(corpo)
			_bater(corpo)
	_antes = item.linear_velocity
	if _tocou and _antes.length() < tabela.voo.acaba_abaixo_de or _ha > tabela.voo.dura_no_maximo:
		item.parar_de_voar()


# ---------- cravar

## Olha o caminho do próximo passo, porque depois da batida ele já rebateu.
func _cravou(delta: float) -> bool:
	var como: Dictionary = tabela.cravar
	var anda := item.linear_velocity
	var rumo := anda.normalized()
	var ponta := _corte.global_position
	var consulta := PhysicsRayQueryParameters3D.create(ponta - rumo * como.olha_de, ponta + anda * delta * 1.5, item.collision_mask, [item.get_rid()])
	if is_instance_valid(quem_jogou):
		consulta.exclude = consulta.exclude + [quem_jogou.get_rid()]
	var achado := item.get_world_3d().direct_space_state.intersect_ray(consulta)
	if achado.is_empty():
		return false
	var em := Materiais.item_de(achado.collider)
	var torto := cos(deg_to_rad(como.graus))
	if not Materiais.crava(em) or anda.length() < como.rapidez_minima or _corte.global_basis.z.normalized().dot(rumo) < torto or (achado.normal as Vector3).dot(-rumo) < torto:
		return false
	_bater(achado.collider)
	var entra: Vector3 = achado.position + rumo * _afiado.fundo - ponta
	Impacto.mostrar(em.get_parent(), achado.position, achado.normal, Impacto.LASCOU)
	item.cravar(em, item.global_transform.translated(entra))
	return true


## No ar, dá as voltas da tabela e chega com o corte para a frente. Sem voltas, a ponta segue a curva, como a de uma flecha.
func _apontar(delta: float) -> void:
	var rumo := item.linear_velocity.normalized()
	var lado := Vector3.UP.cross(rumo).normalized()
	if lado == Vector3.ZERO:
		return
	var falta := maxf(0.0, 1.0 - _ha / maxf(chega_em, delta))
	var certo := Basis(lado, -TAU * tabela.voltas.get(item.tipo, 0) * falta) * Basis(lado, rumo.cross(lado), rumo)
	var no_item := (item.global_basis.inverse() * _corte.global_basis).orthonormalized()
	var quer := (certo * no_item.inverse()).get_rotation_quaternion()
	quer = _saiu.slerp(quer, smoothstep(0.0, tabela.cravar.endireita, _ha))
	var giro := (quer * item.global_basis.get_rotation_quaternion().inverse()).normalized()
	if giro.w < 0.0:
		giro = -giro
	item.angular_velocity = giro.get_axis() * giro.get_angle() / delta if giro.get_angle() > 0.0001 else Vector3.ZERO


func _bater(corpo: Node) -> void:
	if not corpo.is_in_group(Luta.ALVOS) or not corpo.call("aceita_golpe"):
		return
	var batida: Dictionary = tabela.batida
	var contra: Vector3 = _antes - (corpo.velocity if corpo is CharacterBody3D else Vector3.ZERO)
	if contra.length() < batida.rapidez_minima:
		return
	var golpe := golpe_de(item.mass, contra.length(), batida)
	var defendeu: bool = corpo.call("ser_atingido", _antes.slide(Vector3.UP).normalized(), golpe, item.meio())
	item.linear_velocity *= batida.sobra_na_defesa if defendeu else batida.sobra_na_pessoa


## Peso em kg e rapidez em m/s viram um golpe como os de dados/golpes.json.
static func golpe_de(peso: float, rapidez: float, batida: Dictionary) -> Dictionary:
	var joules := 0.5 * peso * rapidez * rapidez
	var golpe := {"dano": clampi(roundi(joules / batida.joules_por_dano), 1, int(batida.dano_maximo))}
	for reacao: Dictionary in batida.reacoes: # da mais forte à mais fraca
		if joules >= reacao.desde:
			return golpe.merged(reacao)
	return golpe


## No ar não há freio, para a curva mostrada valer. Depois da batida, mais que o de sempre, para não rolar meio mapa.
func _frear(quanto: float) -> void:
	item.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	item.angular_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	item.linear_damp = quanto
	item.angular_damp = quanto
