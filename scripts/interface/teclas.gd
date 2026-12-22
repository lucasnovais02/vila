class_name Teclas
## O nome da tecla de cada comando, e a troca dela. Os textos do jogo acompanham sozinhos.
## As teclas de fábrica são as das configurações do projeto. As trocadas, quem guarda é Opcoes.

const BOTOES := {MOUSE_BUTTON_LEFT: "Botão esquerdo", MOUSE_BUTTON_RIGHT: "Botão direito", MOUSE_BUTTON_MIDDLE: "Botão do meio",
		MOUSE_BUTTON_XBUTTON1: "Botão lateral 1", MOUSE_BUTTON_XBUTTON2: "Botão lateral 2"}
const EM_PORTUGUES := {"Space": "Espaço", "Escape": "Esc", "Up": "Seta para cima", "Down": "Seta para baixo", "Left": "Seta para a esquerda",
		"Right": "Seta para a direita", "PageUp": "Page Up", "PageDown": "Page Down", "BackSpace": "Backspace"}


static func nome(comando: String) -> String:
	return nome_do_evento(InputMap.action_get_events(comando)[0])


static func nome_do_evento(evento: InputEvent) -> String:
	if evento is InputEventMouseButton:
		return BOTOES.get(evento.button_index, "Roda do mouse")
	# a posição da tecla é a mesma em todo teclado, e o que está escrito nela, não: onde o americano tem ";", o nosso tem "Ç"
	var tecla: Key = (evento as InputEventKey).physical_keycode
	if DisplayServer.get_name() != "headless":
		tecla = DisplayServer.keyboard_get_label_from_physical(tecla)
	var escrito := OS.get_keycode_string(tecla)
	return EM_PORTUGUES.get(escrito, escrito)


## Junta vários comandos, sem repetir: "W A S D".
static func nomes(comandos: Array) -> String:
	var juntos := PackedStringArray()
	for comando: String in comandos:
		if not nome(comando) in juntos:
			juntos.append(nome(comando))
	return " ".join(juntos)


static func por(comando: String, evento: InputEvent) -> void:
	InputMap.action_erase_events(comando)
	InputMap.action_add_event(comando, evento)


## Volta todos os comandos para as teclas de fábrica.
static func de_fabrica() -> void:
	InputMap.load_from_project_settings()
