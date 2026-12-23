extends "res://scripts/rotinas/falar_com.gd"
## Entrega a outra pessoa uma ordem, igual à que o jogador daria.

var ordem: Rotina


func o_que_dizer() -> String:
	return "%s! %s" % [destinatario.nome, ordem.pedido()]


func depois_de_falar(cabeca: Cabeca) -> void:
	destinatario.cabeca.obedecer(ordem)
	cabeca.concluir()


func pedido() -> String:
	return "Dê um recado a %s." % destinatario.nome


func resposta() -> String:
	return "Vou falar com %s." % destinatario.nome


func guardar(mundo: Mundo) -> Dictionary:
	return super(mundo).merged({"ordem": ordem.para_guardar(mundo)})


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	ordem = Rotina.de_guardada(estado.ordem, mundo)
	return super(estado, mundo) and ordem != null
