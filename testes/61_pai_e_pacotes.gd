extends "res://testes/base.gd"
## O molde diz como a pessoa é, e os pacotes, o que ela sabe fazer. Tarefa 211. Um morador descrito em uma linha se comporta igual a quem tem tudo escrito.

const DO_JOGO := "res://dados_do_jogo/"
## A mesma pessoa, com tudo na linha dela e com molde e pacotes.
const POR_EXTENSO := "npc57"
const POR_PACOTES := "npc58"
## O que é só dela, e não um jeito de ser.
const DE_CADA_UM: Array[String] = ["cores", "falas", "nome"]
const DO_CAMINHO: Array[String] = ["molde", "pacotes"]


func testar() -> void:
	Pessoas.moldes = Tabela.ler(DO_JOGO + "moldes.json")
	Pessoas.npcs = Tabela.ler(DO_JOGO + "npcs.json")
	Pessoas.pacotes = Tabela.ler(DO_JOGO + "pacotes.json")
	conferir("quem é só pai não vira pessoa", not Pessoas.moldes.has("pessoa") and not Pessoas.moldes.homem.has(Tabela.SO_PAI) and Pessoas.moldes.homem.velocidade_andando == 1.5)
	_iguais()
	_quem_ganha()
	_pacotes_do_jogo()
	_de_quem_usa()


func _iguais() -> void:
	var extenso := _comportamento(POR_EXTENSO)
	conferir("por pacotes, é igual a quem tem tudo escrito", _comportamento(POR_PACOTES) == extenso, [_comportamento(POR_PACOTES), extenso])
	var a := Pessoas.criar(POR_EXTENSO) as Humano
	var b := Pessoas.criar(POR_PACOTES) as Humano
	for coluna: String in extenso:
		if coluna in a:
			conferir("no corpo, %s é igual" % coluna, a.get(coluna) == b.get(coluna), [a.get(coluna), b.get(coluna)])
	a.free()
	b.free()


func _comportamento(npc: String) -> Dictionary:
	var dados := Pessoas.dados_de(npc)
	for coluna in DE_CADA_UM + DO_CAMINHO:
		dados.erase(coluna)
	return dados


## A ordem é uma só: a pessoa, o pacote, o molde.
func _quem_ganha() -> void:
	Pessoas.pacotes["prova"] = {"velocidade_andando": 9.0, "velocidade_correndo": 9.0}
	Pessoas.npcs["npc90"] = {"molde": "homem_padrao", "pacotes": ["prova"], "velocidade_correndo": 2.0}
	var dados := Pessoas.dados_de("npc90")
	var origem := Pessoas.origem_de("npc90")
	conferir("o pacote ganha do molde", dados.velocidade_andando == 9.0 and origem.velocidade_andando == "prova")
	conferir("e a pessoa ganha do pacote", dados.velocidade_correndo == 2.0 and origem.velocidade_correndo == Pessoas.DELA)
	conferir("o resto vem do molde", dados.velocidade_carregando == 1.0 and origem.velocidade_carregando == Pessoas.DO_MOLDE)
	conferir("um pacote a mais não tira os do molde", dados.get("golpe_no_alvo", false) and origem.golpe_no_alvo == "luta")
	conferir("e a tabela não muda ao ser lida", not Pessoas.moldes.homem_padrao.has("golpe_no_alvo") and Pessoas.npcs.npc90.size() == 3)
	Pessoas.npcs.erase("npc90")
	Pessoas.pacotes.erase("prova")


## Dois pacotes com a mesma coluna: um trocaria o outro em silêncio, conforme a ordem.
func _pacotes_do_jogo() -> void:
	var corpo := (load(Pessoas.CORPO) as PackedScene).instantiate()
	var donos := {}
	for pacote: String in Pessoas.pacotes:
		for coluna: String in Pessoas.pacotes[pacote]:
			if coluna == Pessoas.PEDE:
				continue
			conferir("%s: %s é uma propriedade da pessoa" % [pacote, coluna], coluna in corpo and coluna != "rotina")
			conferir("%s é de um pacote só" % coluna, not donos.has(coluna), [pacote, donos.get(coluna)])
			donos[coluna] = pacote
	corpo.free()


func _de_quem_usa() -> void:
	for molde: String in Pessoas.moldes:
		Pessoas.npcs["molde " + molde] = {"molde": molde}
	for npc: String in Pessoas.npcs:
		var usados := Pessoas.pacotes_de(npc)
		if usados.is_empty():
			continue
		var pessoa := Pessoas.aparencia_de(npc) as Aparencia
		mundo.add_child(pessoa)
		for pacote in usados:
			for acao: String in Pessoas.pacotes[pacote].get(Pessoas.PEDE, []):
				conferir("%s: o corpo sabe %s, que o pacote %s pede" % [npc, acao, pacote], pessoa.movimentos.has(acao))
		pessoa.free()
