class_name Punho
extends SkeletonModifier3D
## Fecha as mãos em punho, por cima do movimento: em guarda, os dedos dos movimentos prontos ficam meio abertos.
## Dobra o dedo na junta da mão, a ponta na junta do meio, e encolhe o polegar. Os graus estão em dados/poses_das_maos.json.

const LADOS := {".L": 1.0, ".R": -1.0}
const TEMPO_PARA_FECHAR := 0.12

## Para cada osso: [o osso, o eixo da dobra visto por ele, quantos graus].
var _dobras: Array[Array] = []
var _movimento: Tween


static func serve(esqueleto: Skeleton3D) -> bool:
	return ["Hand.L", "Fingers.L", "Pontas.L", "Thumb.L"].all(func(osso: String) -> bool: return esqueleto.find_bone(osso) >= 0)


func _init() -> void:
	name = "Punho"
	active = false
	influence = 0.0


func _ready() -> void:
	var graus: Dictionary = Aparencia.POSES_DAS_MAOS.punho
	var esqueleto := get_skeleton()
	for lado: String in LADOS:
		var mao := esqueleto.get_bone_global_rest(esqueleto.find_bone("Hand" + lado))
		var dedos := (esqueleto.get_bone_global_rest(esqueleto.find_bone("Fingers" + lado)).origin - mao.origin).normalized()
		var polegar := (esqueleto.get_bone_global_rest(esqueleto.find_bone("Thumb" + lado)).origin - mao.origin).slide(dedos).normalized()
		var palma: Vector3 = dedos.cross(polegar) * LADOS[lado]
		# girando nestes eixos, o dedo vai para o lado da palma, e o polegar, para cima dos dedos
		_dobra(esqueleto, "Fingers" + lado, dedos.cross(palma), graus.dedos)
		_dobra(esqueleto, "Pontas" + lado, dedos.cross(palma), graus.pontas)
		_dobra(esqueleto, "Thumb" + lado, polegar.cross(palma), graus.polegar)


func _dobra(esqueleto: Skeleton3D, osso: String, eixo_no_esqueleto: Vector3, graus: float) -> void:
	var i := esqueleto.find_bone(osso)
	var eixo := esqueleto.get_bone_global_rest(i).basis.orthonormalized().inverse() * eixo_no_esqueleto
	_dobras.append([i, eixo.normalized(), deg_to_rad(graus)])


func fechar(sim: bool) -> void:
	if _movimento != null:
		_movimento.kill()
	active = true
	_movimento = create_tween()
	_movimento.tween_property(self, "influence", 1.0 if sim else 0.0, TEMPO_PARA_FECHAR)
	if not sim:
		_movimento.tween_callback(set_active.bind(false))


func _process_modification_with_delta(_delta: float) -> void:
	var esqueleto := get_skeleton()
	for dobra in _dobras:
		var solta := esqueleto.get_bone_rest(dobra[0]).basis.get_rotation_quaternion()
		esqueleto.set_bone_pose_rotation(dobra[0], solta * Quaternion(dobra[1], dobra[2]))
