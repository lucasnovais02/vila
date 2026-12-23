extends "res://testes/base.gd"
## O morador joga o que tem na mão onde o jogador pede: em um lugar com nome, em um boneco ou em quem pediu. Se não dá, diz por quê, e nunca joga em quem está no caminho.

const LUGAR := Vector3(-20, 0, 20)
const OBJETOS: Array[String] = ["graveto", "caneca", "espada"]
## Metros entre o meio do lugar pedido e onde o objeto cai, e onde ele para.
const ERRO := 1.0
const SEM_NADA := "Não tenho nada na mão."
const COM_GENTE := "Tem alguém no caminho."
const COM_ALGO := "Tem algo no caminho."

var _quem: Humano
var _outro: Humano
var _item: Carregavel
var _z: Lugar


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	esvaziar(LUGAR, jogador)
	Pessoas.npcs["npc80"] = {"molde": "masculino", "pecas": {"cabeca": "careca_homem_2", "corpo": "homem_p9"}}
	_quem = _nova_pessoa()
	_outro = _nova_pessoa()
	_z = lugar("Z")
	teclado(false)
	conferir("os caminhos ficam prontos", await esperar_caminhos())
	await _nos_lugares()
	await _pela_roda()
	await _no_alvo()
	await _gente_no_caminho()
	await _nao_da()
	await _reabrir()


