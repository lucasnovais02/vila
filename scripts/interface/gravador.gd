class_name Gravador
extends Node
## Lembra os últimos segundos de quem está perto do jogador: lugar, o que fazia e a pose final de cada osso, já com as mãos, o punho e o olhar.
## Lembra também os comandos apertados, para o testes/cena.gd jogar o mesmo de novo.
## Guarda a pose, e não imagens: assim o relato pode ser refeito e visto de qualquer lado, pelo testes/relato.gd.
## Como o Observador, só existe ao rodar pela Godot.

## Segundos lembrados, e quantas vezes por segundo.
const SEGUNDOS := 6.0
const POR_SEGUNDO := 10.0
## Quem e o que está até esta distância, em metros, e no máximo quantas pessoas, da mais perto à mais longe.
const PERTO := 8.0
const PESSOAS := 6
## Comandos que não mexem na pessoa.
const SO_DA_TELA: Array[String] = ["zoom_aproximar", "zoom_afastar"]

@export var editor: ModoEditor

## Do mais antigo ao mais novo: {"tempo", "pessoas": {id: ...}, "objetos": {id: planta}}.
var momentos: Array[Dictionary] = []
## Só as mudanças: [tempo, comandos apertados, giro da câmera em graus].
var comandos: Array[Array] = []
var por_segundo := POR_SEGUNDO

var _tempo := 0.0
var _falta := 0.0
## O esqueleto que ainda vai dizer a pose → onde ela será anotada.
var _esperando: Dictionary[Skeleton3D, Dictionary] = {}


func _ready() -> void:
	set_physics_process(OS.has_feature("editor"))


func _physics_process(delta: float) -> void:
	_tempo += delta
	_anotar_comandos()
	_falta -= delta
	if _falta > 0.0:
		return
	_falta += 1.0 / por_segundo
	var centro := editor.em_exame()
	if centro == null or not centro.is_inside_tree():
		return
	momentos.append(_agora(centro.global_position))
	if momentos.size() > SEGUNDOS * por_segundo:
		momentos.pop_front()
	while comandos.size() > 1 and not momentos.is_empty() and comandos[1][0] <= momentos[0].tempo:
		comandos.pop_front() # fica o que já estava apertado no começo


## Quem estava no centro, e tudo o que é preciso para refazer a cena.
func relato() -> Dictionary:
	var mundo := editor.mundo
	var tipos := {}
	for momento in momentos:
		for id: int in momento.pessoas.keys() + momento.objetos.keys():
			var item := mundo.item_de(id)
			if item != null:
				tipos[id] = mundo.tipo_de(item)
	var linhas := {}
	for tipo: String in tipos.values():
		if Pessoas.existe(tipo):
			linhas[tipo] = Pessoas.npcs[tipo]
	return {"centro": mundo.id_de(editor.em_exame()), "tipos": tipos, "npcs": linhas, "comandos": comandos, "momentos": momentos}


## Os comandos do jogo que mexem na pessoa.
static func da_pessoa() -> Array[StringName]:
	return InputMap.get_actions().filter(func(comando: StringName) -> bool: return not comando.begins_with("ui_") and comando not in SO_DA_TELA)


func _anotar_comandos() -> void:
	var apertados := da_pessoa().filter(func(comando: StringName) -> bool: return Input.is_action_pressed(comando)).map(func(comando: StringName) -> String: return comando)
	var giro := snappedf(rad_to_deg(editor.camera.global_rotation.y), 0.1)
	if comandos.is_empty() or comandos[-1][1] != apertados or comandos[-1][2] != giro:
		comandos.append([snappedf(_tempo, 0.001), apertados, giro])


## Um lugar em 12 números: os três eixos e a posição.
static func numeros(t: Transform3D) -> Array:
	var lista := []
	for v: Vector3 in [t.basis.x, t.basis.y, t.basis.z, t.origin]:
		for n in 3:
			lista.append(snappedf(v[n], 0.0001))
	return lista


static func lugar(n: Array) -> Transform3D:
	return Transform3D(Vector3(n[0], n[1], n[2]), Vector3(n[3], n[4], n[5]), Vector3(n[6], n[7], n[8]), Vector3(n[9], n[10], n[11]))


func _agora(centro: Vector3) -> Dictionary:
	var mundo := editor.mundo
	var gente: Array[Humano] = []
	var objetos := {}
	for item in mundo.itens:
		if item.global_position.distance_to(centro) > PERTO:
			continue
		if item is Humano:
			gente.append(item)
		else:
			objetos[mundo.id_de(item)] = numeros(item.global_transform)
	gente.sort_custom(func(a: Humano, b: Humano) -> bool:
		return a.global_position.distance_squared_to(centro) < b.global_position.distance_squared_to(centro))
	var pessoas := {}
	for quem in gente.slice(0, PESSOAS):
		pessoas[mundo.id_de(quem)] = _da_pessoa(quem)
	return {"tempo": snappedf(_tempo, 0.01), "pessoas": pessoas, "objetos": objetos}


func _da_pessoa(quem: Humano) -> Dictionary:
	var animacoes := quem.aparencia.animacoes
	var dados := {
		"onde": numeros(quem.global_transform), "aparencia": numeros(quem.aparencia.global_transform),
		"acao": quem.animador.acao, "animacao": animacoes.current_animation,
		"instante": snappedf(animacoes.current_animation_position, 0.01) if animacoes.is_playing() else 0.0,
		"rapidez": snappedf(quem.velocity.length(), 0.01), "nas_maos": quem.carregador.tipo_nas_maos(),
		"guarda": quem.luta.em_guarda, "defendendo": quem.luta.defendendo, "manobra": quem.manobra.preso(),
		"caindo": quem.tombo.preso(), "ocupada": quem.ocupacao.ativa(), "vida": quem.vida.atual, "ossos": {},
	}
	var esqueletos := quem.aparencia.find_children("*", "Skeleton3D", true, false)
	if not esqueletos.is_empty():
		var esqueleto := esqueletos[0] as Skeleton3D
		if not _esperando.has(esqueleto):
			esqueleto.skeleton_updated.connect(_anotar_pose.bind(esqueleto), CONNECT_ONE_SHOT)
		_esperando[esqueleto] = dados.ossos
	return dados


## A Godot só mostra a pose final, com as mãos e o olhar, no instante em que ela é feita.
func _anotar_pose(esqueleto: Skeleton3D) -> void:
	var ossos: Dictionary = _esperando[esqueleto]
	_esperando.erase(esqueleto)
	for i in esqueleto.get_bone_count():
		var giro := esqueleto.get_bone_pose_rotation(i)
		var lugar_dele := esqueleto.get_bone_pose_position(i)
		ossos[esqueleto.get_bone_name(i)] = [giro.x, giro.y, giro.z, giro.w, lugar_dele.x, lugar_dele.y, lugar_dele.z].map(func(n: float) -> float: return snappedf(n, 0.0001))
