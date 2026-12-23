extends "res://testes/base.gd"
## Correndo, virar e parar com o pé firme no chão, sem demorar mais para responder. Compara com quem não tem a coluna "firma_o_pe".
## E mirar andando, para quem tem "mira_andando": oito direções, sem tirar o braço da mira, e jogar no meio do passo.

const LUGAR := Vector3(-20, 0, 20)
const QUEM := {"molde": "homem", "pecas": {"cabeca": "careca_homem_2", "corpo": "homem_p11"}, "anda_de_lado": true, "ritmo_maximo": 1.3}
## Graus que vira. "parar" solta a tecla.
const CASOS := {"reto": 0.0, "45": 45.0, "90": 90.0, "135": 135.0, "180": 180.0, "parar": null}
## Instantes da troca, em segundos: cada um pega o passo em um ponto.
const QUANDO := [0.9, 1.0, 1.1, 1.2, 1.3, 1.4]
const DEPOIS := 0.7
## Mais alto que isto acima do repouso, em metros, o pé já pode estar no ar.
const RENTE := 0.005
## O que se aceita, em m/s, de pé apoiado que escorrega.
const ACEITA := 0.3
const JOELHO := 0.02
## A partir destes graus fora do parado, o tronco deitado para trás se vê, e por quanto tempo, em segundos.
const SE_VE := 5.0
const TEMPO_DE_VER := 0.2
## Quanto a resposta pode piorar, em segundos.
const FOLGA := 0.02
## As teclas de cada rumo da tela.
const RUMOS := [[KEY_W], [KEY_W, KEY_D], [KEY_D], [KEY_S, KEY_D], [KEY_S], [KEY_S, KEY_A], [KEY_A], [KEY_W, KEY_A]]
## Metros que a mão pode sair do lugar, visto pela pessoa, entre mirar parada e andando.
const MAO := 0.15
## Metros entre onde a curva dizia e onde bateu.
const ERRO := 0.3

var _quem: Humano
var _item: Carregavel
var _esqueleto: Skeleton3D
var _pes := {}
var _olhando := false
var _ao_contrario := 0.0
var _desliza: Array[float] = []
var _tronco: Array[float] = []
## Metros do pé mais baixo até o chão, a cada quadro.
var _alto: Array[float] = []


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	var antes := {}
	for firma: bool in [false, true]:
		await _criar({"firma_o_pe": firma})
		for caso: String in CASOS:
			var deu := await _medir(CASOS[caso])
			print("MEDIDA %s %-6s pé %.2f m/s (pior quadro %.1f), responde em %.2f s, no rumo em %.2f s, tronco %.0f graus, à vista por %.2f s, joelho %.3f; sem pé no chão em %.0f%% do tempo, até %.0f cm" % ["firme" if firma else "antes", caso, deu.pe, deu.pior, deu.responde, deu.chega, deu.graus, deu.vista, deu.joelho, deu.no_ar * 100.0, deu.alto * 100.0])
			if not firma:
				antes[caso] = deu
				continue
			conferir("%s: o pé apoiado não escorrega" % caso, deu.pe < ACEITA, deu.pe)
			conferir("%s: responde tão depressa quanto antes" % caso, deu.responde <= antes[caso].responde + FOLGA and deu.chega <= antes[caso].chega + FOLGA, [deu.responde, deu.chega])
			conferir("%s: o joelho não dobra para trás" % caso, deu.joelho < JOELHO, deu.joelho)
			if caso == "parar":
				conferir("a parada se vê", deu.vista >= TEMPO_DE_VER, deu.vista)
	await _interromper()
	await _npc_correndo()
	await _mirar_andando()


