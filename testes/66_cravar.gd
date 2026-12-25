extends "res://testes/base.gd"
## O que é afiado, jogado com força, crava na madeira e fica: de ponta ou de fio, sem salto na hora. Na pedra, rebate. Cego, rebate em tudo. Dá para arrancar, vai junto com o que se mexe, e o progresso guarda.

const LUGAR := Vector3(-20, 0, 20)
const QUEM := "npc63"
const LONGE := 3.2
const AFIADOS: Array[String] = ["espada", "flecha", "machadinha"]
## Metros da ponta para dentro, graus entre o corte e o caminho, e graus que ele pode girar no quadro em que crava.
const DENTRO := Vector2(0.02, 0.16)
const TORTO := 40.0
const GIRA := 25.0

var _quem: Humano
var _item: Carregavel
var _alvo: Node3D


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"), true)
	Pessoas.npcs.merge(Tabela.ler("res://dados_do_jogo/npcs.json"), true)
	_quem = mundo.criar(QUEM, Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	_quem.cabeca.definir_rotina("")
	esvaziar(LUGAR, _quem)
	conferir("o material vem da tabela", Materiais.de(_por_alvo("teste_alvo_de_madeira")) == "madeira" and Materiais.de(_por_alvo("teste_alvo_de_pedra")) == "pedra")
	for tipo: String in Pegadas.objetos:
		conferir("%s: só o que crava tem corte" % tipo, (tipo in AFIADOS) == Pegadas.objetos[tipo].has("crava") and Voo.afiado(_novo(tipo)) == (tipo in AFIADOS))
	for tipo in AFIADOS:
		_por_alvo("teste_alvo_de_madeira")
		await _jogar(tipo)
		_como_ficou(tipo)
		await _arrancar(tipo)
	_por_alvo("teste_alvo_de_pedra")
	await _jogar("flecha")
	conferir("na pedra, a flecha rebate", not _item.cravado() and _item.global_position.y < 0.4, _item.global_position)
	_por_alvo("teste_alvo_de_madeira")
	await _jogar("graveto")
	conferir("o graveto rebate na madeira", not _item.cravado() and _item.global_position.y < 0.4, _item.global_position)
	await _no_boneco()
	await _na_caixa()
	await _progresso()


func _tirar(o_que: Variant) -> void:
	if is_instance_valid(o_que):
		mundo.retirar(o_que)
		o_que.free()


func _novo(tipo: String) -> Carregavel:
	_tirar(_item)
	_item = mundo.criar(tipo, Transform3D(Basis.IDENTITY, LUGAR + Vector3.LEFT * 2)) as Carregavel
	mundo.adicionar(_item)
	return _item


func _por_alvo(tipo: String) -> Node3D:
	_tirar(_alvo)
	_alvo = mundo.criar(tipo, Transform3D(Basis(Vector3.UP, PI), LUGAR + Vector3.BACK * LONGE))
	mundo.adicionar(_alvo)
	return _alvo


## Joga reto na altura do peito, e olha o giro no quadro em que crava.
func _jogar(tipo: String) -> void:
	_quem.arremesso.desistir()
	_quem.carregador.soltar()
	_tirar(_item)
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 5)
	_item = mundo.criar(tipo, _quem.global_transform) as Carregavel
	mundo.adicionar(_item)
	_quem.carregador.pegar(_item, true)
	await esperar(0.5)
	_quem.arremesso.mirar()
	_quem.arremesso.apontar(Vector3.BACK, LONGE, LUGAR + Vector3(0, 1.3, LONGE - 0.1))
	await esperar(0.6)
	_quem.arremesso.jogar()
	await ate(_item.voando, 1.0)
	var antes := _item.global_basis.get_rotation_quaternion()
	_item.set_meta("girou", 0.0)
	for i in 180:
		await physics_frame
		var agora := _item.global_basis.get_rotation_quaternion()
		if _item.cravado():
			_item.set_meta("girou", rad_to_deg(antes.angle_to(agora)))
			break
		antes = agora
	await esperar(0.8)


