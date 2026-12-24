extends "res://testes/base.gd"
## Começar a andar ou a correr, e parar, pelo movimento gravado, de dados/arranques.json: o pé não escorrega, e as teclas respondem quase tão depressa quanto sem ele.

const LUGAR := Vector3(-20, 0, 20)
const QUEM := {"molde": "homem", "pecas": {"cabeca": "careca_homem_2", "corpo": ""}, "anda_de_lado": true, "ritmo_maximo": 1.3, "firma_o_pe": true}
## O corpo que sabe cada passo, quanto antes solta a tecla, em segundos, e o que se aceita: metros para parar, segundos a mais para responder, e m/s de pé apoiado que escorrega. A corrida de antes, do homem_p14, mede 0,28 em linha reta.
const PASSOS := {"andar": {"corpo": "homem_p14", "antes": 0.0, "para_em": 0.4, "folga": 0.06, "aceita": 0.2}, "correr": {"corpo": "homem_p15", "antes": 0.5, "para_em": 0.8, "folga": 0.02, "aceita": 0.4}}
## Instantes em que solta a tecla, em segundos: cada um pega o passo em um ponto.
const QUANDO := [1.6, 1.7, 1.8, 1.9, 2.0, 2.1, 2.2, 2.3, 2.4, 2.5]
const DEPOIS := 1.5
## Mais alto que isto acima do repouso, em metros, o pé já pode estar no ar.
const RENTE := 0.02
## Na meia-volta, o pé que vinha no ar ainda anda uns três quadros rente ao chão, ao pousar. Sem segurar o pé, era 0,67.
const ACEITA_NA_VOLTA := 0.3
## Mais rápido que isto, em m/s, o pé rente ao chão deu um salto.
const SALTO := 2.0
## Metros da mão, vista pela pessoa, em um quadro.
const SALTO_DA_MAO := 0.2
## Correndo, o pé que vai a mais que isto, em m/s, está no ar: é a rapidez do corpo.
const NO_AR := 3.4
const VIRADAS := [0.0, 45.0, 90.0, 135.0, 180.0]

var _quem: Humano
var _passo := ""
var _rapidez := 0.0
var _esqueleto: Skeleton3D
var _pes := {}
var _olhando := false
var _desliza: Array[float] = []


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	for passo: String in PASSOS:
		await _testar(passo)


