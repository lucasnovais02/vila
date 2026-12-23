extends "res://testes/base.gd"
## Jogar o que está nas mãos, com a tecla T: a curva mostrada acerta, o peso manda na distância e no dano, a defesa segura, e nada atravessa parede nem se perde.

const LUGAR := Vector3(-20, 0, 20)
const OBJETOS: Array[String] = ["graveto", "caneca", "espada", "caixa"]
## Quem joga: com o movimento novo, com um que já existia, e sem dedos, que joga tudo com os dois braços.
const CORPOS := {"npc80": {"molde": "masculino", "pecas": {"cabeca": "careca_homem_2", "corpo": "homem_p9"}}, "npc81": {"molde": "feminino", "pecas": {"cabeca": "mulher_p5", "corpo": "mulher_p5"}}}
## Metros entre onde a curva dizia e onde bateu.
const ERRO := 0.3

var _quem: Humano
var _item: Carregavel


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	for nome: String in CORPOS:
		Pessoas.npcs[nome] = CORPOS[nome]
		_quem = mundo.criar(nome, Transform3D(Basis.IDENTITY, LUGAR)) as Humano
		mundo.adicionar(_quem)
		mundo.definir_jogador(_quem)
		esvaziar(LUGAR, _quem) # só depois, para o mapa nunca ficar sem jogador
		await _alcance(nome)
		if nome == "npc80":
			await _correndo()
			await _teclado()
			await _mouse()
			await _parede()
			await _pessoas()
			await _progresso()


func _dar(tipo: String) -> void:
	if is_instance_valid(_item):
		mundo.itens.erase(_item)
		_item.queue_free()
	_quem.carregador.entregar()
	_quem.arremesso.desistir()
	_item = mundo.criar(tipo, _quem.global_transform) as Carregavel
	mundo.adicionar(_item)
	_quem.carregador.pegar(_item, true)
	await esperar(0.5)


## Segura e solta o T. Devolve a conta que valeu.
func _jogar(mirando := 0.6) -> Dictionary:
	await segurar(KEY_T)
	await esperar(mirando)
	await soltar(KEY_T)
	return _quem.arremesso._mira


## Do voo até a primeira batida: onde o meio do objeto estava.
func _onde_bate() -> Vector3:
	await ate(_item.voando, 1.0)
	var onde := _item.meio()
	for i in 300:
		if not _item.voando() or _item._voo._tocou:
			break
		onde = _item.meio()
		await physics_frame
	return onde


func _alcance(nome: String) -> void:
	var longe := {}
	for tipo in OBJETOS:
		await por(_quem, LUGAR, LUGAR + Vector3.BACK * 5.0)
		await _dar(tipo)
		await segurar(KEY_T)
		await esperar(0.6)
		var braco: Vector3 = _quem.global_transform.affine_inverse() * _item.meio()
		conferir("%s, %s: mirando, com a curva à vista" % [nome, tipo], _quem.arremesso.mirando() and controle._curva.visible)
		await soltar(KEY_T)
		var conta: Dictionary = _quem.arremesso._mira
		var espera := 0
		while not _item.voando() and espera < 120:
			espera += 1
			await physics_frame
		var saiu := _item.meio()
		var rapidez := _item.linear_velocity.length()
		var bateu := await _onde_bate()
		var erro := bateu.distance_to(conta.fim)
		longe[tipo] = (bateu - LUGAR).length()
		conferir("%s, %s: a curva acerta onde cai" % [nome, tipo], erro < ERRO, erro)
		conferir("%s, %s: sai de perto de onde a curva começa" % [nome, tipo], saiu.distance_to(conta.pontos[0]) < 0.25, saiu - conta.pontos[0])
		await ate(func() -> bool: return not _item.voando(), 6.0)
		await esperar(1.0)
		conferir("%s, %s: para, e dá para pegar de novo" % [nome, tipo], _item.linear_velocity.length() < 0.1 and _item.pegar.monitorable and _item.global_position.y > -0.05, _item.global_position)
		conferir("%s, %s: ela volta ao normal" % [nome, tipo], not _quem.arremesso.preso() and _quem.pode_interagir() and animacao(_quem) == "parado", animacao(_quem))
		print("MEDIDA %s %-8s %.1f kg: sai a %.1f m/s, cai a %.2f m, erro da curva %.0f cm, %.2f s do botão à soltura, para a %.2f m. Mirando, em %.2v; saiu a %.2v do previsto" % [nome, tipo, _item.mass, rapidez, longe[tipo], erro * 100.0, espera / 60.0, _item.global_position.distance_to(LUGAR), braco, _quem.global_basis.inverse() * (saiu - conta.pontos[0])])
	conferir("%s: o leve vai longe e o pesado, perto" % nome, longe.graveto > longe.espada + 0.5 and longe.espada > longe.caixa + 1.0, longe)


