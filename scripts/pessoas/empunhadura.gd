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

## Partes do braço esticado até onde a esquerda vai buscar o cabo.
const QUASE_ESTICADO := 0.98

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


## A "direita" de uma pose de dados/poses_das_maos.json, a "esquerda", se houver, o "tronco", que são os graus que ele se inclina para a frente, e "com_o_peito", de 0 a 1: quanto ela gira junto com ele. Vazia, o braço volta ao movimento.
func por_o_braco(pose: Dictionary, segundos := TEMPO_PARA_CHEGAR) -> void:
	if pose.is_empty() and _peso == 0.0:
		return
	if _braco != null:
		_braco.kill()
	_braco = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not pose.is_empty():
		var nova := {"tronco": pose.get("tronco", 0.0), "com_o_peito": pose.get("com_o_peito", 0.0), DIREITA: _contato(pose.direita)}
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
	var pose := {"tronco": lerpf(_de.tronco, _para.tronco, _foi), "com_o_peito": lerpf(_de.com_o_peito, _para.com_o_peito, _foi)}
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
		var girou := Quaternion.IDENTITY.slerp(_giro_do_peito(esqueleto, da_pessoa), pose.com_o_peito)
		for lado: String in Braco.LADOS:
			var quanto := _peso if lado == DIREITA else _peso_da_outra
			if quanto > 0.0 and pose.has(lado):
				var contato: Dictionary = pose[lado]
				for rumo: String in ["cotovelo", "dedos", "palma"]:
					contato[rumo] = girou * (contato[rumo] as Vector3)
				contato.ponto = cabeca + girou * (contato.ponto as Vector3)
				contato.peso = quanto
				Braco.por_aos_poucos(esqueleto, da_pessoa.affine_inverse(), lado, contato)
		if _segurando() and pose.has(DIREITA):
			_trazer_para_a_esquerda(esqueleto, da_pessoa, pose[DIREITA])
	if _segurando():
		Braco.por_aos_poucos(esqueleto, do_mundo, ESQUERDA, _no_cabo(esqueleto, _segundo_cabo(esqueleto)))


func _segurando() -> bool:
	return _peso_da_esquerda > 0.0 and is_instance_valid(_objeto)


## No mundo, contado da mão direita desta pose: o objeto mesmo só chega lá depois.
func _segundo_cabo(esqueleto: Skeleton3D) -> Transform3D:
	return (esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("Hand" + DIREITA)) * _na_mao * _objeto.transform * _objeto.segundo_cabo.transform).orthonormalized()


## Se o movimento leva o ombro esquerdo para longe, a direita chega a ferramenta para perto, só o que falta.
func _trazer_para_a_esquerda(esqueleto: Skeleton3D, da_pessoa: Transform3D, contato: Dictionary) -> void:
	var osso := func(nome: String) -> Vector3: return da_pessoa * esqueleto.get_bone_global_pose(esqueleto.find_bone(nome + ESQUERDA)).origin
	var ombro: Vector3 = osso.call("UpperArm")
	var cotovelo: Vector3 = osso.call("Forearm")
	var alcance := (ombro.distance_to(cotovelo) + cotovelo.distance_to(osso.call("Hand"))) * QUASE_ESTICADO
	for vez in 2: # chegando para perto, a mão muda um pouco de rumo
		var ate_la := _pessoa.global_transform.affine_inverse() * Braco.pulso_de(_no_cabo(esqueleto, _segundo_cabo(esqueleto))) - ombro
		var falta := ate_la.length() - alcance
		if falta <= 0.0:
			return
		contato.ponto -= ate_la.normalized() * falta * _peso_da_esquerda
		Braco.por_aos_poucos(esqueleto, da_pessoa.affine_inverse(), DIREITA, contato)


## Quanto o peito saiu do repouso, visto pela pessoa. Quem leva algo com as duas mãos o leva junto com os ombros: senão, quando o peito vira, um dos braços não alcança.
func _giro_do_peito(esqueleto: Skeleton3D, da_pessoa: Transform3D) -> Quaternion:
	var peito := esqueleto.find_bone("Chest")
	var girou := esqueleto.get_bone_global_pose(peito).basis * esqueleto.get_bone_global_rest(peito).basis.inverse()
	return (da_pessoa.basis * girou * da_pessoa.basis.inverse()).orthonormalized().get_rotation_quaternion()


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
