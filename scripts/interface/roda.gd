class_name Roda
extends Control
## Roda de opções: abre ao segurar um botão, escolhe com o mouse e confirma ao soltar.
## Se a escolha abre outra roda, as próximas ficam abertas sem segurar nada, e o clique confirma.
## Não conhece as opções. Quem chama entrega a lista, e ela só mostra.

const LIMITE_DE_OPCOES := 8
const RAIO := 170.0
## No meio da roda nada é escolhido: é assim que se cancela.
const RAIO_DO_CENTRO := 55.0
const VAO := 0.025

var aberta := false

var _opcoes: Array[Opcao] = []
var _titulo := ""
## Aberta por uma escolha anterior: o clique ou o botão de usar confirma.
var _solta := false
## Para onde o mouse aponta, a partir do centro.
var _mira := Vector2.ZERO


func _ready() -> void:
	hide()


func abrir(opcoes: Array[Opcao], titulo := "", solta := false) -> void:
	assert(opcoes.size() <= LIMITE_DE_OPCOES, "Opções demais para uma roda só")
	_opcoes = opcoes
	_titulo = titulo
	_solta = solta
	_mira = Vector2.ZERO
	aberta = true
	show()
	queue_redraw()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED # o mouse só mexe na roda, e volta para onde estava


## Fecha e faz o que estiver escolhido.
func confirmar() -> void:
	var escolhida := _escolhida()
	cancelar()
	if escolhida < 0 or _opcoes[escolhida].impedimento != "":
		return
	var opcao := _opcoes[escolhida]
	if opcao.proximas.is_valid():
		abrir(opcao.proximas.call(), opcao.titulo, true)
	else:
		opcao.fazer.call()


func cancelar() -> void:
	if aberta:
		aberta = false
		hide()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_PAUSED or aviso == NOTIFICATION_APPLICATION_FOCUS_OUT:
		cancelar()


func _input(evento: InputEvent) -> void:
	if not aberta:
		return
	if evento is InputEventMouseMotion:
		_mira = (_mira + evento.relative).limit_length(RAIO)
		queue_redraw()
	elif evento.is_action_pressed("ui_cancel") or _clicou(evento, MOUSE_BUTTON_RIGHT):
		cancelar()
	elif _solta and (_clicou(evento, MOUSE_BUTTON_LEFT) or evento.is_action_pressed("usar")):
		confirmar()
	else:
		return
	get_viewport().set_input_as_handled()


func _clicou(evento: InputEvent, botao: MouseButton) -> bool:
	return evento is InputEventMouseButton and evento.pressed and evento.button_index == botao


## Número da fatia sob a mira, ou -1 no centro. A primeira fica em cima e as outras seguem o relógio.
func _escolhida() -> int:
	if _mira.length() < RAIO_DO_CENTRO:
		return -1
	var fatia := TAU / _opcoes.size()
	return int(fposmod(_mira.angle() + PI / 2.0 + fatia / 2.0, TAU) / fatia)


func _draw() -> void:
	var meio := size / 2.0
	var fatia := TAU / _opcoes.size()
	var escolhida := _escolhida()
	_escrever(_titulo, meio - Vector2(0.0, RAIO + 24.0), get_theme_color("font_color", "Tecla"))
	for i in _opcoes.size():
		var angulo := i * fatia - PI / 2.0
		var apagada := _opcoes[i].impedimento != ""
		var fundo := get_theme_color("fatia_escolhida" if i == escolhida and not apagada else "fatia", "Roda")
		draw_colored_polygon(_contorno(meio, angulo - fatia / 2.0 + VAO, angulo + fatia / 2.0 - VAO), fundo)
		_escrever(_opcoes[i].nome, meio + Vector2.from_angle(angulo) * (RAIO + RAIO_DO_CENTRO) / 2.0,
				get_theme_color("font_disabled_color" if apagada else "font_color", "Button"))
	if escolhida >= 0:
		draw_circle(meio + _mira.normalized() * (RAIO_DO_CENTRO - 10.0), 5.0, get_theme_color("font_color", "Tecla"))
		_escrever(_opcoes[escolhida].impedimento, meio + Vector2(0.0, RAIO + 28.0), get_theme_color("font_color", "Tecla"))


func _contorno(meio: Vector2, de: float, ate: float) -> PackedVector2Array:
	var pontos := PackedVector2Array()
	var passos := maxi(4, int((ate - de) * 10.0))
	for i in passos + 1:
		pontos.append(meio + Vector2.from_angle(lerpf(de, ate, i / float(passos))) * RAIO)
	for i in passos + 1:
		pontos.append(meio + Vector2.from_angle(lerpf(ate, de, i / float(passos))) * RAIO_DO_CENTRO)
	return pontos


## Texto centralizado no ponto, com uma palavra por linha quando é comprido.
func _escrever(texto: String, onde: Vector2, cor: Color) -> void:
	var fonte := get_theme_font("font", "Label")
	var tamanho := 17
	var linhas := texto.split(" ") if texto.length() > 12 and onde.distance_to(size / 2.0) < RAIO else PackedStringArray([texto])
	for i in linhas.size():
		var largura := fonte.get_string_size(linhas[i], HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
		var base := onde + Vector2(-largura / 2.0, (i - (linhas.size() - 1) / 2.0) * tamanho * 1.15 + tamanho * 0.35)
		draw_string_outline(fonte, base, linhas[i], HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, 5, Color(0.0, 0.0, 0.0, 0.6))
		draw_string(fonte, base, linhas[i], HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)
