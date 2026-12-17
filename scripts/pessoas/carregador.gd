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


## Devolve se conseguiu. Falha com as mãos ocupadas ou se outra pessoa pegou antes.
func pegar(novo: Carregavel) -> bool:
	if item != null or not novo.ser_pego(dono, dono.aparencia.ponto_carga):
		return false
	item = novo
	dono.olhar_para(novo.global_position)
	forma_carga.set_deferred("disabled", false)
	return true


func soltar() -> void:
	if item != null:
		item.ser_solto()
		_esvaziar()


## Coloca o que está nas mãos em um ponto do chão.
func pousar_em(ponto: Vector3) -> void:
	if item != null:
		item.ser_pousado(ponto)
		_esvaziar()


func _esvaziar() -> void:
	item = null
	forma_carga.set_deferred("disabled", true)
