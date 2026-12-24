extends "res://testes/base.gd"
## A tabela pai dos movimentos, dados/movimentos.json: nenhum nome solto, toda reserva acaba em um movimento que existe, e o que falta está marcado.

const COLUNAS := ["acaba_em", "camada", "classe", "de", "entra", "falta", "mostra", "repete", "reserva", "ritmo", "rumo", "so_para_ver", "tipo", "varia", "vira"]
const CAMADAS := ["base", "mundo", "maos", "acoes"]
const TIPOS := ["passo", "em_pe", "passagem"]
const PESSOAS := "res://vila_modelos/pessoas/"
## De onde os outros partem: todo corpo tem de saber.
const RAIZ := "parado"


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


## Onde as reservas acabam, ou vazio se dão a volta ou apontam para fora da tabela.
func _fim(nome: String) -> String:
	for _vez in Movimentos.tabela.size():
		if not Movimentos.tabela.has(nome):
			return ""
		if Movimentos.reserva(nome) == "":
			return nome
		nome = Movimentos.reserva(nome)
	return ""
