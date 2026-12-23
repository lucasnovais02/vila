extends "res://testes/base.gd"
## Encostada em uma parede, a pessoa não põe braço, perna nem corpo dentro dela, e o joelho não dobra ao contrário para sair. Achado pelo vigia. E longe dela nada muda.

const LUGAR := Vector3(-20, 0, 20)
const OSSOS := ["Hips", "Chest", "Head", "Forearm.L", "Forearm.R", "Hand.L", "Hand.R", "Shin.L", "Shin.R", "Foot.L", "Foot.R"]
## O que pode entrar, e por quanto tempo, em metros e segundos: o recuo leva um instante para chegar.
const ENTRA := 0.02
const POR := 0.12
## Quanto um joelho pode dobrar para trás, em metros.
const JOELHO := 0.02
const LARGURA := 16.0
## m/s que o pé apoiado pode escorregar enquanto ela raspa na parede. Sem o giro do corpo, passa de 0,6.
const ESCORREGA := 0.3
const CORPOS := {"npc88": ["homem", {}], "npc89": ["feminino", {"cabeca": "careca_mulher", "corpo": "mulher_p5"}]}

var _quem: Humano
var _esqueleto: Skeleton3D
var _dentro := {}
var _quadro := -1
var _pior := 0.0
var _onde := ""
var _ao_contrario := 0.0


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	var muro := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(LARGURA, 3, 1)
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
		await _raspar(nome, "andando", false)
		await _raspar(nome, "correndo", true)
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
	_ao_contrario = 0.0
	fazer.call()
	await esperar(1.8)
	conferir("%s, %s: nada fica dentro da parede" % [nome, fazendo], _pior < POR, [_pior, _onde])
	conferir("%s, %s: o joelho não dobra para trás" % [nome, fazendo], _ao_contrario < JOELHO, _ao_contrario)


## Na diagonal contra a parede, ela desliza: o corpo que se vê vai para onde ela vai de verdade.
func _raspar(nome: String, como: String, correndo: bool) -> void:
	await por(_quem, LUGAR + Vector3(-LARGURA / 2.0 + 1.0, 0, -0.4), LUGAR + Vector3(9, 0, 9))
	_quem.direcao = Vector3(1, 0, 1).normalized()
	_quem.correndo = correndo
	await esperar(0.8)
	var escorrega := await escorregar(_quem)
	conferir("%s, %s de raspão na parede: o pé não escorrega" % [nome, como], escorrega < ESCORREGA, [escorrega, rapidez(_quem), animacao(_quem)])
	_quem.direcao = Vector3.ZERO
	_quem.correndo = false
	await esperar(0.4)


## O esqueleto às vezes se atualiza duas vezes no mesmo quadro, e o tempo contaria em dobro.
func _olhar() -> void:
	var novo_quadro := Engine.get_process_frames() != _quadro
	_quadro = Engine.get_process_frames()
	for lado: String in Braco.LADOS:
		_ao_contrario = maxf(_ao_contrario, joelho_ao_contrario(_osso("Thigh" + lado), _osso("Shin" + lado), _osso("Foot" + lado), frente_do_quadril(_esqueleto)))
	for osso: String in OSSOS:
		var z := _osso(osso).z
		if z <= LUGAR.z + ENTRA:
			_dentro[osso] = 0.0
		elif novo_quadro:
			_dentro[osso] = _dentro.get(osso, 0.0) + 1.0 / 60.0
		if _dentro.get(osso, 0.0) > _pior:
			_pior = _dentro[osso]
			_onde = osso


func _osso(nome: String) -> Vector3:
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(nome)).origin