func _criar(colunas: Dictionary) -> void:
	if _quem != null:
		mundo.retirar(_quem)
		_quem.free()
	Pessoas.npcs["npc88"] = QUEM.merged(colunas)
	_quem = mundo.criar("npc88", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	_quem.cabeca.definir_rotina("")
	_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	_esqueleto.skeleton_updated.connect(_olhar)


func _correr(quando: float) -> void:
	_quem.direcao = Vector3.ZERO
	await por(_quem, LUGAR + Vector3(0, 0, -4), LUGAR + Vector3(0, 0, 9))
	_quem.direcao = Vector3.BACK
	_quem.correndo = true
	await esperar(quando)


## A média de todas as trocas. "responde": até metade da rapidez no rumo novo, ou até perder metade dela. "chega": até ir quase toda para lá, ou até parar.
func _medir(graus: Variant) -> Dictionary:
	var soma := {"responde": 0.0, "chega": 0.0, "vista": 0.0, "graus": 0.0}
	_desliza.clear()
	_alto.clear()
	_ao_contrario = 0.0
	for quando: float in QUANDO:
		await _correr(quando)
		var rumo: Vector3 = Vector3.BACK.rotated(Vector3.UP, deg_to_rad(graus)) if graus != null else Vector3.ZERO
		_quem.direcao = rumo
		_pes.clear()
		_tronco.clear()
		_olhando = true
		var responde := -1.0
		var chega := -1.0
		for i in int(DEPOIS * 60.0):
			await physics_frame
			var ha := (i + 1) / 60.0
			var vai := _quem.velocity.dot(rumo) if graus != null else _quem.velocidade_correndo - _quem.velocity.length()
			if responde < 0.0 and vai > _quem.velocidade_correndo * 0.5:
				responde = ha
			if chega < 0.0 and vai > _quem.velocidade_correndo * 0.9:
				chega = ha
		_olhando = false
		soma.responde += responde if responde >= 0.0 else DEPOIS
		soma.chega += chega if chega >= 0.0 else DEPOIS
		soma.vista += _tronco.filter(func(g: float) -> bool: return g < -SE_VE).size() / 60.0
		soma.graus += _tronco.min()
	for nome: String in soma:
		soma[nome] /= QUANDO.size()
	soma.pe = _desliza.reduce(func(a: float, b: float) -> float: return a + b, 0.0) / maxi(_desliza.size(), 1)
	soma.pior = _desliza.max()
	soma.joelho = _ao_contrario
	soma.no_ar = float(_alto.filter(func(a: float) -> bool: return a > 0.03).size()) / _alto.size()
	soma.alto = _alto.max()
	return soma


## Dos pés apoiados, o que menos anda. E quanto o tronco está deitado para a frente, em graus, visto por quem anda.
func _olhar() -> void:
	if not _olhando:
		return
	for lado: String in Braco.LADOS:
		_ao_contrario = maxf(_ao_contrario, joelho_ao_contrario(_osso("Thigh" + lado), _osso("Shin" + lado), _osso("Foot" + lado), frente_do_quadril(_esqueleto)))
	var menor := INF
	for osso: String in ["Toe.L", "Toe.R"]:
		var onde := _osso(osso)
		if _pes.has(osso) and onde.y - _quem.global_position.y < _esqueleto.get_bone_global_rest(_esqueleto.find_bone(osso)).origin.y * _esqueleto.global_basis.get_scale().y + RENTE:
			menor = minf(menor, Vector2(onde.x - _pes[osso].x, onde.z - _pes[osso].z).length() * 60.0)
		_pes[osso] = onde
	_alto.append(minf(_osso("Toe.L").y, _osso("Toe.R").y) - _quem.global_position.y - _esqueleto.get_bone_global_rest(_esqueleto.find_bone("Toe.L")).origin.y * _esqueleto.global_basis.get_scale().y)
	if menor != INF:
		_desliza.append(menor)
	var tronco := _osso("Neck") - _osso("Hips")
	_tronco.append(rad_to_deg(atan2(tronco.dot(_quem.global_basis.z), tronco.y)))


func _osso(nome: String) -> Vector3:
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(nome)).origin


func _dar(tipo: String) -> void:
	if is_instance_valid(_item):
		mundo.itens.erase(_item)
		_item.queue_free()
	_quem.carregador.entregar()
	_item = mundo.criar(tipo, _quem.global_transform) as Carregavel
	mundo.adicionar(_item)
	_quem.carregador.pegar(_item, true)
	await esperar(0.5)


