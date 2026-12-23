class_name Curva
extends MultiMeshInstance3D
## A mira do arremesso: cubinhos no caminho do objeto, a sombra dele no chão e uma marca onde cai. Fica de outra cor se vai acertar alguém.

const CUBO := 0.09
const MARCA := 0.4
const FINA := 0.012
## Um cubinho a cada tantos metros.
const ESPACO := 0.3
const CAMINHO := Color(1.0, 1.0, 1.0)
const SOMBRA := Color(0.12, 0.1, 0.08)
const EM_ALGUEM := Color(0.9, 0.12, 0.05)


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = BoxMesh.new()
	multimesh.mesh.size = Vector3.ONE
	multimesh.mesh.material = material
	hide()


## Recebe o que Arremesso.trajetoria devolve.
func mostrar(conta: Dictionary) -> void:
	var lugares: Array[Vector3] = []
	var falta := ESPACO
	for i in range(1, conta.pontos.size()):
		falta -= conta.pontos[i].distance_to(conta.pontos[i - 1])
		if falta <= 0.0:
			falta += ESPACO
			lugares.append(conta.pontos[i])
	var no_alvo: bool = conta.alvo != null and conta.alvo.is_in_group(Luta.ALVOS)
	var cor := EM_ALGUEM if no_alvo else CAMINHO
	multimesh.instance_count = lugares.size() * 2 + 2
	for i in lugares.size():
		_por(i * 2, lugares[i], Vector3.ONE * CUBO, cor)
		_por(i * 2 + 1, _no_chao(lugares[i]), Vector3(CUBO, FINA, CUBO), SOMBRA)
	_por(multimesh.instance_count - 2, conta.fim, Vector3.ONE * CUBO * 1.5, cor)
	_por(multimesh.instance_count - 1, _no_chao(conta.fim), Vector3(MARCA, FINA, MARCA), cor)


func _por(qual: int, onde: Vector3, tamanho: Vector3, cor: Color) -> void:
	multimesh.set_instance_transform(qual, Transform3D(Basis.from_scale(tamanho), onde))
	multimesh.set_instance_color(qual, cor)


## O que estiver embaixo: chão, caixa ou muro.
func _no_chao(ponto: Vector3) -> Vector3:
	var raio := PhysicsRayQueryParameters3D.create(ponto + Vector3.UP * CUBO, ponto + Vector3.DOWN * 20.0, 1)
	var chao := get_world_3d().direct_space_state.intersect_ray(raio)
	return (chao.position if not chao.is_empty() else ponto) + Vector3.UP * FINA
