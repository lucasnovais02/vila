class_name Relato
extends CanvasLayer
## A tecla 9, "isto está estranho": guarda a foto do que está na tela e os últimos segundos do Gravador em uma pasta de _Docs/relatos/,
## com uma frase de quem viu, se ele quiser escrever. O jogo espera enquanto isso. Quem lê é o testes/relato.gd.
## Como o Observador, só existe ao rodar pela Godot.

const PASTA := "res://_Docs/relatos/"

@export var gravador: Gravador
@export var camera: CameraIsometrica
@export var observador: Observador
@export var relogio: Relogio

var _foto: Image
var _dados := {}
var _estava_pausado := false

@onready var _frase: LineEdit = %Frase


func _ready() -> void:
	hide()
	Textos.preencher(self)
	set_process_input(OS.has_feature("editor"))


## Aberto, as teclas são da frase: os números do Observador não podem agir.
func _input(evento: InputEvent) -> void:
	var tecla := evento as InputEventKey
	if tecla == null or not tecla.pressed or tecla.echo:
		return
	if not visible and tecla.keycode == KEY_9 and not get_viewport().gui_get_focus_owner() is LineEdit:
		_abrir()
	elif visible and tecla.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		guardar(_frase.text)
		_fechar()
	elif visible and tecla.keycode == KEY_ESCAPE:
		_fechar()
	else:
		return
	get_viewport().set_input_as_handled()


## Devolve a pasta do relato.
func guardar(frase: String) -> String:
	var pasta := PASTA + Time.get_datetime_string_from_system().replace("T", "_").replace(":", "-")
	DirAccess.make_dir_recursive_absolute(pasta)
	if _foto != null:
		_foto.save_jpg(pasta.path_join("foto.jpg"), 0.9)
	_dados.frase = frase.strip_edges()
	Tabela.gravar_texto(pasta.path_join("relato.json"), JSON.stringify(_dados))
	return pasta


func _abrir() -> void:
	# a foto primeiro, antes de a caixa aparecer
	_foto = get_viewport().get_texture().get_image() if DisplayServer.get_name() != "headless" else null
	_dados = gravador.relato().duplicate(true)
	_dados.merge({"hora": relogio.texto(), "camera": Gravador.numeros(camera.global_transform), "camera_altura": camera.size, "terceira_pessoa": camera.terceira_pessoa})
	_estava_pausado = get_tree().paused
	get_tree().paused = true
	observador.set_process_input(false)
	_frase.clear()
	show()
	_frase.grab_focus()


func _fechar() -> void:
	hide()
	get_tree().paused = _estava_pausado
	observador.set_process_input(true)
