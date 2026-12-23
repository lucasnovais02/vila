extends "res://testes/base.gd"


func testar() -> void:
	# deixar o jogo em um estado bem diferente do mapa
	for qual in [2, 3]:
		pessoa(qual).cabeca.definir_rotina("")
	var caixa := objeto("caixa") as Carregavel
	var balde := objeto("balde") as Balde
	var banco := objeto("banco", 2)
	await por_objeto(caixa, Vector3(9, 0, 9))
	balde.cheio = true
	await por(jogador, Vector3(12, 0, 11))
	jogador.carregador.pegar(balde)
	await por(pessoa(3), Vector3(-9, 0, 8))
	pessoa(2).ocupacao.ocupar(banco.get_node("Assento2"))
	await esperar(0.8)
	relogio.avancar(30.0)
	conferir("virou o dia", relogio.dia == 2 and absf(relogio.hora - 14.0) < 0.2, relogio.texto())
	conferir("guarda", progresso.guardar())
	DirAccess.copy_absolute(Progresso.ARQUIVO, "user://progresso_para_testes_dados.json") # para renovar testes/dados/progresso_v1.json

	await abrir()
	await esperar(0.8)
	conferir("o jogador volta onde estava", jogador.global_position.distance_to(Vector3(12, 0, 11)) < 0.1, jogador.global_position)
	conferir("com o balde cheio nas mãos", jogador.carregador.item == objeto("balde") and objeto("balde").cheio)
	conferir("a caixa também", objeto("caixa").global_position.distance_to(Vector3(9, 0, 9)) < 0.1)
	conferir("quem estava sentado continua sentado", objeto("banco", 2).get_node("Assento2").ocupante == pessoa(2))
	conferir("a hora continua", relogio.dia == 2 and relogio.hora > 13.9, relogio.texto())

	# o mapa vale mais que o progresso para o que foi arrumado depois
	caixa = objeto("caixa")
	mundo.mover(caixa, Transform3D(Basis.IDENTITY, Vector3(4, 0, -4)))
	mundo.salvar()
	await abrir()
	conferir("o que mudou no mapa vale o mapa", objeto("caixa").global_position.distance_to(Vector3(4, 0, -4)) < 0.1, objeto("caixa").global_position)
	conferir("o mapa não guardou o progresso", mundo.planta_de(jogador).origin.distance_to(Vector3(1.5, 0, 1.5)) < 0.01)

	conferir("arquivo provisório não sobra", not FileAccess.file_exists(Progresso.ARQUIVO + ".tmp"))


	# luz
	var luz: DirectionalLight3D = cena.get_node("Sol")
	for caso: Array in [[17.0, 1.9], [12.0, 1.25], [0.5, 0.45], [5.45, 0.0]]:
		relogio.hora = caso[0]
		await quadros()
		conferir("luz às %s" % relogio.texto(), absf(luz.light_energy - caso[1]) < 0.06, luz.light_energy)
	var das_pessoas: DirectionalLight3D = cena.get_node("LuzDasPessoas")
	relogio.hora = 22.0
	await quadros()
	conferir("de noite as pessoas têm luz própria", das_pessoas.visible)
	relogio.hora = 12.0
	await quadros()
	conferir("de dia não", not das_pessoas.visible)
	relogio.hora = 23.999
	relogio.avancar(0.01)
	await quadros()
	conferir("passa da meia-noite", relogio.hora < 1.0 and relogio.dia == 3)

	# menu
	await teclar(KEY_ESCAPE)
	conferir("o menu mostra dia e hora", menu._titulo.text.begins_with("Dia 3"), menu._titulo.text)
	menu._recomecar.pressed.emit()
	conferir("recomeçar pede confirmação", menu._recomecar.text != "Recomeçar" and FileAccess.file_exists(Progresso.ARQUIVO))
	await teclar(KEY_ESCAPE)
	await teclar(KEY_ESCAPE)
	conferir("fechar o menu cancela o pedido", menu._recomecar.text == "Recomeçar")
	menu._recomecar.pressed.emit()
	menu._recomecar.pressed.emit()
	await esperar(0.5)
	conferir("recomeça do mapa", not paused and current_scene != null and not FileAccess.file_exists(Progresso.ARQUIVO))
	await abrir()
	conferir("no primeiro dia, às 8", relogio.dia == 1 and int(relogio.hora) == 8, relogio.texto())

	# um progresso da versão 1, guardado para sempre: tem de abrir inteiro em qualquer versão nova
	DirAccess.copy_absolute("res://testes/dados/progresso_v1.json", Progresso.ARQUIVO)
	await abrir()
	await esperar(0.8)
	conferir("progresso da versão 1 abre", jogador.global_position.distance_to(Vector3(12, 0, 11)) < 0.1 and relogio.dia == 2, jogador.global_position)

	# nada se perde
	progresso.guardar()
	progresso.guardar()
	conferir("a gravação de antes vira cópia", FileAccess.file_exists(Progresso.ARQUIVO + ".1") and FileAccess.file_exists(Progresso.ARQUIVO + ".2"))
	var id_do_balde := str(mundo.id_de(objeto("balde")))
	jogador.carregador.soltar()
	progresso.guardar()
	var balde_saiu := objeto("balde")
	mundo.retirar(balde_saiu)
	balde_saiu.queue_free()
	mundo.salvar()
	await abrir()
	progresso.guardar()
	conferir("o que era de um objeto que saiu do mapa é guardado de volta", _itens_gravados().has(id_do_balde))
	var copias := range(1, Progresso.COPIAS + 1).map(func(n: int) -> String: return FileAccess.get_file_as_string("%s.%d" % [Progresso.ARQUIVO, n]))
	Tabela.gravar_texto(Progresso.ARQUIVO, JSON.stringify({"versao": 99, "relogio": {}, "itens": {}}))
	await abrir()
	var de_lado := Array(DirAccess.get_files_at("user://")).filter(func(a: String) -> bool: return a.begins_with("progresso_nao_lido") and a.ends_with(".json"))
	conferir("progresso de versão mais nova fica de lado, intacto", de_lado.size() == 1 and FileAccess.get_file_as_string("user://" + de_lado[0]).contains("99"), de_lado)
	var copias_de_lado := range(1, Progresso.COPIAS + 1).map(func(n: int) -> String: return FileAccess.get_file_as_string("user://%s.%d" % [de_lado[0], n]))
	conferir("as cópias dele vão junto, inteiras", not "" in copias and copias_de_lado == copias)
	progresso.guardar()
	progresso.guardar()
	conferir("e o jogo que começa não encosta nelas", copias_de_lado == range(1, Progresso.COPIAS + 1).map(func(n: int) -> String: return FileAccess.get_file_as_string("user://%s.%d" % [de_lado[0], n])))

	# sair: por último, porque fecha o jogo
	await teclar(KEY_F1)
	editor._selecionar(objeto("banco"))
	await teclar(KEY_Q)
	await teclar(KEY_F1)
	await teclar(KEY_ESCAPE)
	menu._sair.pressed.emit()
	conferir("sair avisa se o mapa não foi salvo", menu._sair.text != "Sair")
	conferir("abrir o menu já guardou o progresso", FileAccess.file_exists(Progresso.ARQUIVO))
	print("FIM ", _conferencias)
	menu._sair.pressed.emit()
	await esperar(3.0)
	conferir("sair fecha o jogo", false)


func _itens_gravados() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(Progresso.ARQUIVO)).itens
