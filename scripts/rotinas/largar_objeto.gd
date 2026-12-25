extends Rotina
## Larga o que tem nas mãos. Pedido na hora, só as abre. Como passo de uma lista é serviço: toma a vez do que ela fazia, e põe com cuidado.


func cumprir_ja(cabeca: Cabeca) -> bool:
	cabeca.humano.carregador.soltar()
	return true


func decidir(cabeca: Cabeca) -> void:
	cabeca.humano.carregador.por_ou_soltar()
	cabeca.concluir()


## Acaba na primeira decisão.
func o_que_falta(_cabeca: Cabeca) -> Array:
	return []


func impedimento(quem: Humano) -> String:
	return Textos.de("falas.nada_na_mao") if quem.carregador.item == null else ""


func pedido() -> String:
	return Textos.de("ordens.largue")


func resposta() -> String:
	return Textos.de("falas.esta_bem")
