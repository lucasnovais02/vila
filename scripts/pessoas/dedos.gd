class_name Dedos
extends SkeletonModifier3D
## Fecha cada mão em uma pegada, por cima do movimento: os dedos dos movimentos prontos ficam meio abertos.
## Dobra o dedo na junta da mão, a ponta na junta do meio, e encolhe o polegar. Os graus de cada pegada estão em dados/pegadas.json.

const TEMPO_PARA_FECHAR := 0.12
static var pegadas: Dictionary = Tabela.ler("res://dados/pegadas.json")

## Para cada lado, os três ossos: [o osso, o eixo da dobra visto por ele].
var _juntas: Dictionary[String, Array] = {}
## Para cada lado, os graus de agora, na mesma ordem, e o quanto valem sobre o movimento, de 0 a 1.
var _graus: Dictionary[String, Vector3] = {}
var _peso: Dictionary[String, float] = {}
var _movimentos: Dictionary[String, Tween] = {}


static func serve(esqueleto: Skeleton3D) -> bool:
	return ["Hand.L", "Fingers.L", "Pontas.L", "Thumb.L"].all(func(osso: String) -> bool: return esqueleto.find_bone(osso) >= 0)


func _init() -> void:
	name = "Dedos"
	active = false


func _ready() -> void:
	var esqueleto := get_skeleton()
	for lado: String in Braco.LADOS:
		var solta := Braco.direcoes_soltas(esqueleto, lado)
		# girando nestes eixos, o dedo vai para o lado da palma, e o polegar, para cima dos dedos
		var dos_dedos: Vector3 = solta.dedos.cross(solta.palma)
		_juntas[lado] = [_junta(esqueleto, "Fingers" + lado, dos_dedos), _junta(esqueleto, "Pontas" + lado, dos_dedos),
				_junta(esqueleto, "Thumb" + lado, solta.polegar.cross(solta.palma))]
		_peso[lado] = 0.0


func _junta(esqueleto: Skeleton3D, osso: String, eixo_no_esqueleto: Vector3) -> Array:
	var i := esqueleto.find_bone(osso)
	return [i, (esqueleto.get_bone_global_rest(i).basis.orthonormalized().inverse() * eixo_no_esqueleto).normalized()]


## Sem pegada, a mão volta a ser a do movimento.
func fechar(lado: String, pegada: String) -> void:
	var de_peso := _peso[lado]
	var para_peso := 0.0 if pegada == "" else 1.0
	if de_peso == 0.0 and para_peso == 0.0:
		return
	var para := _graus.get(lado, Vector3.ZERO) as Vector3
	if pegada != "":
		para = Vector3(pegadas[pegada].dedos, pegadas[pegada].pontas, pegadas[pegada].polegar)
	var de: Vector3 = _graus[lado] if de_peso > 0.0 else para
	if _movimentos.has(lado):
		_movimentos[lado].kill()
	active = true
	_movimentos[lado] = create_tween()
	_movimentos[lado].tween_method(func(quanto: float) -> void:
		_graus[lado] = de.lerp(para, quanto)
		_peso[lado] = lerpf(de_peso, para_peso, quanto), 0.0, 1.0, TEMPO_PARA_FECHAR)
	_movimentos[lado].tween_callback(_descansar)


## De 0 a 1: quanto esta mão está fechada na pegada dela.
func fechada(lado: String) -> float:
	return _peso[lado]


func _descansar() -> void:
	active = _peso.values().any(func(peso: float) -> bool: return peso > 0.0)


func _process_modification_with_delta(_delta: float) -> void:
	var esqueleto := get_skeleton()
	for lado in _graus:
		for i in 3:
			var osso: int = _juntas[lado][i][0]
			var fechado := esqueleto.get_bone_rest(osso).basis.get_rotation_quaternion() * Quaternion(_juntas[lado][i][1], deg_to_rad(_graus[lado][i]))
			esqueleto.set_bone_pose_rotation(osso, esqueleto.get_bone_pose_rotation(osso).slerp(fechado, _peso[lado]))
