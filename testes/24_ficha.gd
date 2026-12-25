extends "res://testes/base.gd"
## Modo Editor: o botão direito em alguém mostra o que está acoplado a essa pessoa.


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc50"] = {"molde": "feminino", "pecas": {"cabeca": "guild_tailor"}, "cores": {"cabelo": "#8a3f24"}, "medidas": {"peso": 0.5}, "pacotes": ["segura"]}
	var quem := mundo.criar("npc50", Transform3D(Basis.IDENTITY, Vector3(-2, 0, 4.5))) as Humano
	mundo.adicionar(quem)
	await teclar(KEY_F1)
	camera.centralizar(quem)
	await quadros()
	await _botao_direito(quem)
	conferir("o botão direito abre a ficha", editor._ficha.visible and editor._selecionado == quem)
	conferir("diz as peças, a própria e a do molde", _valor("cabeca") == "guild_tailor" and _valor("corpo") == "cargo_pants_girl")
	conferir("e a cor, e as que dá para mudar", _valor("cabelo") == "#8a3f24" and _linha("calca", "CORES").get_text(1) == "a do modelo")
	conferir("diz de que pacote veio", _valor("pega firme") == "true   (segura)", _valor("pega firme"))
	conferir("a medida, com o limite", _valor("peso").begins_with("0.5 ") and _valor("altura").begins_with("1"), _valor("peso"))
	conferir("e de onde vem cada movimento", _valor("conjunto") == "mixamo" and _valor("correr").begins_with("Mixamo: ")
			and _valor("andar").begins_with("Quaternius "), [_valor("conjunto"), _valor("correr"), _valor("andar")])
	var tela := editor.get_viewport().get_visible_rect()
	conferir("cabe inteira na tela", tela.encloses(editor._ficha.get_global_rect()), editor._ficha.get_global_rect())
	await _trocar_pela_ficha(quem)
	await _mostrar_pela_ficha(quem)
	editor._selecionar(null)
	conferir("fecha ao escolher outra coisa", not editor._ficha.visible)

	camera.centralizar(pessoa(2))
	await quadros()
	await _botao_direito(pessoa(2))
	conferir("serve para as pessoas de cubos", editor._ficha.visible and _valor("aparencia") == "moca" and _valor("conjunto") == "o do próprio modelo")
	await teclar(KEY_M)
	conferir("M atualiza a ficha aberta", editor._ficha.visible and _valor("rotina") == Pessoas.ROTINA_COMUM, _valor("rotina"))
	await teclar(KEY_F1)
	conferir("sair do modo fecha a ficha", not editor._ficha.visible)


## Cabelo só aparece na lista de quem é careca, e troca na hora, com desfazer.
func _trocar_pela_ficha(quem: Humano) -> void:
	conferir("quem já tem cabelo não ganha outro", _linha("cabelo", "PEÇAS") == null)
	await _escolher("cabeca", "careca_mulher")
	conferir("trocou a cabeça", _valor("cabeca") == "careca_mulher" and quem.aparencia.find_child("cabelo", true, false) == null)
	await _escolher("cabelo", "coque")
	conferir("pôs o cabelo", quem.aparencia.find_child("cabelo", true, false) != null and Pessoas.npcs["npc50"].pecas.cabelo == "coque")
	conferir("e tem mudança para salvar", editor.tem_mudancas())
	editor._ficha._rolar_ate(120.0)
	await _escolher("cabelo", "nenhuma")
	conferir("a ficha não volta para o topo", editor._ficha._linhas.get_scroll().y > 60.0, editor._ficha._linhas.get_scroll().y)
	conferir("tirou o cabelo", quem.aparencia.find_child("cabelo", true, false) == null and not Pessoas.npcs["npc50"].pecas.has("cabelo"))
	editor._desfazer()
	await quadros(3)
	conferir("Ctrl+Z traz de volta", quem.aparencia.find_child("cabelo", true, false) != null)


## Clicar em um movimento mostra a pessoa fazendo, com o jogo parado. Depois ela volta a ficar em pé.
func _mostrar_pela_ficha(quem: Humano) -> void:
	await _botao_direito(quem) # desfazer fechou a ficha
	await _escolher("corpo", "mulher_p2")
	conferir("os que ninguém usa ainda estão marcados", _linha("pegar da mesa", "OBJETOS (só para ver)") != null and _linha("andar", "BÁSICOS") != null)
	_linha("morrer", "QUEDA E DANO").select(1)
	var cabeca := quem.aparencia.ponto_cabeca
	await esperar(2.0)
	conferir("clicar em morrer deita a pessoa", paused and cabeca.global_position.y < 0.7, cabeca.global_position.y)
	await esperar(2.2)
	conferir("e recomeça sozinho", quem.aparencia.animacoes.is_playing())
	editor._selecionar(null)
	await quadros(3)
	conferir("ao largar, volta a ficar em pé", cabeca.global_position.y > 1.4 and quem.aparencia.animacoes.process_mode == Node.PROCESS_MODE_INHERIT, cabeca.global_position.y)


func _escolher(parte: String, modelo: String) -> void:
	var linha := _linha(parte, "PEÇAS")
	conferir("%s está na lista de %s" % [modelo, parte], modelo in linha.get_text(1).split(","))
	editor._ficha.trocar_peca.emit(editor._ficha._quem, linha.get_metadata(0), "" if modelo == "nenhuma" else modelo)
	await quadros(3)


func _linha(nome: String, grupo: String) -> TreeItem:
	for um in editor._ficha._linhas.get_root().get_children():
		for linha in um.get_children():
			if um.get_text(0) == grupo and linha.get_text(0) == nome:
				return linha
	return null


func _botao_direito(quem: Humano) -> void:
	var ponto := camera.unproject_position(quem.global_position + Vector3.UP)
	await mover_mouse(ponto)
	await botao_do_mouse(ponto, true, MOUSE_BUTTON_RIGHT)
	await botao_do_mouse(ponto, false, MOUSE_BUTTON_RIGHT)


func _valor(nome: String) -> String:
	for grupo in editor._ficha._linhas.get_root().get_children():
		for linha in grupo.get_children():
			if linha.get_text(0) == nome:
				if linha.get_cell_mode(1) == TreeItem.CELL_MODE_RANGE:
					return linha.get_text(1).split(",")[int(linha.get_range(1))]
				return linha.get_text(1)
	return ""
