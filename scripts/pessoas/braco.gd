class_name Braco
## As contas de dobrar um braço, para a mão chegar aonde se quer. Não guarda nada. Quem usa: Maos e Empunhadura.
## Um "contato" diz como a mão fica: "ponto", onde o meio dela encosta, "palma" e "dedos", para onde os dois apontam, e, se importar, "cotovelo", "longe", do pulso até a face da palma, e "pulso", até quantos graus ele dobra.

## A esquerda da pessoa é +X.
const LADOS := {".L": 1.0, ".R": -1.0}
## Da junta do pulso até a palma, e até o meio da mão, em metros.
const ATE_A_PALMA := 0.024
const ATE_O_MEIO := 0.075
## O osso de meia dobra de cada junta do braço gira metade do que ela gira. É a mesma regra do meia_dobra.mjs.
const MEIAS_DOBRAS := {"Ombro": "UpperArm", "Cotovelo": "Forearm"}
## Quanto a frente do quadril pesa na direção do joelho, em metros de dobra.
const PESO_DA_FRENTE := 0.1
const MEIAS_DA_PERNA := {"Virilha": "Thigh", "Joelho": "Shin"}


## Para onde apontam os dedos, o polegar e a palma, com a mão em repouso, no espaço do esqueleto.
static func direcoes_soltas(esqueleto: Skeleton3D, lado: String) -> Dictionary:
	var pulso := esqueleto.get_bone_global_rest(esqueleto.find_bone("Hand" + lado)).origin
	var dedos := (esqueleto.get_bone_global_rest(esqueleto.find_bone("Fingers" + lado)).origin - pulso).normalized()
	var polegar := esqueleto.get_bone_global_rest(esqueleto.find_bone("Thumb" + lado)).origin - pulso
	var unhas := esqueleto.find_bone("Unhas" + lado)
	if unhas >= 0: # na mão nova o polegar sai para o lado da palma, e quem sabe para onde ela olha é este osso
		polegar = esqueleto.get_bone_global_rest(unhas).basis.z
	polegar = polegar.slide(dedos).normalized()
	return {"dedos": dedos, "polegar": polegar, "palma": dedos.cross(polegar) * LADOS[lado]}


static func por_aos_poucos(esqueleto: Skeleton3D, do_mundo: Transform3D, lado: String, contato: Dictionary) -> void:
	var antes: Dictionary[int, Quaternion] = {}
	for nome: String in ["UpperArm", "Forearm", "Hand"] + MEIAS_DOBRAS.keys():
		var osso := esqueleto.find_bone(nome + lado)
		if osso >= 0:
			antes[osso] = esqueleto.get_bone_pose_rotation(osso)
	por_a_mao(esqueleto, do_mundo, lado, contato)
	for osso in antes:
		esqueleto.set_bone_pose_rotation(osso, antes[osso].slerp(esqueleto.get_bone_pose_rotation(osso), contato.peso))


## Onde a junta do pulso fica, para a palma encostar no ponto.
static func pulso_de(contato: Dictionary) -> Vector3:
	return contato.ponto - contato.palma * contato.get("longe", ATE_A_PALMA) - contato.dedos * ATE_O_MEIO


static func por_a_mao(esqueleto: Skeleton3D, do_corpo: Transform3D, lado: String, contato: Dictionary) -> void:
	var braco := esqueleto.find_bone("UpperArm" + lado)
	var ante := esqueleto.find_bone("Forearm" + lado)
	var mao := esqueleto.find_bone("Hand" + lado)
	var pulso: Vector3 = do_corpo * pulso_de(contato)
	var cotovelo: Variant = do_corpo.basis * (contato.cotovelo as Vector3) if contato.has("cotovelo") else null
	alcancar(esqueleto, braco, ante, mao, pulso, cotovelo)
	_virar_a_mao(esqueleto, lado, (do_corpo.basis * contato.dedos).normalized(), (do_corpo.basis * contato.palma).normalized())
	if contato.has("pulso"):
		endireitar_o_pulso(esqueleto, lado, contato.pulso)
	_dividir_torcao(esqueleto, ante, mao)
	meio_dobrar(esqueleto, lado, MEIAS_DOBRAS)


static func meio_dobrar(esqueleto: Skeleton3D, lado: String, meias: Dictionary) -> void:
	for meio: String in meias:
		var osso := esqueleto.find_bone(meio + lado)
		if osso >= 0:
			var dobra := esqueleto.find_bone(meias[meio] + lado)
			var solta := esqueleto.get_bone_rest(osso).basis.get_rotation_quaternion()
			esqueleto.set_bone_pose_rotation(osso, solta.slerp(esqueleto.get_bone_pose_rotation(dobra), 0.5))


