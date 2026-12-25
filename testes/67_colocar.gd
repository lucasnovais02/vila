extends "res://testes/base.gd"
## Pôr o que se segura em um ponto escolhido: com E segurado, o fantasma mostra onde fica, a roda gira, e soltar põe ali. Onde não dá, não põe.

const LUGAR := Vector3(-20, 0, 20)
const PESSOAS := ["npc63", "npc64"]
## Metros e graus entre o escolhido e o que ficou.
const ERRO := Vector2(0.02, 2.0)
## O gramado fica abaixo da praça.
const CHAO := -0.055
const DEMORA := 5.0

var _quem: Humano
var _item: Carregavel
var _novos: Array[Node3D] = []


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"), true)
	Pessoas.npcs.merge(Tabela.ler("res://dados_do_jogo/npcs.json"), true)
	for nome: String in PESSOAS:
		_quem = mundo.criar(nome, Transform3D(Basis.IDENTITY, LUGAR)) as Humano
		mundo.adicionar(_quem)
		_quem.cabeca.definir_rotina("")
		mundo.definir_jogador(_quem)
		esvaziar(LUGAR, _quem)
		await _no_ponto(nome, "caixa", Vector3(0.4, 0, 1.3), 20.0)
		await _no_ponto(nome, "enxada", Vector3(-0.5, 0, 1.2), 60.0)
		await _limpar()
		_criar("teste_alturas", LUGAR + Vector3(0, 0, 1.6))
		await _no_ponto(nome, "caixa", Vector3(-0.2, 0.75, 1.6), 0.0)
		await _no_ponto(nome, "caneca", Vector3(0.45, 0.75, 1.5), 90.0)
		await _no_ponto(nome, "caneca", Vector3(-1.6, 0.4, 1.5), 0.0)
		await _limpar()
		var debaixo := _criar("caixa", LUGAR + Vector3(0, 0.02, 1.3)) as Carregavel
		await esperar(0.6)
		await _no_ponto(nome, "caixa", Vector3(0, debaixo.global_position.y + Formas.caixa(debaixo).end.y, 1.3), 10.0)
		conferir("%s: a de baixo não sai do lugar" % nome, debaixo.global_position.distance_to(LUGAR + Vector3(0, debaixo.global_position.y, 1.3)) < 0.03, debaixo.global_position)
		await _limpar()
	await _onde_nao_da()
	await _teclado()
	await _marca()


func _tirar(o_que: Variant) -> void:
	if is_instance_valid(o_que):
		mundo.retirar(o_que)
		o_que.free()


func _criar(tipo: String, onde: Vector3) -> Node3D:
	var novo := mundo.criar(tipo, Transform3D(Basis.IDENTITY, onde))
	mundo.adicionar(novo)
	_novos.append(novo)
	return novo


func _limpar() -> void:
	_quem.carregador.soltar()
	await physics_frame
	for novo in _novos:
		_tirar(novo)
	_novos.clear()
	await esperar(0.1)


func _dar(tipo: String) -> void:
	_quem.carregador.soltar()
	await por(_quem, LUGAR, LUGAR + Vector3.BACK * 5)
	_item = _criar(tipo, _quem.global_position) as Carregavel
	_quem.carregador.pegar(_item, true)
	await esperar(0.5)


func _meio() -> Vector3:
	return _item.global_transform * Formas.caixa(_item).get_center()


func _no_ponto(nome: String, tipo: String, ponto: Vector3, graus: float) -> void:
	var qual := "%s, %s em %s" % [nome, tipo, ponto]
	await _dar(tipo)
	var pega := _quem.carregador.pega
	var comecou := Time.get_ticks_usec()
	var plano := pega.planos.plano_para(LUGAR + ponto)
	var custou := (Time.get_ticks_usec() - comecou) / 1000.0
	conferir("%s: há um jeito" % qual, not plano.is_empty())
	plano = pega.planos.plano_para(LUGAR + ponto, deg_to_rad(graus)) if tipo != "caneca" else plano
	conferir("%s: e virado como se pediu" % qual, not plano.is_empty())
	if plano.is_empty():
		return
	conferir("%s: começa" % qual, pega.por_conforme(plano))
	await ate(func() -> bool: return not _quem.manobra.preso(), DEMORA)
	await esperar(0.8)
	var longe := (_meio() - LUGAR - ponto).slide(Vector3.UP).length()
	var torto := rad_to_deg(_item.global_basis.get_rotation_quaternion().angle_to((plano.alvo as Transform3D).basis.get_rotation_quaternion()))
	print("MEDIDA %-44s a %.1f cm, %.1f graus; escolher custa %.2f ms" % [qual, longe * 100.0, torto, custou])
	conferir("%s: fica ali" % qual, _quem.carregador.item == null and longe < ERRO.x and torto < ERRO.y, [longe, torto])
	conferir("%s: na altura certa" % qual, absf(_item.global_position.y + _item.base() - (ponto.y if ponto.y > 0.0 else CHAO)) < 0.02, _item.global_position.y + _item.base())


