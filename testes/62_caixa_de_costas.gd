extends "res://testes/base.gd"
## O que a npc59 consertou na npc57: quem leva a caixa grande de costas ou de lado dá esses passos, e o ombro não sobe até a orelha no chute e nos socos.

const LUGAR := Vector3(-20, 0, 20)
const CORPO := "homem_p23"
## Graus que a clavícula sobe do repouso, com o braço caído e com ele todo erguido. No homem_p22, o chute chegava a 51 com o braço na horizontal.
const SOBE := [12.0, 45.0]
const FOLGA := 1.5
const GOLPES: Array[String] = ["chute", "direto", "gancho", "gancho_de_baixo", "soco_curto", "soco_forte"]
## O contrário de cada passo: é o que dá quem está do outro lado da caixa.
const DO_OUTRO_LADO := {"carregar_andar": "carregar_andar_tras", "carregar_andar_esquerda": "carregar_andar_direita"}

var _um: Humano
var _outro: Humano


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc94"] = Tabela.ler("res://dados_do_jogo/npcs.json").npc59
	_ombros()
	await _os_dois_lados()


func _ombros() -> void:
	var pessoa := Montagem.montar({"cabeca": "careca_homem_2", "corpo": CORPO})
	mundo.add_child(pessoa)
	var esqueleto: Skeleton3D = pessoa.find_children("*", "Skeleton3D", true, false)[0]
	for golpe in GOLPES:
		var pior := -INF
		pessoa.animacoes.play(pessoa.animacao(golpe), 0.0)
		for i in 40:
			pessoa.animacoes.seek(pessoa.duracao(golpe) * i / 40.0, true)
			for lado: String in Braco.LADOS:
				pior = maxf(pior, _passou(esqueleto, lado))
		conferir("%s: o ombro sobe só o que o braço pede" % golpe, pior < FOLGA, pior)
	pessoa.free()


## Quantos graus a clavícula está acima do que a altura do braço permite, contados no peito.
func _passou(esqueleto: Skeleton3D, lado: String) -> float:
	var onde := func(osso: String, repouso: bool) -> Vector3:
		var i := esqueleto.find_bone(osso + lado)
		return (esqueleto.get_bone_global_rest(i) if repouso else esqueleto.get_bone_global_pose(i)).origin
	var i_do_peito := esqueleto.find_bone("Chest")
	var peito := (esqueleto.get_bone_global_pose(i_do_peito).basis * esqueleto.get_bone_global_rest(i_do_peito).basis.inverse()).orthonormalized().inverse()
	var repouso := _acima(onde.call("UpperArm", true) - onde.call("Clavicle", true))
	var clavicula := _acima(peito * (onde.call("UpperArm", false) - onde.call("Clavicle", false)))
	var braco := 90.0 + _acima(peito * (onde.call("Forearm", false) - onde.call("UpperArm", false)))
	return clavicula - repouso - lerpf(SOBE[0], SOBE[1], braco / 180.0)


func _acima(para: Vector3) -> float:
	return rad_to_deg(asin(clampf(para.normalized().y, -1.0, 1.0)))


func _os_dois_lados() -> void:
	var grande := objeto("caixa_grande") as CargaPesada
	await por_objeto(grande, LUGAR)
	_um = _por_na_alca(grande, 0)
	_outro = _por_na_alca(grande, 1)
	await ate(func() -> bool: return grande.erguida() and _um.ocupacao.chegou() and _outro.ocupacao.chegou(), 6.0)
	await esperar(0.8)
	conferir("os dois a ergueram, de frente um para o outro", grande.erguida() and _um.global_basis.z.dot(_outro.global_basis.z) < -0.99)
	grande.guia = _um
	for vezes in 2:
		var frente := _um.global_basis.z * (1.0 if vezes == 0 else -1.0)
		_um.direcao = frente
		await esperar(1.0)
		var passos := [animacao(_um), animacao(_outro)]
		if vezes == 1:
			passos.reverse()
		conferir("um vai de frente e o outro de costas, vez %d" % vezes, passos[1] == DO_OUTRO_LADO.get(passos[0]) and passos[0] == "carregar_andar", passos)
		conferir("o passo está no corpo, sem reserva", _um.aparencia.sabe(passos[0]) and _um.aparencia.sabe(passos[1]))
		_um.direcao = Vector3.ZERO
		await esperar(0.8)
		conferir("parados, os dois só seguram", animacao(_um) == "carregar_parado" and animacao(_outro) == "carregar_parado", [animacao(_um), animacao(_outro)])
	_um.direcao = _um.global_basis.x
	await esperar(0.4)
	conferir("para o lado, um dá passos para a esquerda e o outro para a direita", animacao(_um) == "carregar_andar_esquerda" and animacao(_outro) == DO_OUTRO_LADO.carregar_andar_esquerda, [animacao(_um), animacao(_outro)])
	_um.direcao = Vector3.ZERO
	grande.guia = null


func _por_na_alca(grande: CargaPesada, qual: int) -> Humano:
	var alca: Alca = grande.find_children("*", "Alca", false)[qual]
	var pessoa := mundo.criar("npc94", Transform3D(Basis.IDENTITY, alca.global_position)) as Humano
	mundo.adicionar(pessoa)
	pessoa.cabeca.definir_rotina("")
	pessoa.ocupacao.ocupar(alca)
	return pessoa
