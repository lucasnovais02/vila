class_name Formas
## Mede a forma de verdade de um objeto, pela malha que aparece: o tamanho dele, e onde um raio toca.
## Serve para as mãos acharem a superfície e para o Modo Editor achar o que está sob o mouse.

## Triângulos de cada malha, guardados no primeiro uso.
static var _triangulos: Dictionary[Mesh, TriangleMesh] = {}


static func malhas(objeto: Node) -> Array[MeshInstance3D]:
	var achadas: Array[MeshInstance3D] = []
	achadas.assign(objeto.find_children("*", "MeshInstance3D", true, false))
	return achadas


## O tamanho e o lugar do objeto, visto por ele mesmo.
static func caixa(objeto: Node3D) -> AABB:
	var toda := AABB()
	var para_o_objeto := objeto.global_transform.affine_inverse()
	for malha in malhas(objeto):
		var uma := para_o_objeto * malha.global_transform * malha.get_aabb()
		toda = uma if toda.size == Vector3.ZERO else toda.merge(uma)
	return toda


## Onde o raio toca esta malha: {"position", "normal"}, no mundo. Vazio se não toca.
static func toque(malha: MeshInstance3D, de: Vector3, rumo: Vector3) -> Dictionary:
	var para_local := malha.global_transform.affine_inverse()
	var o := para_local * de
	var d := (para_local.basis * rumo).normalized()
	if malha.mesh == null or malha.mesh.get_aabb().intersects_ray(o, d) == null:
		return {}
	if not _triangulos.has(malha.mesh):
		_triangulos[malha.mesh] = malha.mesh.generate_triangle_mesh()
	var achado := _triangulos[malha.mesh].intersect_ray(o, d)
	if achado.is_empty():
		return {}
	return {
		"position": malha.global_transform * (achado.position as Vector3),
		"normal": (para_local.basis.transposed() * (achado.normal as Vector3)).normalized(),
	}


## O primeiro toque do raio no objeto inteiro.
static func toque_no_objeto(objeto: Node3D, de: Vector3, rumo: Vector3) -> Dictionary:
	var primeiro := {}
	for malha in malhas(objeto):
		var um := toque(malha, de, rumo) if malha.visible else {}
		if not um.is_empty() and (primeiro.is_empty() or de.distance_to(um.position) < de.distance_to(primeiro.position)):
			primeiro = um
	return primeiro
