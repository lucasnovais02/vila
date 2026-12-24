extends "res://testes/base.gd"
## A tela inicial e as três vagas: um jogo não aparece no outro, e nada se perde.

const PERTO := Vector3(9, 0, 9)
const LONGE := Vector3(-9, 0, 8)

var tela: TelaInicial


func testar() -> void:
	conferir("o jogo abre direto, sem a tela inicial", ProjectSettings.get_setting("application/run/main_scene") == TelaInicial.JOGO)
	conferir("na primeira vez, é a vaga 1", Progresso.vaga == 1)

	# o progresso de quando não havia vagas
	for arquivo in DirAccess.get_files_at("user://"):
		if arquivo.begins_with("progresso"):
			DirAccess.remove_absolute("user://" + arquivo)
	DirAccess.copy_absolute("res://testes/dados/progresso_v1.json", "user://progresso.json")
	Tabela.gravar_texto(Opcoes.ARQUIVO, '{"tamanho": 1.25, "tela_cheia": false, "teclas": {}}')
	await _abrir_tela()
	conferir("as opções já valem na tela inicial", root.content_scale_factor == 1.25)
	conferir("o progresso antigo está na vaga 1", _texto(1).contains("Dia 2, 14:0") and _texto(1).contains("Rapaz 01"), _texto(1))
	var hoje := Time.get_datetime_dict_from_system()
	conferir("com a data em que foi guardado", _texto(1).contains("%02d/%02d/%d" % [hoje.day, hoje.month, hoje.year]), _texto(1))
	conferir("as outras estão vazias, sem o que apagar", _texto(2).contains("Vazia") and _texto(3).contains("Vazia") and _botao_de_apagar(2) == null)
	conferir("e ela já vem escolhida", root.gui_get_focus_owner() == tela._botao_de_entrar(1))
	await _entrar_com_enter()
	await esperar(0.5)
	conferir("um Enter entra, com tudo no lugar", jogador.global_position.distance_to(Vector3(12, 0, 11)) < 0.1 and relogio.dia == 2 and jogador.carregador.item == objeto("balde"), jogador.global_position)
	await por_objeto(objeto("caixa"), PERTO)

	# sair para a tela, com um jogo novo em outra vaga
	await _sair_para_a_tela()
	conferir("sair volta à tela, sem pausa", tela != null and not paused)
	conferir("os botões mostram frases, e não chaves", tela.get_node("%Sair").text == "Sair" and tela._abrir_opcoes.text == "Opções")
	await clicar(tela._botao_de_entrar(2).get_global_rect().get_center())
	await _pegar_a_cena()
	conferir("a vaga vazia começa do mapa", Progresso.vaga == 2 and relogio.dia == 1 and objeto("caixa").global_position.distance_to(PERTO) > 1.0 and jogador.carregador.item == null)
	await por_objeto(objeto("caixa"), LONGE)
	relogio.dia = 7
	var antes := FileAccess.get_file_as_string("user://progresso.json")
	await _sair_para_a_tela()
	conferir("guardar a vaga 2 não mexe na 1", FileAccess.get_file_as_string("user://progresso.json") == antes and _texto(1).contains("Dia 2") and _texto(2).contains("Dia 7"), [_texto(1), _texto(2)])
	conferir("a última usada vem escolhida", root.gui_get_focus_owner() == tela._botao_de_entrar(2))
	conferir("e é nela que o jogo abre direto", Progresso.ultima_vaga() == 2)
	await _entrar_com_enter()
	conferir("continua de onde parou", relogio.dia == 7 and objeto("caixa").global_position.distance_to(LONGE) < 0.1, objeto("caixa").global_position)
	await _sair_para_a_tela()
	await _entrar(1)
	conferir("e a outra também", relogio.dia == 2 and objeto("caixa").global_position.distance_to(PERTO) < 0.1, objeto("caixa").global_position)

	# recomeçar
	var da_dois := FileAccess.get_file_as_string(Progresso.arquivo_da(2))
	progresso.recomecar()
	await _pegar_a_cena()
	conferir("recomeçar vale só para o jogo aberto", Progresso.vaga == 1 and relogio.dia == 1 and FileAccess.get_file_as_string(Progresso.arquivo_da(2)) == da_dois)
	progresso.guardar()
	progresso.guardar()

	# apagar
	await _sair_para_a_tela()
	await clicar(_botao_de_apagar(2).get_global_rect().get_center())
	conferir("apagar pede confirmação", Progresso.tem_jogo(2) and _botao_de_apagar(2).text != "Apagar")
	await teclar(KEY_ESCAPE)
	conferir("Esc desiste", _botao_de_apagar(2).text == "Apagar")
	var da_um := FileAccess.get_file_as_string("user://progresso.json")
	for vez in 2:
		await clicar(_botao_de_apagar(2).get_global_rect().get_center())
	await quadros()
	conferir("apaga, e a vaga fica vazia", not Progresso.tem_jogo(2) and _texto(2).contains("Vazia") and tela._vagas.get_child_count() == 3, _texto(2))
	conferir("sem tocar na outra, nem nas cópias dela", FileAccess.get_file_as_string("user://progresso.json") == da_um and FileAccess.file_exists("user://progresso.json.1"))
	var de_lado := _arquivos("progresso_2_apagado")
	conferir("o jogo apagado e as cópias ficam de lado", not de_lado.is_empty() and FileAccess.get_file_as_string("user://" + de_lado[0]) == da_dois
			and de_lado.has(de_lado[0] + ".1") and not FileAccess.file_exists(Progresso.arquivo_da(2) + ".1"), de_lado)

	# estragados: cada um de um jeito
	for estragado: String in ["{ isto não é", "[1, 2]", '{"versao": 1}', '{"versao": 99, "relogio": {}, "itens": {}}']:
		Tabela.gravar_texto(Progresso.arquivo_da(3), estragado)
		await _abrir_tela()
		conferir("arquivo estragado: a tela abre e avisa", _texto(3).contains("Não consigo ler") and _texto(1).contains("Dia 1"), estragado)
		conferir("e olhar não mexe no arquivo", FileAccess.get_file_as_string(Progresso.arquivo_da(3)) == estragado)
	await _entrar(1)
	conferir("a outra vaga abre", relogio.dia == 1 and mundo.jogador != null)
	await _sair_para_a_tela()
	await _entrar(3)
	de_lado = _arquivos("progresso_3_nao_lido")
	conferir("entrar na estragada começa do início e guarda o arquivo", relogio.dia == 1 and de_lado.size() == 1 and FileAccess.get_file_as_string("user://" + de_lado[0]).contains("99"), de_lado)

	# o menu de pausa, com todos os botões, no maior tamanho
	Opcoes.tamanho = Opcoes.TAMANHOS[-1]
	Opcoes.aplicar_na_janela(root)
	await teclar(KEY_ESCAPE)
	menu._abrir_placas.show()
	await quadros(3)
	var do_menu := (menu.get_node("Centro/Painel") as Control).get_global_rect()
	conferir("o menu de pausa cabe em 150%", root.get_visible_rect().encloses(do_menu), [do_menu, root.get_visible_rect()])
	await teclar(KEY_ESCAPE)

	# mapa por salvar
	await teclar(KEY_F1)
	editor._selecionar(objeto("banco"))
	await teclar(KEY_Q)
	await teclar(KEY_F1)
	await teclar(KEY_ESCAPE)
	menu._sair_para_a_tela.pressed.emit()
	await quadros()
	conferir("sair para a tela avisa se o mapa não foi salvo", current_scene == cena and menu._sair_para_a_tela.text.contains("Mapa não salvo"))
	menu._sair_para_a_tela.pressed.emit()
	await _pegar_a_tela()
	conferir("e no segundo clique sai", tela != null)

	# opções, com tudo cabendo em qualquer tamanho
	await clicar(tela._abrir_opcoes.get_global_rect().get_center())
	conferir("as Opções abrem daqui", tela._opcoes.visible and not tela._inicio.visible)
	for tamanho in Opcoes.TAMANHOS:
		tela._opcoes._mudar_tamanho(tamanho)
		for nas_opcoes: bool in [true, false]:
			tela._opcoes.visible = nas_opcoes
			tela._inicio.visible = not nas_opcoes
			await quadros(3)
			var painel := (tela.get_node("Centro/Painel") as Control).get_global_rect()
			conferir("%s cabem em %d%%" % ["as opções" if nas_opcoes else "as vagas", tamanho * 100], root.get_visible_rect().encloses(painel), painel)
	tela._mostrar_opcoes()
	await teclar(KEY_ESCAPE)
	conferir("Esc volta das Opções", tela._inicio.visible and not tela._opcoes.visible)

	Tabela.gravar_texto(Progresso.ULTIMA_VAGA, "banana")
	await _abrir_tela()
	conferir("sem saber a última, escolhe a primeira", root.gui_get_focus_owner() == tela._botao_de_entrar(1))


func _abrir_tela() -> void:
	paused = false
	change_scene_to_file(TelaInicial.CENA)
	await _pegar_a_tela()


func _pegar_a_tela() -> void:
	await quadros(3)
	tela = current_scene as TelaInicial


func _sair_para_a_tela() -> void:
	await teclar(KEY_ESCAPE)
	await clicar(menu._sair_para_a_tela.get_global_rect().get_center())
	await _pegar_a_tela()


func _entrar(vaga: int) -> void:
	tela._botao_de_entrar(vaga).pressed.emit()
	await _pegar_a_cena()


func _entrar_com_enter() -> void:
	await teclar(KEY_ENTER)
	await _pegar_a_cena()


func _texto(vaga: int) -> String:
	return tela._botao_de_entrar(vaga).text


func _botao_de_apagar(vaga: int) -> Button:
	var linha := tela._vagas.get_child(vaga - 1)
	return linha.get_child(1) if linha.get_child_count() > 1 else null


func _arquivos(comeco: String) -> Array:
	return Array(DirAccess.get_files_at("user://")).filter(func(a: String) -> bool: return a.begins_with(comeco))
