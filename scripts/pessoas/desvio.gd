class_name Desvio
extends SkeletonModifier3D
## Tira os braços e as pernas de dentro das paredes: o corpo que esbarra nas coisas é mais estreito que eles.
## Primeiro o tronco, que um golpe joga para a frente, e depois cada membro. Do meio do corpo sai um raio até cada parte. Se há parede antes dela, a mão ou o pé recua até a parede, e o cotovelo ou o joelho dobra.
## É o último ajuste do corpo. O Humano só o liga perto de alguma coisa parada.

## Raiz, dobra e ponta de cada membro, e o que mais dele não pode entrar.
const BRACO := ["UpperArm", "Forearm", "Hand", ["Forearm", "Hand", "Fingers", "Pontas"]]
const PERNA := ["Thigh", "Shin", "Foot", ["Shin", "Foot", "Toe"]]
## Do tronco, metade da grossura de cada parte, em metros.
const TRONCO := {"Hips": 0.14, "Chest": 0.14, "Head": 0.12}
## Com o quadril mais baixo que isto acima dos pés, em metros, ela está agachada: o joelho não tem para onde ir, e o corpo todo recua por ele.
const AGACHADA := 0.75
## Metros entre a junta e a parede: a grossura da mão e do pé.
const FOLGA := 0.035
## Com que rapidez uma parte recua e volta, em m/s: de uma vez, ela daria um salto.
const RAPIDEZ := 6.0
## Quanto o joelho que desvia ainda aponta para a frente, em metros de dobra.
const JOELHO_NA_FRENTE := 0.1
## Quantas vezes o cotovelo que ainda está na parede é empurrado de novo. Cada uma o tira mais.
const VEZES_DO_COTOVELO := 3
## Mais deitado que isto é chão, e não parede.
const CHAO := 0.6
## A altura do meio do corpo de onde os raios saem não passa disto, em metros a partir dos pés.
const MAIS_BAIXO := 0.06
const MAIS_ALTO := 1.6

## Com as mãos em um objeto ou em um apoio, os braços não desviam.
var bracos := true
## Há parede ao alcance. Sem ela, só acaba de voltar ao lugar.
var perto := false

var _pessoa: Node3D
var _ignora: Array[RID] = []
## Quanto cada parte está recuada agora, no mundo.
var _recuo: Dictionary[String, Vector3] = {}


static func serve(esqueleto: Skeleton3D) -> bool:
	return ["UpperArm.L", "Forearm.L", "Hand.L", "Thigh.L", "Shin.L", "Foot.L", "Hips", "Chest", "Head"].all(func(osso: String) -> bool: return esqueleto.find_bone(osso) >= 0)


func _init(de_quem: Node3D = null) -> void:
	_pessoa = de_quem
	name = "Desvio"
	var corpo := de_quem.get_parent() as CollisionObject3D if de_quem != null else null
	if corpo != null:
		_ignora = [corpo.get_rid()]


func _process_modification_with_delta(delta: float) -> void:
	var esqueleto := get_skeleton()
	_recuar_o_tronco(esqueleto, delta)
	for lado: String in Braco.LADOS:
		if bracos:
			_recuar(esqueleto, lado, BRACO, Braco.MEIAS_DOBRAS, delta)
		_recuar(esqueleto, lado, PERNA, Braco.MEIAS_DA_PERNA, delta)
	if not perto and _recuo.is_empty():
		active = false


func _recuar_o_tronco(esqueleto: Skeleton3D, delta: float) -> void:
	var sai := Vector3.ZERO
	for parte: String in TRONCO:
		var esta := _quanto_entra(_onde(esqueleto, parte), TRONCO[parte])
		sai = esta if esta.length() > sai.length() else sai
	if _onde(esqueleto, "Hips").y - _pessoa.global_position.y < AGACHADA:
		for lado: String in Braco.LADOS:
			var do_joelho := _quanto_entra(_onde(esqueleto, "Shin" + lado))
			sai = do_joelho if do_joelho.length() > sai.length() else sai
	sai = _aos_poucos("tronco", sai, delta)
	if sai != Vector3.ZERO:
		var quadril := esqueleto.find_bone("Hips")
		var do_pai := esqueleto.get_bone_global_pose(quadril)
		do_pai.origin += esqueleto.global_basis.inverse() * sai
		var pai := esqueleto.get_bone_parent(quadril)
		esqueleto.set_bone_pose_position(quadril, (esqueleto.get_bone_global_pose(pai).affine_inverse() * do_pai).origin if pai >= 0 else do_pai.origin)


