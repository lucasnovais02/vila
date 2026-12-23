extends "res://testes/base.gd"
## Guarda, golpes, defesa e tombo, pelo teclado e pelo mouse. Cair de um lugar alto e agachar também.

var _a: Humano
var _b: Humano


func testar() -> void:
	await _braco_por_fora()
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	_a = _criar(Vector3(14, 0, 14))
	_b = _criar(Vector3(14, 0, 14.8))
	mundo.definir_jogador(_a)
	await por(_a, Vector3(14, 0, 14), Vector3(14, 0, 15))
	await por(_b, Vector3(14, 0, 14.8), Vector3(14, 0, 14))
	await _golpes()
	await _defesa()
	await _guarda()
	await _com_caixa()
	await _queda()
	await _agachar()
	await teclar(KEY_Q)
	conferir("os modelos de cubos ainda não sabem lutar", await _de_cubos())


func _criar(onde: Vector3) -> Humano:
	Pessoas.npcs["npc%d" % (70 + Pessoas.npcs.size())] = {"molde": "feminino", "pecas": {"cabeca": "mulher_p2", "corpo": "mulher_p2"}}
	var quem := mundo.criar(Pessoas.npcs.keys()[-1], Transform3D(Basis.IDENTITY, onde)) as Humano
	mundo.adicionar(quem)
	return quem


func _golpes() -> void:
	await _mouse(MOUSE_BUTTON_LEFT, 0.05)
	conferir("fora da guarda, o clique não faz nada", not _a.luta.ocupada())
	await teclar(KEY_Q)
	await esperar(0.3)
	conferir("Q entra em guarda", _a.luta.em_guarda and animacao(_a) == "guarda", animacao(_a))
	conferir("em guarda, as mãos fecham", _a.aparencia._dedos != null and _a.aparencia._dedos.active and _a.aparencia._dedos.fechada(".L") > 0.9 and _a.aparencia._dedos.fechada(".R") > 0.9)
	await _mouse(MOUSE_BUTTON_LEFT, 0.05)
	var antes_do_golpe := _b.vida.atual
	await ate(func() -> bool: return _b.vida.atual < antes_do_golpe, 1.5)
	conferir("no acerto, os dois param um instante e quem apanha treme (hitstop)", _a.aparencia.animacoes.speed_scale == 0.0 and _b.aparencia.animacoes.speed_scale == 0.0)
	await esperar(0.2)
	conferir("e voltam a se mexer", _a.aparencia.animacoes.speed_scale > 0.0 and is_zero_approx(_b.aparencia.position.x))
	await esperar(2.0)
	await por(_a, Vector3(14, 0, 14), Vector3(14, 0, 15))
	await por(_b, Vector3(14, 0, 14.8), Vector3(14, 0, 14))
	await _mouse(MOUSE_BUTTON_LEFT, 0.05)
	conferir("tocar é o soco curto", animacao(_a) == "soco_curto", animacao(_a))
	conferir("e só acerta quando o braço chega", not _b.tombo.preso())
	await esperar(0.5)
	conferir("o soco curto balança o outro", animacao(_b) == "levar_golpe" and not _b.tombo.no_chao(), animacao(_b))
	await esperar(1.5)
	conferir("os dois voltam ao normal", not _a.luta.ocupada() and not _b.tombo.preso() and animacao(_a) == "guarda" and animacao(_b) == "parado", [animacao(_a), animacao(_b)])
	await _mouse(MOUSE_BUTTON_LEFT, 0.4)
	conferir("segurar é o soco forte", animacao(_a) == "soco_forte", animacao(_a))
	await esperar(0.9)
	conferir("que derruba", _b.tombo.no_chao() and animacao(_b) == "morrer", animacao(_b))
	var lugar := _b.global_position
	_b.direcao = Vector3.RIGHT
	await esperar(1.2)
	conferir("no chão não anda", _b.global_position.distance_to(lugar) < 0.1, _b.global_position.distance_to(lugar))
	conferir("depois levanta", animacao(_b) == "levantar", animacao(_b))
	_b.direcao = Vector3.ZERO
	await esperar(3.5)
	conferir("e fica em pé", not _b.tombo.preso() and animacao(_b) == "parado", animacao(_b))
	await teclar(KEY_SPACE)
	conferir("em guarda, o pulo vira chute", animacao(_a) == "chute" and _a.is_on_floor(), animacao(_a))
	await esperar(7.0)
	await por(_b, Vector3(14, 0, 16.5))
	_a.luta.golpear("soco_forte")
	await esperar(2.0)
	conferir("de longe não acerta", not _b.tombo.preso())


