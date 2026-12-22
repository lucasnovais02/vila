class_name Escada
extends Interagivel
## Subir ou descer uma escada de mão. Há uma no pé e outra no alto, e as duas apontam para o mesmo "pe".

## Onde a escada toca o chão, com +Z para o lado em que ela encosta.
@export var pe: Node3D
@export var altura := 2.6
## Do meio até cada vara.
@export var meia_largura := 0.28
@export var descendo := false


func _init() -> void:
	pede_as_duas_maos = true


func interagir(quem: Humano) -> bool:
	if descendo:
		quem.manobra.descer_escada(pe.global_transform, altura, meia_largura)
	else:
		quem.manobra.subir_escada(pe.global_transform, altura, meia_largura)
	return quem.manobra.preso()
