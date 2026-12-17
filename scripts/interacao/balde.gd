class_name Balde
extends Carregavel
## Balde que pode estar vazio ou cheio de água.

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


func guardar() -> Dictionary:
	return super().merged({"cheio": cheio})


func restaurar(estado: Dictionary, mundo: Mundo) -> void:
	super(estado, mundo)
	cheio = estado.cheio
