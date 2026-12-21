class_name Maos
extends SkeletonModifier3D
## Encosta as mãos no que a pessoa segura, seja qual for o tamanho e a forma. Não há medida de objeto nenhum aqui:
## ela procura a superfície do modelo com um raio, põe a palma nela e dobra o braço para chegar lá.
## Entra por cima do movimento que o corpo estiver fazendo. Quem cria e chama é a Aparencia.

## LADOS: uma mão de cada lado, com os dedos para a frente, como em uma caixa. FRENTE: as duas na face da frente, com os dedos para cima, como quem empurra.
enum Jeito { LADOS, FRENTE }

## Da junta do pulso até a palma, e até o meio da mão, em metros.
const ATE_A_PALMA := 0.024
const ATE_O_MEIO := 0.075
## A que altura do objeto a mão pega, em partes da altura dele.
const ALTURA_DA_PEGADA := 1.0 / 3.0
## Na face da frente: a distância entre cada mão e o meio do corpo, e o quanto ela fica longe da beirada do objeto.
const MEIA_ABERTURA := 0.19
const LONGE_DA_BEIRADA := 0.05
const TEMPO_PARA_CHEGAR := 0.25
## O osso de meia dobra de cada junta do braço gira metade do que ela gira. É a mesma regra do meia_dobra.mjs.
const MEIAS_DOBRAS := {"Ombro": "UpperArm", "Cotovelo": "Forearm"}
## A esquerda da pessoa é +X.
const LADOS := {".L": 1.0, ".R": -1.0}

var objeto: Node3D
## Fazendo uma pose sem objeto, como a defesa.
var posando := false
var jeito := Jeito.LADOS

## Cujo +Z é a frente da pessoa.
var _pessoa: Node3D
var _movimento: Tween
## Onde cada mão encosta, visto pela pessoa, e como o objeto estava quando isso foi medido.
var _contatos: Dictionary[String, Dictionary] = {}
var _medido_em := Transform3D(Basis(), Vector3.INF)


## Se este esqueleto tem braços que ela sabe dobrar.
static func serve(esqueleto: Skeleton3D) -> bool:
	return ["UpperArm.L", "Forearm.L", "Hand.L", "Fingers.L", "Thumb.L"].all(func(osso: String) -> bool: return esqueleto.find_bone(osso) >= 0)


func _init(de_quem: Node3D = null) -> void:
	_pessoa = de_quem
	name = "Maos"
	active = false
	influence = 0.0


func segurar(qual: Node3D, como: Jeito) -> void:
	objeto = qual
	jeito = como
	_medido_em.origin = Vector3.INF
	active = true
	_mudar_influencia(1.0)


## As mãos vão para lugares escolhidos, sem objeto: os pontos vêm vistos pela pessoa. A direita é o espelho da esquerda.
func posar(esquerda: Dictionary, segundos: float) -> void:
	objeto = null
	posando = true
	var espelho := Vector3(-1, 1, 1)
	for lado: String in LADOS:
		var lado_x: Vector3 = Vector3.ONE if lado == ".L" else espelho
		_contatos[lado] = {"ponto": _vetor(esquerda.ponto) * lado_x, "palma": _vetor(esquerda.palma).normalized() * lado_x, "dedos": _vetor(esquerda.dedos).normalized() * lado_x}
		if esquerda.has("cotovelo"):
			_contatos[lado].cotovelo = _vetor(esquerda.cotovelo).normalized() * lado_x
	active = true
	_mudar_influencia(1.0, segundos)


func soltar(segundos := TEMPO_PARA_CHEGAR) -> void:
	if objeto != null or posando:
		objeto = null # as mãos saem de onde estavam, e não seguem o que foi largado
		posando = false
		_mudar_influencia(0.0, segundos)


static func _vetor(lista: Array) -> Vector3:
	return Vector3(lista[0], lista[1], lista[2])


func contatos_no_mundo() -> Array[Vector3]:
	var pontos: Array[Vector3] = []
	for lado: String in _contatos:
		pontos.append(_pessoa.global_transform * (_contatos[lado].ponto as Vector3))
	return pontos


func _mudar_influencia(para: float, segundos := TEMPO_PARA_CHEGAR) -> void:
	if _movimento != null:
		_movimento.kill()
	_movimento = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_movimento.tween_property(self, "influence", para, segundos)
	if para == 0.0:
		_movimento.tween_callback(set_active.bind(false))


