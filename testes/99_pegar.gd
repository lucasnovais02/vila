extends "res://testes/base.gd"
## Pegar e pôr com as mãos, da npc53 em diante: no chão, na mesa e no alto, com uma mão e com as duas.
## No quadro do toque a palma está no objeto. Antes dele o objeto pegado não sai do lugar, e depois não sai da mão. Posto, fica onde foi posto.
## Só alguns: node testes/rodar.mjs 99 caixa espada

const FATIAS := 3
const LUGAR := Vector3(-20, 0, 20)
const ALTURAS := {"chao": 0.0, "mesa": 0.75, "alto": 1.15}
const OBJETOS := ["caixa", "espada", "caneca", "balde", "enxada", "lampiao", "graveto"]
## Metros: da palma ao objeto no toque e enquanto o leva, quanto ele anda sozinho, quanto entra no apoio e no corpo, e quanto sai do lugar depois de posto.
const NO_TOQUE := 0.01
const LEVANDO := 0.03
const SOZINHO := 0.005
const NO_APOIO := 0.02
const NO_CORPO := 0.02
const DEPOIS := 0.06
const DEMORA := 4.0
const PONTOS := 16
const CORPO := [["Hips", "Neck", 0.09], ["Thigh.L", "Shin.L", 0.05], ["Thigh.R", "Shin.R", 0.05], ["Shin.L", "Foot.L", 0.03], ["Shin.R", "Foot.R", 0.03]]

var _quem: Humano
var _item: Carregavel
var _esqueleto: Skeleton3D
var _apoio: StaticBody3D
## Onde ele repousa, antes de alguém o pegar.
var _altura := 0.0
var _olhando := false
var _tocava := false
var _antes: Transform3D
var _pior := {}
var _quando := {}
var _quadros := 0
## O miolo do objeto, de ponta a ponta.
var _linha: Array[Vector3] = []


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"), true)
	Pessoas.npcs.merge(Tabela.ler("res://dados_do_jogo/npcs.json"), true)
	_nova_pessoa(LUGAR)
	var pedidos := Array(OS.get_cmdline_user_args()).filter(func(p: String) -> bool: return p in OBJETOS)
	for tipo: String in da_fatia(pedidos if not pedidos.is_empty() else OBJETOS):
		for altura: String in ALTURAS:
			await _pegar_e_por(tipo, altura)
	if primeira_fatia():
		await _primeira_vez()
		await _interrompida()
		await _acenando()
		await _sem_lugar()
		await _virar_com_a_caixa()
	_esqueleto.skeleton_updated.disconnect(_olhar)


func _nova_pessoa(onde: Vector3) -> void:
	_quem = mundo.criar("npc53", Transform3D(Basis.IDENTITY, onde)) as Humano
	mundo.adicionar(_quem)
	_quem.cabeca.definir_rotina("")
	_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	_esqueleto.skeleton_updated.connect(_olhar)


func _pegar_e_por(tipo: String, onde: String) -> void:
	var nome := "%s, %s" % [tipo, onde]
	await _montar(tipo, ALTURAS[onde])
	_altura = _item.global_position.y
	if _item is ObjetoDeMao and _altura + (_item as ObjetoDeMao).cabo.position.y - LUGAR.y > Pega.tabela.mais_alto - 0.1: # a mão não chega lá
		await _desmontar()
		return
	await _medir(func() -> void: _quem.carregador.pegar(_item))
	_mostrar("%s, pegar" % nome)
	conferir("%s: fica com ele" % nome, _quem.carregador.item == _item and not _quem.manobra.preso())
	if _apoio != null: # ela recuou: volta para a frente da mesa, como quem quer pôr nela
		await por(_quem, LUGAR + Vector3(0, 0, -0.15), LUGAR + Vector3.BACK * 50.0)
	await esperar(0.5)
	await _medir(func() -> void: _quem.carregador.por_ou_soltar())
	_mostrar("%s, pôr" % nome)
	var posto := _item.global_position
	conferir("%s: põe na altura certa" % nome, _quem.carregador.item == null and absf(posto.y - _altura) < 0.05, posto)
	await esperar(0.7)
	conferir("%s: e ele fica lá" % nome, _item.global_position.distance_to(posto) < DEPOIS, _item.global_position.distance_to(posto))
	await _desmontar()


