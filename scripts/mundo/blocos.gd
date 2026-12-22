@tool
class_name Blocos
extends StaticBody3D
## Obstáculo feito só de caixas retas, que se veem e que barram. Uma cena com a lista de caixas já é um obstáculo novo.

@export var cor := Color(0.5, 0.48, 0.45)
## Cada uma é o canto de baixo e o tamanho, em metros, a partir do meio do objeto.
@export var caixas: Array[AABB] = []


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_SCENE_INSTANTIATED:
		_montar()


func _montar() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = cor
	material.roughness = 1.0
	for caixa in caixas:
		var malha := MeshInstance3D.new()
		malha.mesh = BoxMesh.new()
		malha.mesh.size = caixa.size
		malha.mesh.material = material
		malha.position = caixa.get_center()
		add_child(malha)
		var forma := CollisionShape3D.new()
		forma.shape = BoxShape3D.new()
		forma.shape.size = caixa.size
		forma.position = caixa.get_center()
		add_child(forma)
