extends "res://scripts/rotinas/ajudar.gd"
## Tenta erguer uma carga pesada sem saber se alguém vem ajudar. Se ninguém vier, larga
## e procura quem pediu para contar. É isto que evita esperar para sempre.

var quem_pediu: Humano


## Sem ajuda combinada, percebe logo que não dá.
func _init() -> void:
	paciencia = Paciencia.segundos_de("segurando_sozinha")


func cansar(cabeca: Cabeca) -> void:
	if not is_instance_valid(quem_pediu) or quem_pediu == cabeca.humano:
		cabeca.desistir(Textos.de("falas.sem_ajuda"))
		return
	var aviso := Rotina.criar("avisar")
	aviso.destinatario = quem_pediu
	aviso.aviso = cabeca.explicar(Textos.de("falas.sem_ajuda_aquela"))
	cabeca.passar_para(aviso)


func pedido() -> String:
	return Textos.de("ordens.pegue_a_grande")


func resposta() -> String:
	return Textos.de("falas.vou_tentar")


func guardar(mundo: Mundo) -> Dictionary:
	return super(mundo).merged({"quem_pediu": mundo.id_de(quem_pediu), "paciencia": paciencia})


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	quem_pediu = mundo.item_de(int(estado.quem_pediu)) as Humano
	paciencia = estado.paciencia
	return super(estado, mundo) and quem_pediu != null
