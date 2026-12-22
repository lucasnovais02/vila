class_name ModoEditor
extends CanvasLayer
## Editor de mapa dentro do jogo. F1 liga e desliga. Ver _Docs/modo_editor.md.
## Só existe ao rodar pela Godot: o jogo final exportado não tem este modo.

## Avisa, ao sair do modo, que algo mudou de lugar.
signal mapa_mudou

const PASSO_DO_GIRO := 15.0
const AFASTAMENTO_DA_COPIA := 0.66
const AJUDA := "lista à esquerda coloca  ·  botão direito em alguém mostra a ficha  ·  segurar o botão direito e arrastar gira a câmera  ·  WASD câmera  ·  roda zoom  ·  arrastar move  ·  Shift+clique, ou arrastar no vazio, seleciona vários  ·  Q/R gira  ·  Ctrl+D duplica  ·  Delete apaga  ·  8 joga com quem está selecionado  ·  M anda ou fica parado  ·  T avança uma hora  ·  V troca o visual  ·  F4 terceira pessoa, e segurar a roda do mouse gira  ·  Ctrl+Z desfaz  ·  Ctrl+Y refaz  ·  Ctrl+S salva  ·  F1 ou Esc sai"
## Pixels que o mouse pode andar com o botão direito apertado e ainda contar como clique.
const CLIQUE_PARADO := 6.0

@export var mundo: Mundo
@export var camera: CameraIsometrica
@export var relogio: Relogio
## Malhas do chão, para os objetos acompanharem a altura da grama e da trilha.
@export var pisos: Array[MeshInstance3D]

var ativo := false

## O que está em amarelo. O último é o principal: é dele a ficha, e é com ele que se joga.
var _selecionados: Array[Node3D] = []
var _selecionado: Node3D:
	get: return null if _selecionados.is_empty() else _selecionados.back()
var _arrastando := false
## Falso enquanto foi só um clique, sem mover o mouse.
var _moveu := false
## Distância entre o ponto clicado e o centro do objeto.
var _pegada := Vector3.ZERO
## Onde cada selecionado estava ao começar o arrasto.
var _partidas: Array[Vector3] = []
## Onde começou o retângulo que seleciona, na tela.
var _laco_de := Vector2.ZERO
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
@onready var _laco: ColorRect = %Laco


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
			_apertar(evento.position, evento.shift_pressed)
		else:
			_soltar(evento.shift_pressed)
	elif evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_RIGHT and not _arrastando:
		# arrastando, quem usa o botão direito é a câmera, para girar
		if evento.pressed:
			_direito_em = evento.position
		elif evento.position.distance_to(_direito_em) < CLIQUE_PARADO:
			_mostrar_ficha(evento.position)
	elif evento is InputEventMouseMotion and _arrastando:
		_arrastar(evento.position)
	elif evento is InputEventMouseMotion and _laco.visible:
		_esticar_laco(evento.position)


## Verdadeiro se há algo no mapa que ainda não foi salvo.
func tem_mudancas() -> bool:
	return historico.get_version() != _versao_salva


## O principal do que está em amarelo, ou null.
func selecionado() -> Node3D:
	return _selecionado


## Tudo o que está em amarelo.
func selecionados() -> Array[Node3D]:
	return _selecionados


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
	_laco.hide()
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
	if _arrastando or _laco.visible:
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
	var novos: Array[Node3D] = []
	if item != null:
		novos.append(item)
	_selecionar_varios(novos)


func _selecionar_varios(novos: Array[Node3D]) -> void:
	for antigo in _selecionados:
		pintar(antigo, null)
		if antigo is Humano:
			antigo.animador.parar_de_mostrar()
	_selecionados = novos.duplicate()
	_ficha.hide()
	for item in _selecionados:
		pintar(item, _destaque)
	atualizar_titulo()


## Shift e clique: entra na seleção, ou sai dela.
func _juntar_ou_tirar(item: Node3D) -> void:
	var novos := _selecionados.duplicate()
	if item in novos:
		novos.erase(item)
	else:
		novos.append(item)
	_selecionar_varios(novos)


