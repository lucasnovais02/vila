extends "res://testes/base.gd"
## A área de testes: o piso com régua, as estações, os bonecos que apanham, as barreiras, os corredores do grupo e o "Ir para..." do menu.

const LUGAR := Vector3(17, 0, -9)
## Um molde ou uma lista de peças para cada corpo que se quer medir.
const CORPOS := {"homem": {"molde": "homem"}, "mulher": {"molde": "feminino", "pecas": {"cabeca": "careca_mulher", "corpo": "mulher_p5"}}}
const ARMAS := {"mão": "", "graveto": "graveto", "espada": "espada"}

var _quem: Humano
var _triangulos: TriangleMesh


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	await por(jogador, Vector3(-25, 0, -25))
	_piso()
	var numero := 90
	for corpo: String in CORPOS:
		Pessoas.npcs["npc%d" % numero] = CORPOS[corpo]
		_quem = mundo.criar("npc%d" % numero, Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0, 4))) as Humano
		mundo.adicionar(_quem)
		numero += 1
		await _degraus(corpo)
		await _vaos(corpo)
		await _teto(corpo)
		await _quedas(corpo)
		if corpo != CORPOS.keys()[-1]:
			mundo.retirar(_quem)
			_quem.free()
	await _morador_no_degrau()
	await _bonecos()
	await _barreiras()
	await _corredores()
	await _ir_para()


# ---------- o piso

func _piso() -> void:
	var area: Dictionary = Tabela.ler("res://vila_modelos/tabelas/voxel.json").chao.areas_de_teste[0]
	var enfeites: Dictionary = (load("res://vila_modelos/cenario/enfeites.json") as JSON).data
	var dentro := 0
	for bloco: Dictionary in enfeites.blocos:
		var bytes := Marshalls.base64_to_raw(bloco.dados)
		for b in range(0, bytes.size(), 5):
			var x: float = (bloco.x + bytes[b] + 0.5) * enfeites.cubo
			var z: float = (bloco.z + bytes[b + 2] + 0.5) * enfeites.cubo
			dentro += int(x > area.x[0] and x < area.x[1] and z > area.z[0] and z < area.z[1])
	conferir("nada de capim no piso de teste", dentro == 0, dentro)
	var piso := (cena.get_node("Cenario/Chao/raiz/praca") as MeshInstance3D).mesh
	var riscos := range(11, 40).map(func(metro: int) -> bool: return _cor(piso, metro, 3.4) != _cor(piso, metro + 0.5, 3.4))
	conferir("há um risco a cada metro", riscos.all(func(tem: bool) -> bool: return tem), riscos)
	conferir("e um mais forte a cada cinco", _cor(piso, 15, 3.4) == _cor(piso, 20, 3.4) and _cor(piso, 15, 3.4) != _cor(piso, 16, 3.4))


## A cor do cubo em que o ponto cai, vista no meio dele: na divisa, o raio escolheria um dos dois.
func _cor(piso: Mesh, x: float, z: float) -> Color:
	x = (floorf(x / 0.055 + 0.001) + 0.5) * 0.055
	if _triangulos == null:
		_triangulos = piso.generate_triangle_mesh()
	var toque := _triangulos.intersect_ray(Vector3(x, 1, z), Vector3.DOWN)
	if toque.is_empty():
		return Color.BLACK
	var dados := piso.surface_get_arrays(0)
	return dados[Mesh.ARRAY_COLOR][dados[Mesh.ARRAY_INDEX][toque.face_index * 3]]


# ---------- o que cada corpo consegue

func _com(tipo: String, onde := LUGAR) -> Node3D:
	var peca := mundo.criar(tipo, Transform3D(Basis.IDENTITY, onde))
	mundo.adicionar(peca)
	await esperar(0.1)
	return peca


func _tirar(peca: Node3D) -> void:
	mundo.retirar(peca)
	peca.free()


## Anda para o norte e diz até onde chegou, a partir do meio da peça.
func _seguir(x: float, segundos: float, pulando := false) -> Vector3:
	await por(_quem, LUGAR + Vector3(x, 0, 1.3), LUGAR + Vector3(x, 0, -9))
	if pulando:
		await andar(_quem, Vector3.FORWARD, 0.15)
		_quem.pular()
	await andar(_quem, Vector3.FORWARD, segundos)
	return _quem.global_position - LUGAR


