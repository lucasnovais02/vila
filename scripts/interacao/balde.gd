class_name Balde
extends ObjetoDeMao
## Balde que pode estar vazio ou cheio de água. Quem pega_firme o leva pela alça, em uma mão. Os outros, nos braços.

## Nó da água no modelo, que aparece quando o balde está cheio.
@export var agua: Node3D
@export var cheio := false:
	set(valor):
		cheio = valor
		if is_node_ready():
			agua.visible = cheio


func _ready() -> void:
	super()
	agua.visible = cheio


func ocupa_os_bracos(de_quem: Aparencia) -> bool:
	return not de_quem.pega_firme or super(de_quem)


func guardar() -> Dictionary:
	return super().merged({"cheio": cheio})


func restaurar(estado: Dictionary, mundo: Mundo) -> void:
	super(estado, mundo)
	cheio = estado.cheio
