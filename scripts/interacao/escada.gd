class_name Escada
extends Interagivel
## Subir ou descer uma escada de mão. Há uma no pé e outra no alto, e as duas apontam para o mesmo "pe".

## Onde a escada toca o chão, com +Z para o lado em que ela encosta.
@export var pe: Node3D
@export var altura := 2.6
@export var descendo := false


func interagir(quem: Humano) -> bool:
	if descendo:
		quem.manobra.descer_escada(pe.global_transform, altura)
	else:
		quem.manobra.subir_escada(pe.global_transform, altura)
	return quem.manobra.preso()
