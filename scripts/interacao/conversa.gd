extends Interagivel
## Interação com uma pessoa. Por enquanto as duas só se viram uma para a outra.

@export var dono: Humano


func aceita(_quem: Humano) -> bool:
	return true # dá para falar com as mãos ocupadas


func interagir(quem: Humano) -> void:
	quem.olhar_para(dono.global_position)
	dono.olhar_para(quem.global_position)
