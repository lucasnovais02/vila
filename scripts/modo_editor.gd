class_name ModoEditor
extends CanvasLayer
## Editor de mapa dentro do jogo. F1 liga e desliga. Ver zDocs/modo_editor.md.
## Só existe ao rodar pela Godot: o jogo final exportado não tem este modo.

const CUBO_CENARIO := 0.055
const PASSO_DO_GIRO := 15.0
const AFASTAMENTO_DA_COPIA := 0.66
## Até onde dá para pôr objetos, a partir do centro do mapa.
const LIMITE := 44.0
const AJUDA := "WASD câmera  ·  roda zoom  ·  arrastar move  ·  Q/R gira  ·  Ctrl+D duplica  ·  Delete apaga  ·  J troca o jogador  ·  Ctrl+Z desfaz  ·  Ctrl+Y refaz  ·  Ctrl+S salva  ·  F1 ou Esc sai"

@export var mundo: Mundo
@export var camera: CameraIsometrica
## Malhas do chão, para os objetos acompanharem a altura da grama e da trilha.
@export var pisos: Array[MeshInstance3D]

var ativo := false

var _selecionado: Node3D
var _arrastando := false
## Falso enquanto foi só um clique, sem mover o mouse.
var _moveu := false
## Distância entre o ponto clicado e o centro do objeto.
var _pegada := Vector3.ZERO
var _historico := UndoRedo.new()
var _versao_salva := 1
var _destaque := StandardMaterial3D.new()
## Triângulos de cada malha, guardados no primeiro clique.
var _triangulos: Dictionary[Mesh, TriangleMesh] = {}

@onready var _titulo: Label = %Titulo
@onready var _ajuda: Label = %Ajuda


func _ready() -> void:
	hide()
	if not OS.has_feature("editor"):
		queue_free()
		return
	_versao_salva = _historico.get_version()
	_ajuda.text = AJUDA
	_destaque.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_destaque.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_destaque.albedo_color = Color(1.0, 0.85, 0.2, 0.4)


func _exit_tree() -> void:
	_historico.clear_history()
	_historico.free()


func _unhandled_input(evento: InputEvent) -> void:
	var tecla := evento as InputEventKey
	if tecla != null and tecla.pressed and not tecla.echo and _liga_ou_desliga(tecla.keycode):
		_alternar()
		get_viewport().set_input_as_handled()
	elif not ativo:
		return
	elif tecla != null and tecla.pressed:
		_usar_tecla(tecla)
	elif evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		if evento.pressed:
			_comecar_arrasto(evento.position)
		else:
			_terminar_arrasto()
	elif evento is InputEventMouseMotion and _arrastando:
		_arrastar(evento.position)


func _liga_ou_desliga(tecla: Key) -> bool:
	if ativo:
		return tecla == KEY_F1 or tecla == KEY_ESCAPE
	# Com o menu aberto o jogo já está pausado, e o Modo Editor espera.
	return tecla == KEY_F1 and not get_tree().paused


func _alternar() -> void:
	_terminar_arrasto()
	ativo = not ativo
	visible = ativo
	if ativo:
		for item in mundo.itens:
			if item is Humano:
				item.parar_tudo()
	else:
		_selecionar(null)
	get_tree().paused = ativo
	camera.livre = ativo
	_atualizar_titulo()


func _usar_tecla(tecla: InputEventKey) -> void:
	if _arrastando:
		return
	if tecla.ctrl_pressed:
		match tecla.keycode:
			KEY_Z:
				_desfazer()
			KEY_Y:
				_refazer()
			KEY_S when not tecla.echo:
				_salvar()
			KEY_D when not tecla.echo:
				_duplicar()
		return
	match tecla.keycode:
		KEY_Q:
			_girar(PASSO_DO_GIRO)
		KEY_R:
			_girar(-PASSO_DO_GIRO)
		KEY_DELETE:
			_apagar()
		KEY_J when not tecla.echo:
			_trocar_jogador()


