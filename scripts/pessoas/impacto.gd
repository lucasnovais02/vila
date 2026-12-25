class_name Impacto
## O sinal de que um golpe acertou: lascas em cubinhos que voam e somem. Vermelhas quando fere, claras quando a defesa segura.

const FERIU := Color(0.55, 0.05, 0.05)
const DEFENDEU := Color(0.95, 0.88, 0.65)
## Da madeira em que algo cravou.
const LASCOU := Color(0.62, 0.43, 0.25)
const LASCAS := 14
const TEMPO := 0.5
const LADO := 0.04

static var _malhas: Dictionary[Color, BoxMesh] = {}


static func mostrar(pai: Node, onde: Vector3, rumo: Vector3, cor: Color) -> void:
	var lascas := CPUParticles3D.new()
	lascas.mesh = _malha(cor)
	lascas.amount = LASCAS
	lascas.lifetime = TEMPO
	lascas.one_shot = true
	lascas.explosiveness = 1.0
	lascas.direction = rumo + Vector3.UP * 0.5
	lascas.spread = 40.0
	lascas.initial_velocity_min = 1.0
	lascas.initial_velocity_max = 2.6
	lascas.scale_amount_min = 0.5
	pai.add_child(lascas)
	lascas.global_position = onde
	lascas.emitting = true
	lascas.finished.connect(lascas.queue_free)


static func _malha(cor: Color) -> BoxMesh:
	if not _malhas.has(cor):
		var material := StandardMaterial3D.new()
		material.albedo_color = cor
		material.roughness = 1.0
		_malhas[cor] = BoxMesh.new()
		_malhas[cor].size = Vector3.ONE * LADO
		_malhas[cor].material = material
	return _malhas[cor]
