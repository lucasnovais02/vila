@tool
class_name Placa
extends Blocos
## Placa com nome, ao lado de uma estação de teste. Todas aparecem em "Ir para...", no menu de pausa. O nome fica na linha dela em mundo.json.

const GRUPO := "placas"
## Quem vai direto a ela aparece a esta distância, na frente, em metros.
const NA_FRENTE := 0.9

@export var nome := ""


func _enter_tree() -> void:
	add_to_group(GRUPO)


func _ready() -> void:
	if nome == "":
		nome = Textos.de("mundo.placa", [get_tree().get_node_count_in_group(GRUPO)])
	$Nome.text = nome


## O que o Mundo grava na linha deste item, além da posição.
func dados_do_mapa() -> Dictionary:
	return {"nome": nome}


func chegada() -> Vector3:
	return global_position + global_basis.z * NA_FRENTE
