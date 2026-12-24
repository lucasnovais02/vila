extends "res://testes/base.gd"
## O que a npc55 trouxe do pacote da Explosive: a defesa é uma postura do corpo todo, que sente o golpe e se abre com o forte; e quem cai é jogado para longe de quem bateu.
## E o que veio do Mixamo do outro projeto: o laço do cavar e o do empurrar não param a cada volta.

const LUGAR := Vector3(-20, 0, 20)
const CORPO := {"cabeca": "careca_homem_2", "corpo": "homem_p21"}
## Metros que o corpo se afasta ao cair.
const PARA_TRAS := 0.6
## Que parte do giro médio dos ossos o primeiro quadro do laço precisa ter. Repetido, é zero.
const ANDA := 0.2
## Quem rola ou esquiva não anda mais que isto, em m/s.
const RAPIDEZ := 12.0
const PELO_CHAO: Array[String] = ["esquivar", "esquivar_rolando", "rolar"]
## O mais rápido que a mão anda em um golpe, em m/s, e o mais perto que ela chega da linha do quadril ao pescoço, em metros. A gravação passava de 40, e a mão entrava 5 cm no peito.
const MAO_RAPIDA := 22.0
const FORA_DO_PEITO := 0.1
const LACOS: Array[String] = ["cavar", "empurrar"]

var _a: Humano
var _b: Humano


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	for nome in ["npc86", "npc87"]:
		Pessoas.npcs[nome] = {"molde": "homem", "pecas": CORPO, "golpe_no_alvo": true}
	_a = _criar("npc86", LUGAR)
	_b = _criar("npc87", LUGAR + Vector3(0, 0, 1.1))
	await _defesa()
	await _queda()
	await _maos()
	for acao in PELO_CHAO:
		_sem_tranco(acao)
	for nome in LACOS:
		_laco(nome)


func _criar(nome: String, onde: Vector3) -> Humano:
	var quem := mundo.criar(nome, Transform3D(Basis.IDENTITY, onde)) as Humano
	mundo.adicionar(quem)
	quem.cabeca.definir_rotina("")
	return quem


func _frente_a_frente() -> void:
	await por(_a, LUGAR, _b.global_position)
	await por(_b, LUGAR + Vector3(0, 0, 1.1), LUGAR)
	for quem: Humano in [_a, _b]:
		if not quem.luta.em_guarda:
			quem.luta.alternar_guarda()
	await esperar(0.4)


func _defesa() -> void:
	await _frente_a_frente()
	_b.luta.defender(true)
	await esperar(0.3)
	conferir("a defesa é do corpo todo", _b.animador.acao == Luta.DEFESA, _b.animador.acao)
	_a.luta.golpear("direto")
	var sentiu: bool = await _logo(func() -> bool: return _b.animador.acao == Luta.DEFESA_ATINGIDA, 1.0)
	conferir("a defesa sente o golpe", sentiu, _b.animador.acao)
	var voltou: bool = await _logo(func() -> bool: return _b.animador.acao == Luta.DEFESA, 1.5)
	conferir("e volta a se defender, sem dar passos", voltou and _b.luta.defendendo and _b.vida.atual == Vida.TOTAL, _b.animador.acao)
	await ate(func() -> bool: return not _a.luta.golpeando(), 2.0)
	await _frente_a_frente()
	_a.luta.golpear("soco_forte")
	var abriu: bool = await _logo(func() -> bool: return _b.tombo.preso(), 1.5)
	conferir("o golpe forte abre a defesa, sem ferir", abriu and not _b.luta.defendendo and _b.vida.atual == Vida.TOTAL)
	await ate(func() -> bool: return not _b.tombo.preso(), 2.0)
	await ate(func() -> bool: return _b.animador.acao == "guarda", 1.0)
	conferir("e ela volta à guarda", _b.animador.acao == "guarda", _b.animador.acao)


