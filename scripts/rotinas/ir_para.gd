extends "res://scripts/rotinas/esperar.gd"
## Vai até um lugar com nome, e acabou. É "esperar" com fim, para servir de passo.


func ao_chegar(cabeca: Cabeca) -> void:
	cabeca.concluir("Cheguei em %s." % onde.nome)


func pedido() -> String:
	return "Vá até %s." % onde.nome


func resposta() -> String:
	return "Vou até %s." % onde.nome
