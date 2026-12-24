extends "res://testes/base.gd"
## O que a npc57 consertou na npc56: com arma na mão, a guarda, os passos, a defesa e os golpes são de um conjunto só. Cada golpe sai da guarda e volta a ela, e os três emendam sem voltar.

const LUGAR := Vector3(-20, 0, 20)
const CORPO := "homem_p22"
const GOLPES: Array[String] = ["espada_direita", "espada_esquerda", "espada_de_cima", "estocada"]
## Quanto o começo e o fim podem fugir da guarda: graus, no osso mais longe, e metros, no pé. Na npc56, até 178 e 0,89.
const GRAUS := 16.0
const METROS := 0.05
const OSSOS: Array[String] = ["Hips", "Chest", "Thigh.L", "Thigh.R", "Shin.L", "Shin.R", "UpperArm.L", "UpperArm.R", "Forearm.R"]
const PASSOS: Array[String] = ["armado_frente", "armado_tras", "armado_esquerda", "armado_direita"]
## Quanto a cabeça pode descer andando em guarda, da altura dela parada, em metros. Os passos de lado do catprisbrey desciam 0,20.
const DESCE := 0.09
const SEQUENCIAS := {"espada": ["espada_direita", "espada_esquerda", "espada_de_cima"], "graveto": ["graveto", "graveto_de_volta", "graveto_de_ponta"]}
## Emendando, a mão não pode saltar mais que isto de um passo da física para o outro, em metros. O corte mais rápido anda uns 0,4.
const SALTO := 0.55
## Na defesa, a ponta da arma fica acima da mão pelo menos esta parte do comprimento.
const PARA_CIMA := 0.6

var _quem: Humano
var _esqueleto: Skeleton3D


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc92"] = Tabela.ler("res://dados_do_jogo/npcs.json").npc57
	_na_guarda()
	_quem = mundo.criar("npc92", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	_esqueleto = _quem.find_children("*", "Skeleton3D", true, false)[0]
	for tipo: String in SEQUENCIAS:
		await _emendar(tipo)


func _na_guarda() -> void:
	var pessoa := Montagem.montar({"cabeca": "careca_homem_2", "corpo": CORPO})
	mundo.add_child(pessoa)
	var guarda := _pose(pessoa, "armado", 0.0)
	for golpe in GOLPES:
		for ponta: float in [0.0, 1.0]:
			var pose := _pose(pessoa, golpe, ponta)
			var pior := 0.0
			for osso in OSSOS:
				pior = maxf(pior, rad_to_deg(guarda[osso].basis.get_rotation_quaternion().angle_to(pose[osso].basis.get_rotation_quaternion())))
			var pe := maxf(guarda["Foot.L"].origin.distance_to(pose["Foot.L"].origin), guarda["Foot.R"].origin.distance_to(pose["Foot.R"].origin))
			conferir("%s: %s na guarda" % [golpe, "começa" if ponta == 0.0 else "acaba"], pior < GRAUS and pe < METROS, [pior, pe])
	for passo in PASSOS:
		var desce := 0.0
		for i in 10:
			desce = maxf(desce, guarda.Head.origin.y - _pose(pessoa, passo, i / 10.0).Head.origin.y)
		conferir("%s: a cabeça fica na altura da guarda" % passo, desce < DESCE, desce)
	pessoa.free()


func _pose(pessoa: Aparencia, acao: String, andamento: float) -> Dictionary:
	var esqueleto: Skeleton3D = pessoa.find_children("*", "Skeleton3D", true, false)[0]
	pessoa.animacoes.play(pessoa.animacao(acao), 0.0)
	pessoa.animacoes.seek(pessoa.duracao(acao) * andamento * 0.999, true)
	var pose := {}
	for osso in OSSOS + (["Foot.L", "Foot.R", "Head"] as Array[String]):
		pose[osso] = esqueleto.get_bone_global_pose(esqueleto.find_bone(osso))
	return pose


func _emendar(tipo: String) -> void:
	await por(_quem, LUGAR, LUGAR + Vector3(0, 0, 9))
	var arma := mundo.criar(tipo, Transform3D(Basis.IDENTITY, LUGAR)) as ObjetoDeMao
	mundo.adicionar(arma)
	_quem.carregador.pegar(arma, true)
	conferir("%s: fora da luta, a guarda é a dela" % tipo, not _quem.luta.armada())
	_quem.luta.alternar_guarda()
	await esperar(0.5)
	conferir("%s: em guarda, está armada" % tipo, _quem.luta.armada() and _quem.aparencia.animacao("guarda").begins_with("armado"), _quem.aparencia.animacao("guarda"))
	var vistos: Array[String] = []
	var salto := 0.0
	var antes := _mao()
	for i in 200:
		if vistos.size() < SEQUENCIAS[tipo].size():
			_quem.luta.golpear_em_sequencia()
		await physics_frame
		salto = maxf(salto, _mao().distance_to(antes))
		antes = _mao()
		if _quem.luta.golpeando() and (vistos.is_empty() or vistos.back() != _quem.luta._ultimo):
			vistos.append(_quem.luta._ultimo)
	conferir("%s: os três golpes emendam" % tipo, vistos.slice(0, 3) == SEQUENCIAS[tipo], vistos)
	conferir("%s: a mão não salta" % tipo, salto < SALTO, salto)
	await ate(func() -> bool: return not _quem.luta.golpeando(), 3.0)
	_quem.luta.defender(true)
	await esperar(0.6)
	conferir("%s: defendendo, a ponta fica para cima" % tipo, (arma.global_basis * arma.cabo.basis.y).normalized().y > PARA_CIMA, (arma.global_basis * arma.cabo.basis.y).normalized())
	_quem.luta.sair_da_guarda()
	_quem.carregador.soltar()
	await esperar(0.5)
	conferir("%s: sem ela, a guarda é a de mãos vazias" % tipo, _quem.aparencia.animacao("guarda").begins_with("guarda"), _quem.aparencia.animacao("guarda"))
	mundo.retirar(arma)
	arma.free()


func _mao() -> Vector3:
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone("Hand.R")).origin