func _nova_pessoa() -> Humano:
	var nova := mundo.criar("npc80", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(nova)
	nova.rotina = ""
	return nova


## Todos no lugar de partida: quem joga a tantos metros de Z, e os outros longe.
func _arrumar(longe: float, tipo := "graveto") -> void:
	for quem: Humano in [_quem, _outro, jogador]:
		quem.cabeca.definir_rotina("")
		quem.parar_tudo()
	await por(_outro, LUGAR + Vector3(12, 0, 0))
	await por(jogador, LUGAR + Vector3(12, 0, 3))
	await por_objeto(_z, LUGAR)
	await por(_quem, LUGAR + Vector3(0, 0, -longe), LUGAR)
	if is_instance_valid(_item):
		mundo.retirar(_item)
		_item.queue_free()
		_item = null
	if tipo != "":
		_item = mundo.criar(tipo, _quem.global_transform) as Carregavel
		mundo.adicionar(_item)
		_quem.carregador.pegar(_item, true)
		await esperar(0.5)


func _jogue(alvo: Node3D) -> Rotina:
	var ordem := Rotina.criar("arremessar")
	ordem.alvo = alvo
	return ordem


## Onde o objeto estava na primeira batida, ou INF se não foi jogado.
func _pedir(alvo: Node3D, segundos := 40.0) -> Vector3:
	_quem.fala.calar()
	_quem.cabeca.obedecer(_jogue(alvo))
	await ate(func() -> bool: return _item == null or _item.voando() or _quem.cabeca._rotina == null, segundos)
	if _item == null or not _item.voando():
		return Vector3.INF
	var onde := _item.meio()
	while _item.voando() and not _item._voo._tocou:
		onde = _item.meio()
		await physics_frame
	return onde


func _nos_lugares() -> void:
	for tipo in OBJETOS:
		for longe: float in [0.0, 1.0, 3.0, 12.0]:
			await _arrumar(longe, tipo)
			var caiu: Vector3 = await _pedir(_z)
			var de_onde := _quem.global_position.distance_to(LUGAR)
			await ate(func() -> bool: return _quem.cabeca._rotina == null, 10.0)
			await esperar(1.0)
			var erro := Pernas.distancia_entre(caiu, LUGAR)
			var parou := Pernas.distancia_entre(_item.meio(), LUGAR)
			print("MEDIDA %s, começando a %.0f m: joga de %.1f m, cai a %.2f m do meio e para a %.2f m" % [tipo, longe, de_onde, erro, parou])
			conferir("%s, começando a %.0f m: cai e para no lugar pedido" % [tipo, longe], erro < ERRO and parou < ERRO, [erro, parou])
			conferir("%s, começando a %.0f m: fica livre e de mãos vazias" % [tipo, longe], _quem.cabeca._rotina == null and _quem.carregador.item == null and _quem.pode_interagir())


func _escolher(nomes: Array) -> void:
	var opcoes := Pedidos.para_pessoa(_quem, jogador, _quem.cabeca.obedecer)
	for nome: String in nomes:
		var achada: Opcao = opcoes.filter(func(opcao: Opcao) -> bool: return opcao.nome == nome)[0]
		if achada.proximas.is_valid():
			opcoes = achada.proximas.call()
		else:
			achada.fazer.call()


func _pela_roda() -> void:
	await _arrumar(4.0)
	_escolher(["Na mão...", "Arremesse...", "Z"])
	conferir("pela roda, ela responde", _quem.fala.text == "Vou jogar em Z.", _quem.fala.text)
	await ate(_item.voando, 20.0)
	conferir("e joga", _item.voando())
	await _arrumar(4.0)
	var opcoes: Array[Opcao] = Pedidos._arremessar(_quem, jogador, Callable()).proximas.call()
	conferir("a roda mostra quem pede, o boneco e os lugares", opcoes.size() <= Roda.LIMITE_DE_OPCOES and opcoes[0].nome == "Em mim" and opcoes[1].nome == "No boneco" and opcoes.any(func(o: Opcao) -> bool: return o.nome == "Z"), opcoes.map(func(o: Opcao) -> String: return o.nome))


func _no_alvo() -> void:
	var boneco := mundo.criar("boneco_de_treino", Transform3D(Basis.IDENTITY, LUGAR + Vector3(4, 0, 0))) as Boneco
	mundo.adicionar(boneco)
	for tipo in OBJETOS:
		await _arrumar(6.0, tipo)
		boneco.vida.atual = Vida.TOTAL
		await _pedir(boneco)
		await esperar(0.2)
		conferir("%s: acerta o boneco de treino" % tipo, boneco.vida.atual < Vida.TOTAL, [boneco.vida.atual, _quem.fala.text])
	mundo.retirar(boneco)
	boneco.queue_free()
	await _arrumar(6.0)
	await por(jogador, LUGAR + Vector3(3, 0, 0))
	jogador.vida.atual = Vida.TOTAL
	await _pedir(jogador)
	await esperar(0.2)
	conferir("acerta quem pediu", jogador.vida.atual < Vida.TOTAL, [jogador.vida.atual, _quem.fala.text])
	jogador.vida.atual = Vida.TOTAL
	await esperar(3.0)
	# quem pediu anda enquanto ela vai
	await _arrumar(12.0)
	await por(jogador, LUGAR + Vector3(3, 0, 0))
	jogador.direcao = Vector3.RIGHT
	_parar_logo(jogador)
	await _pedir(jogador)
	await esperar(0.2)
	conferir("quem pediu anda antes, e ela acompanha", jogador.vida.atual < Vida.TOTAL, [jogador.vida.atual, _quem.fala.text])
	jogador.vida.atual = Vida.TOTAL
	await esperar(3.0)


## Para de andar depois de dois segundos.
func _parar_logo(quem: Humano) -> void:
	await esperar(2.0)
	quem.direcao = Vector3.ZERO


func _gente_no_caminho() -> void:
	# entre os dois: joga de outro lado, sem acertar
	await _arrumar(4.0)
	_outro.vida.atual = Vida.TOTAL
	await por(_outro, LUGAR + Vector3(0, 0, -2))
	var caiu: Vector3 = await _pedir(_z)
	await esperar(2.0)
	conferir("com alguém no meio, joga de outro lado", Pernas.distancia_entre(caiu, LUGAR) < ERRO, [caiu, _quem.fala.text])
	conferir("e não acerta quem estava no meio", _outro.vida.atual == Vida.TOTAL, _outro.vida.atual)
	# em cima do lugar: de lado nenhum dá
	await _arrumar(4.0)
	await por(_outro, LUGAR)
	await _pedir(_z)
	conferir("com alguém em cima do lugar, não joga e diz", _quem.fala.text == COM_GENTE and _quem.carregador.item == _item and _outro.vida.atual == Vida.TOTAL, _quem.fala.text)
	# e se a pessoa sai, joga
	await _arrumar(4.0)
	await por(_outro, LUGAR)
	_quem.cabeca.obedecer(_jogue(_z))
	await esperar(3.0)
	var esperava: bool = _quem.carregador.item == _item and _quem.cabeca._rotina != null
	await por(_outro, LUGAR + Vector3(12, 0, 0))
	await ate(_item.voando, 15.0)
	conferir("se quem estava em cima sai a tempo, joga", esperava and _item.voando(), _quem.fala.text)
	# alguém entra na frente durante a mira
	await _arrumar(4.0)
	_outro.vida.atual = Vida.TOTAL
	_quem.cabeca.obedecer(_jogue(_z))
	await ate(_quem.arremesso.mirando, 5.0)
	_outro.global_position = LUGAR + Vector3(0, 0.03, -2)
	_outro.reset_physics_interpolation()
	await ate(func() -> bool: return _quem.cabeca._rotina == null, 40.0)
	conferir("entrando na frente durante a mira, ninguém é acertado", _outro.vida.atual == Vida.TOTAL and _quem.carregador.item == null, [_outro.vida.atual, _quem.fala.text])


func _nao_da() -> void:
	await _arrumar(4.0, "")
	await _pedir(_z)
	conferir("de mãos vazias, diz na hora", _quem.fala.text == SEM_NADA and _quem.cabeca._rotina == null, _quem.fala.text)
	await _arrumar(4.0)
	var muros: Array[Node] = []
	for lado in 4:
		var muro := StaticBody3D.new()
		var forma := CollisionShape3D.new()
		forma.shape = BoxShape3D.new()
		forma.shape.size = Vector3(3.2, 4, 0.2)
		muro.add_child(forma)
		muro.position = LUGAR + Vector3(0, 2, 1.5).rotated(Vector3.UP, lado * PI / 2.0)
		muro.rotation.y = lado * PI / 2.0
		cena.add_child(muro)
		muros.append(muro)
	await esperar(0.2)
	await _pedir(_z)
	conferir("com muros em volta do lugar, diz e fica com o objeto", _quem.fala.text == COM_ALGO and _quem.carregador.item == _item, _quem.fala.text)
	# ela é que está cercada: não chega perto
	await _arrumar(20.0)
	for i in 4:
		muros[i].position = _quem.global_position + Vector3(0, 2, 1.5).rotated(Vector3.UP, i * PI / 2.0)
	await esperar(0.2)
	await _pedir(_z, 100.0)
	conferir("cercada e longe, desiste e diz", _quem.cabeca._rotina == null and _quem.fala.text == "Não consigo chegar." and _quem.carregador.item == _item, _quem.fala.text)
	for muro in muros:
		muro.free()
	# outra ordem no meio da mira
	await _arrumar(4.0)
	_quem.cabeca.obedecer(_jogue(_z))
	await ate(_quem.arremesso.mirando, 5.0)
	_quem.cabeca.obedecer(Rotina.criar("esperar"))
	await esperar(1.0)
	conferir("outra ordem tira da mira, sem perder o objeto", not _quem.arremesso.preso() and _quem.carregador.item == _item)
	# um golpe no meio da mira
	await _arrumar(4.0)
	_quem.cabeca.obedecer(_jogue(_z))
	await ate(_quem.arremesso.mirando, 5.0)
	_quem.tombo.balancar()
	await ate(_item.voando, 15.0)
	conferir("um golpe atrapalha a mira, e depois ela joga", _item.voando(), _quem.fala.text)


func _reabrir() -> void:
	await _arrumar(12.0)
	_quem.cabeca.obedecer(_jogue(_z))
	var guardado: Dictionary = JSON.parse_string(JSON.stringify(_quem.cabeca.guardar(mundo)))
	_quem.cabeca.definir_rotina("")
	_quem.cabeca.restaurar(guardado, mundo)
	await ate(_item.voando, 20.0)
	conferir("guardada antes de jogar, continua e joga", _item.voando(), _quem.fala.text)
	guardado = JSON.parse_string(JSON.stringify(_quem.cabeca.guardar(mundo)))
	_quem.fala.calar()
	_quem.cabeca.definir_rotina("")
	_quem.cabeca.restaurar(guardado, mundo)
	await ate(func() -> bool: return _quem.cabeca._rotina == null, 10.0)
	conferir("guardada depois de jogar, não reclama de mãos vazias", _quem.cabeca._rotina == null and _quem.fala.text != SEM_NADA, _quem.fala.text)
