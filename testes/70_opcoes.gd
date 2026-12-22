extends "res://testes/base.gd"
## A tela de opções: o que se escolhe vale na hora e continua depois de fechar o jogo.

var opcoes: TelaDeOpcoes


func testar() -> void:
	conferir("sem arquivo, tudo de fábrica", Opcoes.tamanho == 1.0 and not Opcoes.tela_cheia and Teclas.nome("pegar") == "E")
	await _abrir_opcoes()
	conferir("abre a página", opcoes.visible and not menu._inicio.visible)

	# trocar uma tecla, com o clique e o teclado de verdade
	await _trocar("pegar", KEY_P)
	conferir("mostra a tecla nova", opcoes._botoes["pegar"].text == "P", opcoes._botoes["pegar"].text)
	await _trocar("usar", KEY_P)
	conferir("tecla de outro comando: os dois trocam", Teclas.nome("usar") == "P" and Teclas.nome("pegar") == "F", [Teclas.nome("usar"), Teclas.nome("pegar")])
	await _trocar("usar", KEY_F2)
	conferir("tecla reservada não entra, e continua esperando", opcoes.esta_esperando() and Teclas.nome("usar") == "P")
	await teclar(KEY_ESCAPE)
	conferir("Esc desiste, sem sair da página", not opcoes.esta_esperando() and opcoes.visible and opcoes._botoes["usar"].text == "P")
	await _trocar("pular", KEY_SHIFT)
	conferir("Shift também serve, e troca com correr", Teclas.nome("pular") == "Shift" and Teclas.nome("correr") == "Espaço")
	opcoes._botoes["defender"].pressed.emit()
	await clicar(Vector2(5, 5))
	conferir("botão do mouse troca com o golpe", Teclas.nome("defender") == "Botão esquerdo" and Teclas.nome("golpe") == "Botão direito")

	# tamanho, em todos eles tudo cabe na tela
	root.size = Vector2i(1600, 900)
	for i in Opcoes.TAMANHOS.size():
		(opcoes._tamanhos.get_child(i) as Button).pressed.emit()
		for pagina: Control in [opcoes, menu._controles, menu._inicio]:
			for outra: Control in [opcoes, menu._controles, menu._inicio]:
				outra.visible = outra == pagina
			if pagina == menu._controles:
				menu._mostrar_controles()
			menu._caber()
			await quadros(3)
			var painel := (menu.get_node("Centro/Painel") as Control).get_global_rect()
			var tela := root.get_visible_rect()
			conferir("%s cabe em %d%%" % [pagina.name, Opcoes.TAMANHOS[i] * 100], tela.encloses(painel), [painel, tela.size])
	conferir("o tamanho vale na hora", root.content_scale_factor == 1.5)
	editor._ficha.abrir(jogador, mundo.tipo_de(jogador), Vector2(400, 300))
	editor.show()
	await quadros(3)
	conferir("a ficha do Modo Editor cabe em 150%", root.get_visible_rect().encloses(editor._ficha.get_global_rect()), editor._ficha.get_global_rect())
	editor.hide()
	menu._mostrar_inicio(menu._abrir_opcoes)
	Opcoes.tela_cheia = true
	Opcoes.gravar()

	# fechar e abrir: some o que estava na memória, e só o arquivo fica
	Opcoes.tela_cheia = false
	Opcoes.tamanho = 1.0
	Opcoes.teclas_de_fabrica()
	await _reabrir()
	conferir("o tamanho continua", root.content_scale_factor == 1.5)
	conferir("a tela cheia continua", Opcoes.tela_cheia)
	conferir("as teclas continuam", Teclas.nome("pegar") == "F" and Teclas.nome("usar") == "P" and Teclas.nome("golpe") == "Botão direito")

	# a tecla nova faz o comando, a antiga não, e a dica acompanha
	var caixa := objeto("caixa") as Carregavel
	await por_objeto(caixa, Vector3(9, 0, 9))
	await por(jogador, Vector3(9, 0, 9.8), Vector3(9, 0, 9))
	var dica: Label3D = controle.get_node("DicaPegar")
	conferir("a dica mostra a tecla nova", dica.visible and dica.text.begins_with("F "), dica.text)
	await teclar(KEY_E)
	await esperar(1.0)
	conferir("a tecla antiga não pega", jogador.carregador.item == null)
	await teclar(KEY_F)
	await esperar(1.0)
	conferir("a tecla nova pega", jogador.carregador.item == caixa)

	await _abrir_opcoes()
	opcoes.get_node("%TeclasDeFabrica").pressed.emit()
	conferir("volta às teclas de fábrica", Teclas.nome("pegar") == "E" and Teclas.nome("golpe") == "Botão esquerdo" and Opcoes.teclas.is_empty())
	progresso.recomecar()
	await esperar(0.5)
	conferir("recomeçar não apaga as opções", FileAccess.file_exists(Opcoes.ARQUIVO) and root.content_scale_factor == 1.5)

	for estragado: String in ["{ isto não é", "[1, 2]", '{"tamanho": 40, "tela_cheia": 3, "teclas": {"pegar": 5, "nao_existe": {"tecla": 65}}}']:
		Tabela.gravar_texto(Opcoes.ARQUIVO, estragado)
		await _reabrir()
		conferir("arquivo estragado: abre com o de fábrica", root.content_scale_factor == 1.0 and Teclas.nome("pegar") == "E" and not Opcoes.tela_cheia, estragado)


func _reabrir() -> void:
	paused = false
	await abrir()


func _abrir_opcoes() -> void:
	opcoes = menu._opcoes
	await teclar(KEY_ESCAPE)
	await clicar(menu._abrir_opcoes.get_global_rect().get_center())


func _trocar(comando: String, tecla: Key) -> void:
	opcoes._botoes[comando].pressed.emit()
	await teclar(tecla)
