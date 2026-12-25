extends "res://testes/base.gd"
## O pescoço de cada pessoa do jogo fica na altura do tipo de corpo, em vila_modelos/tabelas/corpos.json, qualquer que seja o cabelo. Tarefa 67.

## Metros de diferença aceitos.
const FOLGA := 0.01


func testar() -> void:
	var corpos := Tabela.ler("res://vila_modelos/tabelas/corpos.json")
	var npcs := Tabela.ler("res://dados_do_jogo/npcs.json")
	var moldes := Tabela.ler("res://dados_do_jogo/moldes.json")
	for npc: String in npcs:
		var dados: Dictionary = npcs[npc]
		if not dados.has("pecas") or not corpos.has(dados.molde):
			continue # as de cubos, de antes das peças
		var pecas: Dictionary = moldes[dados.molde].get("pecas", {}).merged(dados.get("pecas", {}), true) # como o jogo: o molde, com as peças da pessoa por cima
		var pessoa := Montagem.montar(pecas)
		mundo.add_child(pessoa)
		pessoa.animacoes.play(pessoa.animacao("parado"), 0.0)
		pessoa.animacoes.seek(0.0, true)
		var esqueleto: Skeleton3D = pessoa.find_children("*", "Skeleton3D", true, false)[0]
		var pescoco := pessoa.to_local(esqueleto.global_transform * esqueleto.get_bone_global_rest(esqueleto.find_bone("Head")).origin).y
		var certo: float = corpos[dados.molde].altura_do_pescoco
		print("MEDIDA %s %-9s %-24s pescoço %.3f m (certo %.2f)" % [npc, dados.molde, JSON.stringify(pecas).replace("\"", ""), pescoco, certo])
		conferir("%s: o pescoço fica na altura do tipo de corpo" % npc, absf(pescoco - certo) < FOLGA, pescoco)
		pessoa.free()
