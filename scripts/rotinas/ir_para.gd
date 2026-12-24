extends "res://scripts/rotinas/esperar.gd"
## Vai até um lugar com nome, e acabou. É "esperar" com fim, para servir de passo.


func ao_chegar(cabeca: Cabeca) -> void:
	cabeca.concluir(Textos.de("falas.cheguei", [onde.nome]))


func pedido() -> String:
	return Textos.de("ordens.va_ate", [onde.nome])


func resposta() -> String:
	return Textos.de("falas.vou_ate", [onde.nome])
