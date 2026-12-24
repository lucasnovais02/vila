extends RefCounted
## Mede a mão contra o objeto que ela segura, triângulo por triângulo: para a palma, os dedos, as pontas e o polegar, quanto falta para encostar e quanto entra. O estúdio usa nas cenas com "foco" em uma mão.
## A pele é calculada dentro de "skeleton_updated", o único momento em que a pose já tem as mãos por cima do movimento.

const PARTES := {"Hand": "palma", "Fingers": "dedos", "Pontas": "pontas", "Unhas": "pontas", "Thumb": "polegar", "PontaThumb": "polegar"}
## Um vértice é da parte cujo osso manda nele mais que isto.
const MANDA := 0.5
## Rumos tortos, para o raio não passar por cima de uma aresta. Está dentro se a maioria disser que sim.
const RUMOS: Array[Vector3] = [Vector3(0.31, 0.87, 0.39), Vector3(-0.74, 0.21, 0.64), Vector3(0.52, -0.43, -0.74)]


## Para cada parte, em milímetros: {"falta": o vértice mais perto, "entra": o mais fundo}.
static func medir(quem: Humano, item: Node3D, lado: String) -> Dictionary:
	var esqueleto: Skeleton3D = quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	var faces := PackedVector3Array()
	var medida := {}
	await esqueleto.skeleton_updated
	for malha: MeshInstance3D in item.find_children("*", "MeshInstance3D", true, false):
		for ponto in malha.mesh.get_faces():
			faces.append(malha.global_transform * ponto)
	for malha: MeshInstance3D in quem.aparencia.find_children("*", "MeshInstance3D", true, false):
		if malha.skin != null and malha.mesh != null and malha.is_visible_in_tree():
			_medir_malha(malha, esqueleto, lado, faces, medida)
	return medida


static func _medir_malha(malha: MeshInstance3D, esqueleto: Skeleton3D, lado: String, faces: PackedVector3Array, medida: Dictionary) -> void:
	var poses: Array[Transform3D] = []
	var partes: Array[String] = []
	for b in malha.skin.get_bind_count():
		var nome := String(malha.skin.get_bind_name(b))
		var osso := esqueleto.find_bone(nome) if nome != "" else malha.skin.get_bind_bone(b)
		nome = esqueleto.get_bone_name(osso)
		poses.append(esqueleto.global_transform * esqueleto.get_bone_global_pose(osso) * malha.skin.get_bind_pose(b))
		partes.append(PARTES.get(Dedos.fileira_do(nome.trim_suffix(lado)), "") if nome.ends_with(lado) else "")
	for s in malha.mesh.get_surface_count():
		var dados := malha.mesh.surface_get_arrays(s)
		var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
		var ossos: PackedInt32Array = dados[Mesh.ARRAY_BONES]
		var pesos: PackedFloat32Array = dados[Mesh.ARRAY_WEIGHTS]
		var n := pesos.size() / pontos.size()
		for p in pontos.size():
			var parte := ""
			var lugar := Vector3.ZERO
			for i in range(p * n, p * n + n):
				lugar += poses[ossos[i]] * pontos[p] * pesos[i]
				if pesos[i] > MANDA:
					parte = partes[ossos[i]]
			if parte != "":
				var longe := _distancia(lugar, faces)
				var dela: Dictionary = medida.get_or_add(parte, {"falta": INF, "entra": 0.0})
				if longe < 0.0:
					dela.entra = maxf(dela.entra, -longe * 1000.0)
				dela.falta = minf(dela.falta, maxf(longe, 0.0) * 1000.0)


## Até a superfície, em metros. Negativa do lado de dentro.
static func _distancia(ponto: Vector3, faces: PackedVector3Array) -> float:
	var perto := INF
	var cruza := [0, 0, 0]
	for f in range(0, faces.size(), 3):
		perto = minf(perto, _ate_a_face(ponto, faces[f], faces[f + 1], faces[f + 2]))
		for r in 3:
			if Geometry3D.ray_intersects_triangle(ponto, RUMOS[r], faces[f], faces[f + 1], faces[f + 2]) != null:
				cruza[r] += 1
	return -perto if cruza.filter(func(vezes: int) -> bool: return vezes % 2 == 1).size() >= 2 else perto


static func _ate_a_face(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> float:
	var normal := (b - a).cross(c - a)
	if normal.is_zero_approx():
		return INF
	normal = normal.normalized()
	var no_plano := p - normal * normal.dot(p - a)
	if (b - a).cross(no_plano - a).dot(normal) >= 0.0 and (c - b).cross(no_plano - b).dot(normal) >= 0.0 and (a - c).cross(no_plano - c).dot(normal) >= 0.0:
		return absf(normal.dot(p - a))
	var menor := INF
	for aresta: Array in [[a, b], [b, c], [c, a]]:
		menor = minf(menor, p.distance_to(Geometry3D.get_closest_point_to_segment(p, aresta[0], aresta[1])))
	return menor
