extends "res://testes/base.gd"
## O que a npc57 consertou na npc56: ao pegar e ao pôr no chão, nenhum dedo entra nele. E o balde não fica dentro da perna. Um objeto por vez, com a pose final de cada quadro.

const LUGAR := Vector3(-20, 0, 20)
const OBJETOS := ["balde", "caixa", "caneca", "enxada", "espada", "flor", "graveto", "lampiao"]
const DEDOS := ["Fingers", "Pontas", "Unhas", "Thumb", "PontaThumb", "Indicador", "Medio", "Anelar", "Minimo"]
## Metros que a junta de um dedo pode ficar abaixo do chão. Na npc56, até 0,05 na espada.
const ENTRA := 0.0
## Metros do meio do balde até o osso da perna, parada: a metade da largura dele e a da perna. Na npc56, 0,1.
const DA_PERNA := 0.22

var _quem: Humano
var _esqueleto: Skeleton3D
var _ossos: Array[int] = []
var _baixo := INF
## A altura do chão ali, que não é zero.
var _chao := 0.0
var _qual := ""


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc93"] = Tabela.ler("res://dados_do_jogo/npcs.json").npc57
	_quem = mundo.criar("npc93", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	_quem.cabeca.definir_rotina("")
	_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	for osso in _esqueleto.get_bone_count():
		var nome := _esqueleto.get_bone_name(osso)
		if DEDOS.any(func(dedo: String) -> bool: return nome.begins_with(dedo)):
			_ossos.append(osso)
	_esqueleto.skeleton_updated.connect(_ver)
	for tipo: String in OBJETOS:
		await _pegar_e_por(tipo)


func _pegar_e_por(tipo: String) -> void:
	await por(_quem, LUGAR, LUGAR + Vector3(0, 0, 9))
	var item := mundo.criar(tipo, Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0.02, 0.6))) as Carregavel
	mundo.adicionar(item)
	await esperar(0.5)
	_chao = _quem.global_position.y + _quem.manobra._altura_em(LUGAR)
	_baixo = INF
	_quem.carregador.pegar(item)
	await ate(func() -> bool: return _quem.carregador.item == item and not _quem.manobra.preso(), 5.0)
	conferir("%s, pegar: nenhum dedo entra no chão" % tipo, _quem.carregador.item == item and _baixo > -ENTRA, [_baixo, _qual])
	await esperar(0.7)
	if tipo == "balde":
		conferir("balde: não entra na perna", _da_perna(item) > DA_PERNA, _da_perna(item))
	_baixo = INF
	_quem.carregador.por_ou_soltar()
	await ate(func() -> bool: return _quem.carregador.item == null and not _quem.manobra.preso(), 5.0)
	conferir("%s, pôr: nenhum dedo entra no chão" % tipo, _quem.carregador.item == null and _baixo > -ENTRA, [_baixo, _qual])
	mundo.retirar(item)
	item.free()


func _ver() -> void:
	for osso in _ossos:
		var alto := (_esqueleto.global_transform * _esqueleto.get_bone_global_pose(osso)).origin.y - _chao
		if alto < _baixo:
			_baixo = alto
			_qual = "%s a %.2f s" % [_esqueleto.get_bone_name(osso), _quem.manobra._tempo]


## No plano do chão, do meio do balde até o osso da perna direita, na altura dele.
func _da_perna(balde: Carregavel) -> float:
	var perto := INF
	var onde := func(osso: String) -> Vector3: return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(osso)).origin
	var meio := balde.global_transform * Formas.caixa(balde).get_center()
	for parte: Array in [["Thigh.R", "Shin.R"], ["Shin.R", "Foot.R"]]:
		for passo in 21:
			var ponto: Vector3 = (onde.call(parte[0]) as Vector3).lerp(onde.call(parte[1]), passo / 20.0)
			if absf(ponto.y - meio.y) < Formas.caixa(balde).size.y / 2.0:
				perto = minf(perto, (ponto - meio).slide(Vector3.UP).length())
	return perto