func _degraus(corpo: String) -> void:
	var peca := await _com("teste_degraus")
	var andando: Array[float] = []
	var pulando: Array[float] = []
	for i in 5:
		var altura := 0.1 * (i + 1)
		var x := -2.4 + i * 1.2
		if (await _seguir(x, 0.9)).y > altura - 0.05:
			andando.append(altura)
		if (await _seguir(x, 0.9, true)).y > altura - 0.05:
			pulando.append(altura)
	print("MEDIDA %s: sobe andando os degraus de %s m, e pulando os de %s m" % [corpo, andando, pulando])
	conferir("%s: andando, sobe até 0,2 m, e mais alto que isso, não" % corpo, andando.size() == 2, andando)
	conferir("%s: pulando, sobe todos os degraus" % corpo, pulando.size() == 5, pulando)
	await _sem_tranco(corpo)
	_tirar(peca)


## No degrau de 0,2 m, o corpo que se vê sobe aos poucos, e ela não perde o embalo.
func _sem_tranco(corpo: String) -> void:
	var de := LUGAR + Vector3(-1.2, 0, 1.2)
	await por(_quem, de, de + Vector3.FORWARD * 9.0)
	_quem.direcao = Vector3.FORWARD
	var visto := {"antes": _quem.aparencia.global_position, "salto": 0.0, "lenta": INF}
	for i in 70:
		await physics_frame
		var agora := _quem.aparencia.global_position
		visto.salto = maxf(visto.salto, absf(agora.y - visto.antes.y))
		if i > 25 and agora.z > LUGAR.z - 0.6:
			visto.lenta = minf(visto.lenta, (visto.antes.z - agora.z) * Engine.physics_ticks_per_second)
		visto.antes = agora
	_quem.direcao = Vector3.ZERO
	conferir("%s: sobe sem tranco e sem parar" % corpo, visto.salto < 0.05 and visto.lenta > 0.8, visto)


func _vaos(corpo: String) -> void:
	var peca := await _com("teste_vaos")
	var passa: Array[float] = []
	var x := -2.0
	for vao: float in [0.6, 0.8, 1.0]:
		if (await _seguir(x + vao / 2.0, 2.0)).z < -0.8:
			passa.append(vao)
		x += vao + 0.8
	print("MEDIDA %s: passa nos vãos de %s m" % [corpo, passa])
	conferir("%s: passa nos três vãos" % corpo, passa.size() == 3, passa)
	_tirar(peca)


func _teto(corpo: String) -> void:
	var peca := await _com("teste_teto_baixo")
	await por(_quem, LUGAR + Vector3(0, 0, 2.2), LUGAR)
	await andar(_quem, Vector3.FORWARD, 3.0)
	conferir("%s: em pé, o teto baixo segura" % corpo, _quem.global_position.z > LUGAR.z + 1.0, _quem.global_position - LUGAR)
	_quem.agachar()
	await andar(_quem, Vector3.FORWARD, 2.0)
	conferir("%s: e embaixo dele não levanta" % corpo, not _quem.em_pe())
	await andar(_quem, Vector3.FORWARD, 4.0)
	conferir("%s: agachado, passa" % corpo, _quem.global_position.z < LUGAR.z - 1.4 and _quem.em_pe(), _quem.global_position - LUGAR)
	_tirar(peca)


func _quedas(corpo: String) -> void:
	var peca := await _com("teste_quedas")
	await por(_quem, LUGAR + Vector3(-3.6, 0, 0), LUGAR)
	for altura in [1, 2, 3]:
		await andar(_quem, Vector3.RIGHT, 1.4)
		_quem.pular()
		await ate(func() -> bool: return not _quem.manobra.preso(), 5.0)
		await esperar(0.2)
		conferir("%s: escala até %d m" % [corpo, altura], absf(_quem.global_position.y - altura) < 0.1, _quem.global_position - LUGAR)
	for altura: int in [1, 3]:
		_quem.reviver()
		await por(_quem, LUGAR + Vector3(altura * 2 - 4, altura, 0.4), LUGAR + Vector3(0, altura, 9)) # o de 1 m vai de -3 a -1, e o de 3 m, de 1 a 3
		await andar(_quem, Vector3.BACK, 1.2)
		await esperar(3.0)
		conferir("%s: cai de %d m, chega ao chão e volta a obedecer" % [corpo, altura], _quem.global_position.y < 0.1 and _quem.pode_interagir(), [_quem.global_position - LUGAR, animacao(_quem)])
	_tirar(peca)


