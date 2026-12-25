class_name Maos
extends SkeletonModifier3D
## Encosta as mãos no que a pessoa segura, seja qual for o tamanho e a forma. Não há medida de objeto nenhum aqui:
## ela procura a superfície do modelo com um raio, põe a palma nela e dobra o braço para chegar lá.
## Entra por cima do movimento que o corpo estiver fazendo. Quem cria e chama é a Aparencia.

## LADOS: uma mão de cada lado, com os dedos para a frente, como em uma caixa. FRENTE: as duas na face da frente, com os dedos para cima, como quem empurra.
enum Jeito { LADOS, FRENTE }

## A que altura do objeto a mão pega, em partes da altura dele.
const ALTURA_DA_PEGADA := 1.0 / 3.0
## Na face da frente: a distância entre cada mão e o meio do corpo, e o quanto ela fica longe da beirada do objeto.
const MEIA_ABERTURA := 0.19
const LONGE_DA_BEIRADA := 0.05
const TEMPO_PARA_CHEGAR := 0.25
## Apoiando-se na pista, ou empurrando, o corpo todo vai até tantos metros na direção da mão que não alcança, e o braço fica quase esticado.
const CORPO_VAI_ATE := 0.35
const QUASE_ESTICADO := 0.98
## Quem pega algo longe curva o tronco até tantos radianos, em tantas tentativas.
const CURVA_ATE := 1.0
const TENTATIVAS := 6
## Subindo em algo, da junta dos dedos do pé até a sola, e até a ponta deles.
const ATE_A_SOLA := 0.03
const ATE_A_PONTA := 0.07
## Da junta da mão até a face do muro, por fora.
const FORA_DA_FACE := 0.03

var objeto: Node3D
## Fazendo uma pose sem objeto, como a defesa.
var posando := false
## Os contatos são de uma pose: contados a partir da cabeça. Continua assim enquanto as mãos voltam, senão elas dão um salto.
var _em_pose := false
var jeito := Jeito.LADOS
## De 0, só o movimento, a 1, as mãos no lugar. Não é o "influence" da Godot: com o cotovelo muito dobrado, em zero ele ainda deixa o braço 50 graus fora do movimento.
var peso := 0.0

## Cujo +Z é a frente da pessoa.
var _pessoa: Aparencia
## Como a mão aberta deste corpo encosta em uma face: ver "aberta" em dados/encaixes.json. Vazio, os dedos ficam em repouso.
var _aberta := {}
var _juntas: Dictionary[String, Array] = {}
var _movimento: Tween
var _frente := 0.0
## Os pontos da pose viram e tombam junto com a cabeça: "com_a_cabeca", em dados/poses_das_maos.json. Sem isto, no bloqueio, a cabeça inclinada punha um olho atrás do punho.
var _com_a_cabeca := false
## O tronco se curva para a mão que não alcança, em vez de o corpo todo ir: ver _curvar.
var _curvando := false
## Chamada em cada quadro, antes de as mãos irem para o lugar, com o meio das duas no movimento, no mundo: ela leva o objeto. Ver Pega.
var _leva := Callable()
## Na pista, quem diz onde cada mão se apoia é a Manobra. Ver "apoiar".
var _apoio := Callable()
## A beirada do que ela sobe, com +Z para dentro, no mundo. Nulo se não sobe em nada.
var _parede: Variant = null
## Onde cada mão encosta, visto pela pessoa, e como o objeto estava quando isso foi medido.
var _contatos: Dictionary[String, Dictionary] = {}
## Quem liga é a Aparencia: ver _tirar_a_mao.
var tira_a_mao := false
var _medido_em := Transform3D(Basis(), Vector3.INF)


## Se as mãos estão em alguma coisa: um objeto, um apoio ou outra mão.
func ocupadas() -> bool:
	return active and (objeto != null or _apoio.is_valid())


