extends Rotina
## Usa uma vez o que tem na mão.

var _usou := false


func decidir(cabeca: Cabeca) -> void:
	if cabeca.humano.uso.ativo():
		return
	if _usou:
		cabeca.liberar()
	elif cabeca.humano.carregador.na_mao() == null:
		cabeca.desistir("Não tenho nada na mão.")
	else:
		_usou = cabeca.humano.uso.usar()


func pausa(_humano: Humano) -> float:
	return 0.2


func pedido() -> String:
	return "Use o que tem na mão."


func resposta() -> String:
	return "Está bem."
