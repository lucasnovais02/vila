class_name TelaInicial
extends Control
## Escolhe em qual das vagas se joga. O jogo abre direto, sem passar por ela: chega-se aqui pelo menu de pausa. A usada por último já vem escolhida, e um Enter entra.

const CENA := "res://cenas/interface/tela_inicial.tscn"
const JOGO := "res://cenas/principal.tscn"
## O nome que aparece na tela. É à parte do nome do projeto, porque esse dá nome à pasta do progresso: trocá-lo faria o progresso sumir.
const SOBRE_O_JOGO := "res://dados/jogo.json"

var _confirmacao := Confirmacao.new()

@onready var _inicio: Control = %Inicio
@onready var _vagas: VBoxContainer = %Vagas
@onready var _abrir_opcoes: Button = %AbrirOpcoes
@onready var _opcoes: TelaDeOpcoes = %Opcoes


func _ready() -> void:
	Textos.preencher(self)
	Opcoes.carregar(get_window())
	%Nome.text = Tabela.ler(SOBRE_O_JOGO).nome
	_abrir_opcoes.pressed.connect(_mostrar_opcoes)
	_opcoes.voltou.connect(_mostrar_inicio)
	%Sair.pressed.connect(get_tree().quit)
	var com_quem := _com_quem_se_joga()
	for vaga in range(1, Progresso.VAGAS + 1):
		_vagas.add_child(_linha_da_vaga(vaga, com_quem))
	_botao_de_entrar(Progresso.ultima_vaga()).grab_focus()


func _unhandled_input(evento: InputEvent) -> void:
	if not evento.is_action_pressed("ui_cancel"):
		return
	if _opcoes.visible:
		_mostrar_inicio()
	else:
		_confirmacao.esquecer()
	get_viewport().set_input_as_handled()


func _linha_da_vaga(vaga: int, com_quem: String) -> HBoxContainer:
	var linha := HBoxContainer.new()
	var entrar := Button.new()
	entrar.text = "%d.  %s" % [vaga, _descrever(vaga, com_quem)]
	entrar.alignment = HORIZONTAL_ALIGNMENT_LEFT
	entrar.custom_minimum_size.y = 72.0
	entrar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	entrar.pressed.connect(_entrar.bind(vaga))
	linha.add_child(entrar)
	if Progresso.tem_jogo(vaga):
		var apagar := Button.new()
		apagar.text = Textos.de("vagas.apagar")
		apagar.custom_minimum_size.x = 170.0
		apagar.pressed.connect(_apagar.bind(vaga, apagar))
		linha.add_child(apagar)
	return linha


func _descrever(vaga: int, com_quem: String) -> String:
	if not Progresso.tem_jogo(vaga):
		return Textos.de("vagas.vazia")
	var dados := Progresso.ler(vaga)
	if dados.is_empty():
		return Textos.de("vagas.ilegivel")
	var relogio := Relogio.new()
	relogio.restaurar(dados.relogio)
	var texto := Textos.de("vagas.guardada", [relogio.dia, relogio.texto(), com_quem, _quando(Progresso.arquivo_da(vaga))])
	relogio.free()
	return texto


## A data do arquivo, na hora do computador: "22/12/2026, 18:58".
func _quando(arquivo: String) -> String:
	var minutos_do_fuso: int = Time.get_time_zone_from_system().bias
	var data := Time.get_datetime_dict_from_unix_time(FileAccess.get_modified_time(arquivo) + minutos_do_fuso * 60)
	return "%02d/%02d/%d, %02d:%02d" % [data.day, data.month, data.year, data.hour, data.minute]


## Quem diz é o mapa, que é o mesmo nas três vagas.
func _com_quem_se_joga() -> String:
	Pessoas.carregar()
	for item: Dictionary in Tabela.ler(Mundo.ARQUIVO).objetos:
		if item.get("jogador", false):
			return Pessoas.dados_de(item.tipo).nome
	return Textos.de("vagas.ninguem")


func _botao_de_entrar(vaga: int) -> Button:
	return _vagas.get_child(vaga - 1).get_child(0)


func _entrar(vaga: int) -> void:
	Progresso.vaga = vaga
	get_tree().change_scene_to_file(JOGO)


func _apagar(vaga: int, botao: Button) -> void:
	if not _confirmacao.confirmou(botao, Textos.de("vagas.confirma_apagar")):
		return
	_confirmacao.esquecer()
	Progresso.apagar(vaga)
	var antiga := _vagas.get_child(vaga - 1)
	var nova := _linha_da_vaga(vaga, "")
	antiga.add_sibling(nova)
	_vagas.remove_child(antiga)
	antiga.queue_free()
	_botao_de_entrar(vaga).grab_focus()


func _mostrar_opcoes() -> void:
	_confirmacao.esquecer()
	_inicio.hide()
	_opcoes.abrir()


func _mostrar_inicio() -> void:
	_opcoes.hide()
	_inicio.show()
	_abrir_opcoes.grab_focus()
