class_name ModoEditor
extends CanvasLayer
## Editor de mapa dentro do jogo. F1 liga e desliga. Ver _Docs/modo_editor.md.
## Só existe ao rodar pela Godot: o jogo final exportado não tem este modo.

## Avisa, ao sair do modo, que algo mudou de lugar.
signal mapa_mudou

const PASSO_DO_GIRO := 15.0
const AFASTAMENTO_DA_COPIA := 0.66
const AJUDA := "lista à esquerda coloca  ·  botão direito em alguém mostra a ficha  ·  segurar o botão direito e arrastar gira a câmera  ·  WASD câmera  ·  roda zoom  ·  arrastar move  ·  Q/R gira  ·  Ctrl+D duplica  ·  Delete apaga  ·  8 joga com quem está selecionado  ·  M anda ou fica parado  ·  T avança uma hora  ·  V troca o visual  ·  F4 terceira pessoa, e segurar a roda do mouse gira  ·  Ctrl+Z desfaz  ·  Ctrl+Y refaz  ·  Ctrl+S salva  ·  F1 ou Esc sai"
## Pixels que o mouse pode andar com o botão direito apertado e ainda contar como clique.
const CLIQUE_PARADO := 6.0

@export var mundo: Mundo
@export var camera: CameraIsometrica
@export var relogio: Relogio
## Malhas do chão, para os objetos acompanharem a altura da grama e da trilha.
@export var pisos: Array[MeshInstance3D]

var ativo := false

var _selecionado: Node3D
var _arrastando := false
## Falso enquanto foi só um clique, sem mover o mouse.
var _moveu := false
## Distância entre o ponto clicado e o centro do objeto.
var _pegada := Vector3.ZERO
var historico := UndoRedo.new()
var _versao_salva := 1
var _versao_ao_abrir := 1
var _destaque := StandardMaterial3D.new()
## Onde o botão direito foi apertado.
var _direito_em := Vector2.ZERO

## O que a lista e a ficha pedem para fazer com as pessoas, e onde o mouse aponta.
var _pessoas := PessoasDoEditor.new(self)
var _mira: MiraDoEditor

@onready var _titulo: Label = %Titulo
@onready var _ajuda: Label = %Ajuda
@onready var _lista: ListaDoEditor = %Lista
@onready var _ficha: FichaDaPessoa = %Ficha


func _ready() -> void:
	hide()
	_mira = MiraDoEditor.new(mundo, camera, pisos)
	if not OS.has_feature("editor"):
		process_mode = Node.PROCESS_MODE_DISABLED # o menu ainda pergunta se há mudanças
		return
	_versao_salva = historico.get_version()
	_ajuda.text = AJUDA
	_lista.colocar.connect(_colocar_da_lista)
	_lista.achar.connect(_achar)
	_lista.mudar_movimento.connect(_pessoas.mudar_movimento)
	_ficha.trocar_peca.connect(_pessoas.trocar_peca)
	_ficha.mostrar_movimento.connect(_pessoas.mostrar_movimento)
	_destaque.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_destaque.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_destaque.albedo_color = Color(1.0, 0.85, 0.2, 0.4)


func _exit_tree() -> void:
	historico.clear_history()
	historico.free()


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
	elif evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_RIGHT and not _arrastando:
		# arrastando, quem usa o botão direito é a câmera, para girar
		if evento.pressed:
			_direito_em = evento.position
		elif evento.position.distance_to(_direito_em) < CLIQUE_PARADO:
			_mostrar_ficha(evento.position)
	elif evento is InputEventMouseMotion and _arrastando:
		_arrastar(evento.position)


## Verdadeiro se há algo no mapa que ainda não foi salvo.
func tem_mudancas() -> bool:
	return historico.get_version() != _versao_salva


## O que está em amarelo, ou null.
func selecionado() -> Node3D:
	return _selecionado


## Quem a câmera deve mostrar de perto.
func em_exame() -> Node3D:
	return _selecionado if _selecionado != null else mundo.jogador


func avisar(texto: String) -> void:
	atualizar_titulo(texto)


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
	if ativo:
		_lista.montar(mundo)
		_versao_ao_abrir = historico.get_version()
	elif historico.get_version() != _versao_ao_abrir:
		mapa_mudou.emit()
	atualizar_titulo()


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
		KEY_T:
			relogio.avancar(1.0)
			atualizar_titulo(relogio.texto())
		KEY_V when not tecla.echo:
			_trocar_visual()
		KEY_M when not tecla.echo:
			_pessoas.alternar_movimento()


func _selecionar(item: Node3D) -> void:
	if _selecionado != null:
		pintar(_selecionado, null)
		if _selecionado is Humano:
			_selecionado.animador.parar_de_mostrar()
	_selecionado = item
	_ficha.hide()
	if item != null:
		pintar(item, _destaque)
	atualizar_titulo()


## Clique com o botão direito em uma pessoa: o que está acoplado a ela.
func _mostrar_ficha(mouse: Vector2) -> void:
	_selecionar(_mira.item_sob(mouse))
	if _selecionado is Humano:
		_ficha.abrir(_selecionado, mundo.tipo_de(_selecionado), mouse)


func pintar(item: Node3D, material: Material) -> void:
	for malha in Formas.malhas(item):
		malha.material_overlay = material