## Mandado para cima do degrau de 0,2 m, um morador acha o caminho e sobe sem pular.
func _morador_no_degrau() -> void:
	var peca := await _com("teste_degraus")
	await esperar(3.0) # os caminhos se refazem em segundo plano
	var de := LUGAR + Vector3(-1.2, 0, 1.6)
	await por(_quem, de, LUGAR)
	_quem.cabeca.ir_ate(LUGAR + Vector3(-1.2, 0.2, -0.3), 0.3)
	var visto := {"pulou": false}
	for i in 300:
		await physics_frame
		visto.pulou = visto.pulou or animacao(_quem) in ["pular", "pousar"]
	conferir("o morador sobe o degrau baixo sozinho, sem pular", _quem.global_position.y > 0.15 and not visto.pulou, [_quem.global_position - LUGAR, visto])
	_quem.cabeca.parar()
	_tirar(peca)


# ---------- combate

func _bonecos() -> void:
	for altura: float in [1.2, 1.7, 2.1]:
		var boneco := await _com("boneco_de_treino") as Boneco
		mundo.retirar(boneco)
		boneco.free()
		boneco = mundo._montar({"id": 999, "tipo": "boneco_de_treino", "altura": altura}, Transform3D(Basis.IDENTITY, LUGAR)) as Boneco
		mundo.adicionar(boneco)
		for arma: String in ARMAS:
			var item: Carregavel = null
			if ARMAS[arma] != "":
				item = mundo.criar(ARMAS[arma], Transform3D(Basis.IDENTITY, LUGAR + Vector3(3, 0, 3))) as Carregavel
				mundo.adicionar(item)
				_quem.carregador.pegar(item, true)
			await _bater(boneco, "%s em %.1f m" % [arma, altura], func() -> void: _quem.luta.golpear_em_sequencia())
			if item != null:
				_quem.carregador.soltar()
				mundo.retirar(item)
				item.free()
		await _bater(boneco, "chute em %.1f m" % altura, func() -> void: _quem.luta.golpear("chute"))
		_tirar(boneco)


func _bater(boneco: Boneco, nome: String, golpe: Callable) -> void:
	await por(_quem, LUGAR + Vector3(0, 0, 0.9), LUGAR)
	_quem.luta.alternar_guarda()
	await esperar(0.4)
	golpe.call()
	await ate(func() -> bool: return boneco.vida.atual < Vida.TOTAL, 2.0)
	conferir("%s: o dano aparece" % nome, boneco.vida.visible and boneco.vida.atual < Vida.TOTAL, boneco.vida.text)
	await esperar(0.15)
	conferir("%s: e ele balança" % nome, boneco._corpo.basis.y.normalized().y < 0.999, boneco._corpo.basis.y)
	_quem.luta.sair_da_guarda()
	await esperar(Boneco.DESCANSO + 0.6)
	conferir("%s: volta ao normal no mesmo lugar" % nome, boneco.vida.atual == Vida.TOTAL and not boneco.vida.visible
			and boneco._corpo.basis.y.normalized().y > 0.999 and boneco.global_position.distance_to(LUGAR) < 0.01, boneco.vida.text)


# ---------- barreiras e corredores

func _refazer() -> Caminhos:
	var caminhos := get_first_node_in_group(Caminhos.GRUPO) as Caminhos
	var antes := caminhos.navigation_mesh
	caminhos.refazer()
	var inicio := Time.get_ticks_msec()
	while caminhos.navigation_mesh == antes and Time.get_ticks_msec() - inicio < 20000:
		await physics_frame
	await esperar(0.5)
	return caminhos


