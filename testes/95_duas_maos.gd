extends "res://testes/base.gd"
## Quem é pega_firme não solta a ferramenta: as duas palmas ficam no cabo em todos os quadros, parada, andando, virando, correndo, agachando e em um movimento gravado.
## Tudo se mede dentro de skeleton_updated, depois de quem mexe nos braços.

const QUEM := {"molde": "homem", "pecas": {"cabeca": "careca_homem_2", "corpo": "homem_p16"}, "anda_de_lado": true, "ritmo_maximo": 1.3, "firma_o_pe": true, "pega_firme": true}
const LUGAR := Vector3(-20, 0, 20)
## Do meio de cada mão fechada até o eixo do cabo, em metros.
const NO_CABO := 0.012
## O segundo cabo é uma marca no meio da pegada: a mão pode escorregar isto ao longo dele, em metros.
const AO_LONGO := 0.02
## Graus que o rumo do cotovelo pode virar em um quadro de 60 por segundo.
const VIRA_O_COTOVELO := 20.0
## Grossura de cada parte, em metros: [de que osso, até qual, raio].
const CORPO := [["Hips", "Neck", 0.1], ["Head", "Head", 0.1], ["Thigh.L", "Shin.L", 0.065], ["Thigh.R", "Shin.R", 0.065]]
## A cabeça é uma bola a esta altura da junta dela.
const MEIO_DA_CABECA := 0.12
const PONTOS := 24

var _quem: Humano
var _enxada: ObjetoDeMao
var _esqueleto: Skeleton3D
var _comprido: float
var _pior := {}
var _rumo_antes := {}
var _olhando := false


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc95"] = QUEM
	_quem = mundo.criar("npc95", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	_quem.cabeca.definir_rotina("")
	_enxada = mundo.criar("enxada", Transform3D(Basis.IDENTITY, LUGAR)) as ObjetoDeMao
	mundo.adicionar(_enxada)
	_comprido = Formas.caixa(_enxada).size.z / 2.0
	_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	_esqueleto.skeleton_updated.connect(_olhar)
	await por(_quem, LUGAR, LUGAR + Vector3.BACK)
	_quem.carregador.pegar(_enxada, true)
	await esperar(1.0)
	await _caso("parada", func() -> void: await esperar(1.0))
	await _caso("andando", func() -> void: await andar(_quem, Vector3.BACK, 1.6))
	await _caso("parando", func() -> void: await esperar(1.2))
	await _caso("andando e virando", func() -> void:
		for rumo: Vector3 in [Vector3.BACK, Vector3.RIGHT, Vector3.FORWARD, Vector3.LEFT, Vector3.RIGHT]:
			await andar(_quem, rumo, 0.5))
	await _caso("correndo", func() -> void: await andar(_quem, Vector3.BACK, 1.6, true))
	await _caso("correndo e voltando", func() -> void: await andar(_quem, Vector3.FORWARD, 1.4, true))
	await _caso("freando", func() -> void: await esperar(1.2))
	for graus: float in [90.0, -170.0]:
		await _caso("virando %.0f no lugar" % graus, func() -> void:
			_quem.passo.fixar_giro(_quem.rotation.y + deg_to_rad(graus))
			await esperar(1.3))
	await _caso("agachando", func() -> void:
		_quem.agachar()
		await esperar(1.0))
	await _caso("andando agachada", func() -> void: await andar(_quem, Vector3.BACK, 1.0))
	await _caso("levantando", func() -> void:
		_quem.em_pe()
		await esperar(1.2))
	await _caso("em um movimento gravado", func() -> void:
		_quem.gesticular("comemorar")
		await esperar(1.5))
	var banco := mundo.criar("banco", Transform3D(Basis.IDENTITY, _quem.global_position + Vector3(0, 0, -1))) as Node3D
	mundo.adicionar(banco)
	await _caso("sentando e levantando", func() -> void:
		_quem.ocupacao.ocupar(banco.find_children("*", "Assento", true, false)[0])
		await esperar(2.5)
		_quem.ocupacao.deixar()
		await esperar(2.0))
	_esqueleto.skeleton_updated.disconnect(_olhar)
	await _de_mao_dada()


func _caso(nome: String, fazer: Callable) -> void:
	_pior = {".R": 0.0, ".L": 0.0, "ao_longo": 0.0, "cotovelo.R": 0.0, "cotovelo.L": 0.0, "corpo": INF, "quadros": 0}
	_rumo_antes.clear()
	_olhando = true
	await fazer.call()
	_olhando = false
	print("MEDIDA %-24s direita %.0f mm, esquerda %.0f mm, ao longo %.0f mm, cotovelo %.0f e %.0f graus, corpo a %.0f mm (%s)" % [nome, _pior[".R"] * 1000, _pior[".L"] * 1000, _pior.ao_longo * 1000, _pior["cotovelo.R"], _pior["cotovelo.L"], _pior.corpo * 1000, _pior.get("onde", "")])
	conferir("%s: as duas mãos no cabo" % nome, _pior.quadros > 20 and maxf(_pior[".R"], _pior[".L"]) < NO_CABO and _pior.ao_longo < AO_LONGO, _pior)
	conferir("%s: o cotovelo não vira" % nome, maxf(_pior["cotovelo.R"], _pior["cotovelo.L"]) < VIRA_O_COTOVELO, _pior)
	conferir("%s: a ferramenta não entra no corpo" % nome, _pior.corpo > 0.0, _pior)


func _osso(nome: String) -> Vector3:
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(nome)).origin


