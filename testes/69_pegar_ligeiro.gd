extends "res://testes/base.gd"
## Pegar e pôr sem demora e sem paradas: quanto leva até a mão tocar e até a pessoa ficar livre, e se o corpo todo fica imóvel no meio.
## Quem quer andar depois do toque já sai andando, e quem vinha correndo não para antes de se abaixar.

const LUGAR := Vector3(-20, 0, 20)
const PESSOAS := ["npc60", "npc64"]
## O lampião bateria na mesa: ela ainda recua um passo com ele, e larga o passo se o jogador quiser andar. Objeto, altura, e até quantos segundos, de perto: o toque, ficar livre, e o mesmo ao pôr.
const CASOS := [["caneca", 0.75, 0.42, 0.65, 0.75, 1.0], ["lampiao", 1.15, 0.45, 1.1, 0.8, 1.0], ["graveto", 0.0, 0.55, 0.95, 0.65, 1.0], ["caixa", 0.0, 0.75, 1.3, 0.75, 1.3]]
## Quanto se soma vindo de 1,5 m e no fim de uma corrida.
const DE_LONGE := 0.65
const CORRENDO := 0.4
## Mais devagar que isto, em m/s, está imóvel, e por quantos segundos seguidos pode estar.
const IMOVEL := 0.15
const PAUSA := 0.14
## Segundos depois do toque para já ter saído do lugar, em metros.
const SAI_EM := 0.6
const SAIU := 0.12
## Sobras de 24/12/2026, ao tirar algo da mesa: o tronco curvava 52 graus, e com algo comprido ela recuava de 0,94 a 1,20 m.
const DA_MESA := {"npc65": ["caneca", "espada", "enxada", "graveto"], "npc66": ["caneca", "espada"], "npc67": ["caneca", "espada", "enxada", "graveto"], "npc68": ["caneca", "espada"], "npc69": ["caneca", "espada", "enxada", "graveto"]}
const CURVA := 45.0 # graus do peito, no pior quadro
const RECUA := 0.8 # metros
const NA_MESA := 0.02 # metros que a ponta pode entrar no tampo

var _quem: Humano
var _item: Carregavel
var _mesa: StaticBody3D
var _esqueleto: Skeleton3D
var _olhando := false
var _antes := {}
var _imovel := 0
var _pausa := 0


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"), true)
	Pessoas.npcs.merge(Tabela.ler("res://dados_do_jogo/npcs.json"), true)
	for nome: String in PESSOAS:
		_entra(nome)
		for caso: Array in CASOS:
			await _montar(caso, 0.0)
			await _medir("%s, %s, pegar" % [nome, caso[0]], func() -> void: _quem.carregador.pegar(_item), caso[2], caso[3])
			if _mesa != null:
				await por(_quem, LUGAR + Vector3(0, 0, -0.15), LUGAR + Vector3.BACK * 50)
			await esperar(0.6)
			await _medir("%s, %s, pôr" % [nome, caso[0]], func() -> void: _quem.carregador.por_ou_soltar(), caso[4], caso[5])
			await _desmontar()
			await _montar(caso, 0.8)
			await _medir("%s, %s, de longe" % [nome, caso[0]], func() -> void: _quem.carregador.pegar(_item), caso[2] + DE_LONGE, caso[3] + DE_LONGE)
			await _desmontar()
			await _correndo(nome, caso)
			await _sai_andando(nome, caso)
		_esqueleto.skeleton_updated.disconnect(_olhar)
	for nome: String in DA_MESA:
		_entra(nome)
		for tipo: String in DA_MESA[nome]:
			for altura: float in [0.75, 0.9]:
				await _da_mesa(nome, tipo, altura)