## Vindo de uma corrida, o corpo entra na mira aos poucos. Já entrou de uma vez, com o pé a 50 m/s.
func _correndo() -> void:
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 5.0)
	await _dar("graveto")
	var esqueleto := _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var pe := func() -> Vector3: return _quem.to_local(esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("Foot.L")).origin)
	await segurar(KEY_SHIFT)
	await segurar(KEY_D)
	await esperar(0.7)
	Input.parse_input_event(_tecla(KEY_T))
	var pior := 0.0
	var antes: Vector3 = pe.call()
	for i in 30:
		await process_frame
		var agora: Vector3 = pe.call()
		pior = maxf(pior, agora.distance_to(antes) * Engine.physics_ticks_per_second)
		antes = agora
	conferir("mirar correndo não dá um salto no corpo", _quem.arremesso.mirando() and pior < 18.0, pior)
	for tecla: Key in [KEY_D, KEY_SHIFT, KEY_T]:
		await soltar(tecla)
	await esperar(3.0)


func _tecla(qual: Key) -> InputEventKey:
	var evento := InputEventKey.new()
	evento.physical_keycode = qual
	evento.pressed = true
	return evento


func _teclado() -> void:
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 5.0)
	await _dar("graveto")
	var onde := _quem.global_position
	await segurar(KEY_T)
	await segurar(KEY_D)
	await esperar(0.6)
	var rumo: Vector3 = _quem.arremesso.trajetoria().fim - onde
	await esperar(1.0)
	conferir("a câmera vai até o meio do caminho, e o lugar em que cai cabe em uma tela larga", (camera._foco - onde - camera.adiante).slide(Vector3.UP).length() < 0.1 and camera.adiante.length() * 2.0 < camera.size * 16.0 / 9.0 and camera.adiante.length() > 2.0, [camera.adiante, camera._foco - onde])
	conferir("mirando, as teclas de andar viram a mira, e ela não anda", _quem.global_position.distance_to(onde) < 0.05 and rumo.slide(Vector3.UP).normalized().dot(camera.direcao_das_teclas()) > 0.98, rumo)
	await soltar(KEY_D)
	await teclar(KEY_E)
	conferir("sem mirar, a câmera volta para ela", camera.adiante == Vector3.ZERO)
	conferir("E desiste, e o graveto continua na mão", not _quem.arremesso.preso() and _quem.carregador.item == _item and not controle._curva.visible)
	await soltar(KEY_T)
	await esperar(0.5)
	conferir("soltar depois não joga", _quem.carregador.item == _item and animacao(_quem) == "parado")
	await segurar(KEY_T)
	await botao_do_mouse(Vector2(800, 400), true, MOUSE_BUTTON_RIGHT)
	conferir("o botão direito também desiste", not _quem.arremesso.preso() and _quem.carregador.item == _item)
	await botao_do_mouse(Vector2(800, 400), false, MOUSE_BUTTON_RIGHT)
	await soltar(KEY_T)
	await _jogar(0.0)
	await ate(_item.voando, 1.0)
	conferir("um toque só também joga", _item.voando())
	await ate(func() -> bool: return not _item.voando(), 6.0)
	await teclar(KEY_T)
	await esperar(0.3)
	conferir("de mãos vazias, T não faz nada", not _quem.arremesso.preso() and animacao(_quem) == "parado")
	# no Modo Editor o T é da hora
	await _dar("graveto")
	var hora := relogio.texto()
	await teclar(KEY_F1)
	await teclar(KEY_T)
	conferir("no Modo Editor, T adianta a hora e não mira", relogio.texto() != hora and not _quem.arremesso.preso(), [hora, relogio.texto()])
	await teclar(KEY_F1)
	await esperar(0.3)
	conferir("e não joga nada", not _item.voando())
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 5.0)
	await _dar("graveto")
	# apanhar no meio da mira
	await segurar(KEY_T)
	await esperar(0.4)
	_quem.tombo.balancar()
	conferir("apanhar tira da mira, sem perder o que segura", not _quem.arremesso.preso() and _quem.carregador.item == _item)
	await soltar(KEY_T)
	await esperar(2.0)


