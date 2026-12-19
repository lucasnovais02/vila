class_name ControleJogador
extends Node
## Passa o teclado para um Humano qualquer e mostra com o que ele pode interagir.
## Para o jogador virar outra pessoa, basta chamar "assumir" com ela.

const ALTURA_DA_DICA := 0.5
## Se os dois textos caem quase no mesmo lugar, o de usar sobe isto.
const ESPACO_ENTRE_DICAS := 0.3
## Segurar o botão por mais que isto abre a roda. Menos que isto é um toque.
const TEMPO_DE_SEGURAR := 0.25
## Os gestos que aparecem na roda, na ordem. O modelo pode não saber todos.
const GESTOS := {"acenar": "Acenar", "chamar": "Chamar", "apontar": "Apontar", "comemorar": "Comemorar", "concordar": "Sim", "negar": "Não"}

@export var camera: CameraIsometrica

var humano: Humano

## Comando que está sendo segurado, e há quanto tempo.
var _segurando := ""
var _ha_quanto := 0.0
## O que a roda vai mostrar se continuar segurando.
var _opcoes: Array[Opcao] = []

@onready var _dica_pegar: Label3D = $DicaPegar
@onready var _dica_usar: Label3D = $DicaUsar
@onready var _roda: Roda = %Roda
@onready var _tecla_pegar := Teclas.nome("pegar")
@onready var _tecla_usar := Teclas.nome("usar")


## Quem troca de corpo larga a mão de quem levava.
func assumir(novo: Humano) -> void:
	novo.carregador.soltar_mao()
	if humano != null:
		humano.carregador.soltar_mao()
		humano.direcao = Vector3.ZERO
		humano.correndo = false
		humano.cabeca.ligada = true
	humano = novo
	humano.cabeca.ligada = false
	_segurando = ""


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_PAUSED and is_node_ready():
		_dica_pegar.hide()
		_dica_usar.hide()


func _physics_process(delta: float) -> void:
	if humano == null:
		return
	_contar_tempo(delta)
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
		_apertar("usar", _opcoes_do_alvo())
	elif evento.is_action_pressed("gestos"):
		_apertar("gestos", _opcoes_de_gestos())
	elif _segurando != "" and evento.is_action_released(_segurando):
		_soltar()
	elif evento.is_action_pressed("chapeu"):
		humano.vestuario.trocar_chapeu()
	elif evento.is_action_pressed("pular"):
		humano.pular()


# ---------- toque e segurar

## Com uma opção só não há o que escolher, e a ação sai na hora.
func _apertar(comando: String, opcoes: Array[Opcao]) -> void:
	if opcoes.size() <= 1:
		_tocar(comando)
		return
	_segurando = comando
	_ha_quanto = 0.0
	_opcoes = opcoes


func _contar_tempo(delta: float) -> void:
	if _segurando == "" or _ha_quanto >= TEMPO_DE_SEGURAR: # abre uma vez só, mesmo se for cancelada
		return
	_ha_quanto += delta
	if _ha_quanto >= TEMPO_DE_SEGURAR:
		_roda.abrir(_opcoes)


func _soltar() -> void:
	var comando := _segurando
	_segurando = ""
	if _roda.aberta:
		_roda.confirmar()
	elif _ha_quanto < TEMPO_DE_SEGURAR: # se passou disso, a roda abriu e foi cancelada
		_tocar(comando)


func _tocar(comando: String) -> void:
	if comando == "usar":
		humano.usar()
	else:
		for gesto: String in GESTOS: # o primeiro que o modelo souber
			if humano.aparencia.gestos.has(gesto):
				humano.gesticular(gesto)
				return


func _opcoes_do_alvo() -> Array[Opcao]:
	var alvo := humano.interator.alvo(Interagivel.Modo.USAR) if humano.pode_interagir() else null
	var opcoes: Array[Opcao] = []
	if alvo != null:
		opcoes = alvo.opcoes(humano)
	return opcoes


func _opcoes_de_gestos() -> Array[Opcao]:
	var opcoes: Array[Opcao] = []
	for gesto: String in GESTOS:
		if humano.aparencia.gestos.has(gesto):
			opcoes.append(Opcao.new(GESTOS[gesto], humano.gesticular.bind(gesto),
					"" if humano.pode_gesticular(gesto) else "Mãos ocupadas"))
	return opcoes


func _mostrar_dica(dica: Label3D, tecla: String, modo: Interagivel.Modo) -> void:
	var alvo := humano.interator.alvo(modo) if humano.pode_interagir() else null
	dica.visible = alvo != null and alvo.mostra_dica()
	if dica.visible:
		dica.text = "%s  %s" % [tecla, alvo.acao]
		dica.global_position = alvo.global_position + Vector3.UP * ALTURA_DA_DICA