func _defesa() -> void:
	await por(_b, Vector3(14, 0, 14.8), Vector3(14, 0, 14))
	_b.luta.alternar_guarda()
	_b.luta.defender(true)
	_a.luta.golpear("gancho_de_baixo") # os fortes abrem a guarda: ver o teste 77
	await esperar(2.0)
	conferir("quem se defende de frente não cai", not _b.tombo.preso() and _b.luta.defendendo and _b.aparencia._maos.posando, _b.animador.acao)
	_b.olhar_para(Vector3(14, 0, 20))
	await esperar(0.8)
	_a.luta.golpear("soco_forte")
	await esperar(1.2)
	conferir("pelas costas, cai", _b.tombo.no_chao())
	await esperar(6.0)
	_b.luta.sair_da_guarda()
	await _mouse(MOUSE_BUTTON_RIGHT, 0.0, false)
	conferir("o botão direito defende", _a.luta.defendendo)
	await botao_do_mouse(Vector2(800, 450), false, MOUSE_BUTTON_RIGHT)
	conferir("e soltar abaixa a defesa", not _a.luta.defendendo and _a.luta.em_guarda)
	await teclar(KEY_Q)
	conferir("Q sai da guarda", not _a.luta.em_guarda)


## Em guarda, a pessoa anda para todo lado sem tirar os olhos do outro. Toques seguidos viram uma sequência.
func _guarda() -> void:
	await por(_b, Vector3(14, 0, 16), Vector3(14, 0, 14))
	await por(_a, Vector3(14, 0, 14), Vector3(14, 0, 15))
	_a.luta.alternar_guarda()
	teclado(false)
	for caso: Array in [[Vector3.FORWARD, "guarda_tras"], [Vector3.BACK, "guarda_frente"], [Vector3.RIGHT, "guarda_esquerda"], [Vector3.LEFT, "guarda_direita"]]:
		_a.direcao = caso[0]
		await esperar(0.5)
		var olha := _a.global_basis.z.dot((_b.global_position - _a.global_position).normalized())
		conferir("andando em guarda: %s, sem virar as costas" % caso[1], animacao(_a) == caso[1] and olha > 0.9, [animacao(_a), olha])
	_a.direcao = Vector3.ZERO
	teclado(true)
	await por(_a, Vector3(14, 0, 14), Vector3(14, 0, 15))
	await por(_b, Vector3(14, 0, 14.8), Vector3(14, 0, 14))
	_b.vida.atual = Vida.TOTAL
	for golpe: String in ["soco_curto", "direto", "gancho", "gancho_de_baixo"]:
		_a.luta.golpear_em_sequencia()
		conferir("a sequência tem %s" % golpe, _a.luta._ultimo == golpe or _a.luta._seguinte == golpe, [_a.luta._ultimo, _a.luta._seguinte])
		await ate(func() -> bool: return _a.luta._ultimo == golpe and _a.luta._acertou, 2.0) # o clique seguinte só vale depois do acerto, ou pouco antes
	await esperar(0.5)
	conferir("os quatro acertam, e o último derruba", _b.tombo.no_chao() and _b.vida.atual == Vida.TOTAL - 4, _b.vida.atual)
	await esperar(6.0)
	await por(_b, Vector3(14, 0, 14.8), Vector3(14, 0, 14))
	await por(_a, Vector3(14, 0, 14), Vector3(14, 0, 15))
	_b.luta.alternar_guarda()
	_a.luta.golpear("soco_forte")
	await esperar(0.5)
	_b.manobra.esquivar()
	await esperar(1.5)
	conferir("quem esquiva não é acertado", _b.vida.atual == Vida.TOTAL - 4 and _b.global_position.z > 15.8, [_b.vida.atual, _b.global_position.z])
	_b.luta.sair_da_guarda()
	_a.luta.sair_da_guarda()
	await por(_b, Vector3(14, 0, 14.8), Vector3(14, 0, 20))
	_a.luta.alternar_guarda()
	_a.luta.golpear("chute")
	await esperar(1.3)
	conferir("pelas costas, cai de bruços", animacao(_b) == "cair_de_frente", animacao(_b))
	_a.luta.sair_da_guarda()
	await esperar(6.5)
	conferir("e levanta dali", not _b.tombo.preso())
	_b.reviver()


func _com_caixa() -> void:
	var caixa := objeto("caixa") as Carregavel
	await por_objeto(caixa, Vector3(14.4, 0, 14.8))
	_b.carregador.pegar(caixa)
	_a.luta.alternar_guarda()
	_a.luta.golpear("chute")
	await esperar(1.5)
	conferir("quem cai larga a caixa", _b.tombo.no_chao() and _b.carregador.item == null)
	_a.luta.sair_da_guarda()
	await esperar(6.0)


