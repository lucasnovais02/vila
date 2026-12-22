extends "res://testes/base.gd"
## Todo cabelo cobre o crânio de toda cabeça careca: no alto e atrás. A testa e as orelhas ficam livres. As medidas são as do cortar_cabelo.mjs.

## Metros acima do osso da cabeça: o meio do crânio, e de onde para cima ele tem de estar coberto, no alto e atrás.
const MEIO := 0.17
const ALTO := 0.26
const ATRAS := 0.19
## De onde a linha parte, por fora do cabelo, e quanto do crânio pode aparecer.
const LONGE := 1.0
const ACEITO := 0.01


func testar() -> void:
	var cabelos := {}
	for nome in Montagem.opcoes("cabelo"):
		var malha := TriangleMesh.new()
		malha.create_from_faces(_pontos("cabelos/" + nome, "cabelo"))
		cabelos[nome] = malha
	var carecas := Array(Montagem.opcoes("cabeca")).filter(func(nome: String) -> bool: return Montagem.medidas_de(nome).has("careca") and ResourceLoader.exists("res://vila_modelos/cabecas/%s.glb" % nome))
	conferir("há cabelos e cabeças carecas", cabelos.size() >= 4 and carecas.size() >= 2, [cabelos.keys(), carecas])
	for careca: String in carecas:
		var couro := Array(_pontos("cabecas/" + careca, "cabeca")).filter(func(p: Vector3) -> bool: return p.y > ALTO or p.y > ATRAS and p.z < 0.0)
		conferir("%s tem crânio" % careca, couro.size() > 100, couro.size())
		for nome: String in cabelos:
			var fora := couro.filter(func(p: Vector3) -> bool: return not _coberto(cabelos[nome], p)).size() / float(couro.size())
			conferir("%s cobre a %s" % [nome, careca], fora <= ACEITO, fora)


func _coberto(cabelo: TriangleMesh, p: Vector3) -> bool:
	var meio := Vector3(0, MEIO, 0)
	var rumo := (p - meio).normalized()
	var toque := cabelo.intersect_segment(meio + rumo * LONGE, meio)
	return not toque.is_empty() and toque.position.distance_to(meio) >= p.distance_to(meio) - 0.0005


## Os pontos da peça, medidos a partir do osso da cabeça, que é por onde o jogo junta as peças.
func _pontos(arquivo: String, peca: String) -> PackedVector3Array:
	var modelo: Node3D = (load("res://vila_modelos/%s.glb" % arquivo) as PackedScene).instantiate()
	var malha: MeshInstance3D = modelo.find_child(peca, true, false)
	var osso := Vector3.ZERO
	for i in malha.skin.get_bind_count():
		if malha.skin.get_bind_name(i) == "Head":
			osso = malha.skin.get_bind_pose(i).affine_inverse().origin
	var pontos := malha.mesh.get_faces()
	for i in pontos.size():
		pontos[i] -= osso
	modelo.free()
	return pontos
