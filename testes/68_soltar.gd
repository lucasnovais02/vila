extends "res://testes/base.gd"
## Um toque em E com algo nas mãos: elas abrem e o objeto cai dali, na hora. Ninguém agacha, vira nem para, e ele não atravessa mesa, parede nem quem o soltou.

const LUGAR := Vector3(-20, 0, 20)
const PESSOAS := ["npc60", "npc64"]
const OBJETOS := ["caixa", "caneca", "enxada", "balde", "espada"]
## Metros: quanto o objeto pode sair do lugar no quadro em que é solto, além do que a pessoa já andava, quanto o quadril pode descer, e a que altura ele ainda está no chão.
const SALTO := 0.03
const AGACHA := 0.08
const NO_CHAO := 0.35
## Mais que isto dentro de algo, em metros, não é só encostar.
const ENTRA := 0.03
## Metros que ela anda em 1,5 s depois de soltar a caixa.
const SEGUE := 1.8
## Em quantos segundos ele cai.
const CAI_EM := 1.6

var _quem: Humano
var _item: Carregavel
var _esqueleto: Skeleton3D


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"), true)
	Pessoas.npcs.merge(Tabela.ler("res://dados_do_jogo/npcs.json"), true)
	for nome: String in PESSOAS:
		_quem = mundo.criar(nome, Transform3D(Basis.IDENTITY, LUGAR)) as Humano
		mundo.adicionar(_quem)
		_quem.cabeca.definir_rotina("")
		mundo.definir_jogador(_quem)
		esvaziar(LUGAR, _quem)
		teclado(false)
		_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
		for tipo: String in OBJETOS:
			await _solta(nome, tipo, false)
			await _solta(nome, tipo, true)
	for tipo: String in OBJETOS:
		await _na_parede(tipo)
		await _na_mesa(tipo)
	await _andando_com_a_caixa()
	await _pelo_teclado()
	await _a_pedido()


func _dar(tipo: String) -> void:
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 9)
	_item = mundo.criar(tipo, Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0.1, 0.8))) as Carregavel
	mundo.adicionar(_item)
	_quem.carregador.pegar(_item, true)
	await esperar(0.6)


func _tirar(o_que: Node3D) -> void:
	mundo.retirar(o_que)
	o_que.free()


func _quadril() -> float:
	return (_esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone("Hips"))).origin.y


## Quantos metros ele entrou no que o cerca, menos no que está debaixo.
func _dentro(menos: Array[RID] = []) -> float:
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = _item._forma.shape
	consulta.transform = _item._forma.global_transform.translated(Vector3.UP * 0.04)
	consulta.collision_mask = _item.collision_mask
	consulta.exclude = menos + [_item.get_rid()]
	var pares := _item.get_world_3d().direct_space_state.collide_shape(consulta)
	var pior := 0.0
	for i in range(0, pares.size(), 2):
		pior = maxf(pior, pares[i].distance_to(pares[i + 1]))
	return pior


func _solta(nome: String, tipo: String, correndo: bool) -> void:
	var qual := "%s, %s, %s" % [nome, tipo, "correndo" if correndo else "parada"]
	await _dar(tipo)
	if correndo:
		_quem.direcao = Vector3.BACK
		_quem.correndo = tipo != "caixa" # com ela não se corre, e quem saísse correndo daria com ela, no ar
		await esperar(0.8)
	var antes := _item.global_position
	var rapidez_antes := rapidez(_quem)
	var alto := _quadril()
	_quem.pegar_ou_soltar()
	conferir("%s: sai da mão no mesmo instante" % qual, _quem.carregador.item == null and _item.dono == null and not _quem.manobra.preso())
	await physics_frame
	conferir("%s: sem salto" % qual, _item.global_position.distance_to(antes) < SALTO + (rapidez_antes + 1.0) / 60.0, _item.global_position.distance_to(antes))
	var desceu := 0.0
	var parou := false
	for i in int(CAI_EM * 60):
		await physics_frame
		desceu = maxf(desceu, alto - _quadril())
		parou = parou or correndo and i < 20 and rapidez(_quem) < rapidez_antes * 0.8
	_quem.direcao = Vector3.ZERO
	_quem.correndo = false
	conferir("%s: ninguém agacha" % qual, desceu < AGACHA, desceu)
	conferir("%s: nem para" % qual, not parou)
	conferir("%s: cai no chão" % qual, _item.global_position.y + _item.base() < NO_CHAO and _item.linear_velocity.length() < 1.0, _item.global_position - _quem.global_position)
	conferir("%s: fora de quem soltou" % qual, _dentro() < ENTRA, [_dentro(), _item.global_position - _quem.global_position])
	await por(_quem, _item.meio().slide(Vector3.UP) - Vector3(0, 0, 0.7), _item.meio())
	_quem.pegar_ou_soltar()
	await ate(func() -> bool: return _quem.carregador.item == _item and not _quem.manobra.preso(), 3.0)
	conferir("%s: e pode ser pego de novo" % qual, _quem.carregador.item == _item)
	_quem.carregador.soltar()
	await physics_frame
	_tirar(_item)