## Se este esqueleto tem braços que ela sabe dobrar.
static func serve(esqueleto: Skeleton3D) -> bool:
	return ["UpperArm.L", "Forearm.L", "Hand.L", "Fingers.L", "Thumb.L"].all(func(osso: String) -> bool: return esqueleto.find_bone(osso) >= 0)


func _init(de_quem: Aparencia = null) -> void:
	_pessoa = de_quem
	name = "Maos"
	active = false


func _ready() -> void:
	if _pessoa != null and Dedos.serve(get_skeleton()):
		_aberta = Pegadas.encaixes.get(_pessoa.corpo, {}).get("aberta", {})
		for lado: String in Braco.LADOS:
			_juntas[lado] = Dedos.juntas(get_skeleton(), lado)


## "curvando" deixa o tronco ir atrás do que está longe, como uma caixa no chão.
func segurar(qual: Node3D, como: Jeito, segundos := TEMPO_PARA_CHEGAR, curvando := false) -> void:
	_curvando = curvando
	_apoio = Callable()
	_em_pose = false
	objeto = qual
	jeito = como
	_medido_em.origin = Vector3.INF
	active = true
	_mudar_peso(1.0, segundos)


func levar(como: Callable) -> void:
	_leva = como
	_curvando = _curvando or como.is_valid()


## As mãos vão para lugares escolhidos, sem objeto: os pontos são a partir da junta da cabeça, com o +Z para a frente da pessoa, e servem a qualquer altura.
## A direita é o espelho da esquerda. "frente" é até quantos graus o peito pode ficar de lado: em guarda ele fica a 60, e o braço de trás atravessava o corpo.
func posar(esquerda: Dictionary, segundos: float, frente: float) -> void:
	_apoio = Callable()
	objeto = null
	posando = true
	_em_pose = true
	_frente = deg_to_rad(frente)
	var espelho := Vector3(-1, 1, 1)
	for lado: String in Braco.LADOS:
		var lado_x: Vector3 = Vector3.ONE if lado == ".L" else espelho
		_contatos[lado] = {"ponto": _vetor(esquerda.ponto) * lado_x, "palma": _vetor(esquerda.palma).normalized() * lado_x, "dedos": _vetor(esquerda.dedos).normalized() * lado_x}
		if esquerda.has("cotovelo"):
			_contatos[lado].cotovelo = _vetor(esquerda.cotovelo).normalized() * lado_x
		if esquerda.has("pulso"):
			_contatos[lado].pulso = esquerda.pulso
	_com_a_cabeca = esquerda.get("com_a_cabeca", false)
	active = true
	_mudar_peso(1.0, segundos)


func soltar(segundos := TEMPO_PARA_CHEGAR) -> void:
	if objeto != null or posando:
		objeto = null # as mãos saem de onde estavam, e não seguem o que foi largado
		posando = false
		_mudar_peso(0.0, segundos)


## Em cada quadro, "onde" recebe o lado e o lugar em que o movimento pôs a mão, no mundo, e devolve o contato, também no mundo, com "peso", de 0 a 1. Vazio, a mão fica livre. "puxa", de 0 a 1, é quanto o corpo vai atrás da mão que não alcança. Sem ele, vai todo.
## Com "parede", os pés também não entram nela: ver _parede.
func apoiar(onde: Callable, parede: Variant = null) -> void:
	if not onde.is_valid():
		if _apoio.is_valid(): # senão estava em outra pose, como a defesa, e continua nela
			_mudar_peso(0.0)
		return
	if _movimento != null:
		_movimento.kill()
	objeto = null
	posando = false
	_contatos.clear()
	_apoio = onde
	_parede = parede
	peso = 1.0
	active = true


static func _vetor(lista: Array) -> Vector3:
	return Vector3(lista[0], lista[1], lista[2])


func contatos_no_mundo() -> Array[Vector3]:
	var pontos: Array[Vector3] = []
	for lado: String in _contatos:
		pontos.append(_pessoa.global_transform * (_contatos[lado].ponto as Vector3))
	return pontos


