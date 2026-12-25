class_name ApoioDosPes
extends SkeletonModifier3D
## Na escalada, o pé apoiado fica onde pisou, no degrau, na parede ou no alto, e a perna dobra o que for preciso. Quem diz onde é a Escalada.
## Também emenda uma pose na outra, no tempo que se pedir: a mistura da Godot é curta demais para levantar de um agachamento ou largar o chão.
## As mãos, que vêm depois, são das Maos.

## Recebe o lado e onde a ponta do pé está, no mundo, e devolve {"ponto", "peso"}, ou vazio. Ver "apoiar".
var _onde := Callable()
## A pose de onde a emenda parte, osso a osso, e a do último quadro.
var _de: Array[Transform3D] = []
var _ultima: Array[Transform3D] = []
var _segundos := 0.0
var _tempo := 0.0


func _init() -> void:
	name = "ApoioDosPes"
	active = false


func apoiar(onde: Callable) -> void:
	_onde = onde
	active = active or onde.is_valid()


## A pose de agora vira aos poucos a do movimento que começar a seguir.
func emendar(segundos: float) -> void:
	if not active:
		_ultima.clear() # é de uma emenda que já acabou
	if not active or _tempo > 0.0: # pedida de novo antes de aparecer, ainda parte da mesma pose
		_de = _ultima.duplicate() if not _ultima.is_empty() else _pose()
	_segundos = segundos
	_tempo = 0.0
	active = true


func _pose() -> Array[Transform3D]:
	var esqueleto := get_skeleton()
	var pose: Array[Transform3D] = []
	for osso in esqueleto.get_bone_count():
		pose.append(esqueleto.get_bone_pose(osso))
	return pose


func _process_modification_with_delta(delta: float) -> void:
	var esqueleto := get_skeleton()
	if _tempo < _segundos:
		_tempo += delta
		var parte := smoothstep(0.0, _segundos, _tempo)
		for osso in _de.size():
			esqueleto.set_bone_pose_position(osso, _de[osso].origin.lerp(esqueleto.get_bone_pose_position(osso), parte))
			esqueleto.set_bone_pose_rotation(osso, _de[osso].basis.get_rotation_quaternion().slerp(esqueleto.get_bone_pose_rotation(osso), parte))
	if _onde.is_valid():
		for lado: String in Braco.LADOS:
			_firmar(esqueleto, lado)
	_ultima = _pose()
	if not _onde.is_valid() and _tempo >= _segundos:
		active = false


func _firmar(esqueleto: Skeleton3D, lado: String) -> void:
	var livre := esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("Toe" + lado)).origin
	var apoio: Dictionary = _onde.call(lado, livre)
	if apoio.is_empty() or apoio.peso <= 0.0:
		return
	var pe := esqueleto.find_bone("Foot" + lado)
	var antes := esqueleto.get_bone_global_pose(pe)
	var falta: Vector3 = esqueleto.global_basis.inverse() * (apoio.ponto - livre) * apoio.peso
	Braco.alcancar(esqueleto, esqueleto.find_bone("Thigh" + lado), esqueleto.find_bone("Shin" + lado), pe, antes.origin + falta, Braco.para_o_joelho(esqueleto, lado))
	Braco.por_giro(esqueleto, pe, antes.basis.get_rotation_quaternion())
	Braco.meio_dobrar(esqueleto, lado, Braco.MEIAS_DA_PERNA)
