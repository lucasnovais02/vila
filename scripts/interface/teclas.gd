class_name Teclas
## Nome das teclas de cada comando, lido das configurações do projeto.
## Assim os textos do jogo acompanham sozinhos se uma tecla mudar.

const EM_PORTUGUES := {"Space": "Espaço", "Escape": "Esc"}


static func nome(comando: String) -> String:
	var evento := InputMap.action_get_events(comando)[0]
	if evento is InputEventMouseButton:
		return "Roda do mouse"
	var tecla := OS.get_keycode_string((evento as InputEventKey).physical_keycode)
	return EM_PORTUGUES.get(tecla, tecla)


## Junta vários comandos, sem repetir: "W A S D".
static func nomes(comandos: Array) -> String:
	var juntos := PackedStringArray()
	for comando: String in comandos:
		if not nome(comando) in juntos:
			juntos.append(nome(comando))
	return " ".join(juntos)
