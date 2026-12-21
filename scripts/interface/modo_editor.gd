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
var _historico := UndoRedo.new()
var _versao_salva := 1
var _versao_ao_abrir := 1
var _destaque := StandardMaterial3D.new()
## Onde o botão direito foi apertado.
var _direito_em := Vector2.ZERO

@onready var _titulo: Label = %Titulo
@onready var _ajuda: Label = %Ajuda
@onready var _lista: ListaDoEditor = %Lista
@onready var _ficha: FichaDaPessoa = %Ficha


func _ready() -> void:
	hide()
	if not OS.has_feature("editor"):
		process_mode = Node.PROCESS_MODE_DISABLED # o menu ainda pergunta se há mudanças
		return
	_versao_salva = _historico.get_version()
	_ajuda.text = AJUDA
	_lista.colocar.connect(_colocar_da_lista)
	_lista.achar.connect(_achar)
	_lista.mudar_movimento.connect(_mudar_movimento)
	_ficha.trocar_peca.connect(_trocar_peca)
	_ficha.mostrar_movimento.connect(_mostrar_movimento)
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
	return _historico.get_version() != _versao_salva


## Quem a câmera deve mostrar de perto.
func em_exame() -> Node3D:
	return _selecionado if _selecionado != null else mundo.jogador


func avisar(texto: String) -> void:
	_atualizar_titulo(texto)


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
		_versao_ao_abrir = _historico.get_version()
	elif _historico.get_version() != _versao_ao_abrir:
		mapa_mudou.emit()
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
		KEY_T:
			relogio.avancar(1.0)
			_atualizar_titulo(relogio.texto())
		KEY_V when not tecla.echo:
			_trocar_visual()
		KEY_M when not tecla.echo:
			_alternar_movimento()


func _selecionar(item: Node3D) -> void:
	if _selecionado != null:
		_pintar(_selecionado, null)
		if _selecionado is Humano:
			_selecionado.animador.parar_de_mostrar()
	_selecionado = item
	_ficha.hide()
	if item != null:
		_pintar(item, _destaque)
	_atualizar_titulo()


## Clique com o botão direito em uma pessoa: o que está acoplado a ela.
func _mostrar_ficha(mouse: Vector2) -> void:
	_selecionar(_item_sob(mouse))
	if _selecionado is Humano:
		_ficha.abrir(_selecionado, mundo.tipo_de(_selecionado), mouse)


func _pintar(item: Node3D, material: Material) -> void:
	for malha in Formas.malhas(item):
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
	if _selecionado.global_position.distance_to(planta.origin) > Medidas.CUBO_DO_CENARIO:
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


# ---------- o que a lista pede

## Coloca no meio da tela, já selecionado para arrastar.
func _colocar_da_lista(tipo_de: Callable) -> void:
	var meio := _ponto_no_plano(get_viewport().get_visible_rect().get_center())
	_colocar(tipo_de.call(), Transform3D(Basis.IDENTITY, _encaixar(meio)))


func _achar(quem: Humano) -> void:
	camera.centralizar(quem)
	_selecionar(quem)


# ---------- andar ou ficar parado

## Com alguém selecionado, vale só para essa pessoa. Sem ninguém, vale para todas.
func _alternar_movimento() -> void:
	var quem: Array[Humano] = []
	if _selecionado is Humano:
		quem.append(_selecionado)
	elif _selecionado == null:
		quem.assign(mundo.itens.filter(func(item: Node3D) -> bool: return item is Humano))
	_mudar_movimento(quem, not quem.any(func(um: Humano) -> bool: return um.anda_sozinho()))


func _mudar_movimento(quem: Array[Humano], anda: bool) -> void:
	_historico.create_action("movimento")
	for um in quem:
		var npc := mundo.tipo_de(um)
		_historico.add_do_method(_dar_rotina.bind(um, npc, Pessoas.rotina_de(npc, anda)))
		_historico.add_undo_method(_dar_rotina.bind(um, npc, um.rotina))
	_historico.commit_action()
	_lista.montar(mundo)
	if _ficha.visible:
		_ficha.atualizar()
	_atualizar_titulo("%s: %s" % [mundo.tipo_de(quem[0]) if quem.size() == 1 else "Todos", "anda" if anda else "parado"])


func _dar_rotina(quem: Humano, npc: String, rotina: String) -> void:
	Pessoas.mudar_rotina(npc, rotina)
	quem.mudar_rotina(rotina)


## Clique em um movimento da ficha. Sem o amarelo da seleção, para ver bem.
func _mostrar_movimento(quem: Humano, acao: String) -> void:
	_pintar(quem, null)
	quem.animador.mostrar(acao)
	_atualizar_titulo("Mostrando: %s" % acao.replace("_", " "))


# ---------- peças

