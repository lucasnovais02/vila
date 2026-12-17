class_name Assento
extends Interagivel
## Um lugar de sentar. Fica no chão, embaixo do quadril de quem senta, com +Z para a frente.
## O assento do móvel deve ter 0,44 m de altura.

var ocupante: Humano


func _exit_tree() -> void:
	if ocupante != null:
		ocupante.sair_do_assento()


func aceita(quem: Humano) -> bool:
	# Não dá para sentar atravessando o encosto.
	var pela_frente := to_local(quem.global_position).z > 0.0
	return ocupante == null and pela_frente and super.aceita(quem)


func interagir(quem: Humano) -> void:
	quem.sentar(self)
