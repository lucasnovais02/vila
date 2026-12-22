class_name Vestuario
extends Node
## O que a pessoa usa no corpo. Por enquanto, só o chapéu.

@export var dono: Humano

var chapeu: Chapeu


## Vai direto do chão para a cabeça. Devolve se conseguiu.
func vestir(novo: Chapeu) -> bool:
	if chapeu != null or not novo.ser_pego(dono, dono.aparencia.ponto_cabeca):
		return false
	_ficar_com(novo)
	return true


## O que está na mão vai para a cabeça, e o que está na cabeça vem para a mão.
func trocar_chapeu() -> void:
	var mao := dono.carregador
	if not dono.pode_interagir() or not mao.tipo_nas_maos() in ["", "chapeu"]:
		return
	var da_mao := mao.entregar() as Chapeu
	var da_cabeca := chapeu
	if da_cabeca != null:
		mao.receber(da_cabeca)
		da_cabeca.mudar_de_ponto(dono.aparencia.ponto_carga, da_cabeca.encaixe_nas_maos(dono.aparencia))
	if da_mao != null:
		da_mao.mudar_de_ponto(dono.aparencia.ponto_cabeca)
	_ficar_com(da_mao)


## Chamada quando a pessoa troca de aparência.
func ajustar() -> void:
	if chapeu != null:
		chapeu.reparent(dono.aparencia.ponto_cabeca, false)
	_ficar_com(chapeu)


func _ficar_com(novo: Chapeu) -> void:
	chapeu = novo
	dono.aparencia.cobrir_cabeca(chapeu != null)