func _queda() -> void:
	await _frente_a_frente()
	var antes := _b.global_position
	_a.luta.golpear("gancho_de_baixo")
	var caiu: bool = await _logo(func() -> bool: return _b.tombo.no_chao(), 1.5)
	conferir("o último da sequência derruba", caiu)
	await esperar(0.9)
	conferir("quem cai vai para trás", _b.global_position.z - antes.z > PARA_TRAS, _b.global_position.z - antes.z)
	var levantou: bool = await _logo(func() -> bool: return not _b.tombo.preso() and _b.animador.acao == "guarda", 5.0)
	conferir("e levanta para a guarda", levantou, _b.animador.acao)


## A sequência inteira, em alguém: as mãos não saltam na emenda, nem entram no próprio peito.
func _maos() -> void:
	await _frente_a_frente()
	var esqueleto: Skeleton3D = _a.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	var pior := {"rapida": 0.0, "perto": INF}
	var antes := {}
	var olhar := func() -> void:
		var onde := func(osso: String) -> Vector3: return _a.global_transform.affine_inverse() * (esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(osso))).origin
		for mao: String in ["Fingers.L", "Fingers.R"]:
			var aqui: Vector3 = onde.call(mao)
			pior.rapida = maxf(pior.rapida, aqui.distance_to(antes.get(mao, aqui)) * Engine.physics_ticks_per_second)
			pior.perto = minf(pior.perto, aqui.distance_to(Geometry3D.get_closest_point_to_segment(aqui, onde.call("Hips"), onde.call("Neck"))))
			antes[mao] = aqui
	esqueleto.skeleton_updated.connect(olhar)
	for i in 160:
		if i % 6 == 0:
			_a.luta.golpear_em_sequencia()
		await physics_frame
	esqueleto.skeleton_updated.disconnect(olhar)
	conferir("nenhuma mão salta na sequência", pior.rapida < MAO_RAPIDA, pior.rapida)
	conferir("nem entra no próprio peito", pior.perto > FORA_DO_PEITO, pior.perto)


## O caminho do corpo, no ritmo em que o jogo o toca. O rolar chegou a andar a 19,6 m/s por 3 quadros.
func _sem_tranco(acao: String) -> void:
	var linha := _b.aparencia.no_corpo(Manobra.tabela[acao])
	var movimento: String = linha.get("movimento", acao)
	var quadros := roundi(_b.aparencia.duracao(movimento) / linha.ritmo * Engine.physics_ticks_per_second)
	var maior := 0.0
	for q in quadros:
		maior = maxf(maior, absf(_b.aparencia.caminho(movimento, (q + 1.0) / quadros).x - _b.aparencia.caminho(movimento, float(q) / quadros).x))
	conferir("%s: o corpo não dá tranco" % acao, maior * linha.get("estica", 1.0) * Engine.physics_ticks_per_second < RAPIDEZ, maior * Engine.physics_ticks_per_second)


## O quanto os ossos giram no primeiro quadro, contra a média do laço.
func _laco(nome: String) -> void:
	var gravado := _b.aparencia.animacoes.get_animation(_b.aparencia.animacao(nome))
	var quadros := roundi(gravado.length * 30.0)
	var giros: Array[float] = []
	for q in quadros:
		var soma := 0.0
		for trilha in gravado.get_track_count():
			if gravado.track_get_type(trilha) == Animation.TYPE_ROTATION_3D:
				soma += gravado.rotation_track_interpolate(trilha, q / 30.0).angle_to(gravado.rotation_track_interpolate(trilha, (q + 1) / 30.0))
		giros.append(soma)
	var media: float = giros.reduce(func(s: float, g: float) -> float: return s + g, 0.0) / quadros
	conferir("%s: a volta do laço não trava" % nome, giros[0] > media * ANDA, [giros[0], media])


## Espera até acontecer, e diz se aconteceu.
func _logo(condicao: Callable, segundos: float) -> bool:
	await ate(condicao, segundos)
	return condicao.call()