func _mouse() -> void:
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 5.0)
	camera.centralizar(_quem)
	await _dar("caneca")
	await segurar(KEY_T)
	var ate_la := LUGAR + Vector3(1.5, 0, 2.5)
	await mover_mouse(camera.unproject_position(ate_la) + Vector2.ONE)
	await mover_mouse(camera.unproject_position(ate_la))
	await esperar(0.8)
	await mover_mouse(camera.unproject_position(ate_la))
	await esperar(0.2)
	await soltar(KEY_T)
	var bateu := await _onde_bate()
	conferir("com o mouse, cai perto de onde ele aponta", bateu.slide(Vector3.UP).distance_to(ate_la.slide(Vector3.UP)) < 0.35, bateu - ate_la)
	await esperar(2.0)


func _parede() -> void:
	var muro := StaticBody3D.new() # alto, para nada passar por cima, e fino, para ser fácil de atravessar
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(6, 6, 0.15)
	muro.add_child(forma)
	muro.position = LUGAR + Vector3(0, 3, 3)
	cena.add_child(muro)
	var frente := muro.position.z - 0.075
	for perto: float in [2.0, 0.6, 0.0]:
		for tipo in OBJETOS:
			var quem_em := Vector3(LUGAR.x, 0, frente - 0.25 - perto)
			await _dar(tipo)
			await por(_quem, quem_em, quem_em + Vector3.BACK)
			await _jogar()
			var passou := -INF
			for i in 150:
				if _quem.carregador.item == null:
					passou = maxf(passou, _item.meio().z - frente)
				await physics_frame
			conferir("%s, a %.1f m do muro: bate e volta" % [tipo, perto], passou < 0.02 and _quem.carregador.item == null, passou)
	muro.queue_free()
	# uma caixa no caminho também rebate
	var caixa := mundo.criar("caixa_grande", Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0, 2.5)))
	mundo.adicionar(caixa)
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 5.0)
	await _dar("caneca")
	await segurar(KEY_T)
	controle.set_physics_process(false) # sem o mouse nem as teclas mandando na mira
	_quem.arremesso.apontar(Vector3.BACK, 2.4)
	await esperar(0.5)
	await soltar(KEY_T)
	controle.set_physics_process(true)
	await _onde_bate()
	await esperar(3.0)
	conferir("bate na caixa grande e não entra nela", not Formas.caixa(caixa).grow(-0.02).has_point(caixa.to_local(_item.meio())), caixa.to_local(_item.meio()))
	mundo.retirar(caixa)
	caixa.queue_free()


