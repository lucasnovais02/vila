extends Rotina
## Larga o que tem nas mãos, logo à frente. Só como passo de uma lista toma a vez do que ela fazia.


func cumprir_ja(cabeca: Cabeca) -> bool:
	cabeca.humano.carregador.soltar()
	return true


func decidir(cabeca: Cabeca) -> void:
	cabeca.humano.carregador.soltar()
	cabeca.concluir()


## Acaba na primeira decisão.
func o_que_falta(_cabeca: Cabeca) -> Array:
	return []


func impedimento(quem: Humano) -> String:
	return "Não tenho nada na mão." if quem.carregador.item == null else ""


func pedido() -> String:
	return "Largue o que tem na mão."


func resposta() -> String:
	return "Está bem."
