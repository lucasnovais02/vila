class_name ControleJogador
extends Node
## Passa o teclado para um Humano qualquer e mostra com o que ele pode interagir.
## Para o jogador virar outra pessoa, basta chamar "assumir" com ela.

const ALTURA_DA_DICA := 0.5
## Se os dois textos caem quase no mesmo lugar, o de usar sobe isto.
const ESPACO_ENTRE_DICAS := 0.3
## Segurar o botão por mais que isto abre a roda. Menos que isto é um toque.
const TEMPO_DE_SEGURAR := 0.25
## Metros à frente do ponto para onde olha quem segura a tecla de andar de lado: longe, para não passar dele.
const LONGE := 1000.0
## Os gestos que aparecem na roda, na ordem. O modelo pode não saber todos.
const GESTOS := {"acenar": "Acenar", "chamar": "Chamar", "apontar": "Apontar", "comemorar": "Comemorar", "concordar": "Sim", "negar": "Não"}

@export var camera: CameraIsometrica

var humano: Humano

## Comando que está sendo segurado, e há quanto tempo.
var _segurando := ""
## A tecla de andar de lado está apertada, e foi ela que fez a pessoa olhar para um ponto.
var _encarando := false
var _ha_quanto := 0.0
## O que a roda vai mostrar se continuar segurando.
var _opcoes: Array[Opcao] = []
## Há quanto tempo o botão do golpe está apertado. Negativo se não está, ou se o golpe já saiu.
var _golpe_ha := -1.0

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
		humano.luta.sair_da_guarda()
		humano.parar_de_encarar()
		humano.cabeca.ligada = true
	_encarando = false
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
	_contar_golpe(delta)
	humano.direcao = camera.direcao_das_teclas()
	humano.correndo = Input.is_action_pressed("correr")
	_encarar(Input.is_action_pressed("encarar"))
	if humano.luta.em_guarda and Input.is_action_pressed("defender"):
		humano.luta.defender(true) # apertado no meio de um golpe ou de um tombo, vale assim que der
	_mostrar_dica(_dica_pegar, _tecla_pegar, Interagivel.Modo.PEGAR)
	_mostrar_dica(_dica_usar, _tecla_usar, Interagivel.Modo.USAR)
	if _dica_pegar.visible and _dica_usar.visible \
			and _dica_pegar.global_position.distance_to(_dica_usar.global_position) < ESPACO_ENTRE_DICAS:
		_dica_usar.global_position.y += ESPACO_ENTRE_DICAS


## Segurando a tecla, a pessoa fica virada para onde estava e anda de lado e de costas. Só para quem anda_de_lado.
func _encarar(segurando: bool) -> void:
	if segurando and not _encarando and humano.anda_de_lado:
		_encarando = true
		humano.encarar(humano.global_position + humano.global_basis.z * LONGE)
	elif not segurando and _encarando:
		_encarando = false
		humano.parar_de_encarar()


func _unhandled_input(evento: InputEvent) -> void:
	if humano == null or evento.is_echo():
		return
	if humano.luta.em_guarda and _lutar(evento):
		get_viewport().set_input_as_handled() # em terceira pessoa, o botão direito giraria a câmera
		return
	if evento.is_action_pressed("pegar"):
		humano.pegar_ou_soltar()
	elif evento.is_action_pressed("usar"):
		_apertar("usar", _opcoes_do_alvo())
	elif evento.is_action_pressed("golpe"):
		humano.uso.usar() # fora da guarda, o mesmo botão usa o que está na mão
	elif evento.is_action_pressed("gestos"):
		_apertar("gestos", _opcoes_de_gestos())
	elif _segurando != "" and evento.is_action_released(_segurando):
		_soltar()
	elif evento.is_action_pressed("chapeu"):
		humano.vestuario.trocar_chapeu()
	elif evento.is_action_pressed("guarda"):
		humano.luta.alternar_guarda()
	elif evento.is_action_pressed("agachar"):
		humano.agachar_ou_rolar()
	elif evento.is_action_pressed("pular"):
		humano.pular()


# ---------- luta

## Em guarda: apertar já começa o soco da sequência, e continuar segurando o troca pelo forte. o pulo vira chute, e correr vira esquiva. Devolve se o botão era de luta.
func _lutar(evento: InputEvent) -> bool:
	if evento.is_action("golpe"):
		if evento.is_pressed():
			_golpe_ha = 0.0
			humano.luta.golpear_em_sequencia()
		else:
			_golpe_ha = -1.0
	elif evento.is_action("defender"):
		humano.luta.defender(evento.is_pressed())
	elif evento.is_action_pressed("pular"):
		humano.luta.golpear("chute")
	elif evento.is_action_pressed("correr"):
		humano.luta.esquivar()
	else:
		return false
	return true


func _contar_golpe(delta: float) -> void:
	if _golpe_ha < 0.0:
		return
	_golpe_ha += delta
	if _golpe_ha >= TEMPO_DE_SEGURAR:
		_golpe_ha = -1.0
		humano.luta.golpear_forte(TEMPO_DE_SEGURAR + delta)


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
