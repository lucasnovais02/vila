extends "res://scripts/rotinas/ajudar.gd"
## Tenta erguer uma carga pesada sem saber se alguém vem ajudar. Se ninguém vier, larga
## e procura quem pediu para contar. É isto que evita esperar para sempre.

const PACIENCIA := 4.0

var quem_pediu: Humano
## Com ajuda combinada, vale esperar mais: a outra pessoa está a caminho.
var paciencia := PACIENCIA

var _tentando_ha := 0.0


func decidir(cabeca: Cabeca) -> void:
	if _segurando(cabeca) and cabeca.humano.ocupacao.chegou() and not carga.erguida() and not _ja_subiu:
		_tentando_ha += TEMPO_ENTRE_DECISOES
		if _tentando_ha > paciencia:
			_contar(cabeca)
			return
	super(cabeca)


func _contar(cabeca: Cabeca) -> void:
	if not is_instance_valid(quem_pediu) or quem_pediu == cabeca.humano:
		cabeca.desistir("Não consigo sem ajuda.")
		return
	var aviso := Rotina.criar("avisar")
	aviso.destinatario = quem_pediu
	aviso.aviso = "Não consigo mover aquela caixa sem ajuda."
	cabeca.passar_para(aviso)


func pedido() -> String:
	return "Pegue a caixa grande."


func resposta() -> String:
	return "Vou tentar!"


func guardar(mundo: Mundo) -> Dictionary:
	return super(mundo).merged({"quem_pediu": mundo.id_de(quem_pediu), "paciencia": paciencia})


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	quem_pediu = mundo.item_de(int(estado.quem_pediu)) as Humano
	paciencia = estado.paciencia
	return super(estado, mundo) and quem_pediu != null