func _onde(esqueleto: Skeleton3D, osso: String) -> Vector3:
	return esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(osso)).origin


func _aos_poucos(parte: String, para: Vector3, delta: float) -> Vector3:
	var agora: Vector3 = _recuo.get(parte, Vector3.ZERO).move_toward(para, RAPIDEZ * delta)
	if agora == Vector3.ZERO:
		_recuo.erase(parte)
	else:
		_recuo[parte] = agora
	return agora


func _recuar(esqueleto: Skeleton3D, lado: String, membro: Array, meias: Dictionary, delta: float) -> void:
	var sai := Vector3.ZERO
	var da_dobra := Vector3.ZERO
	for parte: String in membro[3]:
		var osso := esqueleto.find_bone(parte + lado)
		if osso >= 0:
			var esta := _quanto_entra(esqueleto.global_transform * esqueleto.get_bone_global_pose(osso).origin)
			if parte == membro[1]:
				da_dobra = esta
			sai = esta if esta.length() > sai.length() else sai
	sai = _aos_poucos(membro[2] + lado, sai, delta)
	if sai == Vector3.ZERO:
		return
	var do_mundo := esqueleto.global_basis.inverse()
	var raiz := esqueleto.find_bone(membro[0] + lado)
	var dobra := esqueleto.find_bone(membro[1] + lado)
	var ponta := esqueleto.find_bone(membro[2] + lado)
	var antes := esqueleto.get_bone_global_pose(ponta)
	var do_joelho := Braco.para_o_joelho(esqueleto, lado) if membro == PERNA else Vector3.ZERO
	var para_a_dobra: Variant = do_joelho if membro == PERNA else null
	if da_dobra != Vector3.ZERO:
		para_a_dobra = esqueleto.get_bone_global_pose(dobra).origin + do_mundo * da_dobra * 2.0 - esqueleto.get_bone_global_pose(raiz).origin
		if membro == PERNA: # o cotovelo pode ir para trás; o joelho, só para o lado
			var frente := do_joelho.normalized()
			para_a_dobra = para_a_dobra.slide(frente) + frente * maxf(para_a_dobra.dot(frente), JOELHO_NA_FRENTE)
	Braco.alcancar(esqueleto, raiz, dobra, ponta, antes.origin + do_mundo * sai, para_a_dobra)
	if membro == BRACO:
		for vez in VEZES_DO_COTOVELO:
			var ainda := _quanto_entra(esqueleto.global_transform * esqueleto.get_bone_global_pose(dobra).origin)
			if ainda == Vector3.ZERO:
				break
			var do_ombro := esqueleto.get_bone_global_pose(dobra).origin - esqueleto.get_bone_global_pose(raiz).origin
			Braco.alcancar(esqueleto, raiz, dobra, ponta, antes.origin + do_mundo * sai, do_ombro + do_mundo * ainda * 3.0)
	Braco.por_giro(esqueleto, ponta, antes.basis.get_rotation_quaternion())
	Braco.meio_dobrar(esqueleto, lado, meias)


## Quanto este ponto precisa andar para sair da parede, no mundo. Zero se está fora.
func _quanto_entra(ponto: Vector3, folga := FOLGA) -> Vector3:
	if not perto:
		return Vector3.ZERO
	var meio := _pessoa.global_position
	meio.y += clampf(ponto.y - meio.y, MAIS_BAIXO, MAIS_ALTO)
	var rumo := ponto - meio
	if rumo.length() < 0.02:
		return Vector3.ZERO
	var raio := PhysicsRayQueryParameters3D.create(meio, ponto + rumo.normalized() * folga * 2.0, 1, _ignora)
	var parede := _pessoa.get_world_3d().direct_space_state.intersect_ray(raio)
	if parede.is_empty() or not parede.collider is StaticBody3D or absf(parede.normal.y) > CHAO:
		return Vector3.ZERO
	var normal: Vector3 = parede.normal
	return normal * maxf(0.0, (parede.position - ponto).dot(normal) + folga)