func _montar(tipo: String, altura: float) -> void:
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 50.0)
	if altura > 0.0:
		_apoio = StaticBody3D.new()
		var forma := CollisionShape3D.new()
		forma.shape = BoxShape3D.new()
		forma.shape.size = Vector3(1.6, altura, 0.9)
		_apoio.add_child(forma)
		mundo.add_child(_apoio)
		_apoio.global_position = LUGAR + Vector3(0, altura / 2.0, 1.0)
	_item = mundo.criar(tipo, Transform3D(Basis(Vector3.UP, 0.4), LUGAR + Vector3(0.1, altura + 0.01, 0.85 if altura == 0.0 else 0.8))) as Carregavel
	mundo.adicionar(_item)
	_linha = miolo(_item)
	await esperar(0.7)


func _desmontar() -> void:
	_quem.carregador.soltar()
	mundo.retirar(_item)
	_item.queue_free()
	if _apoio != null:
		_apoio.queue_free()
		_apoio = null
	await esperar(0.1)


func _medir(fazer: Callable) -> void:
	_pior = {"toque": -1.0, "levando": 0.0, "sozinho": 0.0, "apoio": 0.0, "corpo": 0.0}
	_quando = {}
	_quadros = 0
	_antes = _item.global_transform
	fazer.call()
	_tocava = _nas_maos()
	_olhando = true
	var inicio := Engine.get_physics_frames()
	await ate(func() -> bool: return not _quem.manobra.preso(), DEMORA)
	_pior.demora = (Engine.get_physics_frames() - inicio) / float(Engine.physics_ticks_per_second)
	_olhando = false


func _mostrar(nome: String) -> void:
	print("MEDIDA %-24s toque %.1f cm, levando %.1f, sozinho %.1f, no apoio %.1f, no corpo %.1f %s, %.1f s" % [nome, _pior.toque * 100, _pior.levando * 100, _pior.sozinho * 100, _pior.apoio * 100, _pior.corpo * 100, _quando.get("corpo", ""), _pior.demora])
	conferir("%s: a palma está nele no toque" % nome, _pior.toque >= 0.0 and _pior.toque < NO_TOQUE, _pior.toque)
	conferir("%s: não sai da mão" % nome, _pior.levando < LEVANDO, [_pior.levando, _quando.get("levando")])
	conferir("%s: não anda sozinho" % nome, _pior.sozinho < SOZINHO, _pior.sozinho)
	conferir("%s: não entra no apoio" % nome, _pior.apoio < NO_APOIO, [_pior.apoio, _quando.get("apoio")])
	conferir("%s: não entra no corpo" % nome, _pior.corpo < NO_CORPO, [_pior.corpo, _quando.get("corpo")])
	conferir("%s: acaba logo" % nome, _pior.demora < DEMORA * 0.75, _pior.demora)


# ---------- medir

func _nas_maos() -> bool:
	return _item.dono == _quem and not _item.reservado() # sem pedir o ponto da mão: ele nasce na primeira vez que ela pega algo, e já deu defeito


func _ver(medida: String, quanto: float, onde: String) -> void:
	if quanto > _pior[medida]:
		_pior[medida] = quanto
		_quando[medida] = "%s, quadro %d" % [onde, _quadros]


func _osso(nome: String) -> Transform3D:
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(nome))


