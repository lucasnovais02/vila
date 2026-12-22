class_name MenuPausa
extends CanvasLayer
## Menu que abre com Esc e pausa o jogo.

## O que aparece em Controles: descrição, comandos e, se for o caso, o que vai antes da tecla. Comando novo entra aqui.
const CONTROLES := [
	["Andar", ["andar_cima", "andar_esquerda", "andar_baixo", "andar_direita"]],
	["Correr, segurando", ["correr"]],
	["Andar de lado e de costas, segurando. Só quem sabe", ["encarar"]],
	["Pular, ou passar por cima", ["pular"]],
	["Pegar e soltar", ["pegar"]],
	["Usar, sentar, falar", ["usar"]],
	["Mais opções", ["usar"], "segurar "],
	["Pôr e tirar o chapéu", ["chapeu"]],
	["Acenar", ["gestos"]],
	["Mais gestos", ["gestos"], "segurar "],
	["Agachar. Correndo, rolar", ["agachar"]],
	["Entrar e sair da guarda", ["guarda"]],
	["Em guarda: socos em sequência", ["golpe"]],
	["Em guarda: soco forte", ["golpe"], "segurar "],
	["Em guarda: chute", ["pular"]],
	["Em guarda: esquivar", ["correr"]],
	["Em guarda: defender, segurando", ["defender"]],
	["Zoom", ["zoom_aproximar", "zoom_afastar"]],
]

## Ferramentas de quem faz o jogo. Não vão para o jogo final.
const SO_NA_GODOT := [["Modo Editor", "F1"], ["Câmera lenta", "F2"], ["Congelar", "F3"], ["Terceira pessoa", "F4"], ["Reviver todos", "5"], ["Desenhos de conferência", "6"], ["Trocar de pessoa", "8"], ["Isto está estranho", "9"]]

@export var progresso: Progresso
@export var relogio: Relogio
@export var modo_editor: ModoEditor
@export var mundo: Mundo
@export var camera: CameraIsometrica

## O que o painel ocupa além da lista de cada página, para a lista caber na tela e rolar no que sobrar.
const FORA_DA_LISTA := {"Controles": 170.0, "Placas": 170.0, "Opcoes": 330.0}
const LISTA_MINIMA := 90.0

## Botão que pediu para confirmar, e espera o segundo clique.
var _confirmando: Button

@onready var _painel: Control = $Centro/Painel
@onready var _titulo: Label = %Titulo
@onready var _inicio: Control = %Inicio
@onready var _controles: Control = %Controles
@onready var _continuar: Button = %Continuar
@onready var _abrir_controles: Button = %AbrirControles
@onready var _recomecar: Button = %Recomecar
@onready var _sair: Button = %Sair
@onready var _voltar: Button = %Voltar
@onready var _lista: GridContainer = %Lista
@onready var _abrir_placas: Button = %AbrirPlacas
@onready var _placas: Control = %Placas
@onready var _lista_de_placas: GridContainer = %ListaDePlacas
@onready var _voltar_das_placas: Button = %VoltarDasPlacas
@onready var _abrir_opcoes: Button = %AbrirOpcoes
@onready var _opcoes: TelaDeOpcoes = %Opcoes
@onready var _voltar_das_opcoes: Button = %VoltarDasOpcoes


func _ready() -> void:
	hide()
	Opcoes.carregar(get_window())
	_continuar.pressed.connect(_fechar)
	_abrir_controles.pressed.connect(_mostrar_controles)
	_recomecar.pressed.connect(_ao_recomecar)
	_sair.pressed.connect(_ao_sair)
	_voltar.pressed.connect(_mostrar_inicio.bind(_abrir_controles))
	_abrir_placas.pressed.connect(_mostrar_placas)
	_voltar_das_placas.pressed.connect(_mostrar_inicio.bind(_abrir_placas))
	_abrir_opcoes.pressed.connect(_mostrar_opcoes)
	_voltar_das_opcoes.pressed.connect(_mostrar_inicio.bind(_abrir_opcoes))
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
	_titulo.text = "Dia %d, %s" % [relogio.dia, relogio.texto()]
	_abrir_placas.visible = OS.has_feature("editor") and get_tree().get_node_count_in_group(Placa.GRUPO) > 0
	_mostrar_inicio(_continuar)
	progresso.guardar()


func _fechar() -> void:
	hide()
	get_tree().paused = false


func _ao_recomecar() -> void:
	if _confirmou(_recomecar, "Clique de novo: apaga o progresso"):
		progresso.recomecar()


## O progresso é salvo ao sair, então só pergunta se há mudanças do mapa por salvar.
func _ao_sair() -> void:
	if modo_editor.tem_mudancas() and not _confirmou(_sair, "Mapa não salvo. Sair assim mesmo?"):
		return
	progresso.guardar()
	get_tree().quit()


func _confirmou(botao: Button, pergunta: String) -> bool:
	if _confirmando == botao:
		return true
	_esquecer_confirmacao()
	_confirmando = botao
	botao.text = pergunta
	return false


func _esquecer_confirmacao() -> void:
	_confirmando = null
	_recomecar.text = "Recomeçar"
	_sair.text = "Sair"


func _mostrar_inicio(foco: Button) -> void:
	_esquecer_confirmacao()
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
		_acrescentar(linha[0], (linha[2] if linha.size() > 2 else "") + Teclas.nomes(linha[1]))
	_acrescentar("Abrir este menu", "Esc")
	if OS.has_feature("editor"):
		for linha: Array in SO_NA_GODOT:
			_acrescentar(linha[0], linha[1])
	_inicio.hide()
	_controles.show()
	_caber()
	_voltar.grab_focus()


func _mostrar_opcoes() -> void:
	_inicio.hide()
	_opcoes.abrir()
	_caber()


## Cada lista mostra o que cabe na tela, e o resto rola. Com a interface grande, cabe menos.
func _caber() -> void:
	_lista.columns = 4
	if _painel.get_combined_minimum_size().x > get_viewport().get_visible_rect().size.x:
		_lista.columns = 2
	for pagina: String in FORA_DA_LISTA:
		var rolagem := get_node("Centro/Painel/Margem/%s/Rolagem" % pagina) as ScrollContainer
		var sobra: float = get_viewport().get_visible_rect().size.y - FORA_DA_LISTA[pagina]
		rolagem.custom_minimum_size.y = clampf((rolagem.get_child(0) as Control).get_combined_minimum_size().y, LISTA_MINIMA, maxf(sobra, LISTA_MINIMA))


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
