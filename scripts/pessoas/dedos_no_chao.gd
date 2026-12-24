class_name DedosNoChao
extends SkeletonModifier3D
## Enquanto uma mão pega ou põe algo, cada dedo para no chão ou na mesa, e só acaba de se fechar quando ela sobe.
## Vem depois de tudo que mexe no braço: antes disso, a mão ainda não está onde vai ficar. Quem cria e chama é a Aparencia.

## Da última junta até a ponta do dedo, e do osso até a pele, em metros. E quantas vezes se divide ao meio para achar quanto o dedo dobra.
const ATE_A_PONTA := 0.02
const GROSSURA := 0.007
const PROCURAS := 6

var _dedos: Dedos
## Para cada lado, a altura em que os dedos param, no mundo.
var _alturas: Dictionary[String, float] = {}


func _init(de_quem: Dedos = null) -> void:
	_dedos = de_quem
	name = "DedosNoChao"
	active = false


## Com -INF, nada mais os segura.
func parar_em(lado: String, altura: float) -> void:
	if is_finite(altura):
		_alturas[lado] = altura
	else:
		_alturas.erase(lado)
	active = not _alturas.is_empty()


func _process_modification_with_delta(_delta: float) -> void:
	for lado in _alturas:
		var estado := _dedos.estado(lado)
		if not estado[1].is_empty():
			for dedo: Array in _separar(estado[0]).values():
				_encolher(estado, dedo, _alturas[lado])


## Os números das juntas de cada dedo, da mão para a ponta.
static func _separar(juntas: Array) -> Dictionary:
	var dedos := {}
	for i in juntas.size():
		var qual: String = juntas[i][3]
		var dedo := qual.left(-1) if qual.left(-1) in Dedos.SOLTOS else "polegar" if qual.ends_with("Thumb") else "fileira"
		dedos.get_or_add(dedo, []).append(i)
	return dedos


## O dedo que passaria do chão se estica, em volta da junta dele, só até caber.
func _encolher(estado: Array, dedo: Array, altura: float) -> void:
	if _mais_baixo(estado[0], dedo) >= altura:
		return
	var cabe := 0.0
	var passa := 1.0
	for vez in PROCURAS:
		var meio := (cabe + passa) / 2.0
		_dobrar(estado, dedo, meio)
		if _mais_baixo(estado[0], dedo) >= altura:
			cabe = meio
		else:
			passa = meio
	_dobrar(estado, dedo, cabe)


## De 0, esticado, a 1, todo na pegada.
func _dobrar(estado: Array, dedo: Array, quanto: float) -> void:
	for i: int in dedo:
		var osso: int = estado[0][i][0]
		var solto := get_skeleton().get_bone_rest(osso).basis.get_rotation_quaternion()
		get_skeleton().set_bone_pose_rotation(osso, solto.slerp(solto * (estado[1][i] as Quaternion), quanto))


## A altura, no mundo, da pele mais baixa deste dedo.
func _mais_baixo(juntas: Array, dedo: Array) -> float:
	var baixo := INF
	var antes := Vector3.INF
	var aqui := Vector3.INF
	for i: int in dedo:
		antes = aqui
		aqui = get_skeleton().global_transform * get_skeleton().get_bone_global_pose(juntas[i][0]).origin
		baixo = minf(baixo, aqui.y)
	return minf(baixo, (aqui + (aqui - antes).normalized() * ATE_A_PONTA).y) - GROSSURA
