class_name Anel
extends MultiMeshInstance3D
## O anel de cubinhos no chão, em volta de quem o golpe do jogador vai acertar. O tamanho e a cor estão em "anel", em dados/combate.json.

var _quem: Node3D


func _ready() -> void:
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var jeito: Dictionary = Luta.regras.anel
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(jeito.cor)
	material.roughness = 1.0
	var cubo := BoxMesh.new()
	cubo.size = Vector3(jeito.lado, jeito.alto, jeito.lado)
	cubo.material = material
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = cubo
	multimesh.instance_count = jeito.cubos
	for i in multimesh.instance_count:
		var onde: Vector3 = Vector3.BACK.rotated(Vector3.UP, TAU * i / multimesh.instance_count) * jeito.raio
		multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, onde + Vector3.UP * jeito.alto))
	hide()


## Chamada a cada passo da física. Com null, some.
func marcar(quem: Node3D) -> void:
	visible = quem != null
	if quem == null:
		return
	global_position = quem.global_position
	if quem != _quem:
		_quem = quem
		reset_physics_interpolation() # não atravessa o chão de um para o outro
