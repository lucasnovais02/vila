class_name Ocupacao
extends Node
## Prende a pessoa a um Posto, como um assento ou uma alça, e cuida de entrar, ficar e sair.

const TEMPO_DE_TRANSICAO := 0.35

@export var humano: Humano

var posto: Posto

var _chegou := false
## Movimento de entrar ou sair. Enquanto dura, a pessoa não faz outra coisa.
var _transicao: Tween
## Quem chegou andando precisa soltar a direção antes de poder sair com ela.
var _soltou_direcao := false


func ocupar(novo: Posto) -> void:
	posto = novo
	novo.ocupante = humano
	_soltou_direcao = false
	humano.animador.ficar(novo.animacao())
	_deslizar_para(novo.onde_ficar(), novo.global_rotation.y)
	_transicao.chain().tween_callback(_chegar)


## Sai andando. Devolve falso se não há espaço.
func deixar() -> bool:
	var saida: Variant = posto.saida(humano)
	if saida == null:
		humano.fala.dizer("Não tenho espaço para sair.")
		return false
	var giro := posto.global_rotation.y
	_liberar()
	humano.animador.ficar("parado")
	_deslizar_para(saida, giro)
	return true


## Sai na hora, sem animação, de onde estiver. Também é chamada quando o posto deixa de existir.
func soltar() -> void:
	if _transicao != null:
		_transicao.kill()
	_liberar()
	humano.passo.fixar_giro(humano.rotation.y)


## Sai na hora para o lugar de saída.
func soltar_e_afastar() -> void:
	if posto == null:
		return
	var saida: Variant = posto.saida(humano)
	soltar()
	if saida != null:
		humano.global_position = saida
		humano.reset_physics_interpolation()


func ativa() -> bool:
	return posto != null


## Verdadeiro depois do movimento de entrar.
func chegou() -> bool:
	return posto != null and _chegou


func em_transicao() -> bool:
	return _transicao != null and _transicao.is_running()


## Se está em um posto que se deixa com este botão.
func presa_por(modo: Interagivel.Modo) -> bool:
	return chegou() and posto.modo == modo


## Chamada a cada passo da física enquanto está no posto.
func acompanhar() -> void:
	humano.animador.ficar(posto.animacao(), posto.rapidez())
	if humano.direcao == Vector3.ZERO:
		_soltou_direcao = true
	elif _soltou_direcao and posto.sai_andando():
		_soltou_direcao = false
		deixar()


func guardar(mundo: Mundo) -> Array:
	return [mundo.id_de(mundo.item_que_contem(posto)), String(posto.name)] if posto != null else []


func restaurar(estado: Array, mundo: Mundo) -> void:
	var objeto := mundo.item_de(int(estado[0])) if not estado.is_empty() else null
	var guardado := objeto.get_node_or_null(NodePath(estado[1])) as Posto if objeto != null else null
	if guardado != null and guardado.ocupante == null:
		ocupar(guardado)


func _chegar() -> void:
	_chegou = true
	posto.ao_ocupar()


func _liberar() -> void:
	_chegou = false
	if posto != null:
		var antigo := posto
		antigo.ocupante = null
		posto = null
		antigo.ao_desocupar(humano)


func _deslizar_para(lugar: Vector3, giro: float) -> void:
	# O giro mais curto, para não dar a volta inteira.
	var alvo := humano.rotation.y + angle_difference(humano.rotation.y, giro)
	humano.frear()
	humano.passo.fixar_giro(alvo)
	_transicao = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
	_transicao.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_transicao.tween_property(humano, "global_position", lugar, TEMPO_DE_TRANSICAO)
	_transicao.tween_property(humano, "rotation:y", alvo, TEMPO_DE_TRANSICAO)
