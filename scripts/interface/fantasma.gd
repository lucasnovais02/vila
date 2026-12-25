class_name Fantasma
extends Node3D
## O objeto como vai ficar, transparente, no lugar em que a pessoa quer pôr. Verde se dá, vermelho se não.

const DA := Color(0.35, 1.0, 0.45, 0.45)
const NAO_DA := Color(1.0, 0.25, 0.2, 0.45)

var _de_quem: Node3D
var _material := StandardMaterial3D.new()


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hide()


func mostrar(item: Node3D, onde: Transform3D, da: bool) -> void:
	if item != _de_quem:
		_copiar(item)
	_material.albedo_color = DA if da else NAO_DA
	global_transform = onde
	show()


func _copiar(item: Node3D) -> void:
	_de_quem = item
	for antiga in get_children():
		antiga.queue_free()
	for malha in Formas.malhas(item):
		var copia := MeshInstance3D.new()
		copia.mesh = malha.mesh
		copia.material_override = _material
		copia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(copia)
		copia.transform = item.global_transform.affine_inverse() * malha.global_transform