func _entra(nome: String) -> void:
	_quem = mundo.criar(nome, Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	_quem.cabeca.definir_rotina("")
	mundo.definir_jogador(_quem)
	esvaziar(LUGAR, _quem)
	teclado(false)
	_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	_esqueleto.skeleton_updated.connect(_olhar)


func _montar(caso: Array, longe: float) -> void:
	await por(_quem, LUGAR + Vector3.FORWARD * longe, LUGAR + Vector3.BACK * 9)
	var alto: float = caso[1]
	if alto > 0.0:
		_mesa = StaticBody3D.new()
		var forma := CollisionShape3D.new()
		forma.shape = BoxShape3D.new()
		forma.shape.size = Vector3(1.6, alto, 0.9)
		_mesa.add_child(forma)
		mundo.add_child(_mesa)
		_mesa.global_position = LUGAR + Vector3(0, alto / 2.0, 1.0)
	_item = mundo.criar(caso[0], Transform3D(Basis(Vector3.UP, 0.4), LUGAR + Vector3(0.1, alto + 0.01, 0.85 if alto == 0.0 else 0.8))) as Carregavel
	mundo.adicionar(_item)
	await esperar(0.7)


func _desmontar() -> void:
	_quem.direcao = Vector3.ZERO
	_quem.correndo = false
	_quem.carregador.soltar()
	await physics_frame
	mundo.retirar(_item)
	_item.free()
	if _mesa != null:
		_mesa.free()
		_mesa = null



func _da_mesa(nome: String, tipo: String, altura: float) -> void:
	var qual := "%s, %s, mesa de %.2f" % [nome, tipo, altura]
	await _montar([tipo, altura], 0.0)
	var linha := miolo(_item)
	_quem.carregador.pegar(_item)
	var pior := {"curva": 0.0, "entra": 0.0}
	var olhar := func() -> void:
		var peito := _esqueleto.find_bone("Chest")
		var virou := (_esqueleto.get_bone_global_pose(peito).basis * _esqueleto.get_bone_global_rest(peito).basis.inverse()).orthonormalized()
		pior.curva = maxf(pior.curva, rad_to_deg((virou * Vector3.UP).angle_to(Vector3.UP)))
		if _nas_maos():
			for ponto: Vector3 in linha:
				var onde := _item.global_transform * ponto
				pior.entra = maxf(pior.entra, minf(LUGAR.y + altura - onde.y, onde.z - (_mesa.global_position.z - 0.45)))
	_esqueleto.skeleton_updated.connect(olhar)
	await ate(_nas_maos, 4.0)
	var de := _quem.global_position
	await ate(func() -> bool: return not _quem.manobra.preso(), 4.0)
	await esperar(0.5)
	_esqueleto.skeleton_updated.disconnect(olhar)
	print("MEDIDA %s: curva %.0f, recua %.2f, entra %.3f" % [qual, pior.curva, _quem.global_position.distance_to(de), pior.entra])
	conferir("%s: o tronco não curva demais" % qual, pior.curva < CURVA, pior.curva)
	conferir("%s: recua pouco" % qual, _quem.global_position.distance_to(de) < RECUA, _quem.global_position.distance_to(de))
	conferir("%s: e nada entra na mesa" % qual, pior.entra < NA_MESA, pior.entra)
	await _desmontar()


func _nas_maos() -> bool:
	return _item.dono == _quem and not _item.reservado()


func _medir(qual: String, fazer: Callable, toca_ate: float, livre_ate: float) -> void:
	var estava := _nas_maos()
	_antes = {}
	_imovel = 0
	_pausa = 0
	var inicio := Engine.get_physics_frames()
	fazer.call()
	_olhando = true
	await ate(func() -> bool: return _nas_maos() != estava, 4.0)
	var toque := (Engine.get_physics_frames() - inicio) / 60.0
	await ate(func() -> bool: return not _quem.manobra.preso(), 4.0)
	var livre := (Engine.get_physics_frames() - inicio) / 60.0
	_olhando = false
	print("MEDIDA %-30s toque %.2f s, livre %.2f s, imóvel %.2f s" % [qual, toque, livre, _pausa / 60.0])
	conferir("%s: toca logo" % qual, _nas_maos() != estava and toque < toca_ate, toque)
	conferir("%s: e fica livre logo" % qual, livre < livre_ate, livre)
	conferir("%s: sem parar no meio" % qual, _pausa / 60.0 < PAUSA, _pausa / 60.0)


func _olhar() -> void:
	if not _olhando:
		return
	var osso := func(nome: String) -> Vector3: return (_esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(nome))).origin
	var agora := {"mao": osso.call("Hand.R"), "quadril": osso.call("Hips"), "corpo": _quem.global_position}
	if not _antes.is_empty():
		var parado := agora.keys().all(func(parte: String) -> bool: return (agora[parte] as Vector3).distance_to(_antes[parte]) * 60.0 < IMOVEL)
		_imovel = _imovel + 1 if parado else 0
		_pausa = maxi(_pausa, _imovel)
	_antes = agora


## Vem no embalo da corrida: não anda devagar até lá.
func _correndo(nome: String, caso: Array) -> void:
	await _montar(caso, 3.0)
	_quem.direcao = Vector3.BACK
	_quem.correndo = true
	await ate(func() -> bool: return _quem.global_position.z > LUGAR.z - 0.6, 3.0)
	_quem.direcao = Vector3.ZERO
	_quem.correndo = false
	await _medir("%s, %s, correndo" % [nome, caso[0]], func() -> void: _quem.carregador.pegar(_item), caso[2] + CORRENDO, caso[3] + CORRENDO)
	await _desmontar()


func _sai_andando(nome: String, caso: Array) -> void:
	await _montar(caso, 0.0)
	_quem.carregador.pegar(_item)
	await ate(_nas_maos, 4.0)
	var de := _quem.global_position
	_quem.direcao = Vector3.LEFT
	await esperar(SAI_EM)
	conferir("%s, %s: quem quer andar já sai com ele" % [nome, caso[0]], _quem.global_position.distance_to(de) > SAIU and _nas_maos(), _quem.global_position.distance_to(de))
	await _desmontar()
