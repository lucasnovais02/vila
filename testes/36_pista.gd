extends "res://testes/base.gd"
## Os obstáculos da pista: o jogador passa com o Espaço, com C e com F, e um NPC passa sozinho quando o caminho pede.

const LUGAR := Vector3(-20, 0, 20)
## Obstáculo → altura em que a pessoa fica, e quanto passa do meio dele, em metros.
const PASSA := {"pista_cerca": [0.0, 0.6], "pista_muro_baixo": [1.4, -0.4], "pista_muro_alto": [2.1, -0.4]}

var _quem: Humano
var _peca: Node3D
var _esqueleto: Skeleton3D
## Onde as mãos estavam em cada quadro da manobra, já com a pose final do quadro: {"acao", "andamento", "lado", "onde"}.
var _maos_vistas: Array[Dictionary] = []


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc90"] = {"molde": "feminino", "pecas": {"cabeca": "mulher_p2", "corpo": "mulher_p2"}}
	_quem = mundo.criar("npc90", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	_esqueleto = _quem.find_children("*", "Skeleton3D", true, false)[0]
	_esqueleto.skeleton_updated.connect(_ver_maos)
	for tipo: String in PASSA:
		await _passar(tipo, 1.0)
		await _passar(tipo, 0.4)
	await _rolar()
	await _escada()
	await _esbarrar()
	await _npc()


func _por_peca(tipo: String) -> void:
	_peca = mundo.criar(tipo, Transform3D(Basis.IDENTITY, LUGAR))
	mundo.adicionar(_peca)
	await esperar(0.1)


func _tirar_peca() -> void:
	mundo.retirar(_peca)
	_peca.free()


func _passar(tipo: String, longe: float) -> void:
	await _por_peca(tipo)
	var face := Formas.caixa(_peca).position.z
	await por(_quem, LUGAR + Vector3(0.2, 0, face - longe), LUGAR + Vector3(0.2, 0, 9))
	var alto := _quem.manobra._altura_em(LUGAR + Vector3(0.2, 0, face + 0.03)) # a trave da cerca é mais baixa que o poste
	_maos_vistas.clear()
	_quem.pular()
	conferir("%s a %.1f m: o Espaço passa por ele" % [tipo, longe], _quem.manobra.preso())
	var fundo := await _pe_na_parede(LUGAR.z + face, LUGAR.z + Formas.caixa(_peca).end.z, Formas.caixa(_peca).end.y)
	conferir("%s a %.1f m: o pé não entra na parede" % [tipo, longe], fundo < 0.06, fundo)
	_mao_na_beirada("%s a %.1f m" % [tipo, longe], LUGAR + Vector3(0, alto, face))
	await esperar(0.6)
	var onde := _quem.global_position - LUGAR
	conferir("%s a %.1f m: chegou onde devia" % [tipo, longe], absf(onde.y - PASSA[tipo][0]) < 0.08 and onde.z > PASSA[tipo][1] and onde.z < 2.0, onde)
	conferir("%s a %.1f m: e está livre para andar" % [tipo, longe], _quem.pode_interagir() and animacao(_quem) == "parado", animacao(_quem))
	_tirar_peca()


## Quantos metros a ponta do pé passa da face do obstáculo, abaixo do alto dele, até a manobra acabar.
func _pe_na_parede(face: float, fim: float, alto: float) -> float:
	var fundo := 0.0
	var inicio := Engine.get_physics_frames()
	while _quem.manobra.preso() and Engine.get_physics_frames() - inicio < 360:
		await physics_frame
		for osso in ["Toe.L", "Toe.R"]:
			var p := _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(osso)).origin
			if p.y < LUGAR.y + alto - 0.1 and p.z < fim:
				fundo = maxf(fundo, p.z - face)
	return fundo


func _ver_maos() -> void:
	if not _quem.manobra.preso():
		return
	for lado: String in Braco.LADOS:
		_maos_vistas.append({"acao": _quem.manobra._passo.acao, "andamento": _quem.manobra._tempo / _quem.manobra._dura, "lado": lado,
				"onde": _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone("Fingers" + lado)).origin})


## Enquanto a mão se apoia, ela fica em cima do obstáculo, junto da beirada, sem afundar, sem boiar e sem escorregar.
func _mao_na_beirada(nome: String, beirada: Vector3) -> void:
	var erro := 0.0
	var andou := 0.0
	var primeira: Dictionary[String, Vector3] = {}
	var vezes := 0
	for v in _maos_vistas:
		var janela: Array = Manobra.tabela[v.acao].maos.get(v.lado, [2.0, 2.0])
		if v.andamento < janela[0] or v.andamento > janela[1]:
			continue
		vezes += 1
		var daqui: Vector3 = v.onde - beirada
		erro = maxf(erro, maxf(absf(daqui.y - Braco.ATE_A_PALMA), absf(daqui.z - Manobra.DEPOIS_DA_BEIRADA)))
		andou = maxf(andou, primeira.get_or_add(v.lado, v.onde).distance_to(v.onde))
	conferir("%s: a mão se apoia na beirada" % nome, vezes > 10 and erro < 0.06, [vezes, erro])
	conferir("%s: e não escorrega" % nome, andou < 0.06, andou)


