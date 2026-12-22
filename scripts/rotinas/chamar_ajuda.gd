extends "res://scripts/rotinas/recado.gd"
## Dá um recado a alguém e, em seguida, faz a própria parte do serviço.

var depois: Rotina


func depois_de_falar(cabeca: Cabeca) -> void:
	destinatario.cabeca.obedecer(ordem)
	cabeca.passar_para(depois)


func impedimento(quem: Humano) -> String:
	return depois.impedimento(quem)


func pedido() -> String:
	return "Chame %s para ajudar." % destinatario.nome


func resposta() -> String:
	return "Vou chamar %s." % destinatario.nome


func guardar(mundo: Mundo) -> Dictionary:
	return super(mundo).merged({"depois": depois.para_guardar(mundo)})


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	depois = Rotina.de_guardada(estado.depois, mundo)
	return super(estado, mundo) and depois != null