func _mao() -> Vector3:
	return _quem.global_transform.affine_inverse() * _item.meio()


func _mirar_andando() -> void:
	await _criar({"firma_o_pe": true, "mira_andando": true})
	mundo.definir_jogador(_quem)
	esvaziar(LUGAR, _quem)
	for tipo: String in ["graveto", "caixa"]:
		await por(_quem, LUGAR, LUGAR + Vector3.BACK * 5.0)
		await _dar(tipo)
		await segurar(KEY_T)
		await esperar(0.7)
		var parada := _mao()
		conferir("%s: mirando, com a curva à vista" % tipo, _quem.arremesso.mira_andando() and controle._curva.visible)
		for teclas: Array in RUMOS:
			for tecla: Key in teclas:
				await segurar(tecla)
			await esperar(0.5)
			var de := _quem.global_position
			_pes.clear()
			_desliza.clear()
			_olhando = true
			var saiu := 0.0
			for i in 60:
				await physics_frame
				saiu = maxf(saiu, _mao().distance_to(parada))
			_olhando = false
			var andou := (_quem.global_position - de).slide(Vector3.UP)
			var pe: float = _desliza.reduce(func(a: float, b: float) -> float: return a + b, 0.0) / maxi(_desliza.size(), 1)
			var qual := "%s, para %s" % [tipo, "+".join(teclas.map(func(t: Key) -> String: return OS.get_keycode_string(t)))]
			print("MEDIDA mirando %s: %.2f m/s, %s, a mão sai %.2f m, pé %.2f m/s" % [qual, andou.length(), _quem.animador.acao, saiu, pe])
			conferir("%s: anda para lá, devagar" % qual, andou.normalized().dot(camera.direcao_das_teclas()) > 0.98 and andou.length() > 0.4 and andou.length() < 0.75, andou)
			conferir("%s: sem virar da mira" % qual, _quem.global_basis.z.dot(Vector3.BACK) > 0.99, _quem.global_basis.z)
			conferir("%s: e a mão fica na mira" % qual, saiu < MAO, saiu)
			for tecla: Key in teclas:
				await soltar(tecla)
		await segurar(KEY_D)
		await esperar(0.5)
		await soltar(KEY_T)
		conferir("%s: soltar joga, mesmo andando" % tipo, not _quem.arremesso.mirando() and _quem.arremesso.preso())
		var conta: Dictionary = _quem.arremesso._mira
		await ate(_item.voando, 1.0)
		var onde := _item.meio()
		for i in 300:
			if not _item.voando() or _item._voo._tocou:
				break
			onde = _item.meio()
			await physics_frame
		conferir("%s: jogado andando, cai onde a curva mostrava" % tipo, onde.distance_to(conta.fim) < ERRO, onde.distance_to(conta.fim))
		conferir("%s: e depois ela volta a andar para onde olha" % tipo, not _quem.encarando() and _quem.velocity.length() > 1.0 and animacao(_quem).begins_with("andar"), [animacao(_quem), _quem.velocity])
		await soltar(KEY_D)
		await esperar(1.0)
	await _mouse_andando()
	await _desistir()
	await _npc_nao_muda()