# ---------- arrastar

func _comecar_arrasto(mouse: Vector2) -> void:
	_selecionar(_mira.item_sob(mouse))
	if _selecionado == null:
		return
	_arrastando = true
	_moveu = false
	_pegada = _selecionado.global_position - _mira.ponto_no_plano(mouse)


func _arrastar(mouse: Vector2) -> void:
	_moveu = true
	var lugar := _mira.ponto_no_plano(mouse) + _pegada
	var giro := mundo.planta_de(_selecionado).basis
	mundo.mostrar_em(_selecionado, Transform3D(giro, _mira.encaixar(lugar)))


func _terminar_arrasto() -> void:
	if not _arrastando:
		return
	_arrastando = false
	if _moveu:
		_registrar_movimento("mover", _selecionado.global_transform)


## Onde o selecionado está agora. A caixa, por exemplo, pode ter sido levada durante o jogo.
func _planta_atual() -> Transform3D:
	var planta := mundo.planta_de(_selecionado)
	if _selecionado.global_position.distance_to(planta.origin) > Medidas.CUBO_DO_CENARIO:
		planta.origin = _mira.encaixar(_selecionado.global_position)
	return planta


func _girar(graus: float) -> void:
	if _selecionado == null:
		return
	var planta := _planta_atual()
	planta.basis = Basis(Vector3.UP, planta.basis.get_euler().y + deg_to_rad(graus))
	_registrar_movimento("girar", planta)


func _registrar_movimento(nome: String, nova: Transform3D) -> void:
	historico.create_action(nome)
	historico.add_do_method(mundo.mover.bind(_selecionado, nova))
	historico.add_undo_method(mundo.mover.bind(_selecionado, mundo.planta_de(_selecionado)))
	historico.commit_action()
	atualizar_titulo()


# ---------- o que a lista pede

## Coloca no meio da tela, já selecionado para arrastar.
func _colocar_da_lista(tipo_de: Callable) -> void:
	var meio := _mira.ponto_no_plano(get_viewport().get_visible_rect().get_center())
	_colocar(tipo_de.call(), Transform3D(Basis.IDENTITY, _mira.encaixar(meio)))


func _achar(quem: Humano) -> void:
	camera.centralizar(quem)
	_selecionar(quem)


# ---------- criar e apagar

func _duplicar() -> void:
	if _selecionado == null:
		return
	var planta := _planta_atual()
	planta.origin = _mira.encaixar(planta.origin + camera.global_basis.x * AFASTAMENTO_DA_COPIA)
	var tipo := mundo.tipo_de(_selecionado)
	if Pessoas.existe(tipo):
		# Pessoas não se repetem: a cópia é outra, com número próprio e as mesmas características.
		tipo = Pessoas.nova(Pessoas.npcs[tipo].duplicate(true))
	_colocar(tipo, planta)


func _colocar(tipo: String, planta: Transform3D) -> void:
	var novo := mundo.criar(tipo, planta)
	historico.create_action("colocar")
	historico.add_do_method(mundo.adicionar.bind(novo))
	historico.add_do_reference(novo)
	historico.add_undo_method(mundo.retirar.bind(novo))
	historico.commit_action()
	_selecionar(novo)
	_lista.montar(mundo)


func _apagar() -> void:
	if _selecionado == null:
		return
	if _selecionado == mundo.jogador:
		atualizar_titulo("Este é o jogador, não dá para apagar")
		return
	var item := _selecionado
	_selecionar(null)
	historico.create_action("apagar")
	historico.add_do_method(mundo.retirar.bind(item))
	historico.add_undo_method(mundo.adicionar.bind(item))
	historico.add_undo_reference(item)
	historico.commit_action()
	_lista.montar(mundo)
	atualizar_titulo()


# ---------- jogador e visual

func trocar_jogador() -> void:
	_pessoas.trocar_jogador()


func proxima_pessoa() -> Humano:
	return _pessoas.proxima()


## Passa para a próxima coleção de aparências.
func _trocar_visual() -> void:
	var colecoes := Pessoas.colecoes()
	_selecionar(null)
	mundo.mudar_colecao(colecoes[(colecoes.find(Pessoas.colecao) + 1) % colecoes.size()])
	atualizar_titulo("visual: " + Pessoas.colecao)


func _desfazer() -> void:
	_selecionar(null)
	atualizar_titulo("" if historico.undo() else "Nada para desfazer")
	_lista.montar(mundo)


func _refazer() -> void:
	_selecionar(null)
	atualizar_titulo("" if historico.redo() else "Nada para refazer")
	_lista.montar(mundo)


func _salvar() -> void:
	if mundo.salvar():
		_versao_salva = historico.get_version()
		atualizar_titulo("Mapa salvo")
	else:
		atualizar_titulo("NÃO consegui salvar o mapa")


func atualizar_titulo(aviso := "") -> void:
	var texto := "MODO EDITOR"
	if tem_mudancas():
		texto += "  ·  mudanças não salvas"
	if _selecionado != null:
		texto += "  ·  " + mundo.tipo_de(_selecionado)
		if _selecionado == mundo.jogador:
			texto += " (jogador)"
	if aviso != "":
		texto += "  ·  " + aviso
	_titulo.text = texto