func _mudar_peso(para: float, segundos := TEMPO_PARA_CHEGAR) -> void:
	if _movimento != null:
		_movimento.kill()
	_movimento = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_movimento.tween_property(self, "peso", para, segundos)
	if para == 0.0:
		_movimento.tween_callback(set_active.bind(false))


func _process_modification_with_delta(_delta: float) -> void:
	var esqueleto := get_skeleton()
	if peso >= 1.0:
		_encostar(esqueleto)
		return
	var antes: Array[Transform3D] = []
	for osso in esqueleto.get_bone_count():
		antes.append(esqueleto.get_bone_pose(osso))
	_encostar(esqueleto)
	for osso in antes.size():
		var depois := esqueleto.get_bone_pose(osso)
		if depois != antes[osso]:
			esqueleto.set_bone_pose_position(osso, antes[osso].origin.lerp(depois.origin, peso))
			esqueleto.set_bone_pose_rotation(osso, antes[osso].basis.get_rotation_quaternion().slerp(depois.basis.get_rotation_quaternion(), peso))


func _encostar(esqueleto: Skeleton3D) -> void:
	if _apoio.is_valid():
		_apoiar_as_duas(esqueleto)
		return
	if _leva.is_valid():
		_leva.call(esqueleto.global_transform * (_junta(esqueleto, "Hand.L").lerp(_junta(esqueleto, "Hand.R"), 0.5)))
	var da_pessoa := _pessoa.global_transform.affine_inverse() * esqueleto.global_transform
	if is_instance_valid(objeto) and objeto.is_inside_tree():
		_medir(esqueleto, da_pessoa)
	if _em_pose:
		_por_de_frente(esqueleto, da_pessoa)
	elif jeito == Jeito.FRENTE:
		var falta := Vector3.ZERO
		for lado in _contatos:
			var esta := _quanto_falta(esqueleto, lado, da_pessoa.affine_inverse() * Braco.pulso_de(_contatos[lado]))
			falta = esta if esta.length() > falta.length() else falta
		_aproximar(esqueleto, falta)
	elif _curvando:
		var pulsos: Dictionary[String, Vector3] = {}
		for lado in _contatos:
			pulsos[lado] = da_pessoa.affine_inverse() * Braco.pulso_de(_contatos[lado])
		_curvar(esqueleto, pulsos, 1.0)
	var osso := esqueleto.find_bone("Head")
	var cabeca := da_pessoa * esqueleto.get_bone_global_pose(osso)
	var girou := (cabeca.basis * esqueleto.get_bone_global_rest(osso).basis.inverse() * da_pessoa.basis.inverse()).orthonormalized() if _com_a_cabeca else Basis.IDENTITY
	for lado: String in _contatos:
		var contato := _contatos[lado]
		if _em_pose:
			contato = contato.merged({"ponto": cabeca.origin + girou * (contato.ponto as Vector3)}, true)
		Braco.por_a_mao(esqueleto, da_pessoa.affine_inverse(), lado, contato)
		if not _em_pose:
			_abrir_a_mao(esqueleto, lado)


