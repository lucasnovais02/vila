class_name Tatame
extends Node3D
## Um tapete branco, só para marcar onde se testa o combate. Não barra ninguém nem entra nas ordens, como um Lugar entra.

const LADO := 5.0


func _enter_tree() -> void:
	add_to_group(Lugar.SEM_CAPIM)


func contem(ponto: Vector3) -> bool:
	var dentro := to_local(ponto)
	return absf(dentro.x) <= LADO / 2.0 and absf(dentro.z) <= LADO / 2.0