func _selecionar(item: Node3D) -> void:
	if _selecionado != null:
		_pintar(_selecionado, null)
	_selecionado = item
	if item != null:
		_pintar(item, _destaque)
	_atualizar_titulo()


func _pintar(item: Node3D, material: Material) -> void:
	for malha in _malhas_de(item):
		malha.material_overlay = material


# ---------- arrastar

func _comecar_arrasto(mouse: Vector2) -> void:
	_selecionar(_item_sob(mouse))
	if _selecionado == null:
		return
	_arrastando = true
	_moveu = false
	_pegada = _selecionado.global_position - _ponto_no_plano(mouse)


func _arrastar(mouse: Vector2) -> void:
	_moveu = true
	var lugar := _ponto_no_plano(mouse) + _pegada
	var giro := mundo.planta_de(_selecionado).basis
	mundo.mostrar_em(_selecionado, Transform3D(giro, _encaixar(lugar)))


func _terminar_arrasto() -> void:
	if not _arrastando:
		return
	_arrastando = false
	if _moveu:
		_registrar_movimento("mover", _selecionado.global_transform)


## Onde o selecionado está agora. A caixa, por exemplo, pode ter sido levada durante o jogo.
func _planta_atual() -> Transform3D:
	var planta := mundo.planta_de(_selecionado)
	if _selecionado.global_position.distance_to(planta.origin) > CUBO_CENARIO:
		planta.origin = _encaixar(_selecionado.global_position)
	return planta


func _girar(graus: float) -> void:
	if _selecionado == null:
		return
	var planta := _planta_atual()
	planta.basis = Basis(Vector3.UP, planta.basis.get_euler().y + deg_to_rad(graus))
	_registrar_movimento("girar", planta)


func _registrar_movimento(nome: String, nova: Transform3D) -> void:
	_historico.create_action(nome)
	_historico.add_do_method(mundo.mover.bind(_selecionado, nova))
	_historico.add_undo_method(mundo.mover.bind(_selecionado, mundo.planta_de(_selecionado)))
	_historico.commit_action()
	_atualizar_titulo()


# ---------- criar e apagar

func _duplicar() -> void:
	if _selecionado == null:
		return
	if _selecionado == mundo.jogador:
		_atualizar_titulo("Este é o jogador, só pode existir um")
		return
	var planta := _planta_atual()
	planta.origin = _encaixar(planta.origin + camera.global_basis.x * AFASTAMENTO_DA_COPIA)
	var copia := mundo.criar(mundo.tipo_de(_selecionado), planta)
	_historico.create_action("duplicar")
	_historico.add_do_method(mundo.adicionar.bind(copia))
	_historico.add_do_reference(copia)
	_historico.add_undo_method(mundo.retirar.bind(copia))
	_historico.commit_action()
	_selecionar(copia)


func _apagar() -> void:
	if _selecionado == null:
		return
	if _selecionado == mundo.jogador:
		_atualizar_titulo("Este é o jogador, não dá para apagar")
		return
	var item := _selecionado
	_selecionar(null)
	_historico.create_action("apagar")
	_historico.add_do_method(mundo.retirar.bind(item))
	_historico.add_undo_method(mundo.adicionar.bind(item))
	_historico.add_undo_reference(item)
	_historico.commit_action()
	_atualizar_titulo()


# ---------- jogador

## A pessoa selecionada vira o jogador. Sem outra pessoa selecionada, passa para a próxima do mapa.
func _trocar_jogador() -> void:
	var novo := _selecionado as Humano
	if novo == null or novo == mundo.jogador:
		novo = _proxima_pessoa()
	if novo == mundo.jogador:
		_atualizar_titulo("Não há outra pessoa no mapa")
		return
	_historico.create_action("trocar jogador")
	_historico.add_do_method(mundo.definir_jogador.bind(novo))
	_historico.add_undo_method(mundo.definir_jogador.bind(mundo.jogador))
	_historico.commit_action()
	camera.centralizar(novo)
	_selecionar(novo)
	_atualizar_titulo("agora é o jogador")


