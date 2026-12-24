class_name PessoasDoEditor
## O que o Modo Editor faz com as pessoas: andar ou parar, trocar de peça, mostrar um movimento e trocar de jogador.

var _editor: ModoEditor


func _init(editor: ModoEditor) -> void:
	_editor = editor


## Vale para as pessoas selecionadas. Sem nada selecionado, vale para todas.
func alternar_movimento() -> void:
	var quais := _editor.mundo.itens if _editor.selecionados().is_empty() else _editor.selecionados()
	var quem: Array[Humano] = []
	quem.assign(quais.filter(func(item: Node3D) -> bool: return item is Humano))
	if quem.is_empty():
		return
	mudar_movimento(quem, not quem.any(func(um: Humano) -> bool: return um.anda_sozinho()))


func mudar_movimento(quem: Array[Humano], anda: bool) -> void:
	_editor.historico.create_action("movimento")
	for um in quem:
		var npc := _editor.mundo.tipo_de(um)
		_editor.historico.add_do_method(_dar_rotina.bind(um, npc, Pessoas.rotina_de(npc, anda)))
		_editor.historico.add_undo_method(_dar_rotina.bind(um, npc, um.rotina))
	_editor.historico.commit_action()
	_editor._lista.montar(_editor.mundo)
	if _editor._ficha.visible:
		_editor._ficha.atualizar()
	_editor.atualizar_titulo("%s: %s" % [_editor.mundo.tipo_de(quem[0]) if quem.size() == 1 else Textos.de("editor.varias_pessoas", [quem.size()]), Textos.de("editor.anda") if anda else Textos.de("editor.parado")])


func _dar_rotina(quem: Humano, npc: String, rotina: String) -> void:
	Pessoas.mudar_rotina(npc, rotina)
	quem.mudar_rotina(rotina)


## Clique em um movimento da _ficha. Sem o amarelo da seleção, para ver bem.
func mostrar_movimento(quem: Humano, acao: String) -> void:
	_editor.pintar(quem, null)
	quem.animador.mostrar(acao)
	_editor.atualizar_titulo(Textos.de("editor.mostrando", [acao.replace("_", " ")]))


## Um modelo vazio tira a peça.
func trocar_peca(quem: Humano, parte: String, modelo: String) -> void:
	var npc := _editor.mundo.tipo_de(quem)
	_editor.historico.create_action("trocar peça")
	_editor.historico.add_do_method(_dar_peca.bind(quem, npc, parte, modelo))
	_editor.historico.add_undo_method(_dar_peca.bind(quem, npc, parte, Pessoas.dados_de(npc).pecas.get(parte, "")))
	_editor.historico.commit_action()
	_editor.atualizar_titulo("%s: %s" % [parte, modelo if modelo != "" else Textos.de("editor.peca_nenhuma")])


func _dar_peca(quem: Humano, npc: String, parte: String, modelo: String) -> void:
	Pessoas.mudar_peca(npc, parte, modelo)
	_editor.mundo.vestir_de_novo(quem) # volta sem o amarelo da seleção, para a cor de verdade aparecer
	if _editor._ficha.visible:
		_editor._ficha.atualizar()


## Joga com quem está selecionado, ou, sem ninguém, com a próxima pessoa do mapa. Fica no mapa ao salvar.
func trocar_jogador() -> void:
	var novo := _editor.selecionado() as Humano
	if novo == null or novo == _editor.mundo.jogador:
		novo = proxima()
	if novo == _editor.mundo.jogador:
		_editor.atualizar_titulo(Textos.de("editor.sem_outra_pessoa"))
		return
	_editor.historico.create_action("trocar jogador")
	_editor.historico.add_do_method(_editor.mundo.definir_jogador.bind(novo))
	_editor.historico.add_undo_method(_editor.mundo.definir_jogador.bind(_editor.mundo.jogador))
	_editor.historico.commit_action()
	_editor.camera.centralizar(novo)
	_editor._selecionar(novo)
	_editor.atualizar_titulo(Textos.de("editor.e_o_jogador"))


func proxima() -> Humano:
	var pessoas := _editor.mundo.itens.filter(func(item: Node3D) -> bool: return item is Humano)
	return pessoas[(pessoas.find(_editor.mundo.jogador) + 1) % pessoas.size()]
