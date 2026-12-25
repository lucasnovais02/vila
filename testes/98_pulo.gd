extends "res://testes/base.gd"
## O pulo de quem sabe pular andando e correndo: sai do pé que está no chão, não perde velocidade, não arrasta o pé ao pousar e continua no mesmo passo.
## E as duas tolerâncias, que valem para todos: pular um instante depois de sair da beirada, e pedir um instante antes de pousar.

const LUGAR := Vector3(-20, 0, 20)
## Corpo → como começam os nomes dos pulos dele em movimento. Vazio, só tem o pulo de sempre.
const CORPOS := {"homem_p15": "", "homem_p17": "pular_", "homem_p19": "saltar_"}
## Quanto um pé está mais alto que o outro, em metros, na hora em que o salto pousa: cai em um só, com o outro passando. Os dois juntos era o "sentar no ar".
const PASSADA := 0.12
## Instantes em que se aperta, em segundos andando: cada um pega o passo em um ponto.
const QUANDO := [0.9, 1.05, 1.2, 1.35, 1.5]
## Metros por segundo que a mão ou o pé pode andar, vistos pela pessoa, de um quadro para o outro. O pé que se lança na corrida chega a 14.
const SALTO := 16.0
## Metros que o pé apoiado pode deslizar nos primeiros 0,3 s de chão.
const DESLIZA := 0.12
const APOIADO := 0.05

var _quem: Humano
var _esqueleto: Skeleton3D
var _antes := {}
var _salto := 0.0
var _desliza := 0.0
var _olhando := false


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	for corpo: String in CORPOS:
		_nova(corpo)
		for correndo: bool in [false, true]:
			var usados := {}
			var pior := {"salto": 0.0, "desliza": 0.0, "perde": 1.0, "juntos": INF}
			for quando: float in QUANDO:
				await _pular_andando(quando, correndo, usados, pior)
			var como := "%s, %s" % [corpo, "correndo" if correndo else "andando"]
			print("MEDIDA %-22s %s: salto %.1f m/s, desliza %.0f cm, menor velocidade %.0f%%" % [como, ", ".join(usados.keys()), pior.salto, pior.desliza * 100.0, pior.perde * 100.0])
			if CORPOS[corpo] != "":
				conferir("%s: sai dos dois pés, conforme o passo" % como, usados.size() == 2 and usados.keys().all(func(n: String) -> bool: return n.begins_with(CORPOS[corpo] + ("correndo" if correndo else "andando"))), usados)
				if CORPOS[corpo] == "saltar_":
					conferir("%s: pousa em um pé só" % como, pior.juntos > PASSADA, pior)
				conferir("%s: nada dá salto" % como, pior.salto < SALTO, pior)
				conferir("%s: o pé não arrasta ao pousar" % como, pior.desliza < DESLIZA, pior)
				conferir("%s: não perde a velocidade" % como, pior.perde > 0.9, pior)
			else:
				conferir("%s: o pulo de sempre" % como, usados.keys() == ["pular"], usados)
		await _no_lugar(corpo)
		await _de_novo(corpo)
		await _tolerancias(corpo)
		mundo.retirar(_quem)
		_quem.queue_free()


func _nova(corpo: String) -> void:
	Pessoas.npcs["npc95"] = {"molde": "homem", "pecas": {"cabeca": "careca_homem_2", "corpo": corpo}, "firma_o_pe": true}
	_quem = mundo.criar("npc95", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	_quem.cabeca.definir_rotina("")
	_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	_esqueleto.skeleton_updated.connect(_olhar)


func _pular_andando(quando: float, correndo: bool, usados: Dictionary, pior: Dictionary) -> void:
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 50.0)
	_quem.direcao = Vector3.BACK
	_quem.correndo = correndo
	await esperar(quando)
	var antes := rapidez(_quem)
	_antes.clear()
	_salto = 0.0
	_desliza = 0.0
	_olhando = true
	_quem.pular()
	usados[_quem.animador.acao] = true
	await physics_frame
	await ate(_quem.is_on_floor, 1.5)
	pior.perde = minf(pior.perde, rapidez(_quem) / antes)
	pior.juntos = minf(pior.juntos, absf((_antes["Toe.L"][1] as Vector3).y - _antes["Toe.R"][1].y))
	_desliza = 0.0
	await esperar(0.3)
	_olhando = false
	conferir("depois de pousar, continua no passo", _quem.animador.acao == ("correr" if correndo else "andar"), _quem.animador.acao)
	pior.salto = maxf(pior.salto, _salto)
	pior.desliza = maxf(pior.desliza, _desliza)
	_quem.direcao = Vector3.ZERO
	_quem.correndo = false
	await esperar(0.8)