## Um modelo vazio tira a peça.
func _trocar_peca(quem: Humano, parte: String, modelo: String) -> void:
	var npc := mundo.tipo_de(quem)
	_historico.create_action("trocar peça")
	_historico.add_do_method(_dar_peca.bind(quem, npc, parte, modelo))
	_historico.add_undo_method(_dar_peca.bind(quem, npc, parte, Pessoas.dados_de(npc).pecas.get(parte, "")))
	_historico.commit_action()
	_atualizar_titulo("%s: %s" % [parte, modelo if modelo != "" else "nenhuma"])


func _dar_peca(quem: Humano, npc: String, parte: String, modelo: String) -> void:
	Pessoas.mudar_peca(npc, parte, modelo)
	mundo.vestir_de_novo(quem) # volta sem o amarelo da seleção, para a cor de verdade aparecer
	if _ficha.visible:
		_ficha.atualizar()


# ---------- criar e apagar

func _duplicar() -> void:
	if _selecionado == null:
		return
	var planta := _planta_atual()
	planta.origin = _encaixar(planta.origin + camera.global_basis.x * AFASTAMENTO_DA_COPIA)
	var tipo := mundo.tipo_de(_selecionado)
	if Pessoas.existe(tipo):
		# Pessoas não se repetem: a cópia é outra, com número próprio e as mesmas características.
		tipo = Pessoas.nova(Pessoas.npcs[tipo].duplicate(true))
	_colocar(tipo, planta)


func _colocar(tipo: String, planta: Transform3D) -> void:
	var novo := mundo.criar(tipo, planta)
	_historico.create_action("colocar")
	_historico.add_do_method(mundo.adicionar.bind(novo))
	_historico.add_do_reference(novo)
	_historico.add_undo_method(mundo.retirar.bind(novo))
	_historico.commit_action()
	_selecionar(novo)
	_lista.montar(mundo)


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
	_lista.montar(mundo)
	_atualizar_titulo()


# ---------- jogador

## A pessoa selecionada vira o jogador. Sem outra pessoa selecionada, passa para a próxima do mapa.
## Joga com quem está selecionado, ou, sem ninguém, com a próxima pessoa do mapa. Fica no mapa ao salvar.
func trocar_jogador() -> void:
	var novo := _selecionado as Humano
	if novo == null or novo == mundo.jogador:
		novo = proxima_pessoa()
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


func proxima_pessoa() -> Humano:
	var pessoas := mundo.itens.filter(func(item: Node3D) -> bool: return item is Humano)
	return pessoas[(pessoas.find(mundo.jogador) + 1) % pessoas.size()]


## Passa para a próxima coleção de aparências.
func _trocar_visual() -> void:
	var colecoes := Pessoas.colecoes()
	_selecionar(null)
	mundo.mudar_colecao(colecoes[(colecoes.find(Pessoas.colecao) + 1) % colecoes.size()])
	_atualizar_titulo("visual: " + Pessoas.colecao)


func _desfazer() -> void:
	_selecionar(null)
	_atualizar_titulo("" if _historico.undo() else "Nada para desfazer")
	_lista.montar(mundo)


func _refazer() -> void:
	_selecionar(null)
	_atualizar_titulo("" if _historico.redo() else "Nada para refazer")
	_lista.montar(mundo)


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
		if item.get_parent() != mundo: # está com alguém, como um chapéu na cabeça: vale a pessoa
			continue
		for malha in Formas.malhas(item):
			var toque := Formas.toque(malha, origem, direcao)
			if not toque.is_empty() and origem.distance_to(toque.position) < menor:
				menor = origem.distance_to(toque.position)
				escolhido = item
	return escolhido


func _ponto_no_plano(mouse: Vector2) -> Vector3:
	var ponto: Variant = Plane(Vector3.UP, 0.0).intersects_ray(
			camera.project_ray_origin(mouse), camera.project_ray_normal(mouse))
	return ponto if ponto != null else Vector3.ZERO


## Alinha aos cubos do cenário, mantém dentro do mapa e apoia no chão.
func _encaixar(lugar: Vector3) -> Vector3:
	var x := snappedf(clampf(lugar.x, -Medidas.LIMITE_DO_MAPA, Medidas.LIMITE_DO_MAPA), Medidas.CUBO_DO_CENARIO)
	var z := snappedf(clampf(lugar.z, -Medidas.LIMITE_DO_MAPA, Medidas.LIMITE_DO_MAPA), Medidas.CUBO_DO_CENARIO)
	return Vector3(x, _altura_do_chao(x, z), z)


func _altura_do_chao(x: float, z: float) -> float:
	# Um pouco para dentro do cubo, para não cair bem na linha entre dois.
	var alto := Vector3(x + 0.01, 5.0, z + 0.01)
	for piso in pisos:
		var toque := Formas.toque(piso, alto, Vector3.DOWN)
		if not toque.is_empty():
			return toque.position.y
	return 0.0


func _atualizar_titulo(aviso := "") -> void:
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