func _atravessar() -> Dictionary:
	var pulou := false
	var longe := 0.0
	await por(_quem, LUGAR + Vector3(0.3, 0, 3))
	var destino := LUGAR + Vector3(0.3, 0, -3)
	_quem.cabeca.ir_ate(destino, 0.4)
	for i in 60 * 20:
		await physics_frame
		pulou = pulou or _quem.manobra.preso()
		longe = maxf(longe, absf(_quem.global_position.x - LUGAR.x))
		if _quem.global_position.distance_to(destino) < 0.6:
			break
	_quem.cabeca.parar()
	return {"chegou": _quem.global_position.distance_to(destino) < 0.6, "pulou": pulou, "longe": longe}


func _barreiras() -> void:
	for caso: Array in [["teste_barreira_baixa", true], ["teste_barreira_alta", false]]:
		var peca := await _com(caso[0])
		await _refazer()
		var fez := await _atravessar()
		conferir("%s: chega ao outro lado" % caso[0], fez.chegou, fez)
		conferir("%s: %s" % [caso[0], "pula" if caso[1] else "dá a volta"], fez.pulou == caso[1] and (fez.longe > 3.0) != caso[1], fez)
		_tirar(peca)


func _corredores() -> void:
	var grande := objeto("caixa_grande") as CargaPesada
	var moca := pessoa(2)
	var velho := pessoa(3)
	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
	for caso: Array in [["teste_corredor_estreito", false], ["teste_corredor_largo", true]]:
		var peca := await _com(caso[0])
		var dentro := await _com("lugar") as Lugar
		var caminhos := await _refazer()
		await por_objeto(grande, LUGAR + Vector3(0, 0, 8))
		var inicio := Time.get_ticks_msec()
		while caminhos.rota_larga(grande.global_position, dentro.global_position).is_empty() == caso[1] and Time.get_ticks_msec() - inicio < 20000:
			await physics_frame
		await por(moca, LUGAR + Vector3(2, 0, 8))
		await por(velho, LUGAR + Vector3(-2, 0, 8))
		var leve := Rotina.criar("levar_pesada")
		Tabela.aplicar({"carga": grande, "quem_pediu": jogador, "para": dentro, "paciencia": 25.0}, leve)
		velho.fala.calar()
		velho.cabeca.obedecer(leve)
		if not caso[1]:
			await esperar(0.3)
			conferir("corredor estreito: o grupo recusa e avisa", velho.fala.text == "Não há caminho largo até %s." % dentro.nome, velho.fala.text)
		else:
			var ajude := Rotina.criar("ajudar")
			ajude.carga = grande
			moca.cabeca.obedecer(ajude)
			await ate(func() -> bool: return dentro.contem(grande.global_position), 45.0)
			conferir("corredor largo: o grupo entra com a caixa", dentro.contem(grande.global_position), grande.global_position - LUGAR)
		velho.cabeca.definir_rotina("")
		moca.cabeca.definir_rotina("")
		await esperar(1.0)
		await por_objeto(grande, Vector3(-25, 0, -20))
		_tirar(dentro)
		_tirar(peca)


# ---------- menu

func _ir_para() -> void:
	await teclar(KEY_ESCAPE)
	conferir("sem placa no mapa, o menu não mostra o botão", not menu._abrir_placas.visible)
	await teclar(KEY_ESCAPE)
	var primeira := await _com("placa") as Placa
	var placa := mundo._montar({"id": 998, "tipo": "placa", "nome": "Quedas"}, Transform3D(Basis.IDENTITY, LUGAR + Vector3(9, 0, 0))) as Placa
	mundo.adicionar(placa)
	conferir("placa nova ganha um nome", primeira.nome != "" and primeira.get_node("Nome").text == primeira.nome, primeira.nome)
	conferir("e o nome vai para o mapa", mundo._linha_de(placa).nome == "Quedas")
	await teclar(KEY_ESCAPE)
	await quadros(4)
	await clicar(menu._abrir_placas.get_global_rect().get_center())
	await quadros(4)
	var botoes := menu._lista_de_placas.get_children()
	conferir("o menu lista as placas, da mais perto à mais longe", botoes.map(func(b: Button) -> String: return b.text) == [primeira.nome, "Quedas"])
	await clicar((botoes[1] as Button).get_global_rect().get_center())
	await esperar(0.2)
	conferir("em dois cliques, o jogador está lá", mundo.jogador.global_position.distance_to(placa.chegada()) < 0.3 and not paused, mundo.jogador.global_position)
