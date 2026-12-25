class_name MenuPausa
extends CanvasLayer
## Menu que abre com Esc e pausa o jogo.

## O que aparece em Controles: a chave da descrição em dados/textos.json, os comandos e, se for o caso, a chave do texto em volta da tecla. Comando novo entra aqui.
const CONTROLES := [
	["controles.andar", ["andar_cima", "andar_esquerda", "andar_baixo", "andar_direita"]],
	["controles.correr", ["correr"]],
	["controles.encarar", ["encarar"]],
	["controles.pular", ["pular"]],
	["controles.pegar", ["pegar"]],
	["controles.colocar", ["pegar"], "controles.segurar_tecla"],
	["controles.usar", ["usar"]],
	["controles.mais_opcoes", ["usar"], "controles.segurar_tecla"],
	["controles.mirar", ["arremessar"], "controles.segurar_tecla"],
	["controles.chapeu", ["chapeu"]],
	["controles.acenar", ["gestos"]],
	["controles.mais_gestos", ["gestos"], "controles.segurar_tecla"],
	["controles.agachar", ["agachar"]],
	["controles.guarda", ["guarda"]],
	["controles.socos", ["golpe"]],
	["controles.soco_forte", ["golpe"], "controles.segurar_tecla"],
	["controles.chute", ["pular"]],
	["controles.esquivar", ["correr"]],
	["controles.defender", ["defender"]],
	["controles.zoom", ["zoom_aproximar", "zoom_afastar"]],
]

## Ferramentas de quem faz o jogo. Não vão para o jogo final.
const SO_NA_GODOT := [["controles.modo_editor", "F1"], ["controles.camera_lenta", "F2"], ["controles.congelar", "F3"], ["controles.terceira_pessoa", "F4"], ["controles.reviver", "5"], ["controles.desenhos", "6"], ["controles.trocar_pessoa", "8"], ["controles.estranho", "9"]]

@export var progresso: Progresso
@export var relogio: Relogio
@export var modo_editor: ModoEditor
@export var mundo: Mundo
@export var camera: CameraIsometrica

## O que o painel ocupa na altura, além da lista de Controles ou de placas.
const FORA_DA_LISTA := 170.0

var _confirmacao := Confirmacao.new()

@onready var _painel: Control = $Centro/Painel
@onready var _titulo: Label = %Titulo
@onready var _inicio: Control = %Inicio
@onready var _controles: Control = %Controles
@onready var _continuar: Button = %Continuar
@onready var _abrir_controles: Button = %AbrirControles
@onready var _recomecar: Button = %Recomecar
@onready var _sair_para_a_tela: Button = %SairParaATela
@onready var _sair: Button = %Sair
@onready var _voltar: Button = %Voltar
@onready var _lista: GridContainer = %Lista
@onready var _abrir_placas: Button = %AbrirPlacas
@onready var _placas: Control = %Placas
@onready var _lista_de_placas: GridContainer = %ListaDePlacas
@onready var _voltar_das_placas: Button = %VoltarDasPlacas
@onready var _abrir_opcoes: Button = %AbrirOpcoes
@onready var _opcoes: TelaDeOpcoes = %Opcoes


func _ready() -> void:
	hide()
	Textos.preencher(self)
	Opcoes.carregar(get_window()) # a tela inicial já carregou, mas esta cena também abre sem ela
	_continuar.pressed.connect(_fechar)
	_abrir_controles.pressed.connect(_mostrar_controles)
	_recomecar.pressed.connect(_ao_recomecar)
	_sair_para_a_tela.pressed.connect(_ao_sair_para_a_tela)
	_sair.pressed.connect(_ao_sair)
	_voltar.pressed.connect(_mostrar_inicio.bind(_abrir_controles))
	_abrir_placas.pressed.connect(_mostrar_placas)
	_voltar_das_placas.pressed.connect(_mostrar_inicio.bind(_abrir_placas))
	_abrir_opcoes.pressed.connect(_mostrar_opcoes)
	_opcoes.voltou.connect(_mostrar_inicio.bind(_abrir_opcoes))
	get_viewport().size_changed.connect(_caber)


