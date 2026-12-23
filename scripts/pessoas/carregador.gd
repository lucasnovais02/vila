class_name Carregador
extends Node
## As mãos da pessoa: segura um Carregavel por vez, ou a mão de outra pessoa. O que é de uma mão só, um ObjetoDeMao, deixa o corpo livre.

## O que "tipo_nas_maos" diz de quem está de mão dada. Assim o que pede mãos livres já recusa.
const MAO := "mao"
## O que está mais baixo que isto, em metros: a pessoa se abaixa antes de erguer.
const NO_CHAO := 0.5

@export var dono: Humano
## Volume do objeto na frente da pessoa. Só vale enquanto ela carrega.
@export var forma_carga: CollisionShape3D

var item: Carregavel

## Com quem está de mão dada. Os dois apontam um para o outro.
var _mao: Humano
var _de_mao := false
## Continua depois de soltar: é ele que diz de onde o braço volta, aos poucos.
var _aperto: Aperto


## Com os dois braços ocupados, como por uma caixa. Quem só quer saber se há algo na mão olha "item".
func esta_carregando() -> bool:
	return item != null and item.ocupa_os_bracos(dono.aparencia)


## O que está em uma mão só, ou null.
func na_mao() -> ObjetoDeMao:
	return item as ObjetoDeMao if not esta_carregando() else null


## Tipo do que está nas mãos, ou vazio.
func tipo_nas_maos() -> String:
	if item != null:
		return item.tipo
	return MAO if de_mao_dada() != null else ""


## Devolve se conseguiu. Falha com as mãos ocupadas ou se outra pessoa pegou antes.
func pegar(novo: Carregavel, na_hora := false) -> bool:
	if item != null or novo.dono != null:
		return false
	dono.olhar_para(novo.global_position)
	var embaixo := novo.global_position.y - dono.global_position.y < NO_CHAO
	var espera := dono.manobra.abaixar() if embaixo and not na_hora and dono.pode_interagir() else 0.0
	novo.ser_pego(dono, novo.onde_fica(dono.aparencia), novo.encaixe_nas_maos(dono.aparencia), espera)
	receber(novo)
	return true


## Fica com algo que já era desta pessoa, como o chapéu que estava na cabeça.
func receber(novo: Carregavel) -> void:
	item = novo
	if esta_carregando():
		dono.aparencia.segurar(novo)
		_ocupar_espaco(novo)
	else:
		acertar()


## Os dedos e os braços conforme o que está na mão e o que a pessoa faz. Chamada quando algum dos dois muda.
func acertar() -> void:
	var objeto := na_mao()
	var dados := objeto.dados() if objeto != null else {}
	var punho: Dictionary = Dedos.pegada("punho", dono.aparencia.corpo) if dono.luta.em_guarda else {}
	var pegada := objeto.pegada(dono.aparencia) if objeto != null else punho
	var com_as_duas := objeto != null and objeto.segundo_cabo != null and dono.uso.preso()
	var da_mao: Dictionary = {Empunhadura.DIREITA: pegada, Empunhadura.ESQUERDA: pegada if com_as_duas else punho}
	if _de_mao:
		da_mao[_aperto.lado_de(dono)] = Dedos.pegada("outra_mao", dono.aparencia.corpo)
	for lado: String in da_mao:
		dono.aparencia.fechar_a_mao(lado, da_mao[lado])
	dono.aparencia.usar_a_esquerda(objeto if com_as_duas else null)
	if dono.uso.do_corpo_todo() or dono.luta.golpeando() or dono.arremesso.do_corpo_todo():
		dono.aparencia.por_o_braco("") # o movimento leva o braço
	elif not dono.uso.ativo():
		var quando := "em_guarda" if dono.luta.em_guarda else "correndo" if dono.animador.acao == "correr" else ""
		dono.aparencia.por_o_braco(dados.get(quando, dados.get("braco", "")))


## Na aparência nova, o que está na mão ou nos braços vai para o lugar dela.
func passar_para_a_aparencia(nova: Aparencia) -> void:
	if item != null:
		item.ir_ja_para(item.onde_fica(nova), item.encaixe_nas_maos(nova))
	elif de_mao_dada() != null:
		_aperto.ligar(dono)
	acertar()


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
	var aperto := Aperto.new(dono, outra, lado)
	_segurar(outra, aperto, lado, minha_pose)
	outra.carregador._segurar(dono, aperto, -lado, pose_dela)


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


func _segurar(outra: Humano, aperto: Aperto, lado: float, pose: String) -> void:
	_mao = outra
	_aperto = aperto
	_de_mao = true
	# A frente é +Z, então a esquerda da pessoa é +X.
	dono.animador.manter(pose + ("_esquerda" if lado > 0.0 else "_direita"))
	acertar()


func _largar() -> void:
	var estava := _de_mao
	_mao = null
	_de_mao = false
	if estava:
		dono.animador.soltar_pose()
		dono.aparencia.apoiar_maos(Callable())
		acertar()


## O volume na frente da pessoa é o do objeto.
func _ocupar_espaco(novo: Carregavel) -> void:
	var caixa := novo.encaixe_nas_maos(dono.aparencia) * Formas.caixa(novo)
	var forma := BoxShape3D.new()
	forma.size = caixa.size
	forma_carga.shape = forma
	forma_carga.position = dono.to_local(dono.aparencia.ponto_carga.global_position) + caixa.get_center()
	forma_carga.set_deferred("disabled", false)


func _esvaziar() -> void:
	if item == null:
		return
	dono.aparencia.largar()
	item = null
	dono.uso.interromper()
	acertar()
	forma_carga.set_deferred("disabled", true)
