extends Rotina
## Usa uma vez o que tem na mão.

var _usou := false


func decidir(cabeca: Cabeca) -> void:
	if cabeca.humano.uso.ativo():
		return
	if _usou:
		cabeca.concluir()
	elif cabeca.humano.carregador.na_mao() == null:
		cabeca.desistir(Textos.de("falas.nada_na_mao"))
	else:
		_usou = cabeca.humano.uso.usar()
		if not _usou and cabeca.humano.ocupacao.chegou():
			cabeca.humano.ocupacao.deixar() # só dá para usar de pé


func o_que_falta(cabeca: Cabeca) -> Array:
	return [] if _usou or cabeca.humano.uso.ativo() else ["usando", cabeca.humano.carregador.item, 0.0]


func sem_saida(cabeca: Cabeca, _etapa: String) -> void:
	cabeca.desistir(Textos.de("falas.nao_consigo_usar"))


func guardar(_mundo: Mundo) -> Dictionary:
	return {"usou": _usou}


func restaurar(estado: Dictionary, _mundo: Mundo) -> bool:
	_usou = estado.get("usou", false)
	return true


func pausa(_humano: Humano) -> float:
	return 0.2


func pedido() -> String:
	return Textos.de("ordens.use")


func resposta() -> String:
	return Textos.de("falas.esta_bem")
