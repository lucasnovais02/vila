class_name Passagem
extends NavigationLink3D
## Liga os dois lados de um obstáculo no mapa de caminhos, para os NPCs saberem que dá para passar por cima.

## Vazias em cerca e muro: aí a pessoa mede o obstáculo e escolhe como passar.
@export var sobe: Escada
@export var desce: Escada


## Com algo na mão, só o que se passa com a outra.
func serve(quem: Humano) -> bool:
	return quem.carregador.item == null or sobe == null


func usar(quem: Humano, ate: Vector3) -> void:
	if sobe == null:
		quem.virar_ja(ate)
		quem.manobra.transpor()
	elif ate.y > quem.global_position.y + 1.0:
		sobe.interagir(quem)
	else:
		desce.interagir(quem)
