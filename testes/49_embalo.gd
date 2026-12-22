extends "res://testes/base.gd"
## Correndo e andando para cima de uma cerca: quem salta no_embalo não perde velocidade, a mão não escorrega e sai no passo. E a cambalhota solta antes do fim.

const LUGAR := Vector3(-20, 0, 20)
## Quanto a velocidade pode cair, e quanto a mão apoiada pode andar, em metros.
const CAI := 0.15
const ESCORREGA := 0.03
const CORPOS := {"npc88": ["homem", {}], "npc89": ["feminino", {"cabeca": "careca_mulher", "corpo": "mulher_p5"}]}

var _quem: Humano
var _esqueleto: Skeleton3D
var _mao := Vector3.ZERO


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	var cerca := mundo.criar("pista_cerca", Transform3D(Basis.IDENTITY, LUGAR))
	mundo.adicionar(cerca)
	for nome: String in CORPOS:
		Pessoas.npcs[nome] = {"molde": CORPOS[nome][0], "pecas": CORPOS[nome][1], "no_embalo": true}
		_quem = mundo.criar(nome, Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0, -5))) as Humano
		mundo.adicionar(_quem)
		_quem.cabeca.definir_rotina("")
		_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
		_esqueleto.skeleton_updated.connect(func() -> void: _mao = _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone("Hand.L")).origin)
		for longe: float in [1.2, 0.8]:
			await _passar(nome, true, longe)
			await _passar(nome, false, longe)
		await _parar_no_fim(nome)
		await _rolar(nome)
		mundo.retirar(_quem)
		_quem.free()


func _ir_ate_a_cerca(correndo: bool, longe: float) -> void:
	await por(_quem, LUGAR + Vector3(0, 0, -4), LUGAR + Vector3(0, 0, 9))
	_quem.direcao = Vector3.BACK
	_quem.correndo = correndo
	await ate(func() -> bool: return _quem.global_position.z > LUGAR.z - longe, 6.0)
	_quem.pular()


func _passar(nome: String, correndo: bool, longe: float) -> void:
	await _ir_ate_a_cerca(correndo, longe)
	var qual := "%s, %s, a %.1f m" % [nome, "correndo" if correndo else "andando", longe]
	conferir("%s: salta" % qual, _quem.manobra.preso())
	var pedida := _quem.passo.velocidade_maxima()
	var antes := _quem.global_position.z
	var lenta := INF
	var apoiou := Vector3.INF
	var andou := 0.0
	for i in 90:
		await physics_frame
		if i % 4 == 3:
			lenta = minf(lenta, (_quem.global_position.z - antes) * 15.0)
			antes = _quem.global_position.z
		if _quem.manobra.preso() and _quem.manobra._instante() > 0.27 and _quem.manobra._instante() < 0.6:
			if apoiou == Vector3.INF:
				apoiou = _mao
			andou = maxf(andou, _mao.distance_to(apoiou))
	conferir("%s: não perde velocidade" % qual, lenta > pedida * (1.0 - CAI), [lenta, pedida])
	conferir("%s: a mão apoiada não escorrega" % qual, apoiou != Vector3.INF and andou < ESCORREGA, andou)
	conferir("%s: chega ao outro lado, no chão e no passo" % qual, _quem.global_position.z > LUGAR.z + 1.5 and _quem.global_position.y < 0.05 and animacao(_quem) == ("correr" if correndo else "andar"), [_quem.global_position - LUGAR, animacao(_quem)])


func _parar_no_fim(nome: String) -> void:
	await _ir_ate_a_cerca(true, 1.2)
	_quem.direcao = Vector3.ZERO
	await esperar(1.8)
	conferir("%s: sem a tecla, aterrissa e para" % nome, animacao(_quem) == "parado" and rapidez(_quem) < 0.05 and _quem.global_position.z < LUGAR.z + 3.0, [animacao(_quem), _quem.global_position - LUGAR])


func _rolar(nome: String) -> void:
	await por(_quem, LUGAR + Vector3(-3, 0, -4), LUGAR + Vector3(-3, 0, 9))
	_quem.direcao = Vector3.BACK
	_quem.correndo = true
	await esperar(0.8)
	_quem.agachar_ou_rolar()
	var inicio := Engine.get_physics_frames()
	await ate(func() -> bool: return not _quem.manobra.preso(), 3.0)
	var demorou := float(Engine.get_physics_frames() - inicio) / Engine.physics_ticks_per_second
	await quadros(3)
	conferir("%s: da cambalhota já sai andando" % nome, demorou < 1.1 and rapidez(_quem) > 1.0 and animacao(_quem) in ["andar", "correr"], [demorou, rapidez(_quem), animacao(_quem)])
