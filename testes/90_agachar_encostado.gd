extends "res://testes/base.gd"
## Quem agacha, se abaixa ou rola encostado em um objeto não fica com o corpo dentro dele.
## Os ossos só valem dentro de "skeleton_updated": fora dele, a pose vem sem os ajustes.

const PARTES := ["Head", "Hand.L", "Hand.R", "Fingers.L", "Fingers.R", "Forearm.L", "Forearm.R", "Shin.L", "Shin.R", "Foot.L", "Foot.R"]
## Quantos quadros, de 60, cada parte pode passar dentro. Rolar é rápido, e o corpo raspa.
const QUADROS := {"agachar": 3, "abaixar": 3, "rolar": 15}
const LUGAR := Vector3(-20, 0, 26)

var _quem: Humano
var _esqueleto: Skeleton3D
var _coisa: Node3D
var _dentro := {}
var _olhando := false


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc88"] = {"molde": "homem", "pecas": {"cabeca": "careca_homem_2", "corpo": "homem_p13"}}
	_quem = mundo.criar("npc88", Transform3D(Basis.IDENTITY, Vector3(-20, 0, 20))) as Humano
	mundo.adicionar(_quem)
	_quem.cabeca.definir_rotina("")
	_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	_esqueleto.skeleton_updated.connect(_olhar)
	for tipo: String in ["casinha_lowpoly", "poco", "pedra_3"]:
		esvaziar(LUGAR, _quem)
		_coisa = mundo.criar(tipo, Transform3D(Basis.IDENTITY, LUGAR)) as Node3D
		mundo.adicionar(_coisa)
		await esperar(0.2)
		for faz: String in QUADROS:
			await _encostar_e(faz)
			var pior: int = _dentro.values().max() if not _dentro.is_empty() else 0
			conferir("%s encostado em %s: %d quadros dentro %s" % [faz, tipo, pior, _dentro], pior <= QUADROS[faz])
		await por(_quem, LUGAR + Vector3.FORWARD * 8.0, LUGAR)
		mundo.retirar(_coisa)
		_coisa.queue_free()


func _encostar_e(faz: String) -> void:
	await por(_quem, LUGAR + Vector3.FORWARD * 5.0, LUGAR)
	_quem.direcao = Vector3.BACK
	await esperar(3.6)
	_quem.direcao = Vector3.ZERO
	await esperar(0.4)
	if faz == "agachar":
		_quem.agachar()
	else:
		_quem.manobra._comecar([{"acao": faz}])
	_dentro = {}
	_olhando = true
	await esperar(1.0)
	_olhando = false
	_quem.em_pe()
	await esperar(0.6)


func _olhar() -> void:
	if not _olhando:
		return
	for parte: String in PARTES:
		var ponto := PhysicsPointQueryParameters3D.new()
		ponto.position = _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(parte)).origin
		ponto.collision_mask = 1
		ponto.exclude = [_quem.get_rid()]
		for achado in _quem.get_world_3d().direct_space_state.intersect_point(ponto):
			if achado.collider == _coisa or _coisa.is_ancestor_of(achado.collider):
				_dentro[parte] = _dentro.get(parte, 0) + 1
				break