func _como_ficou(tipo: String) -> void:
	conferir("%s: crava na madeira" % tipo, _item.cravado(), _item.global_position)
	if not _item.cravado():
		return
	var corte: Node3D = (_item as ObjetoDeMao).corte
	var dentro := corte.global_position.z - (LUGAR.z + LONGE - 0.1)
	var torto := rad_to_deg(corte.global_basis.z.angle_to(Vector3.BACK))
	print("MEDIDA %-11s dentro %.1f cm, torto %.0f graus, girou %.0f no quadro, a %.2f m do chão" % [tipo, dentro * 100.0, torto, _item.get_meta("girou"), corte.global_position.y])
	conferir("%s: a ponta entra na madeira" % tipo, dentro > DENTRO.x and dentro < DENTRO.y, dentro)
	conferir("%s: chega com o corte para a frente" % tipo, torto < TORTO, torto)
	conferir("%s: sem salto ao cravar" % tipo, _item.get_meta("girou") < GIRA, _item.get_meta("girou"))
	conferir("%s: perto de onde mirou" % tipo, absf(corte.global_position.y - 1.3) < 0.45, corte.global_position.y)


func _arrancar(tipo: String) -> void:
	await por(_quem, LUGAR + Vector3(0, 0, LONGE - 0.9), LUGAR + Vector3.BACK * 9)
	conferir("%s: dá para alcançar" % tipo, _quem.interator.alvo(Interagivel.Modo.PEGAR) == _item.pegar)
	_quem.pegar_ou_soltar()
	await ate(func() -> bool: return _quem.carregador.item == _item and not _quem.manobra.preso(), 4.0)
	conferir("%s: arranca com a mão" % tipo, _quem.carregador.item == _item and not _item.cravado())
	await esperar(0.5)
	conferir("%s: e ele fica na mão" % tipo, _item.global_position.distance_to(_quem.global_position) < 1.8, _item.global_position)


func _no_boneco() -> void:
	_por_alvo("boneco_de_treino")
	await _jogar("flecha")
	conferir("a flecha crava no boneco, e ele apanha", _item.cravado() and (_alvo as Boneco).vida.atual < Vida.TOTAL)
	if not _item.cravado():
		return
	var antes := _item.global_position
	(_alvo as Boneco)._deitar(Vector3.BACK, 40.0)
	var andou := 0.0
	for i in 20:
		await physics_frame
		andou = maxf(andou, _item.global_position.distance_to(antes))
	conferir("e balança junto com ele", andou > 0.2, andou)


## Quem leva a caixa leva o que está cravado nela. Sem a caixa, cai.
func _na_caixa() -> void:
	_por_alvo("caixa")
	_alvo.global_position = LUGAR + Vector3(0, 0.05, 2.0)
	await _jogar("graveto")
	_quem.carregador.soltar()
	_tirar(_item)
	_item = mundo.criar("flecha", Transform3D(Basis.IDENTITY, _alvo.global_position + Vector3(0, 0.1, -0.6))) as Carregavel
	mundo.adicionar(_item)
	_item.cravar(_alvo, _item.global_transform)
	var nela := _alvo.global_transform.affine_inverse() * _item.global_transform
	await por(_quem, LUGAR + Vector3(0.0, 0, 1.0), _alvo.global_position)
	_quem.carregador.pegar(_alvo, true)
	await esperar(0.6)
	var agora := _alvo.global_transform.affine_inverse() * _item.global_transform
	conferir("vai junto com a caixa", agora.origin.distance_to(nela.origin) < 0.03 and _alvo.global_position.y > 0.5, agora.origin.distance_to(nela.origin))
	_quem.carregador.soltar()
	_tirar(_alvo)
	await esperar(1.0)
	conferir("sem a caixa, cai", not _item.cravado() and _item.global_position.y < 0.2, _item.global_position)


func _progresso() -> void:
	_por_alvo("teste_alvo_de_madeira")
	await _jogar("flecha")
	var estado: Dictionary = JSON.parse_string(JSON.stringify(_item.guardar()))
	var onde := _item.global_position
	_item.global_position = LUGAR
	_item.restaurar(estado, mundo)
	_item.religar(estado, mundo)
	await esperar(0.5)
	conferir("o progresso guarda o que está cravado", _item.cravado() and _item.global_position.distance_to(onde) < 0.01, [estado, _item.global_position])