## O tronco vira para a frente, metade em cada osso, e o pescoço desfaz, para a cabeça continuar olhando para onde estava.
func _por_de_frente(esqueleto: Skeleton3D, da_pessoa: Transform3D) -> void:
	var peito := esqueleto.find_bone("Chest")
	var solto := esqueleto.get_bone_global_rest(peito).basis.get_rotation_quaternion().inverse()
	var olha := da_pessoa.basis * ((esqueleto.get_bone_global_pose(peito).basis.get_rotation_quaternion() * solto) * (da_pessoa.basis.inverse() * Vector3.BACK))
	var lado := atan2(olha.x, olha.z)
	var falta := clampf(lado, -_frente, _frente) - lado
	var cima := (da_pessoa.basis.inverse() * Vector3.UP).normalized()
	var cabeca := esqueleto.find_bone("Head")
	var pescoco := esqueleto.find_bone("Neck")
	var antes := esqueleto.get_bone_global_pose(cabeca).basis.get_rotation_quaternion()
	for osso in [esqueleto.find_bone("Spine"), peito]:
		Braco.por_giro(esqueleto, osso, Quaternion(cima, falta / 2.0) * esqueleto.get_bone_global_pose(osso).basis.get_rotation_quaternion())
	Braco.por_giro(esqueleto, pescoco, Quaternion(cima, -falta / 2.0) * esqueleto.get_bone_global_pose(pescoco).basis.get_rotation_quaternion())
	Braco.por_giro(esqueleto, cabeca, antes)


# ---------- achar a superfície

func _medir(esqueleto: Skeleton3D, da_pessoa: Transform3D) -> void:
	var do_objeto := _pessoa.global_transform.affine_inverse() * objeto.global_transform
	if jeito == Jeito.LADOS and do_objeto.is_equal_approx(_medido_em):
		return # está nas mãos e não mudou de lugar
	_medido_em = do_objeto
	var tamanho := do_objeto * Formas.caixa(objeto)
	for lado: String in Braco.LADOS:
		_contatos[lado] = _contato_dos_lados(tamanho, Braco.LADOS[lado]) if jeito == Jeito.LADOS \
				else _contato_da_frente(tamanho, Braco.LADOS[lado], _altura_que_alcanca(esqueleto, da_pessoa, lado, tamanho.position.z))


## A altura em que a mão já está no movimento. Se a face estiver longe demais para ela, mais para cima, até o braço chegar.
func _altura_que_alcanca(esqueleto: Skeleton3D, da_pessoa: Transform3D, lado: String, face: float) -> float:
	var ombro := da_pessoa * esqueleto.get_bone_global_pose(esqueleto.find_bone("UpperArm" + lado)).origin
	var cotovelo := da_pessoa * esqueleto.get_bone_global_pose(esqueleto.find_bone("Forearm" + lado)).origin
	var pulso := da_pessoa * esqueleto.get_bone_global_pose(esqueleto.find_bone("Hand" + lado)).origin
	var braco := (ombro.distance_to(cotovelo) + cotovelo.distance_to(pulso)) * 0.99
	var desce := sqrt(maxf(0.0, braco * braco - pow(face - Braco.ATE_A_PALMA - ombro.z, 2.0)))
	return maxf(pulso.y, ombro.y - desce) + Braco.ATE_O_MEIO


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
	return {"ponto": ponto, "palma": palma, "dedos": dedos.slide(palma).normalized(), "longe": _aberta.get("palma", Braco.ATE_A_PALMA)}


# ---------- dobrar o braço

func _apoiar_as_duas(esqueleto: Skeleton3D) -> void:
	var do_mundo := esqueleto.global_transform.affine_inverse()
	var contatos: Dictionary[String, Dictionary] = {}
	var falta := Vector3.ZERO
	var pulsos: Dictionary[String, Vector3] = {}
	var curva := 0.0
	for lado: String in Braco.LADOS:
		var contato: Dictionary = _apoio.call(lado, esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("Fingers" + lado)).origin)
		if not contato.is_empty() and contato.peso > 0.0:
			contatos[lado] = contato
			if contato.get("curvando", false):
				pulsos[lado] = do_mundo * Braco.pulso_de(contato)
				curva = maxf(curva, contato.peso)
				continue
			var esta: Vector3 = _quanto_falta(esqueleto, lado, do_mundo * Braco.pulso_de(contato)) * contato.peso * contato.get("puxa", 1.0)
			falta = esta if esta.length() > falta.length() else falta
	_aproximar(esqueleto, falta)
	_curvar(esqueleto, pulsos, curva)
	for lado in contatos:
		Braco.por_aos_poucos(esqueleto, do_mundo, lado, contatos[lado])
	if _parede != null:
		for lado: String in Braco.LADOS:
			_tirar_o_pe(esqueleto, do_mundo, lado)
			if tira_a_mao:
				_tirar_a_mao(esqueleto, do_mundo, lado)


