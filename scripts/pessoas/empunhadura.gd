class_name Empunhadura
extends SkeletonModifier3D
## O braço de quem tem um objeto em uma das mãos, por cima do movimento. O objeto vai preso à mão direita, e o braço balança com o passo.
## Aqui fica o que passa disso: a pose do braço, como a caneca erguida, e a outra mão, que segura o segundo cabo da ferramenta.
## Os dedos são da peça Dedos. Quem cria e chama é a Aparencia.

const DIREITA := ".R"
const ESQUERDA := ".L"
const TEMPO_PARA_CHEGAR := 0.25
## A esquerda chega depois, quando a ferramenta já saiu do ombro.
const TEMPO_DA_ESQUERDA := 0.45

## O objeto cujo segundo cabo a mão esquerda segura.
var _objeto: ObjetoDeMao
## Onde o cabo dele fica nesta mão: ver ObjetoDeMao.ate_o_cabo.
var _ate_o_cabo := Vector3.ZERO
## Cujo +Z é a frente da pessoa.
var _pessoa: Aparencia
## Onde o objeto se prende, visto pelo osso da mão.
var _na_mao: Transform3D
## A pose de onde cada braço vem e a de para onde vai, contadas da junta da cabeça, e quanto já foi, de 0 a 1. A esquerda só entra na pose que fala dela, como a guarda com a espada.
var _de := {}
var _para := {}
var _foi := 1.0
var _peso := 0.0
var _peso_da_outra := 0.0
var _peso_da_esquerda := 0.0
var _braco: Tween
var _outra: Tween


func _init(de_quem: Aparencia = null, na_mao := Transform3D.IDENTITY) -> void:
	_pessoa = de_quem
	_na_mao = na_mao
	name = "Empunhadura"
	active = false


## A "direita" de uma pose de dados/poses_das_maos.json, a "esquerda", se houver, e o "tronco", que são os graus que ele se inclina para a frente. Vazia, o braço volta ao movimento.
func por_o_braco(pose: Dictionary, segundos := TEMPO_PARA_CHEGAR) -> void:
	if pose.is_empty() and _peso == 0.0:
		return
	if _braco != null:
		_braco.kill()
	_braco = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not pose.is_empty():
		var nova := {"tronco": pose.get("tronco", 0.0), DIREITA: _contato(pose.direita)}
		if pose.has("esquerda"):
			nova[ESQUERDA] = _contato(pose.esquerda)
		elif _para.has(ESQUERDA):
			nova[ESQUERDA] = _para[ESQUERDA] # de onde ela volta ao movimento
		_de = nova.merged(_entre(), true) if _peso > 0.0 else nova
		_para = nova
		_foi = 0.0
		_braco.tween_property(self, "_foi", 1.0, segundos)
	active = true
	_braco.tween_property(self, "_peso", 0.0 if pose.is_empty() else 1.0, segundos)
	_braco.tween_property(self, "_peso_da_outra", 1.0 if pose.has("esquerda") else 0.0, segundos)
	_braco.chain().tween_callback(_descansar)


## A mão esquerda vai para o segundo cabo deste objeto. Com null, larga.
func usar_a_esquerda(objeto: ObjetoDeMao) -> void:
	if objeto == null and _peso_da_esquerda == 0.0:
		return
	if objeto != null:
		_objeto = objeto
		_ate_o_cabo = objeto.ate_o_cabo(_pessoa)
	if _outra != null:
		_outra.kill()
	active = true
	_outra = create_tween()
	_outra.tween_property(self, "_peso_da_esquerda", 0.0 if objeto == null else 1.0, TEMPO_DA_ESQUERDA)
	_outra.tween_callback(_descansar)


func _descansar() -> void:
	active = _peso > 0.0 or _peso_da_esquerda > 0.0


static func _contato(lado: Dictionary) -> Dictionary:
	return {"cotovelo": _vetor(lado.cotovelo).normalized(), "dedos": _vetor(lado.dedos).normalized(), "palma": _vetor(lado.palma).normalized(), "ponto": _vetor(lado.ponto), "pulso": lado.get("pulso", 180.0)}


static func _vetor(lista: Array) -> Vector3:
	return Vector3(lista[0], lista[1], lista[2])


func _entre() -> Dictionary:
	var pose := {"tronco": lerpf(_de.tronco, _para.tronco, _foi)}
	for lado: String in Braco.LADOS:
		if _para.has(lado):
			var de: Dictionary = _de[lado]
			var para: Dictionary = _para[lado]
			pose[lado] = {"ponto": (de.ponto as Vector3).lerp(para.ponto, _foi), "pulso": lerpf(de.pulso, para.pulso, _foi)}
			for rumo: String in ["cotovelo", "dedos", "palma"]:
				pose[lado][rumo] = (de[rumo] as Vector3).slerp(para[rumo], _foi)
	return pose


func _process_modification_with_delta(_delta: float) -> void:
	var esqueleto := get_skeleton()
	var do_mundo := esqueleto.global_transform.affine_inverse()
	if _peso > 0.0:
		var da_pessoa := _pessoa.global_transform.affine_inverse() * esqueleto.global_transform
		var pose := _entre()
		_inclinar(esqueleto, (da_pessoa.basis.inverse() * Vector3.RIGHT).normalized(), deg_to_rad(pose.tronco * _peso))
		var cabeca := da_pessoa * esqueleto.get_bone_global_pose(esqueleto.find_bone("Head")).origin
		for lado: String in pose:
			var quanto := _peso if lado == DIREITA else _peso_da_outra if lado == ESQUERDA else 0.0
			if quanto > 0.0:
				var contato: Dictionary = pose[lado]
				contato.ponto += cabeca
				contato.peso = quanto
				Braco.por_aos_poucos(esqueleto, da_pessoa.affine_inverse(), lado, contato)
	if _peso_da_esquerda > 0.0 and is_instance_valid(_objeto):
		var cabo := esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("Hand" + DIREITA)) * _na_mao * _objeto.transform * _objeto.segundo_cabo.transform
		Braco.por_aos_poucos(esqueleto, do_mundo, ESQUERDA, _no_cabo(esqueleto, cabo.orthonormalized()))


func _inclinar(esqueleto: Skeleton3D, para_o_lado: Vector3, quanto: float) -> void:
	if quanto != 0.0:
		for nome: String in ["Spine", "Chest"]:
			var osso := esqueleto.find_bone(nome)
			Braco.por_giro(esqueleto, osso, Quaternion(para_o_lado, quanto / 2.0) * esqueleto.get_bone_global_pose(osso).basis.get_rotation_quaternion())


## A mão fecha em volta do cabo, com o polegar para a ponta, e os dedos seguem o antebraço, para o pulso não torcer.
func _no_cabo(esqueleto: Skeleton3D, cabo: Transform3D) -> Dictionary:
	var polegar := cabo.basis.y
	var cotovelo := esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("Forearm" + ESQUERDA)).origin
	var dedos := (cabo.origin - cotovelo).slide(polegar).normalized()
	var palma := dedos.cross(polegar)
	return {"ponto": cabo.origin - palma * _ate_o_cabo.x - dedos * _ate_o_cabo.z, "palma": palma, "dedos": dedos, "peso": _peso_da_esquerda}
