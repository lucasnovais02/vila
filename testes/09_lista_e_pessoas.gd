extends "res://testes/base.gd"


func testar() -> void:
	await teclar(KEY_F1)
	var lista := editor._lista
	var textos := range(lista.item_count).map(func(i: int) -> String: return lista.get_item_text(i).strip_edges())
	conferir("a lista traz objetos e moldes", "banco" in textos and "poco" in textos and "velho" in textos, textos)

	# apagar o único poço e colocar outro
	editor._selecionar(objeto("poco"))
	await teclar(KEY_DELETE)
	await _clicar_na_lista("poco")
	var poco := objeto("poco")
	conferir("coloca um objeto que não existia mais", editor._selecionado == poco and mundo.id_de(poco) > 60, poco.global_position)
	var zoom := camera._zoom_alvo
	await botao_do_mouse(_centro_da_linha("caixa"), true, MOUSE_BUTTON_WHEEL_DOWN)
	await botao_do_mouse(_centro_da_linha("caixa"), false, MOUSE_BUTTON_WHEEL_DOWN)
	conferir("rolar a lista não mexe no zoom", camera._zoom_alvo == zoom)

	# pessoa fora do mapa e pessoa nova
	editor._selecionar(pessoa(2))
	await teclar(KEY_DELETE)
	conferir("quem sai do mapa vai para a lista", _linha("npc02") >= 0)
	await _clicar_na_lista("npc02")
	conferir("e volta sendo a mesma pessoa", mundo.tipo_de(editor._selecionado) == "npc02" and _linha("npc02") < 0)
	camera.centralizar(objeto("pedra_2"))
	await quadros()
	await _clicar_na_lista("velho")
	var nova := editor._selecionado as Humano
	conferir("pessoa nova recebe o próximo número", mundo.tipo_de(nova) == "npc04")
	await teclar(KEY_S, true)
	await teclar(KEY_F1)
	await abrir()
	conferir("continua depois de reabrir", mundo.itens.map(mundo.tipo_de).has("npc04"))

	# falar
	await esperar_caminhos()
	var quem := pessoa(2)
	quem.falas = ["Primeira.", "Segunda."]
	quem.cabeca.definir_rotina("")
	await por(quem, Vector3(14, 0, 14))
	await por(jogador, Vector3(15, 0, 14), quem.global_position)
	await teclar(KEY_F)
	await esperar(0.5)
	conferir("responde e se vira", quem.fala.visible and quem.fala.text == "Primeira."
			and quem.global_basis.z.dot(quem.global_position.direction_to(jogador.global_position)) > 0.95, quem.fala.text)
	conferir("a dica some durante a fala", not controle.get_node("DicaUsar").visible)
	await teclar(KEY_F)
	conferir("depois diz a próxima fala", quem.fala.text == "Segunda.")
	await esperar(3.0)
	conferir("a fala some", not quem.fala.visible)
	await esperar(2.0)
	quem.cabeca.ir_ate(Vector3(14, 0, 24))
	await esperar(1.5)
	await por(jogador, quem.global_position + Vector3(0.9, 0, 0.6), quem.global_position)
	var alvo := jogador.interator.alvo(Interagivel.Modo.USAR)
	alvo.interagir(jogador)
	await esperar(0.5)
	var parou := rapidez(quem) < 0.05
	await esperar(8.0)
	conferir("para para conversar e depois segue", parou and quem.global_position.z > 17.0, quem.global_position)


func _linha(texto: String) -> int:
	for i in editor._lista.item_count:
		if editor._lista.get_item_text(i).strip_edges() == texto:
			return i
	return -1


func _centro_da_linha(texto: String) -> Vector2:
	var lista := editor._lista
	lista.get_v_scroll_bar().value = lista.get_item_rect(_linha(texto)).position.y - 100.0 # a lista é comprida
	return lista.global_position + lista.get_item_rect(_linha(texto)).get_center() - Vector2(0, lista.get_v_scroll_bar().value)


func _clicar_na_lista(texto: String) -> void:
	await quadros()
	await clicar(_centro_da_linha(texto))