## Clique com o botão direito em uma pessoa: o que está acoplado a ela.
func _mostrar_ficha(mouse: Vector2) -> void:
	_selecionar(_mira.item_sob(mouse))
	if _selecionado is Humano:
		_ficha.abrir(_selecionado, mundo.tipo_de(_selecionado), mouse)


func pintar(item: Node3D, material: Material) -> void:
	for malha in Formas.malhas(item):
		malha.material_overlay = material


# ---------- arrastar

func _apertar(mouse: Vector2, com_shift: bool) -> void:
	var item := _mira.item_sob(mouse)
	if item == null:
		if not com_shift:
			_selecionar(null)
		_laco_de = mouse
		_esticar_laco(mouse)
		_laco.show()
	elif com_shift:
		_juntar_ou_tirar(item)
	else:
		_comecar_arrasto(item, mouse)


func _soltar(com_shift: bool) -> void:
	if _laco.visible:
		_laco.hide()
		_selecionar_no_laco(com_shift)
	_terminar_arrasto()


## Pegar um dos selecionados leva todos. Pegar outro seleciona só ele.
func _comecar_arrasto(item: Node3D, mouse: Vector2) -> void:
	if item in _selecionados:
		_selecionados.erase(item) # vira o principal, e o arrasto segue por ele
		_selecionados.append(item)
	else:
		_selecionar(item)
	_arrastando = true
	_moveu = false
	_pegada = item.global_position - _mira.ponto_no_plano(mouse)
	_partidas.assign(_selecionados.map(func(um: Node3D) -> Vector3: return um.global_position))


func _arrastar(mouse: Vector2) -> void:
	_moveu = true
	var destino := _mira.encaixar(_mira.ponto_no_plano(mouse) + _pegada)
	var lugares := _mira.levar_juntos(_partidas, destino - _partidas.back())
	for i in _selecionados.size():
		mundo.mostrar_em(_selecionados[i], Transform3D(mundo.planta_de(_selecionados[i]).basis, lugares[i]))


func _terminar_arrasto() -> void:
	if not _arrastando:
		return
	_arrastando = false
	if _moveu:
		var plantas: Array[Transform3D] = []
		plantas.assign(_selecionados.map(func(um: Node3D) -> Transform3D: return um.global_transform))
		_registrar_movimento("mover", plantas)
	elif _selecionados.size() > 1: # foi só um clique em um do grupo
		_selecionar(_selecionado)


func _esticar_laco(mouse: Vector2) -> void:
	var area := Rect2(_laco_de, mouse - _laco_de).abs()
	_laco.position = area.position
	_laco.size = area.size


## Seleciona o que tem o meio dentro do retângulo. Com Shift, junta ao que já estava.
func _selecionar_no_laco(com_shift: bool) -> void:
	var area := _laco.get_rect()
	if maxf(area.size.x, area.size.y) < CLIQUE_PARADO:
		return
	var novos: Array[Node3D] = []
	if com_shift:
		novos.assign(_selecionados)
	for item in mundo.itens:
		var solto := item.get_parent() == mundo # o que está com alguém, como um chapéu, vai com a pessoa
		if solto and not item in novos and not camera.is_position_behind(item.global_position) \
				and area.has_point(camera.unproject_position(item.global_transform * Formas.caixa(item).get_center())):
			novos.append(item)
	_selecionar_varios(novos)


## Onde cada selecionado está agora. A caixa, por exemplo, pode ter sido levada durante o jogo.
func _plantas_atuais() -> Array[Transform3D]:
	var plantas: Array[Transform3D] = []
	for item in _selecionados:
		var planta := mundo.planta_de(item)
		if item.global_position.distance_to(planta.origin) > Medidas.CUBO_DO_CENARIO:
			planta.origin = _mira.encaixar(item.global_position)
		plantas.append(planta)
	return plantas