## O mesmo, com a mão: a caminho da beirada, ela atravessava a face do muro.
func _tirar_a_mao(esqueleto: Skeleton3D, do_mundo: Transform3D, lado: String) -> void:
	var parede: Transform3D = _parede
	var da_parede := parede.affine_inverse() * esqueleto.global_transform
	var dentro := 0.0
	var abaixo := 0.0
	for osso: String in ["Hand", "Fingers"]:
		var junta := da_parede * _junta(esqueleto, osso + lado)
		if junta.z > -FORA_DA_FACE and junta.y < 0.0:
			dentro = maxf(dentro, junta.z + FORA_DA_FACE)
			abaixo = maxf(abaixo, -junta.y)
	if dentro <= 0.0 or abaixo <= 0.0:
		return
	var mao := esqueleto.find_bone("Hand" + lado)
	var virada := esqueleto.get_bone_global_pose(mao)
	var sai := parede.basis * (Vector3.FORWARD * dentro if dentro < abaixo else Vector3.UP * abaixo)
	Braco.alcancar(esqueleto, esqueleto.find_bone("UpperArm" + lado), esqueleto.find_bone("Forearm" + lado), mao, virada.origin + do_mundo.basis * sai)
	Braco.por_giro(esqueleto, mao, virada.basis.get_rotation_quaternion())
	Braco.meio_dobrar(esqueleto, lado, Braco.MEIAS_DOBRAS)


## O pé que entraria na parede sai pelo lado mais perto, para trás ou para cima, e a perna dobra o que for preciso.
func _tirar_o_pe(esqueleto: Skeleton3D, do_mundo: Transform3D, lado: String) -> void:
	var parede: Transform3D = _parede
	var pe := esqueleto.find_bone("Foot" + lado)
	var da_parede := parede.affine_inverse() * esqueleto.global_transform
	var junta := da_parede * esqueleto.get_bone_global_pose(esqueleto.find_bone("Toe" + lado)).origin
	var ponta := junta + (junta - da_parede * esqueleto.get_bone_global_pose(pe).origin).normalized() * ATE_A_PONTA
	var dentro := maxf(junta.z + ATE_A_SOLA, ponta.z)
	var abaixo := maxf(ATE_A_SOLA - junta.y, -ponta.y)
	if dentro <= 0.0 or abaixo <= 0.0:
		return
	var sai := parede.basis * (Vector3.FORWARD * dentro if dentro < abaixo else Vector3.UP * abaixo)
	var virado := esqueleto.get_bone_global_pose(pe)
	Braco.alcancar(esqueleto, esqueleto.find_bone("Thigh" + lado), esqueleto.find_bone("Shin" + lado), pe, virado.origin + do_mundo.basis * sai, Braco.para_o_joelho(esqueleto, lado))
	Braco.por_giro(esqueleto, pe, virado.basis.get_rotation_quaternion())
	Braco.meio_dobrar(esqueleto, lado, Braco.MEIAS_DA_PERNA)


func _aproximar(esqueleto: Skeleton3D, falta: Vector3) -> void:
	if falta != Vector3.ZERO:
		var quadril := esqueleto.find_bone("Hips")
		esqueleto.set_bone_pose_position(quadril, esqueleto.get_bone_pose_position(quadril) + falta.limit_length(CORPO_VAI_ATE))