## A mira segue o mouse enquanto as teclas andam, de cima e de perto.
func _mouse_andando() -> void:
	for de_perto: bool in [false, true]:
		await por(_quem, LUGAR, LUGAR + Vector3.BACK * 5.0)
		await _dar("caneca")
		camera.centralizar(_quem)
		if de_perto:
			camera.trocar_de_modo()
			await esperar(0.5)
		await segurar(KEY_T)
		await segurar(KEY_A)
		var ponto := Vector2(1000, 500)
		await mover_mouse(ponto + Vector2.ONE)
		await mover_mouse(ponto)
		await esperar(1.0)
		var ate_la := controle._ponto_do_mouse()
		var rumo := (ate_la - _quem.global_position).slide(Vector3.UP).normalized()
		conferir("%s: anda, e a mira fica no mouse" % ("de perto" if de_perto else "de cima"), rumo.dot(_quem.global_basis.z) > 0.98 and _quem.velocity.length() > 0.4, [rumo.dot(_quem.global_basis.z), _quem.velocity.length()])
		if de_perto:
			await mover_mouse(Vector2(800, 20))
			await esperar(0.5)
			conferir("de perto, no céu: para aquele lado", _quem.global_basis.z.dot((-camera.global_basis.z).slide(Vector3.UP).normalized()) > 0.95, _quem.global_basis.z)
			camera.trocar_de_modo()
		await teclar(KEY_E)
		await soltar(KEY_A)
		await soltar(KEY_T)


func _desistir() -> void:
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 5.0)
	await _dar("graveto")
	await segurar(KEY_T)
	await segurar(KEY_D)
	await esperar(0.5)
	await teclar(KEY_E)
	await esperar(0.5)
	conferir("andando, desistir volta a andar normal, com o graveto na mão", _quem.carregador.item == _item and not _quem.encarando() and _quem.velocity.length() > 1.2 and _quem.animador._mira == "", _quem.velocity)
	await soltar(KEY_D)
	await soltar(KEY_T)
	await esperar(0.5)
	conferir("e parada, descansa", _quem.animador.em_ciclo() and animacao(_quem) == "parado")
	await segurar(KEY_T)
	await esperar(0.2)
	_quem.tombo.balancar()
	conferir("apanhar tira da mira", not _quem.arremesso.preso() and not _quem.encarando() and _quem.carregador.item == _item)
	await soltar(KEY_T)
	await esperar(1.5)


## Quem mira por conta própria continua parado, no movimento do corpo todo.
func _npc_nao_muda() -> void:
	controle.set_physics_process(false) # sem a tecla apertada, ele desistiria
	_quem.arremesso.mirar()
	await esperar(0.5)
	conferir("mira de NPC: parada, e com o corpo todo", _quem.arremesso.mirando() and not _quem.arremesso.mira_andando() and _quem.animador._corpo_todo and _quem.rumo() == Vector3.ZERO)
	_quem.arremesso.desistir()
	controle.set_physics_process(true)


## Um NPC com a coluna, correndo por um caminho com voltas: chega, sem ficar rodando em volta do lugar.
func _npc_correndo() -> void:
	await _criar({"firma_o_pe": true})
	await esperar_caminhos()
	await por(_quem, LUGAR, LUGAR + Vector3.BACK)
	var pernas := _quem.cabeca.pernas
	for para: Vector3 in [Vector3(4, 0, 0), Vector3(4, 0, 4), Vector3(0, 0, 0)]:
		_quem.cabeca.ligada = false
		pernas.comecar(LUGAR + para, 0.3)
		var levou := 0.0
		while levou < 6.0 and pernas.andar(1.0 / 60.0) == Pernas.Andamento.INDO:
			_quem.correndo = true
			await physics_frame
			levou += 1.0 / 60.0
		pernas.parar()
		conferir("NPC correndo chega a %v, sem rodar em volta" % para, _quem.global_position.distance_to(LUGAR + para) < 0.8 and levou < 4.0, levou)
	_quem.correndo = false


## Tecla nova no meio da freada e da virada vale na hora.
func _interromper() -> void:
	for primeira: Vector3 in [Vector3.ZERO, Vector3.FORWARD]:
		await _correr(1.0)
		_quem.direcao = primeira
		await esperar(0.1)
		_quem.direcao = Vector3.BACK
		var antes := _quem.velocity.z
		await esperar(0.05)
		conferir("no meio da %s, a tecla de antes volta a valer" % ("parada" if primeira == Vector3.ZERO else "virada"), _quem.velocity.z > antes, [antes, _quem.velocity.z])
	_quem.direcao = Vector3.ZERO
	await esperar(1.0)