func _testar(passo: String) -> void:
	if _quem != null:
		mundo.retirar(_quem)
		_quem.free()
	var dele: Dictionary = PASSOS[passo]
	Pessoas.npcs["npc88"] = QUEM.duplicate(true)
	Pessoas.npcs["npc88"].pecas.corpo = dele.corpo
	_passo = passo
	_quem = mundo.criar("npc88", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	_quem.cabeca.definir_rotina("")
	_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	_esqueleto.skeleton_updated.connect(_olhar)
	_rapidez = _quem.velocidade_correndo if passo == "correr" else _quem.velocidade_andando
	print("MEDIDA == " + passo)
	var tabela := Arranque.tabela
	Arranque.tabela = {}
	var antes := await _medir("sem")
	Arranque.tabela = tabela
	var deu := await _medir("com")
	conferir("começar: o pé apoiado não escorrega", deu.pe_saindo < dele.aceita, deu.pe_saindo)
	conferir("começar: responde quase tão depressa", deu.sai <= antes.sai + dele.folga, [antes.sai, deu.sai])
	conferir("parar: o pé apoiado não escorrega", deu.pe_parando < dele.aceita, deu.pe_parando)
	conferir("parar: perde metade da rapidez quase tão depressa", deu.freia <= antes.freia + dele.folga, [antes.freia, deu.freia])
	conferir("parar: não passa muito do lugar", deu.andou < dele.para_em, deu.andou)
	await _virar()
	if passo == "andar":
		await _interromper()
	await _pousar_e_parar()
	await _contra_a_parede()


func _por_no_comeco() -> void:
	_quem.direcao = Vector3.ZERO
	_quem.correndo = false
	await por(_quem, LUGAR + Vector3(0, 0, -4), LUGAR + Vector3(0, 0, 9))
	await esperar(0.5)


func _medir(como: String) -> Dictionary:
	var soma := {"sai": 0.0, "freia": 0.0, "andou": 0.0, "parou": 0.0}
	var saindo: Array[float] = []
	var parando: Array[float] = []
	var fez := {}
	for quando: float in QUANDO:
		await _por_no_comeco()
		_comecar_a_olhar()
		_andar()
		var saiu := await _ate_que(func() -> bool: return _quem.velocity.length() > _rapidez * 0.5)
		soma.sai += saiu
		await esperar(1.0 - saiu)
		saindo.append_array(_desliza)
		await esperar(quando - PASSOS[_passo].antes - 1.0)
		_comecar_a_olhar()
		var de := _quem.global_position
		_quem.direcao = Vector3.ZERO
		var freia := await _ate_que(func() -> bool: return _quem.velocity.length() < _rapidez * 0.5)
		fez[_quem.animador.acao] = fez.get(_quem.animador.acao, 0) + 1
		var parou := freia + await _ate_que(func() -> bool: return _quem.velocity.length() < 0.05)
		await esperar(DEPOIS - parou)
		_olhando = false
		parando.append_array(_desliza)
		soma.freia += freia
		soma.parou += parou
		soma.andou += _quem.global_position.distance_to(de)
		conferir("%s arranque, solta em %.1f: acaba em pé, parada" % [como, quando], _quem.animador.acao == "parado" and _quem.velocity.length() < 0.05, _quem.animador.acao)
	for nome: String in soma:
		soma[nome] /= QUANDO.size()
	soma.pe_saindo = _media(saindo)
	soma.pe_parando = _media(parando)
	print("MEDIDA %s: sai em %.2f s, pé %.2f m/s; freia em %.2f s, para em %.2f s e %.2f m, pé %.2f m/s; %s; %d e %d quadros, pior %.1f e %.1f" % [como, soma.sai, soma.pe_saindo, soma.freia, soma.parou, soma.andou, soma.pe_parando, fez, saindo.size(), parando.size(), saindo.max(), parando.max()])
	return soma


func _andar() -> void:
	_quem.direcao = Vector3.BACK
	_quem.correndo = _passo == "correr"


## O pé apoiado e o rumo novo, para cada virada.
func _virar() -> void:
	for graus: float in VIRADAS:
		var pes: Array[float] = []
		var chega := 0.0
		for quando: float in QUANDO:
			await _por_no_comeco()
			_andar()
			await esperar(quando - PASSOS[_passo].antes)
			_comecar_a_olhar()
			var rumo := Vector3.BACK.rotated(Vector3.UP, deg_to_rad(graus))
			_quem.direcao = rumo
			var levou := await _ate_que(func() -> bool: return _quem.velocity.dot(rumo) > _rapidez * 0.9)
			chega += levou / QUANDO.size()
			await esperar(0.6 - levou)
			_olhando = false
			pes.append_array(_desliza)
		print("MEDIDA virar %.0f: no rumo em %.2f s, pé %.2f m/s em %d quadros, pior %.1f" % [graus, chega, _media(pes), pes.size(), pes.max()])
		conferir("virando %.0f graus, o pé apoiado não escorrega" % graus, _media(pes) < (PASSOS[_passo].aceita if graus < 180.0 else maxf(ACEITA_NA_VOLTA, PASSOS[_passo].aceita)), _media(pes))
		if _passo == "andar" and graus < 180.0:
			conferir("virando %.0f graus, sem salto do pé" % graus, pes.max() < SALTO, pes.max())


func _ate_que(pronto: Callable) -> float:
	var quadros := 0
	while not pronto.call() and quadros < 120:
		await physics_frame
		quadros += 1
	return quadros / 60.0


func _comecar_a_olhar() -> void:
	_pes.clear()
	_desliza.clear()
	_olhando = true


## Andando, todo pé rente ao chão conta: um firme não esconde o outro arrastando. Correndo só há um apoiado, e o outro passa rente, depressa, antes de pisar: vale o que menos anda, e só se anda menos que quem está no ar.
func _olhar() -> void:
	if not _olhando:
		return
	var rentes: Array[float] = []
	for osso: String in ["Toe.L", "Toe.R"]:
		var numero := _esqueleto.find_bone(osso)
		var onde := _esqueleto.global_transform * _esqueleto.get_bone_global_pose(numero).origin
		if _pes.has(osso) and onde.y - _quem.global_position.y < _esqueleto.get_bone_global_rest(numero).origin.y * _esqueleto.global_basis.get_scale().y + RENTE:
			rentes.append(Vector2(onde.x - _pes[osso].x, onde.z - _pes[osso].z).length() * 60.0)
		_pes[osso] = onde
	if _passo == "andar":
		_desliza.append_array(rentes)
	elif not rentes.is_empty() and rentes.min() < NO_AR:
		_desliza.append(rentes.min())


func _media(quais: Array[float]) -> float:
	return quais.reduce(func(a: float, b: float) -> float: return a + b, 0.0) / maxi(quais.size(), 1)


## Tecla nova no meio do movimento vale na hora.
func _interromper() -> void:
	await _por_no_comeco()
	_quem.direcao = Vector3.BACK
	await esperar(0.3)
	conferir("está começando a andar", _quem.animador.acao == "comecar_a_andar", _quem.animador.acao)
	_quem.correndo = true
	await esperar(0.35)
	conferir("no meio do começo, correr corre", _quem.animador.acao == "correr" and _quem.velocity.length() > _quem.velocidade_correndo * 0.8, [_quem.animador.acao, _quem.velocity.length()])
	await _por_no_comeco()
	_quem.direcao = Vector3.BACK
	await esperar(1.8)
	conferir("depois do começo, anda na velocidade de sempre", _quem.animador.acao == "andar" and absf(_quem.velocity.length() - _quem.velocidade_andando) < 0.05, [_quem.animador.acao, _quem.velocity.length()])
	for espera: float in [0.08, 0.4]:
		_quem.direcao = Vector3.ZERO
		await esperar(espera)
		_quem.direcao = Vector3.BACK
		await esperar(0.3)
		conferir("parando há %.2f s, a tecla volta a andar" % espera, _quem.velocity.length() > _quem.velocidade_andando * 0.6, [_quem.animador.acao, _quem.velocity.length()])
		await esperar(1.2)


## Soltar a tecla ao pousar de um pulo: a mão não dá um salto.
func _pousar_e_parar() -> void:
	var pior := 0.0
	for espera: int in [0, 2, 4, 6, 9, 12]:
		await _por_no_comeco()
		_andar()
		await esperar(0.8)
		_quem.pular()
		await ate(func() -> bool: return not _quem.is_on_floor(), 0.5)
		await ate(func() -> bool: return _quem.is_on_floor(), 2.0)
		for i in espera:
			await physics_frame
		_quem.direcao = Vector3.ZERO
		var antes := {}
		for i in 30:
			await process_frame
			for osso: String in ["Hand.L", "Hand.R"]:
				var onde := _quem.global_transform.affine_inverse() * (_esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(osso)).origin)
				pior = maxf(pior, onde.distance_to(antes.get(osso, onde)))
				antes[osso] = onde
	print("MEDIDA pousar e parar: a mão anda até %.2f m em um quadro" % pior)
	conferir("soltar a tecla ao pousar: a mão não salta", pior < SALTO_DA_MAO, pior)


## Contra uma parede ninguém anda no lugar.
func _contra_a_parede() -> void:
	await _por_no_comeco()
	var parede := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(4, 3, 0.5)
	parede.add_child(forma)
	mundo.add_child(parede)
	parede.global_position = _quem.global_position + Vector3(0, 1.5, 0.65)
	await esperar(0.1)
	_andar()
	await esperar(1.0)
	conferir("contra a parede, fica parada", _quem.animador.acao == "parado", _quem.animador.acao)
	_quem.direcao = Vector3.ZERO
	parede.free()