## O tronco gira no quadril, na direção da mão a que mais falta braço, até ela chegar ao pulso pedido, no espaço do esqueleto.
func _curvar(esqueleto: Skeleton3D, pulsos: Dictionary[String, Vector3], quanto: float) -> void:
	var ossos: Array[int] = [esqueleto.find_bone("Spine"), esqueleto.find_bone("Chest")]
	var antes := ossos.map(func(osso: int) -> Quaternion: return esqueleto.get_bone_pose_rotation(osso))
	var resta := CURVA_ATE
	for vez in TENTATIVAS:
		var pior := ""
		var falta := 0.002
		for lado in pulsos:
			var ombro := _junta(esqueleto, "UpperArm" + lado)
			var cotovelo := _junta(esqueleto, "Forearm" + lado)
			var braco := (ombro.distance_to(cotovelo) + cotovelo.distance_to(_junta(esqueleto, "Hand" + lado))) * QUASE_ESTICADO
			if ombro.distance_to(pulsos[lado]) - braco > falta:
				falta = ombro.distance_to(pulsos[lado]) - braco
				pior = lado
		if pior == "" or resta <= 0.0:
			break
		var base := esqueleto.get_bone_global_pose(ossos[0]).origin
		var do_ombro := _junta(esqueleto, "UpperArm" + pior) - base
		var eixo := do_ombro.cross(pulsos[pior] - base).normalized()
		if eixo == Vector3.ZERO:
			break
		var giro := minf(falta / do_ombro.length(), resta)
		resta -= giro
		for osso in ossos:
			Braco.por_giro(esqueleto, osso, Quaternion(eixo, giro / 2.0) * esqueleto.get_bone_global_pose(osso).basis.get_rotation_quaternion())
	if quanto < 1.0:
		for i in ossos.size():
			esqueleto.set_bone_pose_rotation(ossos[i], (antes[i] as Quaternion).slerp(esqueleto.get_bone_pose_rotation(ossos[i]), quanto))


static func _junta(esqueleto: Skeleton3D, nome: String) -> Vector3:
	return esqueleto.get_bone_global_pose(esqueleto.find_bone(nome)).origin


## Quem tem o braço curto se puxa para o apoio: quanto o corpo anda para a mão chegar lá, ou zero. Apoio acima do ombro puxa para cima, senão o pé entra na parede.
## Apoio abaixo puxa de lado, senão o pé entra no chão.
func _quanto_falta(esqueleto: Skeleton3D, lado: String, pulso: Vector3) -> Vector3:
	var ombro := esqueleto.get_bone_global_pose(esqueleto.find_bone("UpperArm" + lado)).origin
	var cotovelo := esqueleto.get_bone_global_pose(esqueleto.find_bone("Forearm" + lado)).origin
	var mao := esqueleto.get_bone_global_pose(esqueleto.find_bone("Hand" + lado)).origin
	var braco := (ombro.distance_to(cotovelo) + cotovelo.distance_to(mao)) * QUASE_ESTICADO
	var cima := (esqueleto.global_basis.inverse() * Vector3.UP).normalized()
	var ate := pulso - ombro
	var alto := ate.dot(cima)
	var de_lado := ate - cima * alto
	var longe := de_lado.length()
	if alto > 0.0:
		return cima * maxf(0.0, alto - sqrt(maxf(0.0, braco * braco - longe * longe))) + de_lado.limit_length(maxf(0.0, longe - braco))
	return de_lado.limit_length(maxf(0.0, longe - sqrt(maxf(0.0, braco * braco - alto * alto))))


func _abrir_a_mao(esqueleto: Skeleton3D, lado: String) -> void:
	if not _aberta.is_empty():
		Dedos.dobrar(esqueleto, _juntas[lado], Dedos.dobras(_juntas[lado], _aberta))
		return
	for dedo: String in Dedos.JUNTAS: # os movimentos trazem a mão fechada
		var osso := esqueleto.find_bone(dedo + lado)
		if osso >= 0:
			esqueleto.set_bone_pose_rotation(osso, esqueleto.get_bone_rest(osso).basis.get_rotation_quaternion())