func _process_modification_with_delta(_delta: float) -> void:
	var esqueleto := get_skeleton()
	var da_pessoa := _pessoa.global_transform.affine_inverse() * esqueleto.global_transform
	if is_instance_valid(objeto) and objeto.is_inside_tree():
		_medir(esqueleto, da_pessoa)
	for lado: String in _contatos:
		_por_a_mao(esqueleto, da_pessoa.affine_inverse(), lado, _contatos[lado])


# ---------- achar a superfície

func _medir(esqueleto: Skeleton3D, da_pessoa: Transform3D) -> void:
	var do_objeto := _pessoa.global_transform.affine_inverse() * objeto.global_transform
	if jeito == Jeito.LADOS and do_objeto.is_equal_approx(_medido_em):
		return # está nas mãos e não mudou de lugar
	_medido_em = do_objeto
	var tamanho := do_objeto * Formas.caixa(objeto)
	for lado: String in LADOS:
		_contatos[lado] = _contato_dos_lados(tamanho, LADOS[lado]) if jeito == Jeito.LADOS \
				else _contato_da_frente(tamanho, LADOS[lado], _altura_que_alcanca(esqueleto, da_pessoa, lado, tamanho.position.z))


## A altura em que a mão já está no movimento. Se a face estiver longe demais para ela, mais para cima, até o braço chegar.
func _altura_que_alcanca(esqueleto: Skeleton3D, da_pessoa: Transform3D, lado: String, face: float) -> float:
	var ombro := da_pessoa * esqueleto.get_bone_global_pose(esqueleto.find_bone("UpperArm" + lado)).origin
	var cotovelo := da_pessoa * esqueleto.get_bone_global_pose(esqueleto.find_bone("Forearm" + lado)).origin
	var pulso := da_pessoa * esqueleto.get_bone_global_pose(esqueleto.find_bone("Hand" + lado)).origin
	var braco := (ombro.distance_to(cotovelo) + cotovelo.distance_to(pulso)) * 0.99
	var desce := sqrt(maxf(0.0, braco * braco - pow(face - ATE_A_PALMA - ombro.z, 2.0)))
	return maxf(pulso.y, ombro.y - desce) + ATE_O_MEIO


## A palma olha para dentro, e os dedos vão para a frente, acompanhando a superfície.
func _contato_dos_lados(tamanho: AABB, lado: float) -> Dictionary:
	var meio := tamanho.get_center()
	var de := Vector3(meio.x + lado * tamanho.size.x, tamanho.position.y + tamanho.size.y * ALTURA_DA_PEGADA, meio.z)
	var na_beirada := Vector3(meio.x + lado * tamanho.size.x / 2.0, de.y, de.z)
	return _contato(de, Vector3(-lado, 0, 0), na_beirada, Vector3(0, -0.2, 1))


func _contato_da_frente(tamanho: AABB, lado: float, altura: float) -> Dictionary:
	var x := tamanho.get_center().x + lado * minf(MEIA_ABERTURA, tamanho.size.x / 2.0 - LONGE_DA_BEIRADA)
	var y := clampf(altura, tamanho.position.y + LONGE_DA_BEIRADA, tamanho.end.y - LONGE_DA_BEIRADA)
	return _contato(Vector3(x, y, tamanho.position.z - 1.0), Vector3.BACK, Vector3(x, y, tamanho.position.z), Vector3(0, 1, 0.1))


## Se o raio passar por um vão, vale a beirada do objeto.
func _contato(de: Vector3, rumo: Vector3, na_beirada: Vector3, dedos: Vector3) -> Dictionary:
	var mundo := _pessoa.global_transform
	var achado := Formas.toque_no_objeto(objeto, mundo * de, mundo.basis * rumo)
	var ponto := na_beirada
	var palma := rumo
	if not achado.is_empty():
		ponto = mundo.affine_inverse() * (achado.position as Vector3)
		var fora := (mundo.basis.inverse() * (achado.normal as Vector3)).slide(Vector3.UP)
		if fora.dot(-rumo) > 0.5 * fora.length() and fora.length() > 0.5: # relevo pequeno, como um friso, não vira a mão
			palma = -fora.normalized()
	return {"ponto": ponto, "palma": palma, "dedos": dedos.slide(palma).normalized()}


# ---------- dobrar o braço

