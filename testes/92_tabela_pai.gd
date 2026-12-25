extends "res://testes/base.gd"
## A tabela pai dos movimentos, dados/movimentos.json: nenhum nome solto, toda reserva acaba em um movimento que existe, e o que falta está marcado.

const COLUNAS := ["acaba_em", "camada", "classe", "de", "entra", "falta", "mostra", "repete", "reserva", "ritmo", "rumo", "so_para_ver", "tipo", "varia", "vira"]
const CAMADAS := ["base", "mundo", "maos", "acoes"]
const TIPOS := ["passo", "em_pe", "passagem"]
const PESSOAS := "res://vila_modelos/pessoas/"
## De onde os outros partem: todo corpo tem de saber.
const RAIZ := "parado"
## De onde cada corpo tira os movimentos. Os conjuntos "pai_" são as camadas dos corpos de hoje.
const CONJUNTOS := "res://vila_modelos/tabelas/animacoes.json"
const MODELOS := "res://vila_modelos/tabelas/modelos.json"
## As tabelas com uma linha por corpo. Sem a dele, o corpo novo segura tudo sem o ajuste do anterior, e nada avisa.
const POR_CORPO: Array[String] = ["res://dados_do_jogo/encaixes.json", "res://dados_do_jogo/poses_das_maos.json"]


func testar() -> void:
	var gravados := {}
	for arquivo in ResourceLoader.list_directory(PESSOAS):
		if arquivo.ends_with(".glb"):
			var modelo := (load(PESSOAS + arquivo) as PackedScene).instantiate()
			for nome in (modelo.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer).get_animation_list():
				gravados[String(nome)] = true
			modelo.free()
	for nome: String in Movimentos.tabela:
		var linha: Dictionary = Movimentos.tabela[nome]
		conferir("%s: só colunas conhecidas" % nome, linha.keys().all(func(coluna: String) -> bool: return coluna in COLUNAS), linha.keys())
		conferir("%s: camada, classe e nome para mostrar" % nome, linha.get("camada", "") in CAMADAS and linha.has("classe") and linha.has("mostra"))
		conferir("%s: tipo conhecido" % nome, not linha.has("tipo") or linha.tipo in TIPOS)
		conferir("%s: marcado como falta só enquanto nenhum corpo o tem" % nome, linha.get("falta", false) != gravados.has(nome))
		if linha.has("reserva"):
			conferir("%s: a reserva acaba em %s" % [nome, RAIZ], _fim(nome) == RAIZ, _fim(nome))
		elif linha.get("tipo", "") == "passagem":
			conferir("%s: a passagem acaba em um movimento da tabela" % nome, Movimentos.tabela.has(linha.get("acaba_em", "")) and (not linha.has("de") or Movimentos.tabela.has(linha.de)))
		elif linha.has("tipo"):
			conferir("%s: passo ou espera sem reserva pararia o corpo no meio" % nome, nome == RAIZ)
	for nome: String in Arranque.tabela:
		conferir("%s: a passagem está na tabela pai" % nome, Movimentos.tabela.has(nome))
	conferir("quem acaba de aparecer não vem de movimento nenhum", Movimentos.passagem("", RAIZ) == "", Movimentos.passagem("", RAIZ))
	var faltam := Movimentos.tabela.keys().filter(func(nome: String) -> bool: return Movimentos.tabela[nome].get("falta", false))
	print("faltam na base: ", ", ".join(faltam))

	_conferir_as_camadas()
	_conferir_os_corpos()


## Quem vem de um corpo que está em uma destas tabelas também tem de estar.
func _conferir_os_corpos() -> void:
	var modelos: Dictionary = (load(MODELOS) as JSON).data
	for caminho in POR_CORPO:
		var linhas := Tabela.ler(caminho)
		for corpo: String in modelos.keys().filter(func(nome: String) -> bool: return ResourceLoader.exists(PESSOAS + nome + ".glb")):
			var pai: String = modelos[corpo].get("como", "")
			conferir("%s: tem a linha dele em %s" % [corpo, caminho.get_file()], not linhas.has(pai) or linhas.has(corpo), "falta: vem do " + pai)


## Uma camada só traz o que está escrito nela, e cada movimento mora em uma só. Sem o "com" vazio, ela traria o Quaternius inteiro por cima das outras.
func _conferir_as_camadas() -> void:
	var conjuntos := Tabela.ler(CONJUNTOS)
	var onde := {}
	for camada: String in CAMADAS:
		var pai: Dictionary = conjuntos.get("pai_" + camada, {})
		conferir("pai_%s: não traz outro conjunto" % camada, pai.get("com") == [])
		for nome: String in pai.keys().filter(func(coluna: String) -> bool: return coluna != "com"):
			conferir("%s: mora em uma camada só" % nome, not onde.has(nome), onde.get(nome))
			conferir("%s: na camada que a tabela pai diz" % nome, Movimentos.tabela.get(nome.trim_suffix("_espelhado"), {}).get("camada") == camada)
			onde[nome] = camada
	conferir("pai_armas: não traz outro conjunto", conjuntos.pai_armas.get("com") == [])


## Onde as reservas acabam, ou vazio se dão a volta ou apontam para fora da tabela.
func _fim(nome: String) -> String:
	for _vez in Movimentos.tabela.size():
		if not Movimentos.tabela.has(nome):
			return ""
		if Movimentos.reserva(nome) == "":
			return nome
		nome = Movimentos.reserva(nome)
	return ""
