extends "res://testes/base.gd"
## O que se leva pela alça, como o balde e o lampião, e na ponta dos dedos, como a flor: na mão de quem pega_firme, parado, andando, correndo e agachado.

const QUEM := {"molde": "homem", "pecas": {"cabeca": "careca_homem_2", "corpo": "homem_p16"}, "firma_o_pe": true}
const LUGAR := Vector3(-20, 0, 20)
## Do meio da mão até a alça, em metros.
const NA_MAO := 0.012
## Graus que ele pode balançar, da posição em pé.
const BALANCA := 25.0
## O mesmo enquanto o braço o ergue, e a alça muda de rumo.
const BALANCA_ERGUENDO := 50.0
## Metros da ponta de baixo ao chão, e do meio do objeto até o osso da coxa.
const DO_CHAO := 0.05
const DA_COXA := 0.12

var _quem: Humano
var _item: ObjetoDeMao
var _pior := {}
var _olhando := false


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc95"] = QUEM.merged({"pega_firme": true})
	Pessoas.npcs["npc96"] = QUEM
	_quem = _nova("npc95", LUGAR)
	process_frame.connect(_olhar)
	for tipo: String in ["balde", "lampiao", "flor"]:
		await _levar(tipo)
	process_frame.disconnect(_olhar)
	await _no_poco()
	await _nos_bracos()


func _nova(nome: String, onde: Vector3) -> Humano:
	var nova := mundo.criar(nome, Transform3D(Basis.IDENTITY, onde)) as Humano
	mundo.adicionar(nova)
	nova.cabeca.definir_rotina("")
	return nova


func _objeto(tipo: String, onde: Vector3) -> ObjetoDeMao:
	var novo := mundo.criar(tipo, Transform3D(Basis.IDENTITY, onde)) as ObjetoDeMao
	mundo.adicionar(novo)
	return novo


func _levar(tipo: String) -> void:
	await por(_quem, LUGAR, LUGAR + Vector3.BACK)
	_item = _objeto(tipo, LUGAR + Vector3(0, 0.02, 0.6))
	await esperar(0.4)
	conferir("%s: pega do chão" % tipo, _quem.carregador.pegar(_item))
	await esperar(1.8)
	conferir("%s: em uma mão, com o corpo livre" % tipo, _quem.carregador.na_mao() == _item and not _quem.carregador.esta_carregando() and _quem.aparencia._dedos.fechada(".R") > 0.99)
	var em_pe := _item.dados().get("pende", false) as bool
	await _caso(tipo + " parado", em_pe, func() -> void: await esperar(0.6))
	await _caso(tipo + " andando", em_pe, func() -> void: await andar(_quem, Vector3.BACK, 1.4))
	await _caso(tipo + " virando", em_pe, func() -> void: await andar(_quem, Vector3.RIGHT, 0.8))
	await _caso(tipo + " correndo", em_pe, func() -> void: await andar(_quem, Vector3.FORWARD, 1.2, true))
	await esperar(1.0)
	await _caso(tipo + " agachado", em_pe, func() -> void:
		_quem.agachar()
		await esperar(1.0)
		await andar(_quem, Vector3.BACK, 0.8)
		_quem.em_pe()
		await esperar(1.0))
	if _item.dados().has("usar"):
		conferir("%s: usa" % tipo, _quem.uso.usar())
		await _caso(tipo + " usando", em_pe, func() -> void: await ate(func() -> bool: return not _quem.uso.ativo(), 5.0))
	else:
		conferir("%s: não há o que fazer com ele, e nada quebra" % tipo, not _quem.uso.usar())
	_quem.carregador.soltar()
	await esperar(1.0)
	conferir("%s: larga, e ele cai no chão" % tipo, _item.dono == null and absf(_item.global_position.y) < 0.15, _item.global_position)
	mundo.retirar(_item)
	_item.free()


func _caso(nome: String, em_pe: bool, fazer: Callable) -> void:
	_pior = {"solto": 0.0, "torto": 0.0, "chao": INF, "coxa": INF, "quadros": 0}
	_olhando = true
	await fazer.call()
	_olhando = false
	print("MEDIDA %-20s solto %.0f mm, torto %.0f graus, a %.2f m do chão e %.2f da coxa" % [nome, _pior.solto * 1000, _pior.torto, _pior.chao, _pior.coxa])
	conferir("%s: a mão não sai dele" % nome, _pior.quadros > 20 and _pior.solto < NA_MAO, _pior)
	conferir("%s: não bate no chão" % nome, _pior.chao > DO_CHAO, _pior)
	if em_pe:
		conferir("%s: pende em pé" % nome, _pior.torto < (BALANCA_ERGUENDO if nome.ends_with("usando") else BALANCA), _pior)
		conferir("%s: não entra na perna" % nome, _pior.coxa > DA_COXA, _pior)


## No fim do quadro, como se vê na tela.
func _olhar() -> void:
	if not _olhando:
		return
	_pior.quadros += 1
	var palma := _quem.aparencia.ponto_da_mao().global_transform * _item.ate_o_cabo(_quem.aparencia)
	var dali := (_item.global_transform * _item.cabo.transform).affine_inverse() * palma
	_pior.solto = maxf(_pior.solto, Vector2(dali.x, dali.z).length())
	_pior.torto = maxf(_pior.torto, rad_to_deg(_item.global_basis.y.angle_to(Vector3.UP)))
	var caixa := _item.global_transform * Formas.caixa(_item)
	_pior.chao = minf(_pior.chao, caixa.position.y - _quem.global_position.y)
	var esqueleto: Skeleton3D = _quem.aparencia._esqueleto
	var de := esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("Thigh.R")).origin
	var ate_la := esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("Shin.R")).origin
	var meio := caixa.get_center()
	_pior.coxa = minf(_pior.coxa, meio.distance_to(Geometry3D.get_closest_point_to_segment(meio, de, ate_la)))


## O poço pede um balde, e aceita o que está pendurado na mão.
func _no_poco() -> void:
	var balde := objeto("balde") as Balde
	var poco := objeto("poco")
	_quem.carregador.pegar(balde, true)
	await por(_quem, poco.global_position + Vector3(0, 0, 1.2), poco.global_position)
	await esperar(0.5)
	_quem.usar()
	await esperar(0.5)
	conferir("enche no poço o balde levado pela alça", balde.cheio and _quem.carregador.na_mao() == balde, _quem.fala.text)
	_quem.carregador.soltar()
	await esperar(0.5)


## Quem não pega_firme continua levando o balde nos braços.
func _nos_bracos() -> void:
	var outra := _nova("npc96", LUGAR)
	var balde := _objeto("balde", LUGAR + Vector3.BACK)
	conferir("os outros levam o balde nos braços", outra.carregador.pegar(balde, true) and outra.carregador.esta_carregando() and outra.carregador.na_mao() == null)
	outra.carregador.soltar()