func _por_a_mao(esqueleto: Skeleton3D, do_corpo: Transform3D, lado: String, contato: Dictionary) -> void:
	var braco := esqueleto.find_bone("UpperArm" + lado)
	var ante := esqueleto.find_bone("Forearm" + lado)
	var mao := esqueleto.find_bone("Hand" + lado)
	var pulso: Vector3 = do_corpo * (contato.ponto - contato.palma * ATE_A_PALMA - contato.dedos * ATE_O_MEIO)
	var cotovelo: Variant = do_corpo.basis * (contato.cotovelo as Vector3) if contato.has("cotovelo") else null
	_alcancar(esqueleto, braco, ante, mao, pulso, cotovelo)
	_virar_a_mao(esqueleto, lado, (do_corpo.basis * contato.dedos).normalized(), (do_corpo.basis * contato.palma).normalized())
	_dividir_torcao(esqueleto, ante, mao)
	for meio: String in MEIAS_DOBRAS:
		var osso := esqueleto.find_bone(meio + lado)
		if osso >= 0:
			var dobra := esqueleto.find_bone(MEIAS_DOBRAS[meio] + lado)
			var solta := esqueleto.get_bone_rest(osso).basis.get_rotation_quaternion()
			esqueleto.set_bone_pose_rotation(osso, solta.slerp(esqueleto.get_bone_pose_rotation(dobra), 0.5))


## Dobra o ombro e o cotovelo, que continua apontando para o lado em que estava. Longe demais, o braço só estica.
## "para_o_cotovelo" é para onde o cotovelo deve apontar. Sem ele, continua para o lado em que o movimento o deixou.
func _alcancar(esqueleto: Skeleton3D, braco: int, ante: int, mao: int, alvo: Vector3, para_o_cotovelo: Variant = null) -> void:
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


func _girar(esqueleto: Skeleton3D, osso: int, de: Vector3, para: Vector3) -> void:
	var giro := Quaternion(de.normalized(), para.normalized())
	_por_giro(esqueleto, osso, giro * esqueleto.get_bone_global_pose(osso).basis.get_rotation_quaternion())


func _por_giro(esqueleto: Skeleton3D, osso: int, giro: Quaternion) -> void:
	var do_pai := esqueleto.get_bone_global_pose(esqueleto.get_bone_parent(osso)).basis.get_rotation_quaternion()
	esqueleto.set_bone_pose_rotation(osso, do_pai.inverse() * giro)


func _virar_a_mao(esqueleto: Skeleton3D, lado: String, dedos: Vector3, palma: Vector3) -> void:
	var mao := esqueleto.find_bone("Hand" + lado)
	var solta := esqueleto.get_bone_global_rest(mao)
	var dedos_soltos := (esqueleto.get_bone_global_rest(esqueleto.find_bone("Fingers" + lado)).origin - solta.origin).normalized()
	var polegar_solto := (esqueleto.get_bone_global_rest(esqueleto.find_bone("Thumb" + lado)).origin - solta.origin).slide(dedos_soltos).normalized()
	var polegar: Vector3 = palma.cross(dedos) * LADOS[lado]
	var agora := Basis(dedos_soltos, polegar_solto, dedos_soltos.cross(polegar_solto))
	var depois := Basis(dedos, polegar, dedos.cross(polegar))
	_por_giro(esqueleto, mao, (depois * agora.transposed()).get_rotation_quaternion() * solta.basis.get_rotation_quaternion())


## O antebraço faz metade do giro da mão, senão o punho se fecha como papel de bala. É a mesma regra do animar_pecas.mjs.
func _dividir_torcao(esqueleto: Skeleton3D, ante: int, mao: int) -> void:
	var eixo := esqueleto.get_bone_rest(mao).origin.normalized()
	var giro := esqueleto.get_bone_pose_rotation(mao)
	var torcao := giro * esqueleto.get_bone_rest(mao).basis.get_rotation_quaternion().inverse()
	var metade := Quaternion(eixo, atan(Vector3(torcao.x, torcao.y, torcao.z).dot(eixo) / torcao.w) if absf(torcao.w) > 0.001 else PI / 2.0)
	esqueleto.set_bone_pose_rotation(ante, esqueleto.get_bone_pose_rotation(ante) * metade)
	esqueleto.set_bone_pose_rotation(mao, metade.inverse() * giro)