## Dobra o ombro e o cotovelo, que continua apontando para o lado em que estava. Longe demais, o braço só estica.
## "para_o_cotovelo" é para onde o cotovelo deve apontar. Sem ele, continua para o lado em que o movimento o deixou.
static func alcancar(esqueleto: Skeleton3D, braco: int, ante: int, mao: int, alvo: Vector3, para_o_cotovelo: Variant = null) -> void:
	var ombro := esqueleto.get_bone_global_pose(braco)
	var cotovelo := esqueleto.get_bone_global_pose(ante)
	var pulso := esqueleto.get_bone_global_pose(mao).origin
	var a := ombro.origin.distance_to(cotovelo.origin)
	var b := cotovelo.origin.distance_to(pulso)
	var rumo := (alvo - ombro.origin).normalized()
	var longe := minf(ombro.origin.distance_to(alvo), (a + b) * 0.998)
	var avanco := (a * a - b * b + longe * longe) / (2.0 * longe)
	var lado := ((para_o_cotovelo as Vector3) if para_o_cotovelo != null else cotovelo.origin - ombro.origin).slide(rumo).normalized()
	var novo_cotovelo := ombro.origin + rumo * avanco + lado * sqrt(maxf(0.0, a * a - avanco * avanco))
	_girar(esqueleto, braco, cotovelo.origin - ombro.origin, novo_cotovelo - ombro.origin)
	var depois := esqueleto.get_bone_global_pose(ante).origin
	_girar(esqueleto, ante, esqueleto.get_bone_global_pose(mao).origin - depois, ombro.origin + rumo * longe - depois)


## Para onde o joelho aponta, no espaço do esqueleto: para onde o movimento o dobrou. Com a perna quase reta isso não diz nada, e vale a frente do quadril.
static func para_o_joelho(esqueleto: Skeleton3D, lado: String) -> Vector3:
	var coxa := esqueleto.get_bone_global_pose(esqueleto.find_bone("Thigh" + lado)).origin
	var joelho := esqueleto.get_bone_global_pose(esqueleto.find_bone("Shin" + lado)).origin
	var pe := esqueleto.get_bone_global_pose(esqueleto.find_bone("Foot" + lado)).origin
	var quadril := esqueleto.find_bone("Hips")
	var girou := esqueleto.get_bone_global_pose(quadril).basis * esqueleto.get_bone_global_rest(quadril).basis.inverse()
	return (joelho - coxa).slide((pe - coxa).normalized()) + (girou * Vector3.BACK).normalized() * PESO_DA_FRENTE


static func _girar(esqueleto: Skeleton3D, osso: int, de: Vector3, para: Vector3) -> void:
	var giro := Quaternion(de.normalized(), para.normalized())
	por_giro(esqueleto, osso, giro * esqueleto.get_bone_global_pose(osso).basis.get_rotation_quaternion())


static func por_giro(esqueleto: Skeleton3D, osso: int, giro: Quaternion) -> void:
	var do_pai := esqueleto.get_bone_global_pose(esqueleto.get_bone_parent(osso)).basis.get_rotation_quaternion()
	esqueleto.set_bone_pose_rotation(osso, do_pai.inverse() * giro)


## O pulso sai da linha do antebraço no máximo estes graus. Quem dá soco ou bate com um cabo não o deixa quebrar.
static func endireitar_o_pulso(esqueleto: Skeleton3D, lado: String, graus: float, peso := 1.0) -> void:
	var mao := esqueleto.find_bone("Hand" + lado)
	var agora := esqueleto.get_bone_global_pose(mao)
	var reto := agora.origin - esqueleto.get_bone_global_pose(esqueleto.find_bone("Forearm" + lado)).origin
	var dedos := esqueleto.get_bone_global_pose(esqueleto.find_bone("Fingers" + lado)).origin - agora.origin
	var passa := dedos.angle_to(reto) - deg_to_rad(graus)
	if passa > 0.0:
		por_giro(esqueleto, mao, Quaternion(dedos.cross(reto).normalized(), passa * peso) * agora.basis.get_rotation_quaternion())


static func _virar_a_mao(esqueleto: Skeleton3D, lado: String, dedos: Vector3, palma: Vector3) -> void:
	var mao := esqueleto.find_bone("Hand" + lado)
	var solta := esqueleto.get_bone_global_rest(mao)
	var antes := direcoes_soltas(esqueleto, lado)
	var polegar: Vector3 = palma.cross(dedos) * LADOS[lado]
	var agora := Basis(antes.dedos, antes.polegar, antes.dedos.cross(antes.polegar))
	var depois := Basis(dedos, polegar, dedos.cross(polegar))
	por_giro(esqueleto, mao, (depois * agora.transposed()).get_rotation_quaternion() * solta.basis.get_rotation_quaternion())


## O antebraço faz metade do giro da mão, senão o punho se fecha como papel de bala. É a mesma regra do animar_pecas.mjs.
static func _dividir_torcao(esqueleto: Skeleton3D, ante: int, mao: int) -> void:
	var eixo := esqueleto.get_bone_rest(mao).origin.normalized()
	var giro := esqueleto.get_bone_pose_rotation(mao)
	var torcao := giro * esqueleto.get_bone_rest(mao).basis.get_rotation_quaternion().inverse()
	var metade := Quaternion(eixo, atan(Vector3(torcao.x, torcao.y, torcao.z).dot(eixo) / torcao.w) if absf(torcao.w) > 0.001 else PI / 2.0)
	esqueleto.set_bone_pose_rotation(ante, esqueleto.get_bone_pose_rotation(ante) * metade)
	esqueleto.set_bone_pose_rotation(mao, metade.inverse() * giro)
