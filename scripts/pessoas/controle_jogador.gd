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
## Quanto a face que o mouse toca pode olhar para cima e ainda ser uma parede.
const EM_PE := 0.5
## Os gestos que aparecem na roda, na ordem. O modelo pode não saber todos.
const GESTOS := {"acenar": "gestos.acenar", "chamar": "gestos.chamar", "apontar": "gestos.apontar", "comemorar": "gestos.comemorar", "concordar": "gestos.concordar", "negar": "gestos.negar"}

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
## Quem manda na mira do arremesso: o último que se mexeu, entre o mouse e as teclas de andar. Quem mira andando só usa o mouse, e até ele se mexer a mira fica para a frente.
var _mira_com_o_mouse := false
var _curva := Curva.new()
var _anel := Anel.new()
var _fantasma := Fantasma.new()
## Há quanto tempo o botão de pegar está apertado com algo nas mãos. Negativo se não está. Passando de TEMPO_DE_SEGURAR, escolhe onde pôr.
var _por_ha := -1.0
## Onde o mouse, ou a roda dele, mandou pôr. Infinito, vale o lugar que a pessoa escolheria.
var _por_em := Vector3.INF
## Em radianos. Sem número até a roda girar: vale o melhor para a mão.
var _por_virado := NAN
var _plano := {}

@onready var _dica_pegar: Label3D = $DicaPegar
@onready var _dica_usar: Label3D = $DicaUsar
@onready var _roda: Roda = %Roda


func _ready() -> void:
	add_child(_curva)
	add_child(_anel)
	add_child(_fantasma)


## Quem troca de corpo larga a mão de quem levava.
func assumir(novo: Humano) -> void:
	novo.carregador.soltar_mao()
	largar()
	humano = novo
	humano.cabeca.ligada = false


## Ninguém fica com o teclado, e quem estava com ele volta a decidir sozinho.
func largar() -> void:
	if humano != null:
		humano.carregador.soltar_mao()
		humano.direcao = Vector3.ZERO
		humano.correndo = false
		humano.luta.sair_da_guarda()
		humano.arremesso.desistir()
		humano.parar_de_encarar()
		humano.cabeca.ligada = true
	humano = null
	_encarando = false
	_segurando = ""
	_golpe_ha = -1.0
	_por_ha = -1.0
	_esconder_avisos()


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_PAUSED:
		_esconder_avisos()


func _esconder_avisos() -> void:
	if is_node_ready(): # o mapa escolhe o jogador antes disso
		for aviso: Node3D in [_dica_pegar, _dica_usar, _curva, _anel, _fantasma]:
			aviso.hide()


func _physics_process(delta: float) -> void:
	if humano == null:
		return
	_contar_tempo(delta)
	_contar_golpe(delta)
	humano.direcao = camera.direcao_das_teclas()
	humano.correndo = Input.is_action_pressed("correr")
	if humano.arremesso.mira_andando():
		_encarando = false # quem diz para onde olha é a mira. Se a tecla continua apertada, volta a valer depois
	else:
		_encarar(Input.is_action_pressed("encarar"))
	_mirar()
	_escolher_onde_por(delta)
	if humano.luta.em_guarda and Input.is_action_pressed("defender"):
		humano.luta.defender(true, true) # apertado no meio de um golpe ou de um tombo, vale assim que der
	_anel.marcar(humano.luta.alvo())
	_mostrar_dica(_dica_pegar, "pegar", Interagivel.Modo.PEGAR)
	_mostrar_dica(_dica_usar, "usar", Interagivel.Modo.USAR)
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
	if humano.arremesso.mirando():
		_na_mira(evento)
		return
	if _por_ha >= 0.0 and _ao_por(evento):
		return
	if humano.luta.em_guarda and _lutar(evento):
		# de cima, o botão que defende não gira a câmera. De perto, faz os dois, e soltar sempre chega a ela, para o giro não ficar preso
		if not evento.is_action("defender") or evento.is_pressed() and not camera.terceira_pessoa:
			get_viewport().set_input_as_handled()
		return
	if evento.is_action_pressed("pegar"):
		if humano.carregador.item != null and humano.carregador.pega.sabe() and humano.pode_interagir() and not humano.agachado:
			_por_ha = 0.0
			_por_em = Vector3.INF
			_por_virado = NAN
			_plano = {}
		else:
			humano.pegar_ou_soltar()
	elif evento.is_action_pressed("usar"):
		_apertar("usar", _opcoes_do_alvo())
	elif evento.is_action_pressed("golpe"):
		humano.uso.usar() # fora da guarda, o mesmo botão usa o que está na mão
	elif evento.is_action_pressed("arremessar"):
		_mira_com_o_mouse = false
		humano.arremesso.mirar(true)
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


# ---------- escolher onde pôr

## Um toque só abre as mãos. Segurando, soltar põe no lugar mostrado, e o botão de defender desiste. Devolve se o botão era disto.
func _ao_por(evento: InputEvent) -> bool:
	var escolhendo := _por_ha >= TEMPO_DE_SEGURAR
	if evento.is_action_released("pegar"):
		var plano := _plano
		_parar_de_escolher()
		if not escolhendo:
			humano.pegar_ou_soltar()
		elif not humano.carregador.pega.por_conforme(plano):
			humano.fala.dizer(Textos.de("falas.nao_da_ali"))
		return true
	if not escolhendo:
		return false
	if evento is InputEventMouseMotion and evento.button_mask == 0:
		var achado := _o_que_o_mouse_toca()
		if not achado.is_empty():
			_por_em = achado.position
		return false
	var gira := int(evento.is_pressed() and evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_WHEEL_UP) - int(evento.is_pressed() and evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_WHEEL_DOWN)
	if gira != 0 and _fantasma.visible:
		if not is_finite(_por_virado):
			_por_virado = _fantasma.global_rotation.y
		if not _por_em.is_finite():
			_por_em = _fantasma.global_transform * Formas.caixa(humano.carregador.item).get_center()
		_por_virado += gira * deg_to_rad(Pega.tabela.gira_de)
	elif evento.is_action_pressed("defender"):
		_parar_de_escolher()
	elif gira == 0:
		return false
	get_viewport().set_input_as_handled() # a roda mudaria o zoom, e o botão direito giraria a câmera
	return true


