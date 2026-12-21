extends "res://testes/base.gd"
## Defeito relatado pelo dono: ao pular a cerca correndo, o corpo fica no lugar errado. Aqui se joga como ele: correndo e apertando Espaço.

var _quem: Humano
var _cerca: Node3D


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc91"] = {"molde": "feminino", "pecas": {"cabeca": "mulher_p2", "corpo": "mulher_p2"}}
	_quem = mundo.criar("npc91", Transform3D(Basis.IDENTITY, Vector3(-20, 0, 15))) as Humano
	mundo.adicionar(_quem)
	mundo.definir_jogador(_quem)
	_cerca = mundo.criar("pista_cerca", Transform3D(Basis.IDENTITY, Vector3(-20, 0, 20)))
	mundo.adicionar(_cerca)
	await esperar(0.2)
	for caso: Array in [[0.0, true, 1.2], [0.0, true, 0.5], [0.0, false, 0.4], [30.0, true, 0.9], [-40.0, false, 0.6], [0.0, true, 0.25]]:
		await _pular(caso[0], caso[1], caso[2])


func _pular(graus: float, correndo: bool, longe: float) -> void:
	var rumo := Vector3.BACK.rotated(Vector3.UP, deg_to_rad(graus))
	var antes := 3.0
	await por(_quem, Vector3(-20, 0, 20) - rumo * (antes + longe), Vector3(-20, 0, 20))
	teclado(false)
	_quem.correndo = correndo
	_quem.direcao = rumo
	await ate(func() -> bool: return (_quem.global_position - Vector3(-20, 0, 20)).dot(rumo) >= -longe, 4.0)
	_quem.pular()
	var nome := "%s, %d graus, a %.2f m" % ["correndo" if correndo else "andando", graus, longe]
	var pulou := _quem.manobra.preso()
	var pior := 0.0
	var passou_em := -1.0
	var tempo := 0.0
	while _quem.manobra.preso():
		await physics_frame
		tempo += 1.0 / Engine.physics_ticks_per_second
		var z := _quem.global_position.z - 20.0
		if passou_em < 0.0 and z > 0.0:
			passou_em = tempo
		# o quadril, visto de cima, não pode estar dentro da cerca enquanto está baixo
		var quadril := _osso("Hips")
		if absf(quadril.z - 20.0) < 0.15 and quadril.y < 0.95:
			pior = maxf(pior, 0.95 - quadril.y)
	_quem.direcao = Vector3.ZERO
	_quem.correndo = false
	teclado(true)
	await esperar(0.5)
	conferir("%s: pula" % nome, pulou)
	conferir("%s: o quadril passa por cima" % nome, pior < 0.05, pior)
	conferir("%s: cruza a cerca no meio do salto" % nome, passou_em > 0.35 and passou_em < 0.75, passou_em)
	var fim := _quem.global_position.z - 20.0
	conferir("%s: cai longe da cerca, sem voltar" % nome, fim > 0.6 and fim < 2.5, fim)


func _osso(nome: String) -> Vector3:
	var esqueleto := _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	return esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(nome)).origin
