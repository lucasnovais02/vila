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
## O banco ou a caixa grande em que está, até acabar de sair dele: tapa um pedaço dela, e isso não é estar escondida. Ver Montagem.marcar.
var _movel: Node


func ocupar(novo: Posto) -> void:
	posto = novo
	novo.ocupante = humano
	_soltou_direcao = false
	_desmarcar()
	_movel = novo.owner
	Montagem.marcar(_movel, true)
	humano.carregador.acertar()
	var senta := humano.animador.passar("parado", novo.animacao())
	_deslizar_para(novo.onde_ficar(), novo.global_rotation.y)
	_transicao.tween_interval(senta)
	_transicao.chain().tween_callback(_chegar)


## Sai andando. Devolve falso se não há espaço.
func deixar() -> bool:
	var saida: Variant = posto.saida(humano)
	if saida == null:
		humano.fala.dizer(Textos.de("falas.sem_espaco_para_sair"))
		return false
	var giro := posto.global_rotation.y
	var levanta := humano.animador.passar(posto.animacao(), "parado")
	_liberar()
	_deslizar_para(saida, giro, levanta)
	_transicao.tween_callback(humano.animador.ficar.bind("parado")).set_delay(levanta)
	_transicao.chain().tween_callback(_desmarcar)
	return true


## Sai na hora, sem animação, de onde estiver. Também é chamada quando o posto deixa de existir.
func soltar() -> void:
	if _transicao != null:
		_transicao.kill()
	_liberar()
	_desmarcar()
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
		humano.carregador.acertar()


func _desmarcar() -> void:
	if is_instance_valid(_movel) and _movel.find_children("*", "Posto", true, false).all(func(lugar: Posto) -> bool: return lugar.ocupante == null):
		Montagem.marcar(_movel, false)
	_movel = null


## "depois_de", em segundos: quem levanta de um banco só sai dele em pé. Aí o corpo que se vê já está na frente do banco, e o que colide o alcança no ritmo da mistura, para as pernas não voltarem para dentro.
func _deslizar_para(lugar: Vector3, giro: float, depois_de := 0.0) -> void:
	var de := humano.rotation.y
	humano.frear()
	humano.passo.fixar_giro(giro)
	_transicao = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
	if depois_de == 0.0:
		_transicao.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var dura := TEMPO_DE_TRANSICAO if depois_de == 0.0 else AnimadorHumano.MISTURA_DO_POSTO
	depois_de = maxf(0.0, depois_de - dura / 2.0) # já sai do lugar enquanto acaba de se erguer
	_transicao.tween_property(humano, "global_position", lugar, dura).set_delay(depois_de)
	# O giro mais curto, para não dar a volta inteira.
	_transicao.tween_method(func(quanto: float) -> void: humano.rotation.y = lerp_angle(de, giro, quanto), 0.0, 1.0, dura).set_delay(depois_de)