func _pessoas() -> void:
	Pessoas.npcs["npc82"] = {"molde": "masculino", "pecas": {"cabeca": "careca_homem_2", "corpo": "homem_p8"}}
	var alvo := mundo.criar("npc82", Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0, 2))) as Humano
	mundo.adicionar(alvo)
	alvo.cabeca.definir_rotina("")
	var danos := {}
	for tipo in OBJETOS:
		danos[tipo] = await _acertar(alvo, tipo, true)
		conferir("%s: machuca quem está na frente, e ele reage" % tipo, danos[tipo] > 0 and alvo.tombo.preso(), [danos[tipo], animacao(alvo)])
		conferir("%s: e não fica dentro dele" % tipo, _item.meio().slide(Vector3.UP).distance_to(alvo.global_position.slide(Vector3.UP)) > 0.2)
		print("MEDIDA dano de %s: %d, %s" % [tipo, danos[tipo], animacao(alvo)])
		await ate(func() -> bool: return not alvo.tombo.preso(), 8.0)
	conferir("o pesado machuca mais", danos.caixa > danos.espada and danos.espada > danos.graveto, danos)
	# de costas, defendendo não adianta. De frente, segura
	for tipo in OBJETOS:
		var de_frente := await _acertar(alvo, tipo, true, true)
		conferir("%s: a defesa segura" % tipo, de_frente == 0 and not alvo.tombo.preso() and alvo.luta.defendendo)
		await esperar(1.0)
		conferir("%s: e ele cai ali mesmo" % tipo, _item.meio().y < 0.3 and _item.meio().distance_to(alvo.global_position) < 1.2, _item.meio() - alvo.global_position)
	var pelas_costas := await _acertar(alvo, "graveto", false, true)
	conferir("pelas costas, a defesa não segura", pelas_costas > 0, pelas_costas)
	await ate(func() -> bool: return not alvo.tombo.preso(), 8.0)
	alvo.luta.sair_da_guarda()
	# parado no chão, ou empurrado devagar, não machuca
	alvo.vida.atual = Vida.TOTAL
	await _dar("caixa")
	_quem.carregador.soltar()
	await por_objeto(_item, alvo.global_position + Vector3(0, 0, -0.8))
	_item.linear_velocity = Vector3(0, 0, 2.0)
	await esperar(1.0)
	conferir("rolando devagar, não machuca", alvo.vida.atual == Vida.TOTAL and not alvo.tombo.preso(), alvo.vida.atual)
	mundo.retirar(alvo)
	alvo.queue_free()
	var boneco := mundo.criar("boneco_de_treino", Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0, 2))) as Boneco
	mundo.adicionar(boneco)
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 5.0)
	await _dar("espada")
	await _jogar()
	await _onde_bate()
	await esperar(0.1)
	conferir("o boneco de treino também apanha", boneco.vida.atual < Vida.TOTAL, boneco.vida.atual)
	mundo.retirar(boneco)
	boneco.queue_free()


## Quanto dano fez.
func _acertar(alvo: Humano, tipo: String, de_frente: bool, defendendo := false) -> int:
	alvo.vida.atual = Vida.TOTAL
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 5.0)
	var dele := LUGAR + Vector3(0, 0, 1.3 if tipo == "caixa" else 2.0)
	alvo.velocity = Vector3.ZERO
	await por(alvo, dele, dele + (Vector3.FORWARD if de_frente else Vector3.BACK))
	if defendendo and not alvo.luta.em_guarda:
		alvo.luta.alternar_guarda()
	alvo.luta.defender(defendendo)
	await _dar(tipo)
	alvo.passo.virar_ja(alvo.global_position + (Vector3.FORWARD if de_frente else Vector3.BACK))
	await _jogar()
	conferir("%s: a curva avisa que vai acertar alguém" % tipo, _quem.arremesso._mira.alvo == alvo, _quem.arremesso._mira.alvo)
	await _onde_bate()
	await esperar(0.15)
	return Vida.TOTAL - alvo.vida.atual


func _progresso() -> void:
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 5.0)
	await _dar("caneca")
	await _jogar()
	await ate(_item.voando, 1.0)
	await esperar(0.4)
	var no_ar := _item.meio()
	conferir("está no alto", no_ar.y > 1.0 and _item.voando(), no_ar)
	var guardado := _item.guardar()
	await esperar(3.0)
	_item.restaurar(guardado, mundo)
	conferir("volta para onde estava no ar", _item.meio().distance_to(no_ar) < 0.1)
	await esperar(2.0)
	conferir("cai dali e dá para pegar", _item.global_position.y > -0.05 and _item.meio().y < 0.2 and _item.pegar.monitorable and _item.meio().slide(Vector3.UP).distance_to(no_ar.slide(Vector3.UP)) < 0.3, _item.meio() - no_ar)
	# guardar no meio do voo não estraga o voo
	await _dar("caneca")
	await _jogar()
	await ate(_item.voando, 1.0)
	_item.restaurar(_item.guardar(), mundo)
	conferir("restaurado no meio do voo, deixa de voar", not _item.voando() and not _item.contact_monitor and not _item.continuous_cd)