func _unhandled_input(evento: InputEvent) -> void:
	if not evento.is_action_pressed("ui_cancel"):
		return
	if not visible:
		# Se outra coisa pausou o jogo, como o Modo Editor, o Esc é dela.
		if get_tree().paused:
			return
		_abrir()
	elif _controles.visible:
		_mostrar_inicio(_abrir_controles)
	elif _placas.visible:
		_mostrar_inicio(_abrir_placas)
	elif _opcoes.visible:
		_mostrar_inicio(_abrir_opcoes)
	else:
		_fechar()
	get_viewport().set_input_as_handled()


func _abrir() -> void:
	get_tree().paused = true
	show()
	_titulo.text = Textos.de("menu.dia", [relogio.dia, relogio.texto()])
	_abrir_placas.visible = OS.has_feature("editor") and get_tree().get_node_count_in_group(Placa.GRUPO) > 0
	_mostrar_inicio(_continuar)
	progresso.guardar()


func _fechar() -> void:
	hide()
	get_tree().paused = false


func _ao_recomecar() -> void:
	if _confirmacao.confirmou(_recomecar, Textos.de("menu.confirma_recomecar")):
		progresso.recomecar()


func _ao_sair() -> void:
	if _guardou_para_sair(_sair):
		get_tree().quit()


func _ao_sair_para_a_tela() -> void:
	if _guardou_para_sair(_sair_para_a_tela):
		get_tree().paused = false
		get_tree().change_scene_to_file(TelaInicial.CENA)


## O progresso é salvo ao sair, então só pergunta se há mudanças do mapa por salvar.
func _guardou_para_sair(botao: Button) -> bool:
	if modo_editor.tem_mudancas() and not _confirmacao.confirmou(botao, Textos.de("menu.confirma_sair")):
		return false
	progresso.guardar()
	return true


func _mostrar_inicio(foco: Button) -> void:
	_confirmacao.esquecer()
	_controles.hide()
	_placas.hide()
	_opcoes.hide()
	_inicio.show()
	foco.grab_focus()


## Refeita a cada vez, porque as teclas podem ter sido trocadas.
func _mostrar_controles() -> void:
	for antigo in _lista.get_children():
		antigo.free()
	for linha: Array in CONTROLES:
		var teclas := Teclas.nomes(linha[1])
		_acrescentar(Textos.de(linha[0]), Textos.de(linha[2], [teclas]) if linha.size() > 2 else teclas)
	_acrescentar(Textos.de("controles.abrir_menu"), Textos.de("teclas.esc"))
	if OS.has_feature("editor"):
		for linha: Array in SO_NA_GODOT:
			_acrescentar(Textos.de(linha[0]), linha[1])
	_inicio.hide()
	_controles.show()
	_caber()
	_voltar.grab_focus()


func _mostrar_opcoes() -> void:
	_inicio.hide()
	_opcoes.abrir()


## Cada lista mostra o que cabe na tela, e o resto rola. Com a interface grande, cabe menos.
func _caber() -> void:
	_lista.columns = 4
	if _painel.get_combined_minimum_size().x > get_viewport().get_visible_rect().size.x:
		_lista.columns = 2
	for lista: Control in [_lista, _lista_de_placas]:
		TelaDeOpcoes.caber_na_tela(lista.get_parent(), FORA_DA_LISTA)


## As placas do mapa, da mais perto da praça à mais longe.
func _mostrar_placas() -> void:
	for antigo in _lista_de_placas.get_children():
		antigo.free()
	var placas := get_tree().get_nodes_in_group(Placa.GRUPO)
	placas.sort_custom(func(a: Placa, b: Placa) -> bool: return a.global_position.length() < b.global_position.length())
	for placa: Placa in placas:
		var botao := Button.new()
		botao.text = placa.nome
		botao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		botao.pressed.connect(_ir_para.bind(placa))
		_lista_de_placas.add_child(botao)
	_inicio.hide()
	_placas.show()
	_caber()
	(_lista_de_placas.get_child(0) as Button).grab_focus()


func _ir_para(placa: Placa) -> void:
	var quem := mundo.jogador as Humano
	quem.parar_tudo()
	quem.aparecer_em(placa.chegada())
	camera.centralizar(quem)
	_fechar()


func _acrescentar(descricao: String, teclas: String) -> void:
	var o_que := Label.new()
	o_que.text = descricao
	o_que.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_child(o_que)
	var tecla := Label.new()
	tecla.text = teclas
	tecla.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tecla.theme_type_variation = "Tecla"
	_lista.add_child(tecla)