func _bloco(tamanho: Vector3, onde: Vector3) -> StaticBody3D:
	var bloco := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = tamanho
	bloco.add_child(forma)
	mundo.add_child(bloco)
	bloco.global_position = onde
	return bloco


## Colada em um muro, com ele à frente e à direita, onde está a mão.
func _na_parede(tipo: String) -> void:
	await _dar(tipo)
	var fundo := 0.75 if _quem.carregador.esta_carregando() else 0.32
	var muros := [_bloco(Vector3(3, 2.5, 0.3), LUGAR + Vector3(0, 1.25, fundo + 0.15)), _bloco(Vector3(0.3, 2.5, 3), LUGAR + Vector3(-0.32 - 0.15, 1.25, 0))]
	await physics_frame
	await physics_frame
	_quem.pegar_ou_soltar()
	await esperar(CAI_EM)
	conferir("%s, no canto: fica do lado de cá da parede" % tipo, _dentro([_quem.get_rid()]) < ENTRA and _item.meio().z < LUGAR.z + fundo and _item.meio().x > LUGAR.x - 0.32 and _item.global_position.y > LUGAR.y - 0.3, [_dentro([_quem.get_rid()]), _item.meio() - LUGAR])
	for muro: Node3D in muros:
		muro.free()
	_tirar(_item)


## De frente para uma mesa: cai em cima dela, ou no chão, mas nunca dentro.
func _na_mesa(tipo: String) -> void:
	await _dar(tipo)
	var mesa := _bloco(Vector3(1.6, 0.75, 0.9), LUGAR + Vector3(0, 0.375, 0.8))
	await physics_frame
	await physics_frame
	_quem.pegar_ou_soltar()
	await esperar(CAI_EM)
	conferir("%s, na mesa: não entra nela" % tipo, _dentro() < ENTRA and _item.global_position.y > LUGAR.y - 0.3, [_dentro(), _item.meio() - LUGAR])
	mesa.free()
	_tirar(_item)


## Sobra de 24/12/2026: quem solta a caixa andando a deixa ao lado, e segue o caminho sem parar nela nem passar por dentro.
func _andando_com_a_caixa() -> void:
	await _dar("caixa")
	_quem.direcao = Vector3.BACK
	await esperar(0.8)
	_quem.pegar_ou_soltar()
	var perto := INF
	var de := _quem.global_position.z
	for i in 90:
		await physics_frame
		perto = minf(perto, _item.meio().slide(Vector3.UP).distance_to(_quem.global_position.slide(Vector3.UP)))
	_quem.direcao = Vector3.ZERO
	conferir("andando, não passa por dentro da caixa que soltou", perto > 0.35, perto)
	conferir("e segue o caminho", _quem.global_position.z - de > SEGUE, _quem.global_position.z - de)
	_tirar(_item)


func _pelo_teclado() -> void:
	teclado(true)
	await _dar("caixa")
	await teclar(KEY_E)
	conferir("um toque em E solta", _quem.carregador.item == null and not _quem.manobra.preso())
	_tirar(_item)
	teclado(false)


## O morador a quem se diz "Largue" também só abre a mão.
func _a_pedido() -> void:
	await _dar("caneca")
	Rotina.criar("largar_objeto").cumprir_ja(_quem.cabeca)
	conferir("a pedido, também solta na hora", _quem.carregador.item == null and not _quem.manobra.preso())
	_tirar(_item)
