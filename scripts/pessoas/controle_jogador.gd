class_name ControleJogador
extends Node
## Passa o teclado para um Humano qualquer e mostra com o que ele pode interagir.
## Para o jogador virar outra pessoa, basta chamar "assumir" com ela.

const ALTURA_DA_DICA := 0.5
## Se os dois textos caem quase no mesmo lugar, o de usar sobe isto.
const ESPACO_ENTRE_DICAS := 0.3

@export var camera: CameraIsometrica

var humano: Humano

@onready var _dica_pegar: Label3D = $DicaPegar
@onready var _dica_usar: Label3D = $DicaUsar
# As teclas vêm das configurações do projeto, para o texto acompanhar se elas mudarem.
@onready var _tecla_pegar := _tecla_de("pegar")
@onready var _tecla_usar := _tecla_de("usar")


func assumir(novo: Humano) -> void:
	if humano != null:
		humano.direcao = Vector3.ZERO
		humano.correndo = false
	humano = novo


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_PAUSED and is_node_ready():
		_dica_pegar.hide()
		_dica_usar.hide()


func _physics_process(_delta: float) -> void:
	if humano == null:
		return
	humano.direcao = camera.direcao_das_teclas()
	humano.correndo = Input.is_action_pressed("correr")
	_mostrar_dica(_dica_pegar, _tecla_pegar, Interagivel.Modo.PEGAR)
	_mostrar_dica(_dica_usar, _tecla_usar, Interagivel.Modo.USAR)
	if _dica_pegar.visible and _dica_usar.visible \
			and _dica_pegar.global_position.distance_to(_dica_usar.global_position) < ESPACO_ENTRE_DICAS:
		_dica_usar.global_position.y += ESPACO_ENTRE_DICAS


func _unhandled_input(evento: InputEvent) -> void:
	if humano == null or evento.is_echo():
		return
	if evento.is_action_pressed("pegar"):
		humano.pegar_ou_soltar()
	elif evento.is_action_pressed("usar"):
		humano.usar()
	elif evento.is_action_pressed("pular"):
		humano.pular()
	elif evento.is_action_pressed("acenar"):
		humano.acenar()


func _mostrar_dica(dica: Label3D, tecla: String, modo: Interagivel.Modo) -> void:
	var alvo := humano.interator.alvo(modo) if humano.pode_interagir() else null
	dica.visible = alvo != null
	if alvo != null:
		dica.text = "%s  %s" % [tecla, alvo.acao]
		dica.global_position = alvo.global_position + Vector3.UP * ALTURA_DA_DICA


func _tecla_de(comando: String) -> String:
	var tecla := InputMap.action_get_events(comando)[0] as InputEventKey
	return OS.get_keycode_string(tecla.physical_keycode)