## Um gira no lugar. Vários giram em volta do meio deles, como se fossem uma peça só.
func _girar(graus: float) -> void:
	if _selecionados.is_empty():
		return
	var giro := Basis(Vector3.UP, deg_to_rad(graus))
	var plantas := _plantas_atuais()
	var meio := Vector3.ZERO
	for planta in plantas:
		meio += planta.origin / plantas.size()
	for i in plantas.size():
		if plantas.size() > 1:
			var lugar := meio + giro * (plantas[i].origin - meio)
			if not _mira.cabe_no_mapa(lugar):
				atualizar_titulo("Não gira: sairia do mapa")
				return
			plantas[i].origin = _mira.no_chao(lugar)
		plantas[i].basis = Basis(Vector3.UP, plantas[i].basis.get_euler().y + deg_to_rad(graus))
	_registrar_movimento("girar", plantas)


## Uma ação só, para um Ctrl + Z desfazer o grupo inteiro.
func _registrar_movimento(nome: String, novas: Array[Transform3D]) -> void:
	historico.create_action(nome)
	for i in novas.size():
		historico.add_do_method(mundo.mover.bind(_selecionados[i], novas[i]))
		historico.add_undo_method(mundo.mover.bind(_selecionados[i], mundo.planta_de(_selecionados[i])))
	historico.commit_action()
	atualizar_titulo()


# ---------- o que a lista pede

## Coloca no meio da tela, já selecionado para arrastar.
func _colocar_da_lista(tipo_de: Callable) -> void:
	var meio := _mira.ponto_no_plano(get_viewport().get_visible_rect().get_center())
	_colocar([mundo.criar(tipo_de.call(), Transform3D(Basis.IDENTITY, _mira.encaixar(meio)))])


func _achar(quem: Humano) -> void:
	camera.centralizar(quem)
	_selecionar(quem)


# ---------- criar e apagar

func _duplicar() -> void:
	if _selecionados.is_empty():
		return
	var plantas := _plantas_atuais()
	var lugares: Array[Vector3] = []
	lugares.assign(plantas.map(func(planta: Transform3D) -> Vector3: return planta.origin))
	var destino := _mira.encaixar(lugares.back() + camera.global_basis.x * AFASTAMENTO_DA_COPIA)
	lugares = _mira.levar_juntos(lugares, destino - lugares.back())
	var copias: Array[Node3D] = []
	for i in plantas.size():
		var tipo := mundo.tipo_de(_selecionados[i])
		if Pessoas.existe(tipo):
			# Pessoas não se repetem: a cópia é outra, com número próprio e as mesmas características.
			tipo = Pessoas.nova(Pessoas.npcs[tipo].duplicate(true))
		copias.append(mundo.criar(tipo, Transform3D(plantas[i].basis, lugares[i])))
	_colocar(copias)


func _colocar(novos: Array[Node3D]) -> void:
	historico.create_action("colocar")
	for novo in novos:
		historico.add_do_method(mundo.adicionar.bind(novo))
		historico.add_do_reference(novo)
		historico.add_undo_method(mundo.retirar.bind(novo))
	historico.commit_action()
	_selecionar_varios(novos)
	_lista.montar(mundo)


## O jogador fica, mesmo no meio de um grupo.
func _apagar() -> void:
	if _selecionados.is_empty():
		return
	var tem_jogador := mundo.jogador in _selecionados
	var saem := _selecionados.filter(func(item: Node3D) -> bool: return item != mundo.jogador)
	if not saem.is_empty():
		_selecionar(null)
		historico.create_action("apagar")
		for item: Node3D in saem:
			historico.add_do_method(mundo.retirar.bind(item))
			historico.add_undo_method(mundo.adicionar.bind(item))
			historico.add_undo_reference(item)
		historico.commit_action()
		_lista.montar(mundo)
	atualizar_titulo("O jogador não dá para apagar" if tem_jogador else "")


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
	if _selecionados.size() > 1:
		texto += "  ·  %d selecionados" % _selecionados.size()
	elif _selecionado != null:
		texto += "  ·  " + mundo.tipo_de(_selecionado)
		if _selecionado == mundo.jogador:
			texto += " (jogador)"
	if aviso != "":
		texto += "  ·  " + aviso
	_titulo.text = texto