func _no_lugar(corpo: String) -> void:
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 50.0)
	_quem.pular()
	conferir("%s: parada, pula no lugar" % corpo, _quem.animador.acao == "pular")
	await esperar(1.6)
	conferir("%s: e volta a ficar parada" % corpo, _quem.animador.acao.begins_with("parado"), _quem.animador.acao)


## Pedir outro pulo um instante antes de pousar: ele recomeça o movimento, em vez de ficar parado na última pose do anterior.
func _de_novo(corpo: String) -> void:
	for agachada: bool in [false, true]:
		await por(_quem, LUGAR, LUGAR + Vector3.BACK * 50.0)
		if agachada:
			_quem.agachar_ou_rolar()
		await esperar(0.8)
		_quem.direcao = Vector3.BACK if agachada else Vector3.ZERO
		await esperar(1.0)
		_quem.pular()
		for vez in 3:
			await physics_frame
			await ate(func() -> bool: return _quem.velocity.y < 0.0 and _quem.global_position.y < 0.25, 1.5)
			_quem.pular()
			await ate(func() -> bool: return _quem.velocity.y > 0.0, 1.0)
			var parada := 0
			while _quem.velocity.y > 0.0:
				await physics_frame
				parada += int(not _quem.animador.tocando())
			conferir("%s: pulo %d seguido tem movimento%s" % [corpo, vez + 2, ", vindo de agachada" if agachada else ""], parada == 0 and _quem.animador.fase() < 0.7, [parada, _quem.animador.fase()])
		_quem.direcao = Vector3.ZERO
		await esperar(1.5)


func _tolerancias(corpo: String) -> void:
	# apertar pouco antes de pousar vale; muito antes, não
	for caso: Array in [[0.08, true], [0.3, false]]:
		await por(_quem, LUGAR, LUGAR + Vector3.BACK * 50.0)
		_quem.pular()
		await esperar(2.0 * sqrt(2.0 * _quem.altura_do_pulo / 9.8) - caso[0])
		_quem.pular()
		await esperar(0.2 + caso[0])
		conferir("%s: apertar %.2f s antes de pousar %s" % [corpo, caso[0], "pula de novo" if caso[1] else "não vale"], (_quem.global_position.y > 0.15) == caso[1], _quem.global_position.y)
		await esperar(1.2)
	# da beirada: o chão some, e ela ainda pula
	for caso: Array in [[0.07, true], [0.2, false]]:
		_quem.global_position = LUGAR + Vector3.UP * 0.03
		_quem.direcao = Vector3.BACK # parada, ela descansa e não olha o chão
		await esperar(0.5)
		_quem.global_position.y = 0.9
		_quem.velocity = Vector3.DOWN * 0.1
		await esperar(caso[0])
		_quem.pular()
		conferir("%s: %.2f s depois da beirada %s" % [corpo, caso[0], "ainda pula" if caso[1] else "é tarde"], (_quem.velocity.y > 1.0) == caso[1], _quem.velocity.y)
		_quem.direcao = Vector3.ZERO
		await esperar(1.6)


func _olhar() -> void:
	if not _olhando:
		return
	var da_pessoa := _quem.global_transform.affine_inverse()
	var menor := INF
	for osso: String in ["Hand.L", "Hand.R", "Foot.L", "Foot.R", "Toe.L", "Toe.R"]:
		var onde := _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(osso)).origin
		var dela := da_pessoa * onde
		if _antes.has(osso):
			_salto = maxf(_salto, dela.distance_to(_antes[osso][1]) * Engine.physics_ticks_per_second)
			if osso.begins_with("Toe") and dela.y < APOIADO and _antes[osso][1].y < APOIADO:
				var andou: Vector3 = onde - _antes[osso][0]
				menor = minf(menor, Vector2(andou.x, andou.z).length())
		_antes[osso] = [onde, dela]
	if menor < INF:
		_desliza += menor
