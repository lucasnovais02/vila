class_name MenuPausa
extends CanvasLayer
## Menu que abre com Esc e pausa o jogo.

## O que aparece em Controles: descrição e comandos. Comando novo entra aqui.
const CONTROLES := [
	["Andar", ["andar_cima", "andar_esquerda", "andar_baixo", "andar_direita"]],
	["Correr, segurando", ["correr"]],
	["Pular", ["pular"]],
	["Pegar e soltar", ["pegar"]],
	["Usar, sentar, falar", ["usar"]],
	["Acenar", ["acenar"]],
	["Zoom", ["zoom_aproximar", "zoom_afastar"]],
]

@onready var _inicio: Control = %Inicio
@onready var _controles: Control = %Controles
@onready var _continuar: Button = %Continuar
@onready var _abrir_controles: Button = %AbrirControles
@onready var _voltar: Button = %Voltar
@onready var _lista: GridContainer = %Lista


func _ready() -> void:
	hide()
	_continuar.pressed.connect(_fechar)
	_abrir_controles.pressed.connect(_mostrar_controles)
	_voltar.pressed.connect(_mostrar_inicio.bind(_abrir_controles))
	for linha: Array in CONTROLES:
		_acrescentar(linha[0], Teclas.nomes(linha[1]))
	_acrescentar("Abrir este menu", "Esc")
	if OS.has_feature("editor"):
		_acrescentar("Modo Editor", "F1")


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
	else:
		_fechar()
	get_viewport().set_input_as_handled()


func _abrir() -> void:
	get_tree().paused = true
	show()
	_mostrar_inicio(_continuar)


func _fechar() -> void:
	hide()
	get_tree().paused = false


func _mostrar_inicio(foco: Button) -> void:
	_controles.hide()
	_inicio.show()
	foco.grab_focus()


func _mostrar_controles() -> void:
	_inicio.hide()
	_controles.show()
	_voltar.grab_focus()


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
