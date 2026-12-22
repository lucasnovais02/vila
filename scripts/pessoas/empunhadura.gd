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
## A pose de onde o braço vem e a de para onde vai, contadas da junta da cabeça, e quanto já foi, de 0 a 1.
var _de := {}
var _para := {}
var _foi := 1.0
var _peso := 0.0
var _peso_da_esquerda := 0.0
var _braco: Tween
var _outra: Tween


func _init(de_quem: Aparencia = null, na_mao := Transform3D.IDENTITY) -> void:
	_pessoa = de_quem
	_na_mao = na_mao
	name = "Empunhadura"
	active = false


## A "direita" de uma pose de dados/poses_das_maos.json, e o "tronco", que são os graus que ele se inclina para a frente. Vazia, o braço volta ao movimento.
func por_o_braco(pose: Dictionary, segundos := TEMPO_PARA_CHEGAR) -> void:
	if pose.is_empty() and _peso == 0.0:
		return
	if _braco != null:
		_braco.kill()
	_braco = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not pose.is_empty():
		var nova := {"tronco": pose.get("tronco", 0.0), "cotovelo": _vetor(pose.direita.cotovelo).normalized(), "dedos": _vetor(pose.direita.dedos).normalized(), "palma": _vetor(pose.direita.palma).normalized(), "ponto": _vetor(pose.direita.ponto)}
		_de = _entre() if _peso > 0.0 else nova
		_para = nova
		_foi = 0.0
		_braco.tween_property(self, "_foi", 1.0, segundos)
	active = true
	_braco.tween_property(self, "_peso", 0.0 if pose.is_empty() else 1.0, segundos)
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


static func _vetor(lista: Array) -> Vector3:
	return Vector3(lista[0], lista[1], lista[2])


func _entre() -> Dictionary:
	var contato := {"tronco": lerpf(_de.tronco, _para.tronco, _foi), "ponto": (_de.ponto as Vector3).lerp(_para.ponto, _foi)}
	for rumo: String in ["cotovelo", "dedos", "palma"]:
		contato[rumo] = (_de[rumo] as Vector3).slerp(_para[rumo], _foi)
	return contato


func _process_modification_with_delta(_delta: float) -> void:
	var esqueleto := get_skeleton()
	var do_mundo := esqueleto.global_transform.affine_inverse()
	if _peso > 0.0:
		var da_pessoa := _pessoa.global_transform.affine_inverse() * esqueleto.global_transform
		var contato := _entre()
		_inclinar(esqueleto, (da_pessoa.basis.inverse() * Vector3.RIGHT).normalized(), deg_to_rad(contato.tronco * _peso))
		contato.ponto += da_pessoa * esqueleto.get_bone_global_pose(esqueleto.find_bone("Head")).origin
		contato.peso = _peso
		Braco.por_aos_poucos(esqueleto, da_pessoa.affine_inverse(), DIREITA, contato)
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