func _proxima_pessoa() -> Humano:
	var pessoas := mundo.itens.filter(func(item: Node3D) -> bool: return item is Humano)
	return pessoas[(pessoas.find(mundo.jogador) + 1) % pessoas.size()]


func _desfazer() -> void:
	_selecionar(null)
	_atualizar_titulo("" if _historico.undo() else "Nada para desfazer")


func _refazer() -> void:
	_selecionar(null)
	_atualizar_titulo("" if _historico.redo() else "Nada para refazer")


func _salvar() -> void:
	if mundo.salvar():
		_versao_salva = _historico.get_version()
		_atualizar_titulo("Mapa salvo")
	else:
		_atualizar_titulo("NÃO consegui salvar o mapa")


# ---------- mouse e chão

## Objeto exatamente sob o mouse, testando os triângulos que aparecem na tela.
func _item_sob(mouse: Vector2) -> Node3D:
	var origem := camera.project_ray_origin(mouse)
	var direcao := camera.project_ray_normal(mouse)
	var escolhido: Node3D = null
	var menor := INF
	for item in mundo.itens:
		for malha in _malhas_de(item):
			var ponto: Variant = _toque(malha, origem, direcao)
			if ponto != null and origem.distance_to(ponto) < menor:
				menor = origem.distance_to(ponto)
				escolhido = item
	return escolhido


## Onde a linha toca a malha, ou null.
func _toque(malha: MeshInstance3D, origem: Vector3, direcao: Vector3) -> Variant:
	var para_local := malha.global_transform.affine_inverse()
	var o := para_local * origem
	var d := (para_local.basis * direcao).normalized()
	if malha.mesh.get_aabb().intersects_ray(o, d) == null:
		return null
	if not _triangulos.has(malha.mesh):
		_triangulos[malha.mesh] = malha.mesh.generate_triangle_mesh()
	var toque := _triangulos[malha.mesh].intersect_ray(o, d)
	return null if toque.is_empty() else malha.global_transform * (toque.position as Vector3)


func _malhas_de(item: Node3D) -> Array[MeshInstance3D]:
	var malhas: Array[MeshInstance3D] = []
	malhas.assign(item.find_children("*", "MeshInstance3D", true, false))
	return malhas


func _ponto_no_plano(mouse: Vector2) -> Vector3:
	var ponto: Variant = Plane(Vector3.UP, 0.0).intersects_ray(
			camera.project_ray_origin(mouse), camera.project_ray_normal(mouse))
	return ponto if ponto != null else Vector3.ZERO


## Alinha aos cubos do cenário, mantém dentro do mapa e apoia no chão.
func _encaixar(lugar: Vector3) -> Vector3:
	var x := snappedf(clampf(lugar.x, -LIMITE, LIMITE), CUBO_CENARIO)
	var z := snappedf(clampf(lugar.z, -LIMITE, LIMITE), CUBO_CENARIO)
	return Vector3(x, _altura_do_chao(x, z), z)


func _altura_do_chao(x: float, z: float) -> float:
	# Um pouco para dentro do cubo, para não cair bem na linha entre dois.
	var alto := Vector3(x + 0.01, 5.0, z + 0.01)
	for piso in pisos:
		var ponto: Variant = _toque(piso, alto, Vector3.DOWN)
		if ponto != null:
			return (ponto as Vector3).y
	return 0.0


func _atualizar_titulo(aviso := "") -> void:
	var texto := "MODO EDITOR"
	if _historico.get_version() != _versao_salva:
		texto += "  ·  mudanças não salvas"
	if _selecionado != null:
		texto += "  ·  " + mundo.tipo_de(_selecionado)
		if _selecionado == mundo.jogador:
			texto += " (jogador)"
	if aviso != "":
		texto += "  ·  " + aviso
	_titulo.text = texto
