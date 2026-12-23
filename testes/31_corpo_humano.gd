extends "res://testes/base.gd"
## Os movimentos ficam dentro do que um corpo humano consegue, as juntas grandes têm o osso de meia dobra, que segura o volume da pele,
## e os dedos têm uma junta no meio, para o punho fechar.

const CORPO := "mulher_p2"
## Outros corpos em que o braço também não vai para trás demais. O homem tem a postura "firme", que inclina o peito e abre os braços.
const TAMBEM: Array[String] = ["homem_p2", "homem_p5", "homem_p6", "homem_p7", "homem_p8", "homem_p12"]
## Graus. Para trás, um braço não passa muito disso.
const BRACO_PARA_TRAS := 60.0
## Quanto o cotovelo já precisa estar dobrado para o lado importar.
const QUASE_RETO := 14.0
const MEIOS := {"Ombro": "UpperArm", "Cotovelo": "Forearm", "Virilha": "Thigh", "Joelho": "Shin"}

var _esqueleto: Skeleton3D


func testar() -> void:
	var pessoa := Montagem.montar({"cabeca": CORPO, "corpo": CORPO})
	mundo.add_child(pessoa)
	_esqueleto = pessoa.find_children("*", "Skeleton3D", true, false)[0]
	var tocador := pessoa.animacoes
	for animacao in tocador.get_animation_list():
		_esqueleto.reset_bone_poses()
		tocador.play(animacao, 0.0)
		var atras := 0.0
		var errado := 0.0
		for q in 24:
			tocador.seek(tocador.get_animation(animacao).length * q / 24.0, true)
			for lado: String in [".L", ".R"]:
				atras = maxf(atras, _braco_para_tras(lado))
				errado = maxf(errado, _cotovelo_errado(lado))
		conferir("%s: o braço não vai para trás demais" % animacao, atras <= BRACO_PARA_TRAS, atras)
		conferir("%s: o cotovelo dobra para o lado certo" % animacao, errado < 12.0, errado)

	tocador.play(pessoa.animacao("correr"), 0.0)
	tocador.seek(0.2, true)
	for meio: String in MEIOS:
		var junta := _giro(MEIOS[meio] + ".L")
		conferir("%s gira metade" % meio, absf(_giro(meio + ".L") - junta * 0.5) < 2.0, [_giro(meio + ".L"), junta])
	tocador.play(pessoa.animacao("guarda"), 0.0)
	tocador.seek(0.5, true)
	for lado: String in [".L", ".R"]:
		# pelas posições dos ossos, que não se confundem com o giro de cada um em volta de si
		var junta := rad_to_deg(_rumo("Hand" + lado, "Fingers" + lado).angle_to(_rumo("Fingers" + lado, "Pontas" + lado)))
		conferir("em guarda, o dedo%s dobra, e a ponta vem junto" % lado, junta > 30.0, junta)
	pessoa.free()
	for corpo in TAMBEM:
		await _braco_nao_vai_para_tras(corpo)


func _braco_nao_vai_para_tras(corpo: String) -> void:
	var pessoa := Montagem.montar({"cabeca": corpo, "corpo": corpo})
	mundo.add_child(pessoa)
	_esqueleto = pessoa.find_children("*", "Skeleton3D", true, false)[0]
	var tocador := pessoa.animacoes
	for animacao in tocador.get_animation_list():
		_esqueleto.reset_bone_poses()
		tocador.play(animacao, 0.0)
		var atras := 0.0
		for q in 24:
			tocador.seek(tocador.get_animation(animacao).length * q / 24.0, true)
			for lado: String in [".L", ".R"]:
				atras = maxf(atras, _braco_para_tras(lado))
		conferir("%s, %s: o braço não vai para trás demais" % [corpo, animacao], atras <= BRACO_PARA_TRAS, atras)
	pessoa.free()


func _rumo(de: String, ate: String) -> Vector3:
	return (_onde(ate).origin - _onde(de).origin).normalized()


func _onde(osso: String) -> Transform3D:
	return _esqueleto.get_bone_global_pose(_esqueleto.find_bone(osso))


func _repouso(osso: String) -> Transform3D:
	return _esqueleto.get_bone_global_rest(_esqueleto.find_bone(osso))


## A direção como seria com este osso em repouso.
func _solto(osso: String, rumo: Vector3) -> Vector3:
	return (_onde(osso).basis.orthonormalized() * _repouso(osso).basis.orthonormalized().inverse()).inverse() * rumo


func _braco_para_tras(lado: String) -> float:
	var braco := _solto("Chest", _rumo("UpperArm" + lado, "Forearm" + lado))
	return rad_to_deg(Vector3.DOWN.angle_to(braco)) if braco.z < -absf(braco.x) else 0.0


func _cotovelo_errado(lado: String) -> float:
	var reto := (_repouso("Forearm" + lado).origin - _repouso("UpperArm" + lado).origin).normalized()
	var dobra := _solto("UpperArm" + lado, _rumo("Forearm" + lado, "Hand" + lado))
	var quanto := rad_to_deg(reto.angle_to(dobra))
	var certo := dobra.slide(reto).normalized().z
	return quanto * (1.0 - certo) / 2.0 if quanto > QUASE_RETO and certo < 0.5 else 0.0


func _giro(osso: String) -> float:
	var i := _esqueleto.find_bone(osso)
	return rad_to_deg(_esqueleto.get_bone_pose_rotation(i).angle_to(_esqueleto.get_bone_rest(i).basis.get_rotation_quaternion()))
