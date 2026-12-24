extends Rotina
## Larga o que tem nas mãos, logo à frente. Só como passo de uma lista toma a vez do que ela fazia.


func cumprir_ja(cabeca: Cabeca) -> bool:
	cabeca.humano.carregador.por_ou_soltar()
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