func _onde_nao_da() -> void:
	await _dar("caixa")
	var pega := _quem.carregador.pega
	conferir("longe demais, não", pega.planos.plano_para(LUGAR + Vector3(0, 0, 4.5)).is_empty())
	_criar("teste_alturas", LUGAR + Vector3(0, 0, 1.6))
	await physics_frame
	await physics_frame
	conferir("metade fora da mesa, não", pega.planos.plano_para(LUGAR + Vector3(0, 0.75, 1.3)).is_empty())
	conferir("dentro da mesa, não", pega.planos.plano_para(LUGAR + Vector3(0, 0.0, 1.75)).get("alvo", Transform3D(Basis(), Vector3.UP)).origin.y > 0.5)
	conferir("do outro lado da mesa, não", pega.planos.plano_para(LUGAR + Vector3(0, 0, 2.4)).is_empty())
	await _limpar()


func _teclado() -> void:
	teclado(true)
	await _dar("caixa")
	camera.centralizar(_quem)
	var fantasma: Fantasma = controle._fantasma
	await teclar(KEY_E)
	await ate(func() -> bool: return _quem.carregador.item == null and not _quem.manobra.preso(), DEMORA)
	conferir("um toque em E põe como sempre", _quem.carregador.item == null and not fantasma.visible)
	await _limpar()
	await _dar("caixa")
	await segurar(KEY_E)
	await esperar(0.5)
	conferir("segurando E, aparece onde vai ficar", fantasma.visible and _quem.carregador.item == _item)
	var ponto := LUGAR + Vector3(0.7, CHAO, 1.1)
	await mover_mouse(camera.unproject_position(ponto) + Vector2.ONE)
	await mover_mouse(camera.unproject_position(ponto))
	await esperar(0.2)
	conferir("vai para onde o mouse aponta", (fantasma.global_transform * Formas.caixa(_item).get_center() - ponto).slide(Vector3.UP).length() < 0.06, fantasma.global_position)
	var antes := fantasma.global_rotation.y
	var zoom := camera._zoom_alvo
	for i in 2:
		await _roda(MOUSE_BUTTON_WHEEL_UP)
	await esperar(0.1)
	conferir("a roda gira", absf(rad_to_deg(angle_difference(antes, fantasma.global_rotation.y)) - 2 * Pega.tabela.gira_de) < 1.0, rad_to_deg(angle_difference(antes, fantasma.global_rotation.y)))
	conferir("e não muda o zoom", camera._zoom_alvo == zoom)
	var onde := fantasma.global_transform
	await soltar(KEY_E)
	await ate(func() -> bool: return _quem.carregador.item == null and not _quem.manobra.preso(), DEMORA)
	await esperar(0.5)
	conferir("soltar põe ali", _item.global_position.distance_to(onde.origin) < ERRO.x and not fantasma.visible, _item.global_position - onde.origin)
	await _limpar()
	await _dar("caixa")
	await segurar(KEY_E)
	await esperar(0.5)
	await botao_do_mouse(root.get_mouse_position(), true, MOUSE_BUTTON_RIGHT)
	await esperar(0.1)
	conferir("o botão direito desiste", not fantasma.visible)
	await botao_do_mouse(root.get_mouse_position(), false, MOUSE_BUTTON_RIGHT)
	await soltar(KEY_E)
	await esperar(0.3)
	conferir("e ela continua com a caixa", _quem.carregador.item == _item)
	await _limpar()


func _roda(botao: MouseButton) -> void:
	await botao_do_mouse(root.get_mouse_position(), true, botao)
	await botao_do_mouse(root.get_mouse_position(), false, botao)


func _marca() -> void:
	var marca := _criar("marca", LUGAR + Vector3(0, 0, 1.2)) as Marca
	conferir("a marca vazia não diz nada", marca.medir().is_empty())
	await _dar("caixa")
	_quem.carregador.pega.por_conforme(_quem.carregador.pega.planos.plano_para(LUGAR + Vector3(0.1, 0, 1.2), deg_to_rad(12)))
	await ate(func() -> bool: return not _quem.manobra.preso(), DEMORA)
	await esperar(0.5)
	var achado := marca.medir()
	conferir("a marca mede a distância e o giro", absf(achado.get("longe", 9.0) - 0.1) < 0.01 and absf(achado.get("virado", 90.0) - 12.0) < 1.5, achado)
	await _limpar()
