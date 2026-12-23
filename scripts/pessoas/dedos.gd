class_name Dedos
extends SkeletonModifier3D
## Fecha cada mão em uma pegada, por cima do movimento: os dedos dos movimentos prontos ficam meio abertos.
## Dobra o dedo na junta da mão, a ponta na junta do meio, e encolhe o polegar. A mão nova tem mais uma junta em cada fileira. Os graus comuns de cada pegada estão em dados/pegadas.json, e os de cada corpo com cada objeto, em dados/encaixes.json.

const TEMPO_PARA_FECHAR := 0.12
## Osso → o nome dos graus dele nas tabelas. Unhas e PontaThumb só existem na mão nova: ver vila_modelos/ferramentas/trocar_maos.mjs.
const JUNTAS := {"Fingers": "dedos", "Pontas": "pontas", "Unhas": "unhas", "Thumb": "polegar", "PontaThumb": "ponta_do_polegar"}
## Pegada que não fala destas juntas: elas dobram uma parte da junta de trás.
const ACOMPANHA := {"unhas": ["pontas", 0.5], "ponta_do_polegar": ["polegar", 1.0]}
static var pegadas: Dictionary = Tabela.ler("res://dados/pegadas.json")

## Para cada lado, os ossos que dobram: ver juntas.
var _juntas: Dictionary[String, Array] = {}
## Para cada lado, a dobra de agora, na mesma ordem, e o quanto vale sobre o movimento, de 0 a 1.
var _dobras: Dictionary[String, Array] = {}
var _peso: Dictionary[String, float] = {}
var _movimentos: Dictionary[String, Tween] = {}
## Para cada lado, até quantos graus o pulso sai da linha do antebraço. Sem ele, o pulso é o do movimento.
var _pulsos: Dictionary[String, float] = {}


static func serve(esqueleto: Skeleton3D) -> bool:
	return ["Hand.L", "Fingers.L", "Pontas.L", "Thumb.L"].all(func(osso: String) -> bool: return esqueleto.find_bone(osso) >= 0)


func _init() -> void:
	name = "Dedos"
	active = false


func _ready() -> void:
	var esqueleto := get_skeleton()
	for lado: String in Braco.LADOS:
		_juntas[lado] = juntas(esqueleto, lado)
		_peso[lado] = 0.0


## Uma pegada de dados/pegadas.json, com o que este corpo muda nela, e o "pulso", até onde ele dobra.
static func pegada(nome: String, corpo: String) -> Dictionary:
	return do_corpo(nome, corpo).merged(pegadas[nome])


static func do_corpo(nome: String, corpo: String) -> Dictionary:
	var dele: Dictionary = ObjetoDeMao.encaixes.get(corpo, {})
	var pulso: Dictionary = dele.get("pulso", {})
	return dele.get(nome, {}).merged({"pulso": pulso[nome]} if pulso.has(nome) else {})


## Os ossos que dobram: [o osso, o nome dos graus dele, os eixos vistos por ele]. O polegar tem três eixos: a dobra, o giro sobre si e o que o deita de lado.
static func juntas(esqueleto: Skeleton3D, lado: String) -> Array:
	var solta := Braco.direcoes_soltas(esqueleto, lado)
	# girando nestes eixos, o dedo vai para o lado da palma, e o polegar, para cima dos dedos
	var dos_dedos: Vector3 = solta.dedos.cross(solta.palma)
	var do_polegar := [solta.polegar.cross(solta.palma), solta.polegar, solta.palma * Braco.LADOS[lado]]
	var achadas := []
	for nome: String in JUNTAS:
		var osso := esqueleto.find_bone(nome + lado)
		if osso >= 0:
			var visto := esqueleto.get_bone_global_rest(osso).basis.orthonormalized().inverse()
			var eixos: Array = do_polegar if nome.ends_with("Thumb") else [dos_dedos]
			achadas.append([osso, JUNTAS[nome], eixos.map(func(eixo: Vector3) -> Vector3: return (visto * eixo).normalized())])
	return achadas


## Recebe os graus de cada junta: ver JUNTAS. Vazia, a mão volta a ser a do movimento.
func fechar(lado: String, como: Dictionary) -> void:
	var de_peso := _peso[lado]
	var para_peso := 0.0 if como.is_empty() else 1.0
	if de_peso == 0.0 and para_peso == 0.0:
		return
	var para: Array = dobras(_juntas[lado], como) if not como.is_empty() else _dobras[lado]
	var de: Array = _dobras[lado] if de_peso > 0.0 else para
	if not como.is_empty():
		_pulsos[lado] = como.get("pulso", 180.0)
	if _movimentos.has(lado):
		_movimentos[lado].kill()
	active = true
	_movimentos[lado] = create_tween()
	_movimentos[lado].tween_method(func(quanto: float) -> void:
		_dobras[lado] = range(para.size()).map(func(i: int) -> Quaternion: return de[i].slerp(para[i], quanto))
		_peso[lado] = lerpf(de_peso, para_peso, quanto), 0.0, 1.0, TEMPO_PARA_FECHAR)
	_movimentos[lado].tween_callback(_descansar)


## De 0 a 1: quanto esta mão está fechada na pegada dela.
func fechada(lado: String) -> float:
	return _peso[lado]


func _descansar() -> void:
	active = _peso.values().any(func(peso: float) -> bool: return peso > 0.0)


func _process_modification_with_delta(_delta: float) -> void:
	for lado in _dobras:
		dobrar(get_skeleton(), _juntas[lado], _dobras[lado], _peso[lado])
		Braco.endireitar_o_pulso(get_skeleton(), lado, _pulsos[lado], _peso[lado])


## Os graus de uma pegada viram o giro de cada junta. Um número é só a dobra. Uma lista tem os três eixos do polegar.
static func dobras(as_juntas: Array, como: Dictionary) -> Array:
	return as_juntas.map(func(junta: Array) -> Quaternion:
		var nome: String = junta[1]
		var graus: Variant = como.get(nome)
		if graus == null:
			var de: Variant = como[ACOMPANHA[nome][0]]
			graus = (de[0] if de is Array else de) * ACOMPANHA[nome][1]
		var giro := Quaternion.IDENTITY
		var lista: Array = graus if graus is Array else [graus]
		for i in lista.size():
			giro *= Quaternion(junta[2][i], deg_to_rad(lista[i]))
		return giro)


static func dobrar(esqueleto: Skeleton3D, as_juntas: Array, quanto: Array, peso := 1.0) -> void:
	for i in as_juntas.size():
		var osso: int = as_juntas[i][0]
		var fechado: Quaternion = esqueleto.get_bone_rest(osso).basis.get_rotation_quaternion() * quanto[i]
		esqueleto.set_bone_pose_rotation(osso, esqueleto.get_bone_pose_rotation(osso).slerp(fechado, peso))