func _queda() -> void:
	for caso: Array in [[0.8, "parado"], [2.0, "aterrissar"], [4.5, "morrer"]]:
		await por(_b, Vector3(16, 0, 18))
		_b.global_position.y = caso[0]
		await esperar(0.05)
		await ate(func() -> bool: return _b.is_on_floor(), 2.0)
		await esperar(0.1)
		conferir("cair de %.1f m: %s" % caso, (animacao(_b) == caso[1]) == (caso[1] != "parado") or not _b.tombo.preso(), animacao(_b))
	await esperar(8.5)
	conferir("e levanta da queda", not _b.tombo.preso() and animacao(_b) == "parado", animacao(_b))


func _agachar() -> void:
	var teto := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(1.5, 0.2, 1.5)
	teto.add_child(forma)
	cena.add_child(teto)
	teto.global_position = Vector3(20, 1.45, 14)
	await por(_a, Vector3(20, 0, 12.5))
	await andar(_a, Vector3.BACK, 1.5)
	conferir("em pé, bate no obstáculo", _a.global_position.z < 13.2, _a.global_position.z)
	teclado(true)
	await teclar(KEY_C)
	await esperar(0.3)
	conferir("C agacha", _a.agachado and animacao(_a) == "agachado", animacao(_a))
	teclado(false)
	await andar(_a, Vector3.BACK, 2.0)
	conferir("agachada, passa por baixo", _a.global_position.z > 13.4, _a.global_position.z)
	conferir("e não fica em pé ali", not _a.em_pe() and _a.agachado)
	await andar(_a, Vector3.BACK, 2.5)
	conferir("do outro lado, fica", _a.em_pe() and not _a.agachado)
	teto.free()
	teclado(true)


func _de_cubos() -> bool:
	mundo.definir_jogador(pessoa(1))
	await quadros()
	await teclar(KEY_Q)
	return not jogador.luta.em_guarda


func _mouse(botao: MouseButton, segundos: float, solta := true) -> void:
	await botao_do_mouse(Vector2(800, 450), true, botao)
	await esperar(segundos)
	if solta:
		await botao_do_mouse(Vector2(800, 450), false, botao)


## Defendendo, o braço de trás não atravessa o peito: o tronco vira para a frente. Em guarda ele fica a uns 60 graus. Relatado pelo dono.
func _braco_por_fora() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc91"] = {"molde": "feminino", "pecas": {"cabeca": "mulher_p2", "corpo": "mulher_p2"}}
	var quem := mundo.criar("npc91", Transform3D(Basis.IDENTITY, Vector3(-20, 0, 20))) as Humano
	mundo.adicionar(quem)
	quem.cabeca.definir_rotina("")
	await esperar(0.3)
	quem.luta.alternar_guarda()
	await esperar(0.6)
	quem.luta.defender(true)
	await esperar(0.5)
	var esqueleto: Skeleton3D = quem.find_children("*", "Skeleton3D", true, false)[0]
	var visto := {"lado": 0.0, "vezes": 0}
	esqueleto.skeleton_updated.connect(func() -> void:
		var peito := esqueleto.find_bone("Chest")
		var frente: Vector3 = quem.aparencia.global_basis.inverse() * esqueleto.global_basis * (esqueleto.get_bone_global_pose(peito).basis * esqueleto.get_bone_global_rest(peito).basis.inverse()) * Vector3.BACK
		visto.lado = maxf(visto.lado, absf(rad_to_deg(atan2(frente.x, frente.z))))
		visto.vezes += 1)
	await esperar(1.5)
	conferir("defendendo, o peito fica de frente", visto.vezes > 10 and visto.lado < 35.0, visto)
	# achado pelo vigia: ao soltar, as mãos davam um salto
	var passo := {"antes": {}, "maior": 0.0}
	esqueleto.skeleton_updated.connect(func() -> void:
		for osso: String in ["Hand.L", "Hand.R"]:
			var onde := esqueleto.get_bone_global_pose(esqueleto.find_bone(osso)).origin
			passo.maior = maxf(passo.maior, onde.distance_to(passo.antes.get(osso, onde)))
			passo.antes[osso] = onde)
	quem.luta.defender(false)
	await esperar(0.5)
	conferir("soltando a defesa, as mãos voltam sem salto", passo.antes.size() == 2 and passo.maior < 0.15, passo.maior)
	mundo.retirar(quem)
	quem.free()