func _olhar() -> void:
	if not _olhando:
		return
	_quadros += 1
	var toca := _nas_maos()
	var ali := _item.global_transform
	if toca and not _item.ocupa_os_bracos(_quem.aparencia): # o nó preso ao osso só chega lá depois
		ali = _osso("Hand.R") * _quem.aparencia.ponto_da_mao().transform * _item.transform
	if toca != _tocava:
		_pior.toque = maxf(_pior.toque, _ate_a_palma(ali))
	elif toca:
		_ver("levando", _ate_a_palma(ali), _quem.animador.acao)
	else:
		_ver("sozinho", ali.origin.distance_to(_antes.origin), "")
	_tocava = toca
	_antes = ali
	if not toca:
		return
	for i in PONTOS + 1:
		var ponto := ali * _linha[0].lerp(_linha[1], i / float(PONTOS))
		if not Pega.Fase.ERGUE in _quem.carregador.pega._fases: # parada colada na mesa, a ponta do que ela leva já está dentro
			_ver("apoio", _no_apoio(ponto), "ponto %d" % i)
		for parte: Array in CORPO:
			_ver("corpo", parte[2] - ponto.distance_to(Geometry3D.get_closest_point_to_segment(ponto, _osso(parte[0]).origin, _osso(parte[1]).origin)), "%s, ponto %d" % [parte[0], i])
	if _item.ocupa_os_bracos(_quem.aparencia):
		var caixa := Formas.caixa(_item)
		for parte: Array in CORPO:
			for i in 6:
				_ver("corpo", _dentro(caixa, ali.affine_inverse() * _osso(parte[0]).origin.lerp(_osso(parte[1]).origin, i / 5.0)), parte[0])


## Quanto este ponto entrou na mesa ou no chão.
func _no_apoio(ponto: Vector3) -> float:
	if _apoio == null:
		return _altura - ponto.y
	var forma: BoxShape3D = _apoio.get_child(0).shape
	return _dentro(AABB(-forma.size / 2.0, forma.size), ponto - _apoio.global_position)


## Quanto este ponto está dentro da caixa, ou menos a distância até ela.
func _dentro(caixa: AABB, ponto: Vector3) -> float:
	var fora := (ponto - caixa.get_center()).abs() - caixa.size / 2.0
	return -maxf(fora.x, maxf(fora.y, fora.z))


## Da palma, ou da pior das duas, até o cabo ou a face da caixa.
func _ate_a_palma(ali: Transform3D) -> float:
	var pior := 0.0
	var duas := _item.ocupa_os_bracos(_quem.aparencia)
	for lado: String in (Braco.LADOS.keys() if duas else [".R"]):
		var mao := _osso("Hand" + lado)
		var solta := Braco.direcoes_soltas(_esqueleto, lado)
		var giro := mao.basis.orthonormalized() * _esqueleto.get_bone_global_rest(_esqueleto.find_bone("Hand" + lado)).basis.orthonormalized().inverse()
		if duas:
			var palma: Vector3 = mao.origin + giro * (solta.dedos * Braco.ATE_O_MEIO + solta.palma * _quem.aparencia.grossura_da_mao())
			pior = maxf(pior, absf(_dentro(Formas.caixa(_item), ali.affine_inverse() * palma)))
		else:
			var item := _item as ObjetoDeMao
			var ate_la := item.ate_o_cabo(_quem.aparencia)
			var daqui: Vector3 = (ali * item.cabo.transform).affine_inverse() * (mao.origin + giro * (solta.dedos * (Braco.ATE_O_MEIO + ate_la.z) + solta.palma * (Braco.ATE_A_PALMA + ate_la.x)))
			pior = maxf(pior, daqui.length())
	return pior


# ---------- o que pode dar errado

## A primeira coisa que alguém pega na vida, no lugar em que aparece de verdade.
func _primeira_vez() -> void:
	var antes := _quem
	_esqueleto.skeleton_updated.disconnect(_olhar)
	_nova_pessoa(LUGAR + Vector3(4, 0, 0))
	antes.global_position += Vector3(0, 0, -8)
	await _montar("espada", 0.0)
	var maior := [0.0]
	_quem.carregador.pegar(_item)
	var estava := _item.global_position
	while _quem.manobra.preso():
		await process_frame
		maior[0] = maxf(maior[0], _item.global_position.distance_to(estava))
		estava = _item.global_position
	conferir("na primeira vez, o objeto não dá salto", maior[0] < 0.12, maior[0])
	await _desmontar()

