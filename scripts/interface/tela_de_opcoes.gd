class_name TelaDeOpcoes
extends VBoxContainer
## A página Opções do menu: janela ou tela cheia, tamanho da interface e troca de teclas. Cada escolha vale na hora e já fica guardada.

## Os comandos que podem trocar de tecla, na ordem em que aparecem. O zoom é da roda do mouse, e o Esc é do menu.
const TROCAVEIS := {
	"andar_cima": "Andar para cima",
	"andar_baixo": "Andar para baixo",
	"andar_esquerda": "Andar para a esquerda",
	"andar_direita": "Andar para a direita",
	"correr": "Correr, esquivar",
	"encarar": "Andar de lado",
	"pular": "Pular, chutar",
	"agachar": "Agachar, rolar",
	"pegar": "Pegar e soltar",
	"usar": "Usar, falar",
	"gestos": "Gestos",
	"chapeu": "Chapéu",
	"guarda": "Guarda",
	"golpe": "Soco, usar o que está na mão",
	"defender": "Defender",
}
## Já têm dono: as ferramentas de quem faz o jogo.
const RESERVADAS: Array[Key] = [KEY_F1, KEY_F2, KEY_F3, KEY_F4, KEY_5, KEY_6, KEY_8, KEY_9]
## A roda é do zoom, e o botão do meio gira a câmera.
const BOTOES_ACEITOS: Array[MouseButton] = [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_XBUTTON1, MOUSE_BUTTON_XBUTTON2]
const AJUDA := "Clique em um comando e aperte a tecla nova"

## O comando que espera a tecla nova, ou vazio.
var _esperando := ""
var _botoes: Dictionary[String, Button] = {}

@onready var _tela: Button = %TelaCheia
@onready var _tamanhos: HBoxContainer = %Tamanhos
@onready var _teclas: GridContainer = %ListaDeTeclas
@onready var _aviso: Label = %AvisoDasTeclas


func _ready() -> void:
	_tela.pressed.connect(_trocar_tela)
	%TeclasDeFabrica.pressed.connect(_voltar_ao_de_fabrica)
	visibility_changed.connect(_parar_de_esperar)
	var grupo := ButtonGroup.new()
	for tamanho in Opcoes.TAMANHOS:
		var botao := Button.new()
		botao.text = "%d%%" % roundi(tamanho * 100.0)
		botao.toggle_mode = true
		botao.button_group = grupo
		for estado: String in ["font_pressed_color", "font_hover_pressed_color"]:
			botao.add_theme_color_override(estado, get_theme_color("font_color", "Tecla"))
		botao.pressed.connect(_mudar_tamanho.bind(tamanho))
		_tamanhos.add_child(botao)
	for comando: String in TROCAVEIS:
		var descricao := Label.new()
		descricao.text = TROCAVEIS[comando]
		descricao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_teclas.add_child(descricao)
		var botao := Button.new()
		botao.custom_minimum_size.x = 210.0
		botao.pressed.connect(_esperar_tecla.bind(comando))
		_teclas.add_child(botao)
		_botoes[comando] = botao


func abrir() -> void:
	show()
	_escrever()
	_tela.grab_focus()


func esta_esperando() -> bool:
	return _esperando != ""


# Antes de todos, porque a tecla apertada aqui não pode fazer mais nada: nem fechar o menu, nem apertar outro botão.
func _input(evento: InputEvent) -> void:
	if _esperando == "":
		return
	var tecla := evento as InputEventKey
	var botao := evento as InputEventMouseButton
	if tecla == null and botao == null:
		return
	get_viewport().set_input_as_handled()
	if not evento.is_pressed() or evento.is_echo():
		return
	if tecla != null and tecla.physical_keycode == KEY_ESCAPE:
		_parar_de_esperar()
	elif tecla != null and tecla.physical_keycode in RESERVADAS or botao != null and not botao.button_index in BOTOES_ACEITOS:
		_aviso.text = "%s já tem outro uso. Escolha outra" % Teclas.nome_do_evento(evento)
	else:
		_por(evento)


## Se a tecla é de outro comando, os dois trocam, e nenhum fica sem tecla.
func _por(evento: InputEvent) -> void:
	var comando := _esperando
	var antiga := InputMap.action_get_events(comando)[0]
	var aviso := ""
	for outro: String in TROCAVEIS:
		if outro != comando and InputMap.action_get_events(outro)[0].is_match(evento, false):
			Opcoes.trocar_tecla(outro, antiga)
			aviso = "%s ficou com %s" % [TROCAVEIS[outro], Teclas.nome(outro)]
	Opcoes.trocar_tecla(comando, evento)
	_parar_de_esperar()
	_guardar(aviso)


func _esperar_tecla(comando: String) -> void:
	_esperando = comando
	_botoes[comando].text = "Aperte a tecla..."
	_aviso.text = "Esc desiste"


func _parar_de_esperar() -> void:
	_esperando = ""
	_escrever()


func _trocar_tela() -> void:
	Opcoes.tela_cheia = not Opcoes.tela_cheia
	_mudar_janela()


func _mudar_tamanho(tamanho: float) -> void:
	Opcoes.tamanho = tamanho
	_mudar_janela()


func _mudar_janela() -> void:
	Opcoes.aplicar_na_janela(get_window())
	_guardar()


func _voltar_ao_de_fabrica() -> void:
	Opcoes.teclas_de_fabrica()
	_guardar("Todas as teclas voltaram")


func _guardar(aviso := "") -> void:
	var gravou := Opcoes.gravar()
	_escrever()
	if not gravou:
		_aviso.text = "NÃO consegui guardar as opções"
	elif aviso != "":
		_aviso.text = aviso


func _escrever() -> void:
	_tela.text = "Tela cheia" if Opcoes.tela_cheia else "Janela"
	_tela.disabled = not Opcoes.pode_tela_cheia()
	if _tela.disabled:
		_tela.text = "Janela (dentro da Godot)"
	for i in Opcoes.TAMANHOS.size():
		(_tamanhos.get_child(i) as Button).set_pressed_no_signal(Opcoes.TAMANHOS[i] == Opcoes.tamanho)
	for comando in _botoes:
		_botoes[comando].text = Teclas.nome(comando)
	_aviso.text = AJUDA
