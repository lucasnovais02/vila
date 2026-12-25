extends "res://testes/base.gd"
## Quem tem o pacote "alca" leva a caixa grande pela alça de corda: a mão fecha na corda, com o pulso reto, no chão, erguida e andando. Os aprovados antes continuam com a palma na face.

const LUGAR := Vector3(-20, 0, 20)
## Metros do meio dos dedos à corda.
const PERTO := 0.05
## Graus entre a mão e o antebraço. Com a palma na face passava de 80.
const PULSO_ATE := 45.0

var _um: Humano
var _outro: Humano
var _grande: CargaPesada
## Para cada pessoa e lado, os pontos no mundo, depois das poses.
var _ossos: Dictionary[String, Vector3] = {}


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	var npcs := Tabela.ler("res://dados_do_jogo/npcs.json")
	_grande = objeto("caixa_grande") as CargaPesada
	await por_objeto(_grande, LUGAR)
	for quais: Array in [["npc61", "npc62"], ["npc60", "npc59"]]:
		for i in 2:
			Pessoas.npcs["npc9%d" % (3 + i)] = npcs[quais[i]]
		var fecha: bool = quais[0] == "npc61"
		_um = _por_na_alca(0, "npc93")
		await esperar(1.2)
		_conferir("%s, sozinha, com a caixa no chão" % quais[0], [_um], fecha)
		_outro = _por_na_alca(1, "npc94")
		await ate(func() -> bool: return _grande.erguida() and _outro.ocupacao.chegou(), 6.0)
		await esperar(1.0)
		_conferir("%s e %s, erguida" % quais, [_um, _outro], fecha)
		_grande.guia = _um
		_um.direcao = _um.global_basis.z
		for vez in 6:
			await esperar(0.15)
			_conferir("%s e %s, andando, vez %d" % (quais + [vez]), [_um, _outro], fecha)
		_um.direcao = Vector3.ZERO
		_grande.guia = null
		for quem: Humano in [_um, _outro]:
			quem.ocupacao.soltar_e_afastar()
		await esperar(1.0)
		for quem: Humano in [_um, _outro]:
			conferir("%s: soltou, e as mãos voltaram" % quais[0], not _maos(quem).active and _dedos(quem) == 0.0, _dedos(quem))
			mundo.retirar(quem)
			quem.free()


func _conferir(nome: String, quem: Array, fecha: bool) -> void:
	for pessoa: Humano in quem:
		var alca := pessoa.ocupacao.posto as Alca
		for lado: String in Braco.LADOS:
			var osso := func(qual: String) -> Vector3: return _ossos["%s%s%s" % [pessoa.name, qual, lado]]
			var mao: Vector3 = osso.call("Fingers") - osso.call("Hand")
			var longe: float = osso.call("Fingers").distance_to(alca.na_corda(lado, Vector3.ZERO).ponto)
			var pulso := rad_to_deg(mao.angle_to(osso.call("Hand") - osso.call("Forearm")))
			if fecha:
				conferir("%s%s: a mão está na corda" % [nome, lado], longe < PERTO, longe)
				conferir("%s%s: e o pulso, reto" % [nome, lado], pulso < PULSO_ATE, pulso)
				conferir("%s%s: e os dedos, fechados" % [nome, lado], pessoa.aparencia._dedos.fechada(lado) == 1.0)
			else:
				conferir("%s%s: como foi aprovado, com a mão aberta na face" % [nome, lado], _dedos(pessoa) == 0.0 and pulso > PULSO_ATE, pulso)


func _por_na_alca(qual: int, tipo: String) -> Humano:
	var alca: Alca = _grande.find_children("*", "Alca", false)[qual]
	var pessoa := mundo.criar(tipo, Transform3D(Basis.IDENTITY, alca.global_position)) as Humano
	mundo.adicionar(pessoa)
	pessoa.cabeca.definir_rotina("")
	var esqueleto: Skeleton3D = pessoa.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	esqueleto.skeleton_updated.connect(func() -> void:
		for lado: String in Braco.LADOS:
			for osso: String in ["Forearm", "Hand", "Fingers"]:
				_ossos["%s%s%s" % [pessoa.name, osso, lado]] = esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(osso + lado)).origin)
	pessoa.ocupacao.ocupar(alca)
	return pessoa


func _maos(quem: Humano) -> Maos:
	return quem.aparencia._maos


func _dedos(quem: Humano) -> float:
	var dedos: Dedos = quem.aparencia._dedos
	return maxf(dedos.fechada(".L"), dedos.fechada(".R")) if dedos != null else 0.0
