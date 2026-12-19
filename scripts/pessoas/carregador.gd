class_name Carregador
extends Node
## As mãos da pessoa: segura um Carregavel por vez, ou a mão de outra pessoa.

## O que "tipo_nas_maos" diz de quem está de mão dada. Assim o que pede mãos livres já recusa.
const MAO := "mao"

@export var dono: Humano
## Volume do objeto na frente da pessoa. Só vale enquanto ela carrega.
@export var forma_carga: CollisionShape3D

var item: Carregavel

## Com quem está de mão dada. Os dois apontam um para o outro.
var _mao: Humano
var _de_mao := false


func esta_carregando() -> bool:
	return item != null


## Tipo do que está nas mãos, ou vazio.
func tipo_nas_maos() -> String:
	if item != null:
		return item.tipo
	return MAO if de_mao_dada() != null else ""


## Devolve se conseguiu. Falha com as mãos ocupadas ou se outra pessoa pegou antes.
func pegar(novo: Carregavel) -> bool:
	if item != null or not novo.ser_pego(dono, dono.aparencia.ponto_carga):
		return false
	dono.olhar_para(novo.global_position)
	receber(novo)
	return true


## Fica com algo que já era desta pessoa, como o chapéu que estava na cabeça.
func receber(novo: Carregavel) -> void:
	item = novo
	forma_carga.set_deferred("disabled", false)


## Tira das mãos sem largar, e devolve o que era, ou null.
func entregar() -> Carregavel:
	var era := item
	_esvaziar()
	return era


func soltar() -> void:
	if item != null:
		item.ser_solto()
		_esvaziar()


## Coloca o que está nas mãos em um ponto do chão.
func pousar_em(ponto: Vector3) -> void:
	if item != null:
		item.ser_pousado(ponto)
		_esvaziar()


## Pega a mão de outra pessoa. "lado" é 1 se ela está à esquerda, -1 à direita.
## As poses são o começo do nome, como "puxar": o lado completa.
func dar_a_mao(outra: Humano, lado: float, minha_pose: String, pose_dela: String) -> void:
	_segurar(outra, lado, minha_pose)
	outra.carregador._segurar(dono, -lado, pose_dela)


## Solta a mão dos dois lados. Pode ser chamada de qualquer um, a qualquer hora.
func soltar_mao() -> void:
	var outra := _mao
	_largar()
	if is_instance_valid(outra) and outra.carregador._mao == dono:
		outra.carregador._largar()


func de_mao_dada() -> Humano:
	if _de_mao and not is_instance_valid(_mao):
		_largar() # a outra pessoa saiu do mapa
	return _mao if _de_mao else null


func _segurar(outra: Humano, lado: float, pose: String) -> void:
	_mao = outra
	_de_mao = true
	# A frente é +Z, então a esquerda da pessoa é +X.
	dono.animador.manter(pose + ("_esquerda" if lado > 0.0 else "_direita"))


func _largar() -> void:
	if _de_mao:
		dono.animador.soltar_pose()
	_mao = null
	_de_mao = false


func _esvaziar() -> void:
	item = null
	forma_carga.set_deferred("disabled", true)
