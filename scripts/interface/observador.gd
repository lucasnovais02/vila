class_name Observador
extends Node
## Para olhar o jogo com calma e achar defeitos: F2 deixa em câmera lenta, F3 congela, F4 põe a câmera em terceira pessoa, o 5 cura e revive todo mundo, o 8 troca de pessoa (no Modo Editor, para a selecionada) e o 6 liga os desenhos de conferência.
## Os números, e não F5 a F8, porque com o jogo dentro da Godot essas teclas são dela. Vale jogando e no Modo Editor. Congelado, a câmera ainda gira e aproxima, e nada fica escrito na tela.
## Como o Modo Editor, só existe ao rodar pela Godot.

const LENTIDAO := 0.25
## Os personagens de outros autores, em visitantes/. A base não depende deles: sem a pasta, o grupo fica vazio.
const VISITANTES := "visitantes"

@export var camera: CameraIsometrica
@export var controle: ControleJogador
@export var editor: ModoEditor

var lento := false
## Os desenhos de conferência, quando ligados.
var desenhos: Desenhos
var congelado := false

## Os textos e telas que estavam à vista ao congelar.
var _escondidos: Array[Node] = []
## O visitante com quem se joga. Null quando é uma das nossas pessoas, que é sempre o jogador do mapa.
var _visitante: Node3D


func _ready() -> void:
	set_process_input(OS.has_feature("editor"))
	editor.mundo.jogador_definido.connect(_largar_visitante.unbind(1))


func _exit_tree() -> void:
	Engine.time_scale = 1.0 # é do programa inteiro, e não só desta cena


# Antes dos outros, porque o F1 e o Esc descongelam e depois fazem o que é deles.
func _input(evento: InputEvent) -> void:
	var tecla := evento as InputEventKey
	if tecla == null or not tecla.pressed or tecla.echo:
		return
	match tecla.keycode:
		KEY_F2:
			lento = not lento
			_acertar_o_tempo()
		KEY_F3 when congelado or not get_tree().paused:
			_congelar(not congelado)
		KEY_F4 when congelado or editor.ativo or not get_tree().paused:
			_trocar_camera()
		KEY_8 when editor.ativo or not get_tree().paused:
			_trocar_de_pessoa()
		KEY_6:
			_alternar_desenhos()
		KEY_5:
			_reviver_todos()
		KEY_F1 when congelado:
			_congelar(false)
			return
		KEY_ESCAPE when congelado:
			_congelar(false)
		_:
			return
	get_viewport().set_input_as_handled()


func _congelar(sim: bool) -> void:
	congelado = sim
	get_tree().paused = sim
	camera.congelada = sim
	if sim:
		_escondidos.assign(get_tree().get_nodes_in_group(Rotulo.GRUPO) + get_parent().find_children("*", "CanvasLayer", true, false))
		_escondidos = _escondidos.filter(func(no: Node) -> bool: return no.visible)
	for no in _escondidos:
		if is_instance_valid(no):
			no.visible = not sim
	_acertar_o_tempo()


## Jogando, vai para a próxima pessoa do mapa, sem mudar o mapa salvo. Depois da última vêm os visitantes, e depois deles a primeira.
func _trocar_de_pessoa() -> void:
	var visitantes := get_tree().get_nodes_in_group(VISITANTES)
	if editor.ativo:
		if editor.selecionado() in visitantes:
			_jogar_com_visitante(editor.selecionado())
			editor.atualizar_titulo(Textos.de("editor.e_o_jogador"))
		else:
			editor.trocar_jogador()
		return
	var nova := editor.proxima_pessoa()
	var itens := editor.mundo.itens
	var seguinte := visitantes.find(_visitante) + 1
	if seguinte < visitantes.size() and (_visitante != null or itens.find(nova) <= itens.find(editor.mundo.jogador)):
		_jogar_com_visitante(visitantes[seguinte])
	elif nova != null:
		editor.mundo.definir_jogador(nova)


func _jogar_com_visitante(novo: Node3D) -> void:
	_largar_visitante()
	controle.largar()
	_visitante = novo
	_visitante.call("assumir", camera)
	camera.seguir(_visitante)


func _largar_visitante() -> void:
	if is_instance_valid(_visitante):
		_visitante.call("largar")
	_visitante = null


func _alternar_desenhos() -> void:
	if is_instance_valid(desenhos):
		desenhos.queue_free()
		desenhos = null
	else:
		desenhos = Desenhos.new()
		add_child(desenhos)


func _reviver_todos() -> void:
	for quem: Humano in get_tree().get_nodes_in_group(Humano.GRUPO):
		quem.reviver()
	if editor.ativo:
		editor.avisar(Textos.de("editor.todos_revividos"))


## A pausa para os scripts, e o tempo em zero para também o que é desenhado sozinho, como a piscada.
func _acertar_o_tempo() -> void:
	Engine.time_scale = 0.0 if congelado else LENTIDAO if lento else 1.0


## Vai para quem estiver selecionado no Modo Editor, ou para o jogador.
func _trocar_camera() -> void:
	camera.trocar_de_modo()
	if camera.terceira_pessoa:
		camera.centralizar(editor.em_exame())
	if editor.ativo:
		editor.avisar(Textos.de("editor.terceira_pessoa") if camera.terceira_pessoa else Textos.de("editor.camera_normal"))