func _olhar() -> void:
	if not _olhando:
		return
	_pior.quadros += 1
	# onde a ferramenta está nesta pose: o nó preso ao osso só chega lá depois
	var preso := _quem.aparencia.ponto_da_mao()
	var ferramenta := _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone("Hand.R")) * preso.transform * _enxada.transform
	_uma_mao(".R", ferramenta * _enxada.cabo.transform)
	_uma_mao(".L", ferramenta * _enxada.segundo_cabo.transform)
	for i in PONTOS + 1:
		var ponto := ferramenta * Vector3(0, 0.02, lerpf(-_comprido, _comprido, i / float(PONTOS)))
		for parte: Array in CORPO:
			var de := _osso(parte[0])
			var ate_la := _osso(parte[1])
			if parte[0] == "Head":
				de += Vector3.UP * MEIO_DA_CABECA
				ate_la = de + Vector3.UP * 0.01
			var falta: float = ponto.distance_to(Geometry3D.get_closest_point_to_segment(ponto, de, ate_la)) - parte[2] - 0.015
			if falta < _pior.corpo:
				_pior.corpo = falta
				_pior.onde = "%s no quadro %d" % [parte[0], _pior.quadros]


func _uma_mao(lado: String, cabo: Transform3D) -> void:
	var mao := _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone("Hand" + lado))
	var solta := Braco.direcoes_soltas(_esqueleto, lado)
	var giro := mao.basis.orthonormalized() * _esqueleto.get_bone_global_rest(_esqueleto.find_bone("Hand" + lado)).basis.orthonormalized().inverse()
	var ate_la := _enxada.ate_o_cabo(_quem.aparencia)
	var meio: Vector3 = mao.origin + giro * (solta.dedos * (Braco.ATE_O_MEIO + ate_la.z) + solta.palma * (Braco.ATE_A_PALMA + ate_la.x))
	var daqui := cabo.affine_inverse() * meio
	_pior[lado] = maxf(_pior[lado], Vector2(daqui.x, daqui.z).length())
	if lado == ".L":
		_pior.ao_longo = maxf(_pior.ao_longo, absf(daqui.y))
	var ombro := _osso("UpperArm" + lado)
	var da_pessoa := _quem.aparencia.global_basis.orthonormalized().inverse()
	var rumo: Vector3 = da_pessoa * (_osso("Forearm" + lado) - ombro).slide((mao.origin - ombro).normalized()).normalized()
	if _rumo_antes.has(lado):
		_pior["cotovelo" + lado] = maxf(_pior["cotovelo" + lado], rad_to_deg(rumo.angle_to(_rumo_antes[lado])))
	_rumo_antes[lado] = rumo


## Quem dá a mão solta uma delas do cabo, e volta a segurar com as duas depois.
func _de_mao_dada() -> void:
	var outra := mundo.criar(Pessoas.nova({"molde": "feminino"}), Transform3D(Basis.IDENTITY, _quem.global_position + Vector3(0.6, 0, 0))) as Humano
	mundo.adicionar(outra)
	outra.cabeca.definir_rotina("")
	var solta := func() -> bool: return _quem.aparencia._empunhadura._peso_da_esquerda == 0.0
	(outra.get_node("Mao") as Interagivel).interagir(_quem)
	await esperar(1.0)
	if _quem.carregador.de_mao_dada() != null:
		conferir("de mão dada, a outra mão larga o cabo", solta.call())
		_quem.carregador.soltar_mao()
		await esperar(1.0)
	conferir("depois, volta a segurar com as duas", _quem.aparencia._empunhadura._peso_da_esquerda == 1.0)
	_quem.carregador.soltar()
	await esperar(0.8)
	conferir("larga a enxada, e os braços voltam ao movimento", _quem.carregador.item == null and not _quem.aparencia._empunhadura.active)