## Interrompida antes do toque, o objeto continua no lugar, e outra pessoa pode pegá-lo.
## Acenar enquanto se abaixa: o gesto era cortado no quadro do toque, e a mão saltava a 47 m/s.
func _acenando() -> void:
	await _montar("enxada", 0.0)
	_quem.carregador.pegar(_item)
	await esperar(0.3)
	_quem.gesticular("acenar")
	conferir("pegando, não acena", _quem.manobra.preso() and _quem.animador.gesto() == "", _quem.animador.gesto())
	await ate(func() -> bool: return not _quem.manobra.preso(), DEMORA)
	_quem.carregador.soltar()
	await _desmontar()


func _interrompida() -> void:
	await _montar("caneca", 0.0)
	var onde := _item.global_position
	_quem.carregador.pegar(_item)
	await esperar(0.25)
	_quem.manobra.cancelar()
	await esperar(0.3)
	conferir("interrompida, não fica com ele", _quem.carregador.item == null and _item.dono == null)
	conferir("e ele não sai do lugar", _item.global_position.distance_to(onde) < DEPOIS, _item.global_position.distance_to(onde))
	_quem.carregador.pegar(_item)
	await esperar(0.25)
	_quem.carregador.soltar()
	await ate(func() -> bool: return not _quem.manobra.preso(), DEMORA)
	conferir("largado antes do toque, não vai para a mão", _quem.carregador.item == null and _item.dono == null and _item.get_parent() == mundo, _item.get_parent())
	_quem.carregador.pegar(_item)
	await ate(func() -> bool: return not _quem.manobra.preso(), DEMORA)
	conferir("depois, pega de novo", _quem.carregador.item == _item)
	_quem.carregador.por_ou_soltar()
	await esperar(0.2)
	_quem.manobra.cancelar()
	await esperar(0.4)
	conferir("interrompida ao pôr, continua com ele", _quem.carregador.item == _item and _nas_maos())
	_quem.carregador.soltar()
	await _desmontar()


## Parada com a caixa, vira pelos passos gravados: os pés pisam, e ela continua entre as mãos.
func _virar_com_a_caixa() -> void:
	await _montar("caixa", 0.0)
	_quem.carregador.pegar(_item)
	await ate(func() -> bool: return not _quem.manobra.preso(), DEMORA)
	await esperar(0.3)
	for graus: float in [90.0, -90.0, 180.0]:
		var alvo := _quem.rotation.y + deg_to_rad(graus)
		_quem.passo.fixar_giro(alvo)
		await esperar(0.1)
		conferir("com a caixa, virando %.0f: dá os passos" % graus, Movimentos.viradas().has(_quem.animador.acao), _quem.animador.acao)
		var pior := 0.0
		while not is_zero_approx(angle_difference(_quem.rotation.y, alvo)) and Movimentos.viradas().has(_quem.animador.acao):
			await _esqueleto.skeleton_updated
			pior = maxf(pior, _ate_a_palma(_item.global_transform))
		await esperar(0.2)
		conferir("com a caixa, virando %.0f: chega e fica parada com ela" % graus, absf(angle_difference(_quem.rotation.y, alvo)) < 0.05 and _quem.animador.acao == "carregar_parado", [_quem.rotation.y, alvo, _quem.animador.acao])
		conferir("com a caixa, virando %.0f: as mãos não saem dela" % graus, pior < LEVANDO, pior)
	await _desmontar()


## De frente para um muro não há onde pôr: solta, como sempre foi.
func _sem_lugar() -> void:
	await _montar("caixa", 0.0)
	_quem.carregador.pegar(_item)
	await ate(func() -> bool: return not _quem.manobra.preso(), DEMORA)
	var muro := mundo.criar("pista_muro_alto", Transform3D(Basis.IDENTITY, _quem.global_position + Vector3(0, 0, 0.7)))
	mundo.adicionar(muro)
	await esperar(0.3)
	_quem.carregador.por_ou_soltar()
	await esperar(0.1)
	conferir("sem lugar à frente, solta", _quem.carregador.item == null and not _quem.manobra.preso())
	mundo.retirar(muro)
	muro.queue_free()
	await _desmontar()
