extends "res://testes/base.gd"


func testar() -> void:
	conferir("cada pessoa tem o seu molde", _modelo(pessoa(1)).contains("rapaz") and _modelo(pessoa(3)).contains("velho"), _modelo(pessoa(1)))

	# a prova da tarefa: mudar uma palavra na tabela muda a pessoa
	_mudar_tabela(Pessoas.NPCS, "npc01", {"molde": "moca", "velocidade_correndo": 2.0})
	await abrir()
	conferir("trocar o molde muda a aparência", _modelo(jogador).contains("moca"), _modelo(jogador))
	conferir("o valor da pessoa vale por cima do molde", jogador.velocidade_correndo == 2.0 and pessoa(2).velocidade_correndo == 3.4)
	await por(jogador, Vector3(14, 0, 14))
	teclado(false)
	await andar(jogador, Vector3.BACK, 0.8, true)
	teclado(true)
	conferir("continua sendo o jogador e funciona", mundo.tipo_de(jogador) == "npc01" and jogador.global_position.z > 14.8)
	_mudar_tabela(Pessoas.MOLDES, "velho", {"aparencia": "velho", "velocidade_andando": 0.8, "velocidade_carregando": 0.6, "velocidade_correndo": 2.1})
	await abrir()
	conferir("mudar o molde muda quem o usa", pessoa(3).velocidade_andando == 0.8)

	# duplicar cria outra pessoa
	await teclar(KEY_F1)
	editor._selecionar(pessoa(3))
	await teclar(KEY_D, true)
	var nova := editor._selecionado as Humano
	conferir("duplicar cria o npc04, com o mesmo molde", mundo.tipo_de(nova) == "npc04" and nova.velocidade_andando == 0.8)
	await teclar(KEY_DELETE)
	editor._selecionar(pessoa(3))
	await teclar(KEY_D, true)
	conferir("número não é reaproveitado", mundo.tipo_de(editor._selecionado) == "npc05")
	mundo.itens[5].get_meta("dados")["apelido"] = "preferido"
	await teclar(KEY_S, true)
	await teclar(KEY_F1)
	await abrir()
	conferir("a pessoa nova continua ao reabrir", pessoa(4) != null and mundo.tipo_de(pessoa(4)) == "npc05")
	conferir("salvar não apaga informação a mais", mundo.itens[5].get_meta("dados").get("apelido") == "preferido")

	# quem acrescenta objetos no fim do arquivo não mexe no proximo_id
	var mapa := Tabela.ler(Mundo.ARQUIVO)
	mapa.proximo_id = 1
	Tabela.gravar_texto(Mundo.ARQUIVO, JSON.stringify(mapa))
	await abrir()
	var numeros := mundo.itens.map(func(i: Node3D) -> int: return i.get_meta("dados").id)
	var novo := mundo.criar("caixa", Transform3D.IDENTITY)
	conferir("o objeto novo ganha um número que ninguém tem", not novo.get_meta("dados").id in numeros, novo.get_meta("dados").id)
	novo.free()
	var ids := mundo.itens.map(mundo.id_de)
	conferir("cada item tem um número só dele", ids.all(func(id: int) -> bool: return ids.count(id) == 1))


func _modelo(quem: Humano) -> String:
	return quem.aparencia.get_child(0).scene_file_path


func _mudar_tabela(caminho: String, linha: String, valores: Dictionary) -> void:
	var tabela := Tabela.ler(caminho).duplicate(true)
	tabela[linha] = valores
	Tabela.gravar(caminho, tabela)
