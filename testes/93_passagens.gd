extends "res://testes/base.gd"
## As passagens gravadas da tabela pai, no homem_p16: virar no lugar, sentar e levantar, agachar e levantar, e se mexer parado. O pé apoiado não escorrega, e a tecla nova vale na hora.

const QUEM := {"molde": "homem", "pecas": {"cabeca": "careca_homem_2", "corpo": "homem_p16"}, "anda_de_lado": true, "ritmo_maximo": 1.3, "firma_o_pe": true}
const LUGAR := Vector3(-20, 0, 20)
const VIRADAS := [45.0, 60.0, 90.0, -90.0, 135.0, -135.0, 180.0, -170.0]
## Metros acima do repouso em que o pé já pode estar no ar, e m/s que o apoiado pode escorregar.
const RENTE := 0.02
const ACEITA := 0.3
## Segundos para terminar uma virada.
const DEMORA := 1.3
## Metros da mão, vista pela pessoa, em um quadro.
const SALTO_DA_MAO := 0.2

var _quem: Humano
var _esqueleto: Skeleton3D
var _antes := {}
var _olhando := false
var _desliza: Array[float] = []
var _salto := 0.0
## Quanto o corpo girou, somando todos os quadros, e o maior tanto que o quadril voltou para trás, visto pela pessoa.
var _girou := 0.0
var _giro_antes := 0.0
var _mais_adiante := -INF
var _para_tras := 0.0


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc93"] = QUEM
	_quem = mundo.criar("npc93", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	_quem.cabeca.definir_rotina("")
	_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	_esqueleto.skeleton_updated.connect(_olhar)
	await _virar()
	await _agachar()
	await _sentar()
	await _parada()


func _virar() -> void:
	for graus: float in VIRADAS:
		await por(_quem, LUGAR)
		_quem.passo.fixar_giro(_quem.rotation.y)
		await esperar(0.6)
		var alvo := _quem.rotation.y + deg_to_rad(graus)
		_comecar_a_olhar()
		_quem.passo.fixar_giro(alvo)
		await esperar(0.1)
		var gravada := Movimentos.viradas().has(_quem.animador.acao)
		conferir("virando %.0f: pelo movimento gravado só quando vale o passo" % graus, gravada == (absf(graus) > 50.0), _quem.animador.acao)
		await ate(func() -> bool: return absf(angle_difference(_quem.rotation.y, alvo)) < 0.02, DEMORA)
		conferir("virando %.0f: chega a tempo" % graus, absf(angle_difference(_quem.rotation.y, alvo)) < 0.02, rad_to_deg(angle_difference(_quem.rotation.y, alvo)))
		await esperar(0.5)
		_olhando = false
		conferir("virando %.0f: acaba parada" % graus, _quem.animador.acao == "parado", _quem.animador.acao)
		conferir("virando %.0f: o pé apoiado não escorrega" % graus, _media() < ACEITA, _media())
		conferir("virando %.0f: a mão não salta" % graus, _salto < SALTO_DA_MAO, _salto)
	# no meio, a tecla manda
	_quem.passo.fixar_giro(_quem.rotation.y + PI / 2.0)
	await esperar(0.3)
	var de := _quem.global_position
	_quem.direcao = Vector3.BACK
	await esperar(0.5)
	conferir("no meio da virada, a tecla faz andar na hora", _quem.global_position.distance_to(de) > 0.35, _quem.global_position.distance_to(de))
	_quem.direcao = Vector3.ZERO
	await esperar(1.0)


func _agachar() -> void:
	await por(_quem, LUGAR)
	await esperar(0.5)
	_comecar_a_olhar()
	_quem.agachar()
	conferir("agacha pelo movimento", _quem.animador.acao == "agachar", _quem.animador.acao)
	await esperar(1.0)
	conferir("e fica agachada", _quem.animador.acao == "agachado", _quem.animador.acao)
	_quem.em_pe()
	conferir("levanta pelo movimento", _quem.animador.acao == "desagachar", _quem.animador.acao)
	await esperar(1.6)
	_olhando = false
	conferir("e fica de pé", _quem.animador.acao == "parado", _quem.animador.acao)
	conferir("agachar e levantar: o pé apoiado não escorrega", _media() < ACEITA, _media())
	conferir("agachar e levantar: a mão não salta", _salto < SALTO_DA_MAO, _salto)
	_quem.agachar()
	await esperar(0.15)
	_quem.direcao = Vector3.BACK
	await esperar(0.2)
	conferir("no meio, a tecla faz andar agachada", _quem.animador.acao == "andar_agachado", _quem.animador.acao)
	for passo: Array in [[Vector3.FORWARD, "andar_agachado_tras"], [Vector3.RIGHT, "andar_agachado_esquerda"], [Vector3.LEFT, "andar_agachado_direita"], [Vector3.BACK, "andar_agachado"]]:
		_quem.rotation.y = 0.0
		_quem.encarar(_quem.global_position + Vector3.BACK * 1000.0)
		_quem.direcao = passo[0]
		await esperar(0.6)
		conferir("agachada, anda para o rumo certo sem ficar em pé", _quem.animador.acao == passo[1], _quem.animador.acao)
	_quem.parar_de_encarar()
	_quem.direcao = Vector3.ZERO
	await esperar(0.4)
	_quem.em_pe()
	await esperar(1.2)


func _sentar() -> void:
	var assento := objeto("banco").get_node("Assento1") as Assento
	await por(_quem, assento.lugar_de_uso())
	await esperar(0.4)
	_comecar_a_olhar()
	assento.interagir(_quem)
	conferir("senta pelo movimento", _quem.animador.acao == "sentar", _quem.animador.acao)
	await ate(_quem.ocupacao.chegou, 2.0)
	conferir("e chega sentada em menos de 1,2 s", _quem.ocupacao.chegou())
	var baixa := _quadril()
	await esperar(0.5)
	conferir("sentar acaba onde o sentado começa", _quadril().distance_to(baixa) < 0.03 and _quem.animador.acao == "sentado", _quadril().distance_to(baixa))
	var giro := _quem.rotation.y
	_girou = 0.0
	conferir("levanta", _quem.ocupacao.deixar())
	conferir("pelo movimento", _quem.animador.acao == "levantar_do_banco", _quem.animador.acao)
	await ate(func() -> bool: return not _quem.ocupacao.em_transicao(), 2.0)
	await esperar(0.5)
	_olhando = false
	conferir("ao levantar, não dá volta nenhuma", _girou < 0.1, [_girou, giro])
	conferir("e o pé não volta para dentro do banco", _para_tras < 0.08, _para_tras)
	conferir("e fica de pé, na frente do banco", _quem.animador.acao == "parado" and _quem.global_position.distance_to(assento.global_position) > 0.5, _quem.animador.acao)
	conferir("sentar e levantar: a mão não salta", _salto < SALTO_DA_MAO, _salto)


func _parada() -> void:
	await por(_quem, LUGAR)
	await esperar(0.5)
	_comecar_a_olhar()
	_quem.animador._varia_depois = 0
	await ate(func() -> bool: return _quem.animador.acao in Movimentos.variacoes("parado"), 2.0)
	conferir("parada, de vez em quando se mexe", _quem.animador.acao in Movimentos.variacoes("parado"), _quem.animador.acao)
	conferir("e continua valendo como parada", _quem.animador.parada())
	await esperar(3.0)
	conferir("se mexendo: o pé apoiado não escorrega", _media() < ACEITA, _media())
	_quem.direcao = Vector3.BACK
	await esperar(0.2)
	_olhando = false
	conferir("e sai andando na hora, pelo começo gravado", _quem.animador.acao == "comecar_a_andar", _quem.animador.acao)
	conferir("se mexendo: a mão não salta", _salto < SALTO_DA_MAO, _salto)
	_quem.direcao = Vector3.ZERO


func _comecar_a_olhar() -> void:
	_antes.clear()
	_desliza.clear()
	_salto = 0.0
	_olhando = true


## O pé que está rente ao chão agora e estava no quadro anterior.
func _olhar() -> void:
	if not _olhando:
		return
	_girou += absf(angle_difference(_giro_antes, _quem.global_rotation.y))
	_giro_antes = _quem.global_rotation.y
	if _quem.animador.acao == "levantar_do_banco" or _quem.ocupacao.em_transicao() and _quem.ocupacao.posto == null:
		var adiante := _quadril().dot(_quem.global_basis.z)
		_mais_adiante = maxf(_mais_adiante, adiante)
		_para_tras = maxf(_para_tras, _mais_adiante - adiante)
	for osso: String in ["Toe.L", "Toe.R", "Hand.L", "Hand.R"]:
		var i := _esqueleto.find_bone(osso)
		var onde := _esqueleto.global_transform * _esqueleto.get_bone_global_pose(i).origin
		var solto := (_esqueleto.global_transform * _esqueleto.get_bone_global_rest(i).origin).y
		if osso.begins_with("Hand"):
			onde = _quem.global_transform.affine_inverse() * onde
			if _antes.has(osso):
				_salto = maxf(_salto, onde.distance_to(_antes[osso]))
		elif _antes.has(osso) and onde.y < solto + RENTE and _antes[osso].y < solto + RENTE:
			_desliza.append(Vector2(onde.x - _antes[osso].x, onde.z - _antes[osso].z).length() * 60.0)
		_antes[osso] = onde


func _media() -> float:
	var soma := 0.0
	for v in _desliza:
		soma += v
	return soma / maxf(1.0, _desliza.size())


func _quadril() -> Vector3:
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone("Hips")).origin
