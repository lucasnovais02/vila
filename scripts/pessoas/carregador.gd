class_name Carregador
extends Node
## As mãos da pessoa: segura um Carregavel por vez.

@export var dono: Humano
## Volume do objeto na frente da pessoa. Só vale enquanto ela carrega.
@export var forma_carga: CollisionShape3D

var item: Carregavel


func esta_carregando() -> bool:
	return item != null


## Tipo do que está nas mãos, ou vazio.
func tipo_nas_maos() -> String:
	return item.tipo if item != null else ""


func pegar(novo: Carregavel) -> void:
	if item != null:
		return
	item = novo
	dono.olhar_para(novo.global_position)
	novo.ser_pego(dono.aparencia.ponto_carga)
	forma_carga.set_deferred("disabled", false)


func soltar() -> void:
	if item == null:
		return
	forma_carga.set_deferred("disabled", true)
	item.ser_solto(dono)
	item = null
