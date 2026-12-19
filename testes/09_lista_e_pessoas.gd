extends "res://testes/base.gd"


func testar() -> void:
	await teclar(KEY_F1)
	var lista := editor._lista
	var textos := []
	for grupo in lista.get_root().get_children():
		textos.append_array(grupo.get_children().map(func(linha: TreeItem) -> String: return linha.get_meta("nome")))
	conferir("a lista traz objetos e moldes", "banco" in textos and "poco" in textos and "velho" in textos, textos)

	# apagar o único poço e colocar outro
	editor._selecionar(objeto("poco"))
	await teclar(KEY_DELETE)
	await _clicar_na_lista("poco")
	var poco := objeto("poco")
	conferir("coloca um objeto que não existia mais", editor._selecionado == poco and mundo.id_de(poco) > 60, poco.global_position)
	var zoom := camera._zoom_alvo
	await botao_do_mouse(await _centro_da_linha("caixa"), true, MOUSE_BUTTON_WHEEL_DOWN)
	await botao_do_mouse(await _centro_da_linha("caixa"), false, MOUSE_BUTTON_WHEEL_DOWN)
	conferir("rolar a lista não mexe no zoom", camera._zoom_alvo == zoom)

	# grupos que abrem e fecham, e lembram como ficaram
	var arvores := _linha("arvore_pinheiro").get_parent()
	conferir("objetos em grupos, pela tabela", arvores.get_meta("titulo") == "ÁRVORES" and _linha("banco").get_parent().get_meta("titulo") == "MÓVEIS")
	arvores.collapsed = true
	await teclar(KEY_F1)
	await teclar(KEY_F1)
	conferir("o grupo fechado continua fechado", _grupo("ÁRVORES").collapsed and not _grupo("NO MAPA").collapsed)

	# andar ou ficar parado. Aqui os moldes não têm rotina, então todos começam parados
	var moca := pessoa(2)
	editor._selecionar(null)
	await teclar(KEY_M)
	conferir("sem ninguém selecionado, M vale para todos", moca.anda_sozinho() and pessoa(3).anda_sozinho() and Pessoas.npcs.npc02.rotina == "passear")
	editor._selecionar(moca)
	await teclar(KEY_M)
	conferir("com uma pessoa, só para ela, e a tabela não guarda o que é igual ao molde", not moca.anda_sozinho() and pessoa(3).anda_sozinho()
			and not Pessoas.npcs.npc02.has("rotina"))
	await clicar(await _centro_da_linha("npc02", 1))
	conferir("a caixinha da lista faz o mesmo", moca.anda_sozinho())
	await teclar(KEY_Z, true)
	conferir("e dá para desfazer", not moca.anda_sozinho() and pessoa(3).anda_sozinho())
	await _clicar_na_lista("npc03")
	conferir("clicar no nome acha a pessoa no mapa", editor._selecionado == pessoa(3))

	# pessoa fora do mapa e pessoa nova
	editor._selecionar(pessoa(2))
	await teclar(KEY_DELETE)
	conferir("quem sai do mapa vai para a lista", _linha("npc02").get_parent().get_meta("titulo") == "FORA DO MAPA")
	await _clicar_na_lista("npc02")
	conferir("e volta sendo a mesma pessoa", mundo.tipo_de(editor._selecionado) == "npc02" and _linha("npc02").get_parent().get_meta("titulo") == "NO MAPA")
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


## A linha com este nome. Abre o grupo dela, se estiver fechado.
func _linha(texto: String) -> TreeItem:
	for grupo in editor._lista.get_root().get_children():
		for linha in grupo.get_children():
			if linha.get_meta("nome") == texto:
				grupo.collapsed = false
				return linha
	return null


func _centro_da_linha(texto: String, coluna := 0) -> Vector2:
	var lista := editor._lista
	var linha := _linha(texto)
	await quadros()
	lista.scroll_to_item(linha)
	await quadros()
	return lista.global_position + lista.get_item_area_rect(linha, coluna).get_center() - lista.get_scroll()


func _clicar_na_lista(texto: String) -> void:
	await quadros()
	await clicar(await _centro_da_linha(texto))


func _grupo(titulo: String) -> TreeItem:
	return editor._lista.get_root().get_children().filter(func(grupo: TreeItem) -> bool: return grupo.get_meta("titulo") == titulo)[0]