## Cada mão parada tem um degrau, a borda do alto ou a vara. Devolve quanto falta para o apoio mais perto, no pior caso, em metros.
func _mao_no_degrau() -> float:
	var alturas: Array[float] = [LUGAR.y + 2.6]
	for degrau: Node3D in _peca.find_children("Degrau*", "", true, false):
		alturas.append(degrau.global_position.y + 0.02)
	var pior := 0.0
	var antes: Dictionary[String, Vector3] = {}
	for v in _maos_vistas:
		var parada: bool = antes.has(v.lado) and antes[v.lado].distance_to(v.onde) < 0.0005
		antes[v.lado] = v.onde
		if v.acao == "subir_escada" and v.andamento > 0.2 and parada:
			pior = maxf(pior, alturas.map(func(y: float) -> float: return absf(y - v.onde.y)).min())
	return pior


func _rolar() -> void:
	await _por_peca("pista_barra")
	teclado(false)
	await por(_quem, LUGAR + Vector3(0, 0, -3))
	await andar(_quem, Vector3.BACK, 3.0, true)
	conferir("correndo em pé, a barra segura", _quem.global_position.z < LUGAR.z, _quem.global_position.z - LUGAR.z)
	await por(_quem, LUGAR + Vector3(0, 0, -3.2))
	_quem.direcao = Vector3.BACK
	_quem.correndo = true
	await esperar(0.6)
	_quem.agachar_ou_rolar()
	conferir("C correndo rola", animacao(_quem) == "rolar", animacao(_quem))
	await ate(func() -> bool: return not _quem.manobra.preso(), 4.0)
	_quem.direcao = Vector3.ZERO
	_quem.correndo = false
	conferir("e passa por baixo", _quem.global_position.z > LUGAR.z + 0.3, _quem.global_position.z - LUGAR.z)
	teclado(true)
	_tirar_peca()


func _escada() -> void:
	await _por_peca("pista_plataforma")
	var pe := _peca.get_node("Embaixo") as Escada
	await por(_quem, LUGAR + Vector3(0, 0, -1.6), LUGAR)
	_maos_vistas.clear()
	_quem.usar()
	conferir("F sobe a escada", animacao(_quem) == "subir_escada", animacao(_quem))
	await ate(func() -> bool: return not _quem.manobra.preso(), 9.0)
	await esperar(0.3)
	conferir("na escada, cada mão parada está em um degrau", _maos_vistas.size() > 100 and _mao_no_degrau() < 0.05, [_maos_vistas.size(), _mao_no_degrau()])
	conferir("até o alto", absf(_quem.global_position.y - pe.altura) < 0.08, _quem.global_position - LUGAR)
	await por(_quem, LUGAR + Vector3(0, pe.altura, -0.4))
	_quem.usar()
	await ate(func() -> bool: return not _quem.manobra.preso(), 9.0)
	await esperar(0.3)
	conferir("e F desce", _quem.global_position.y < 0.08 and _quem.global_position.z < LUGAR.z - 1.0, _quem.global_position - LUGAR)
	_tirar_peca()


## O que não é obstáculo de passar por cima continua no pulo comum.
func _esbarrar() -> void:
	await por(_quem, LUGAR, LUGAR + Vector3.BACK)
	_quem.pular()
	conferir("sem nada na frente, é o pulo", animacao(_quem) == "pular", animacao(_quem))
	await esperar(1.0)
	var casa := mundo.criar("casinha_lowpoly", Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0, 4)))
	mundo.adicionar(casa)
	await por(_quem, LUGAR + Vector3(1.2, 0, 1), LUGAR + Vector3(1.2, 0, 9))
	await andar(_quem, Vector3.BACK, 1.5)
	_quem.pular()
	conferir("parede de casa não se escala", not _quem.manobra.preso())
	await esperar(1.0)
	mundo.retirar(casa)
	casa.free()
	var outro := pessoa(2)
	await por(outro, LUGAR + Vector3(0, 0, 0.8))
	await por(_quem, LUGAR, LUGAR + Vector3.BACK)
	_quem.pular()
	conferir("nem gente", not _quem.manobra.preso())
	await esperar(1.0)


## Um corredor fechado: a única saída é por cima.
func _npc() -> void:
	var lados: Array[StaticBody3D] = []
	for x: float in [-1.6, 1.6]:
		var parede := StaticBody3D.new()
		var forma := CollisionShape3D.new()
		forma.shape = BoxShape3D.new()
		forma.shape.size = Vector3(1.0, 3.0, 60.0)
		parede.add_child(forma)
		mundo.add_child(parede)
		parede.global_position = LUGAR + Vector3(x, 1.5, -5)
		lados.append(parede)
	for tipo: String in ["pista_cerca", "pista_plataforma"]:
		await _por_peca(tipo)
		var caminhos := get_first_node_in_group(Caminhos.GRUPO) as Caminhos
		caminhos.refazer()
		await _esperar_mapa(caminhos)
		await por(_quem, LUGAR + Vector3(0, 0, -4))
		var destino := LUGAR + (Vector3(0, 0, 4) if tipo == "pista_cerca" else Vector3(0, 2.6, 0.3))
		_quem.cabeca.ir_ate(destino, 0.4)
		await ate(func() -> bool: return _quem.global_position.distance_to(destino) < 0.6, 14.0)
		conferir("%s: o NPC passa sozinho" % tipo, _quem.global_position.distance_to(destino) < 0.6, _quem.global_position - LUGAR)
		_quem.cabeca.parar()
		_tirar_peca()
	for parede in lados:
		parede.free()


## O mapa de caminhos é calculado em tempo real, e o teste roda acelerado.
func _esperar_mapa(caminhos: Caminhos) -> void:
	var antes := caminhos.navigation_mesh
	var inicio := Time.get_ticks_msec()
	while caminhos.navigation_mesh == antes and Time.get_ticks_msec() - inicio < 20000:
		await physics_frame
	await esperar(0.5)
