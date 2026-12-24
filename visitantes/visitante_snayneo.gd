extends "res://visitantes/snayneo/hero.gd"
## A Scarlet, com o controle do próprio autor, que calcula o corpo na hora em vez de tocar animações. Aqui só se ligam as nossas teclas e a nossa câmera às dele.
## Na pasta snayneo mudaram só os endereços dos arquivos e o limite do cenário dele.

const TINTA := preload("res://visitantes/snayneo/Demon_2K.png")
const DESENHO := preload("res://visitantes/snayneo/ruby.gdshader")
## As direções do autor. Com a câmera dele em zero, elas são os lados do mundo.
const DIRECOES: Array[StringName] = [&"west", &"east", &"north", &"south"]
## Nossa tecla → o pedido do autor.
const PEDIDOS := {"agachar": &"dash", "golpe": &"attack", "pegar": &"skill", "pular": &"jump", "usar": &"flip"}
## Quanto acima e abaixo do corpo se procura o chão, em metros.
const ALCANCE_DO_CHAO := 1.0

## De onde vem o rumo das teclas. Null se ninguém joga com ela.
var _camera: CameraIsometrica
var _expressao := 0


func _ready() -> void:
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF # o autor já suaviza por conta própria
	var pele := ShaderMaterial.new()
	pele.shader = DESENHO
	pele.set_shader_parameter("paint", TINTA)
	for malha: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		malha.material_override = pele
	Visitante.apresentar(self, Tabela.ler(Visitante.TABELA).visitantes[tipo()].nome)
	var olho := FollowCamera.new()
	olho.set_process(false)
	olho.set_process_unhandled_input(false)
	olho.top_level = true
	add_child(olho)
	await get_tree().physics_frame
	var lugar := position
	_heading = rotation.y
	_aim = _heading
	start(_altura_do_chao, olho)
	position = lugar


func tipo() -> String:
	return scene_file_path.get_file().get_basename()


## Passa a obedecer às teclas.
func assumir(nossa: CameraIsometrica) -> void:
	_camera = nossa


func largar() -> void:
	_camera = null


func _unhandled_input(evento: InputEvent) -> void:
	if _camera == null or evento.is_echo():
		return
	for tecla: String in PEDIDOS:
		if evento.is_action_pressed(tecla):
			press(PEDIDOS[tecla])
	if evento.is_action_pressed("acenar"):
		face.pick(_expressao)
		_expressao = (_expressao + 1) % Face.PICKS.size()


func _physics_process(delta: float) -> void:
	if camera == null:
		return
	var rumo := _camera.direcao_das_teclas() if _camera != null else Vector3.ZERO
	var forcas: Array[float] = [-rumo.x, rumo.x, -rumo.z, rumo.z]
	for i in DIRECOES.size():
		if not InputMap.has_action(DIRECOES[i]): # voltar as teclas de fábrica apaga as dele
			InputMap.add_action(DIRECOES[i], 0.0)
		if forcas[i] > 0.0:
			Input.action_press(DIRECOES[i], forcas[i])
		else:
			Input.action_release(DIRECOES[i])
	_walk_only = not Input.is_action_pressed("correr")
	super(delta)
	camera.yaw = 0.0
	if _camera != null:
		camera.global_transform = _camera.global_transform # para onde ela olha


func _altura_do_chao(x: float, z: float) -> float:
	var alto := Vector3(x, global_position.y + ALCANCE_DO_CHAO, z)
	var busca := PhysicsRayQueryParameters3D.create(alto, alto + Vector3.DOWN * ALCANCE_DO_CHAO * 2.0, collision_mask, [get_rid()])
	var achou := get_world_3d().direct_space_state.intersect_ray(busca)
	return achou.position.y if achou else global_position.y
