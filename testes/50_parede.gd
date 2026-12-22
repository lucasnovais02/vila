extends "res://testes/base.gd"
## Encostada em uma parede, a pessoa não põe braço, perna nem corpo dentro dela. Achado pelo vigia. E longe dela nada muda.

const LUGAR := Vector3(-20, 0, 20)
const OSSOS := ["Hips", "Chest", "Head", "Forearm.L", "Forearm.R", "Hand.L", "Hand.R", "Shin.L", "Shin.R", "Foot.L", "Foot.R"]
## O que pode entrar, e por quanto tempo, em metros e segundos: o recuo leva um instante para chegar.
const ENTRA := 0.02
const POR := 0.12
const CORPOS := {"npc88": ["homem", {}], "npc89": ["feminino", {"cabeca": "careca_mulher", "corpo": "mulher_p5"}]}

var _quem: Humano
var _esqueleto: Skeleton3D
var _dentro := {}
var _pior := 0.0
var _onde := ""


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	var muro := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(4, 3, 1)
	muro.add_child(forma)
	mundo.add_child(muro)
	muro.global_position = LUGAR + Vector3(0, 1.5, 0.5)
	for nome: String in CORPOS:
		Pessoas.npcs[nome] = {"molde": CORPOS[nome][0], "pecas": CORPOS[nome][1]}
		_quem = mundo.criar(nome, Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0, -4))) as Humano
		mundo.adicionar(_quem)
		_quem.cabeca.definir_rotina("")
		_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
		_esqueleto.skeleton_updated.connect(_olhar)
		await _encostar(nome, "parada de frente", 0.26, func() -> void: pass)
		await _encostar(nome, "correndo contra ela", 0.6, func() -> void: _quem.direcao = Vector3.BACK; _quem.correndo = true)
		_quem.direcao = Vector3.ZERO
		_quem.correndo = false
		for golpe: String in ["soco_curto", "direto", "gancho", "soco_forte", "chute"]:
			await _encostar(nome, golpe, 0.35, func() -> void: _quem.luta.golpear(golpe), true)
		_quem.luta.sair_da_guarda()
		await por(_quem, LUGAR + Vector3(0, 0, -5))
		await esperar(0.8)
		conferir("%s: longe da parede, o desvio se desliga" % nome, _quem.aparencia._desvio != null and not _quem.aparencia._desvio.active)
		mundo.retirar(_quem)
		_quem.free()


func _encostar(nome: String, fazendo: String, longe: float, fazer: Callable, em_guarda := false) -> void:
	await por(_quem, LUGAR + Vector3(0, 0, -longe), LUGAR + Vector3(0, 0, 9))
	if em_guarda and not _quem.luta.em_guarda:
		_quem.luta.alternar_guarda()
		await esperar(0.4)
	_dentro.clear()
	_pior = 0.0
	_onde = ""
	fazer.call()
	await esperar(1.8)
	conferir("%s, %s: nada fica dentro da parede" % [nome, fazendo], _pior < POR, [_pior, _onde])


func _olhar() -> void:
	for osso: String in OSSOS:
		var z := (_esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(osso)).origin).z
		_dentro[osso] = _dentro.get(osso, 0.0) + 1.0 / 60.0 if z > LUGAR.z + ENTRA else 0.0
		if _dentro[osso] > _pior:
			_pior = _dentro[osso]
			_onde = osso
