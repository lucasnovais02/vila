extends "res://testes/base.gd"


func testar() -> void:
	await teclar(KEY_ESCAPE)
	conferir("Esc abre e pausa", menu.visible and paused)
	var zoom := camera._zoom_alvo
	await botao_do_mouse(Vector2(50, 50), true, MOUSE_BUTTON_WHEEL_UP)
	await botao_do_mouse(Vector2(50, 50), false, MOUSE_BUTTON_WHEEL_UP)
	conferir("a roda não mexe no zoom", camera._zoom_alvo == zoom)
	await teclar(KEY_F1)
	conferir("F1 não abre o editor por cima", not editor.ativo)
	await clicar(menu._abrir_controles.get_global_rect().get_center())
	conferir("abre os controles", menu._controles.visible)
	var textos := menu._lista.get_children().map(func(linha: Label) -> String: return linha.text)
	conferir("mostra as teclas", "W A S D" in textos and "Espaço" in textos and "G" in textos, textos)
	await teclar(KEY_ESCAPE)
	conferir("Esc volta", menu.visible and not menu._controles.visible)
	await teclar(KEY_SPACE)
	await esperar(0.2)
	conferir("Espaço aciona o botão e não pula", menu._controles.visible and jogador.is_on_floor())
	await teclar(KEY_ESCAPE)
	await teclar(KEY_ESCAPE)
	conferir("Esc fecha", not menu.visible and not paused)
	var escritos := cena.find_children("*", "Control", true, false).filter(func(no: Control) -> bool: return "text" in no).map(func(no: Control) -> String: return no.get("text"))
	conferir("as cenas mostram frases, e não chaves", "Continuar" in escritos and "O que está estranho?" in escritos and not escritos.any(Textos.tem), escritos.filter(Textos.tem))
