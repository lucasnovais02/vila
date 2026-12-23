class_name Voo
extends Node
## O que um Carregavel ganha ao ser jogado, e perde quando para: rebate, machuca e não atravessa parede.
## O dano vem do peso e da rapidez na hora da batida. Objeto parado, largado ou rolando devagar não machuca. Os números estão em dados/arremesso.json.

const CONTATOS := 4

static var _material: PhysicsMaterial

var item: Carregavel
var quem_jogou: CharacterBody3D
var tabela: Dictionary

var _ha := 0.0
## A rapidez antes da batida: depois dela, a física já a mudou.
var _antes := Vector3.ZERO
var _tocou := false
var _ja_bateu: Array[Node] = []
var _material_dele: PhysicsMaterial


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
