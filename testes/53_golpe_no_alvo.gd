extends "res://testes/base.gd"
## O golpe com o corpo todo, da npc41 em diante: o corpo que colide vai com o quadril, ninguém entra em ninguém, e o punho encosta em quem apanha, de qualquer altura. Achado pelo raio-x.

const LUGAR := Vector3(-20, 0, 20)
const CORPOS := {"npc88": ["homem", {}], "npc87": ["homem", {"cabeca": "careca_homem_2", "corpo": "homem_p21"}], "npc89": ["feminino", {"cabeca": "careca_mulher", "corpo": "mulher_p5"}], "npc86": ["mulher_padrao", {}]}
const ALTURAS := [0.85, 1.0, 1.12]
const GOLPES := ["soco_curto", "direto", "gancho", "gancho_de_baixo", "soco_forte", "chute"]
## Do punho até a pele, no acerto, em metros. Sem o ajuste, até 0,4.
const ENCOSTA := 0.04
## Do quadril até o meio do corpo que colide, em metros. Sem a investida, 0,76.
const JUNTO := 0.12
## Entre os dois quadris.
const SEPARADOS := 0.35

## O máximo que um pé anda em um quadro: 18 m/s, o limite do vigia.
const SALTO := 0.3
## O máximo que o corpo anda em um golpe, em m/s: o quadril gravado não passa disto.
const RAPIDEZ := 6.0

var _bate: Humano
var _leva: Humano
var _esqueleto: Skeleton3D
var _punho := INF
var _quadril := 0.0
var _perto := INF
var _pes := {}
var _salto := 0.0
## A maior rapidez do corpo que colide, em m/s, e onde ele estava.
var _rapidez := 0.0
var _estava := Vector3.INF


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc90"] = {"molde": "homem"}
	for nome: String in CORPOS:
		Pessoas.npcs[nome] = {"molde": CORPOS[nome][0], "pecas": CORPOS[nome][1], "golpe_no_alvo": true}
		_bate = mundo.criar(nome, Transform3D(Basis.IDENTITY, LUGAR)) as Humano
		mundo.adicionar(_bate)
		_bate.cabeca.definir_rotina("")
		_esqueleto = _bate.aparencia.find_children("*", "Skeleton3D", true, false)[0]
		_esqueleto.skeleton_updated.connect(_olhar)
		for altura: float in ALTURAS:
			Pessoas.npcs["npc90"]["medidas"] = {"altura": altura}
			_leva = mundo.criar("npc90", Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0, 3))) as Humano
			mundo.adicionar(_leva)
			_leva.cabeca.definir_rotina("")
			for golpe: String in GOLPES:
				await _golpear("%s em %.2f, %s" % [nome, altura, golpe], golpe)
			mundo.retirar(_leva)
			_leva.free()
		for golpe: String in GOLPES:
			await _no_ar(nome, golpe)
		mundo.retirar(_bate)
		_bate.free()


func _golpear(nome: String, golpe: String) -> void:
	await por(_leva, LUGAR + Vector3(0, 0, _bate.aparencia.no_corpo(Luta.golpes[golpe]).distancia + 0.1), LUGAR)
	await por(_bate, LUGAR, _leva.global_position)
	if not _bate.luta.em_guarda:
		_bate.luta.alternar_guarda()
	_leva.vida.atual = Vida.TOTAL
	await esperar(0.5)
	_punho = INF
	_quadril = 0.0
	_perto = INF
	_salto = 0.0
	_rapidez = 0.0
	_estava = Vector3.INF
	_bate.luta.golpear(golpe)
	await esperar(1.5)
	print("MEDIDA %-36s punho a %4.1f cm da pele, quadril a %4.1f do corpo, um a %.2f m do outro" % [nome, _punho * 100.0, _quadril * 100.0, _perto])
	conferir("%s: acerta" % nome, _leva.vida.atual == Vida.TOTAL - 1, _leva.vida.atual)
	conferir("%s: o punho encosta" % nome, _punho < ENCOSTA, _punho)
	conferir("%s: o corpo vai junto" % nome, _quadril < JUNTO, _quadril)
	conferir("%s: nenhum pé salta, nem na volta à guarda" % nome, _salto < SALTO, _salto)
	conferir("%s: o corpo não dá tranco" % nome, _rapidez < RAPIDEZ, _rapidez)
	conferir("%s: um não entra no outro" % nome, _perto > SEPARADOS, _perto)
	if _leva.tombo.preso():
		await ate(func() -> bool: return not _leva.tombo.preso(), 9.0)


## Sem ninguém na frente, até o movimento acabar sozinho.
func _no_ar(nome: String, golpe: String) -> void:
	await por(_bate, LUGAR, LUGAR + Vector3(0, 0, 3))
	await esperar(0.5)
	_rapidez = 0.0
	_estava = Vector3.INF
	_bate.luta.golpear(golpe)
	await esperar(1.6)
	conferir("%s, %s no ar: o corpo não dá tranco" % [nome, golpe], _rapidez < RAPIDEZ, _rapidez)


func _olhar() -> void:
	if _estava != Vector3.INF:
		_rapidez = maxf(_rapidez, _bate.global_position.distance_to(_estava) * Engine.physics_ticks_per_second)
	_estava = _bate.global_position
	for pe: String in ["Foot.L", "Foot.R"]:
		var onde := _osso(pe)
		_salto = maxf(_salto, onde.distance_to(_pes.get(pe, onde)))
		_pes[pe] = onde
	if not _bate.luta.golpeando() or _leva == null or not is_instance_valid(_leva):
		return
	var quadril := _osso("Hips")
	_quadril = maxf(_quadril, (quadril - _bate.global_position).slide(Vector3.UP).length())
	_perto = minf(_perto, (quadril - _leva.global_position).slide(Vector3.UP).length())
	var encosta := _bate.aparencia.investida().encosta
	if encosta != Vector3.INF:
		_punho = minf(_punho, _osso(Luta.golpes[_bate.animador.acao].com).distance_to(encosta))


func _osso(nome: String) -> Vector3:
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(nome)).origin
