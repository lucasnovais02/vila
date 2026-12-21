extends "res://testes/base.gd"
## As tabelas de verdade, e não as dos testes: todo molde e toda pessoa têm de poder nascer. Pega nome escrito errado.

const DO_JOGO := "res://dados_do_jogo/"
const ROTINAS := "res://scripts/rotinas/%s.gd"


func testar() -> void:
	Pessoas.moldes = Tabela.ler(DO_JOGO + "moldes.json")
	Pessoas.npcs = Tabela.ler(DO_JOGO + "npcs.json")
	for molde: String in Pessoas.moldes:
		Pessoas.npcs["molde " + molde] = {"molde": molde}
	for npc: String in Pessoas.npcs:
		var dados := Pessoas.dados_de(npc)
		var corpo := Pessoas.criar(npc)
		conferir("%s nasce" % npc, corpo != null)
		if corpo != null:
			corpo.free()
		var rotina: String = dados.get("rotina", "")
		conferir("%s tem uma rotina que existe" % npc, rotina == "" or ResourceLoader.exists(ROTINAS % rotina), rotina)
		if dados.has("pecas"):
			_conferir_nomes(npc, dados)
			conferir("%s pisca" % npc, Montagem.medidas_de(dados.pecas.cabeca).has("pisca"))


## Só o que a própria linha diz: as cores do molde podem ser de um tecido que o corpo trocado não tem.
func _conferir_nomes(npc: String, dados: Dictionary) -> void:
	var do_corpo := Montagem.medidas_de(dados.pecas.corpo)
	var tecidos := []
	for parte: String in dados.pecas:
		if parte != "cabeca":
			tecidos.append_array(Montagem.medidas_de(dados.pecas[parte]).tecidos)
	for cor: String in Pessoas.npcs[npc].get("cores", {}):
		conferir("%s: %s é uma cor que muda" % [npc, cor], cor == "cabelo" or cor in tecidos, tecidos)
	for medida: String in Pessoas.npcs[npc].get("medidas", {}):
		conferir("%s: %s é uma medida do corpo" % [npc, medida], do_corpo.limites.has(medida), do_corpo.limites.keys())