func _parar_de_escolher() -> void:
	_por_ha = -1.0
	_fantasma.hide()


func _escolher_onde_por(delta: float) -> void:
	if _por_ha < 0.0:
		return
	if humano.carregador.item == null or not humano.pode_interagir() or not Input.is_action_pressed("pegar"): # também se soltou com o jogo pausado
		_parar_de_escolher()
		return
	_por_ha += delta
	if _por_ha < TEMPO_DE_SEGURAR:
		return
	var pega := humano.carregador.pega
	_plano = pega.planos.plano_para(_por_em, _por_virado) if _por_em.is_finite() else pega.planos.plano_de_agora()
	if not _plano.is_empty():
		_fantasma.mostrar(humano.carregador.item, _plano.alvo, true)
	elif _por_em.is_finite():
		_fantasma.mostrar(humano.carregador.item, pega.planos.onde_ficaria(_por_em, _por_virado if is_finite(_por_virado) else humano.rotation.y), false)
	else:
		_fantasma.hide()


# ---------- arremesso

## Mirando, soltar joga. O botão de pegar, ou o de defender, desiste. O resto espera.
func _na_mira(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion:
		_mira_com_o_mouse = _mira_com_o_mouse or evento.button_mask == 0 or camera.terceira_pessoa # de perto, girar a câmera também mira
	elif evento.is_action_released("arremessar"):
		humano.arremesso.jogar()
	elif evento.is_action_pressed("pegar") or evento.is_action_pressed("defender"):
		humano.arremesso.desistir()
		get_viewport().set_input_as_handled() # o botão direito giraria a câmera


## Com as teclas, para aquele lado e com toda a força. Com o mouse, até onde ele aponta. Quem mira andando usa as teclas para andar.
func _mirar() -> void:
	var arremesso := humano.arremesso
	if arremesso.mirando() and not Input.is_action_pressed("arremessar"):
		arremesso.desistir() # soltou com o jogo pausado
	_curva.visible = arremesso.mirando()
	camera.adiante = Vector3.ZERO
	if not arremesso.mirando():
		return
	if humano.direcao != Vector3.ZERO and not arremesso.mira_andando():
		_mira_com_o_mouse = false
		arremesso.apontar(humano.direcao)
	elif _mira_com_o_mouse:
		var face := _face_no_mouse()
		var ate := ((face if face.is_finite() else _ponto_do_mouse()) - humano.global_position).slide(Vector3.UP)
		arremesso.apontar(ate, ate.length(), face)
	var conta := arremesso.trajetoria()
	_curva.mostrar(conta)
	if not _mira_com_o_mouse and not camera.terceira_pessoa: # com o mouse, o lugar já está na tela, e a câmera andando mudaria para onde ele aponta
		camera.adiante = (conta.fim - humano.global_position).slide(Vector3.UP) / 2.0


## No plano do chão em que a pessoa pisa.
func _ponto_do_mouse() -> Vector3:
	var mouse := get_viewport().get_mouse_position()
	var raio := camera.project_ray_normal(mouse)
	var ponto: Variant = Plane(Vector3.UP, humano.global_position.y).intersects_ray(camera.project_ray_origin(mouse), raio)
	if ponto == null and humano.arremesso.mira_andando(): # acima do horizonte, na câmera de perto: para aquele lado, longe
		return humano.global_position + raio.slide(Vector3.UP).normalized() * LONGE
	return ponto if ponto != null else humano.global_position + humano.global_basis.z * LONGE


## Onde o mouse toca uma parede ou outra face em pé, ou infinito: mirar nela é mirar naquele ponto, e não no chão atrás.
func _face_no_mouse() -> Vector3:
	var achado := _o_que_o_mouse_toca()
	return achado.position if not achado.is_empty() and absf(achado.normal.y) < EM_PE else Vector3.INF


func _o_que_o_mouse_toca() -> Dictionary:
	var mouse := get_viewport().get_mouse_position()
	var de := camera.project_ray_origin(mouse)
	var fora: Array[RID] = [humano.get_rid()]
	if humano.carregador.item != null:
		fora.append(humano.carregador.item.get_rid())
	var consulta := PhysicsRayQueryParameters3D.create(de, de + camera.project_ray_normal(mouse) * LONGE, humano.collision_mask, fora)
	return humano.get_world_3d().direct_space_state.intersect_ray(consulta)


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
	if _golpe_ha >= Luta.regras.segurar_para_o_forte:
		_golpe_ha = -1.0
		humano.luta.golpear_forte(Luta.regras.segurar_para_o_forte + delta)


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
			opcoes.append(Opcao.new(Textos.de(GESTOS[gesto]), humano.gesticular.bind(gesto),
					"" if humano.pode_gesticular(gesto) else Textos.de("gestos.maos_ocupadas")))
	return opcoes


func _mostrar_dica(dica: Label3D, comando: String, modo: Interagivel.Modo) -> void:
	var alvo := humano.interator.alvo(modo) if humano.pode_interagir() else null
	dica.visible = alvo != null and alvo.mostra_dica()
	if dica.visible:
		dica.text = "%s  %s" % [Teclas.nome(comando), Textos.de(alvo.acao)]
		dica.global_position = alvo.global_position + Vector3.UP * ALTURA_DA_DICA
