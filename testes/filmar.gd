extends "res://testes/base.gd"
## Joga com uma pessoa em tempo real e guarda cada movimento como uma tira de quadros. Abre uma janela e usa o mapa do dono.
## Uso: node testes/rodar.mjs filmar npc26. As tiras vão para _Docs/fotos/.
## Em câmera lenta, com o triplo dos quadros: filmar npc26 devagar. Só algumas cenas: filmar npc26 devagar bracos.
## Um movimento qualquer do movimentos.json, pelo nome: filmar npc26 rapido morrer.

const QUADRO := Vector2i(240, 420)
## Na câmera lenta o jogo anda a esta parte da velocidade.
const LENTIDAO := 0.25
## Um lugar aberto, sem nada na frente da câmera.
const LUGAR := Vector3(-14, 0, 14)
## Nome, se corre, e de que lado a câmera olha: 0 é por trás, 90 de lado, 180 de frente. As do rosto são filmadas de perto.
const CENAS := [["andar_lado", false, 90.0], ["correr_lado", true, 90.0], ["correr_frente", true, 155.0], ["correr_costas", true, 20.0], ["virar", true, 120.0], ["pulo_frente", false, 150.0], ["pulo_lado", true, 90.0],
		["rosto_frente", true, 170.0], ["rosto_lado", true, 110.0], ["rosto_virar", true, 150.0],
		["pes_lado", false, 90.0], ["pes_costas", false, 20.0],
		["bracos_lado", false, 90.0], ["bracos_correndo", true, 130.0], ["bracos_costas", true, 25.0],
		["encarando_de_costas", false, 90.0], ["encarando_de_lado", false, 0.0], ["encarando_na_diagonal", false, 45.0]]
## Nas cenas "encarando", para onde a pessoa olha enquanto anda: o rumo girado deste tanto. Só para quem anda_de_lado.
const OLHANDO := {"encarando_de_costas": PI, "encarando_de_lado": PI / 2.0, "encarando_na_diagonal": PI * 3.0 / 4.0}
## Altura do que aparece na tela e altura do ponto para onde a câmera olha, em metros.
const DE_LONGE := Vector2(2.1, 0.9)
const DE_PERTO := Vector2(0.75, 1.5)
const DOS_PES := Vector2(0.8, 0.28)
const DOS_BRACOS := Vector2(1.15, 1.1)
const DO_ROSTO := Vector2(0.55, 1.6)
## Movimentos que não dependem de andar, vistos parados.
const PARADOS: Array[String] = ["sentado", "carregar_parado", "comemorar", "pular"]

var _quem: Humano
var _nome := ""
var _quadros := 16
var _por_linha := 8
var _tamanho := QUADRO
## Segundos entre um quadro e outro, contados no relógio de verdade.
var _intervalo := 0.09


func testar() -> void:
	var pedido := OS.get_cmdline_user_args()
	_nome = pedido[1]
	var lento := pedido.size() > 2 and pedido[2] == "devagar"
	var so := pedido[3] if pedido.size() > 3 else ""
	if lento:
		Engine.time_scale = LENTIDAO
		_quadros = 48
		_por_linha = 12
		_tamanho = QUADRO * 2 / 3
		_intervalo = 0.03 / LENTIDAO
	for item in mundo.itens:
		if item is Humano and mundo.tipo_de(item) == _nome:
			_quem = item
	if _quem == null:
		conferir("%s está no mapa" % _nome, false)
		return
	relogio.hora = 11.0
	root.size = Vector2i(640, 720)
	mundo.definir_jogador(_quem)
	controle.set_physics_process(false)
	camera.trocar_de_modo()
	camera.suavidade = 200.0
	for cena: Array in CENAS:
		if cena[0].begins_with(so):
			await _filmar_andando(cena[0], cena[1], cena[2])
	# num lugar livre: na fila, há gente e pedra na frente
	await por(_quem, LUGAR)
	camera.centralizar(_quem)
	if _quem.expressoes and "expressoes".begins_with(so):
		await _filmar_expressoes()
	if "passagens".begins_with(so):
		await _filmar_passagens()
	_quem.set_physics_process(false)
	for movimento in PARADOS:
		if movimento.begins_with(so):
			await _filmar_parado(movimento)
	if not so in PARADOS and _quem.aparencia.sabe(so):
		await _filmar_parado(so)


func _enquadrar(quadro: Vector2) -> void:
	camera._zoom_alvo = quadro.x
	camera.perto_altura_do_foco = quadro.y


func _filmar_andando(nome: String, correndo: bool, lado: float) -> void:
	await por(_quem, LUGAR)
	_enquadrar(DE_PERTO if nome.begins_with("rosto") else DOS_PES if nome.begins_with("pes") else DOS_BRACOS if nome.begins_with("bracos") else DE_LONGE)
	camera.centralizar(_quem)
	camera._olhar = Vector2(-6, 45 + lado)
	var rumo := Vector3(-1, 0, -1).normalized()
	if OLHANDO.has(nome):
		if not _quem.anda_de_lado:
			return
		_quem.encarar(_quem.global_position + rumo.rotated(Vector3.UP, OLHANDO[nome]) * 1000.0)
	await esperar(0.5 / Engine.time_scale)
	await _tira(nome, func(q: int) -> void:
		_quem.correndo = correndo
		if nome.begins_with("pulo") and q == _quadros / 4:
			_quem.pular()
		_quem.direcao = rumo if q < _quadros * 3 / 4 else Vector3.ZERO
		if nome.ends_with("virar") and q % 8 >= 4:
			_quem.direcao = -rumo)
	_quem.direcao = Vector3.ZERO
	_quem.correndo = false
	_quem.parar_de_encarar()


## Virar no lugar, agachar e sentar, ida e volta: cada um na metade de uma tira.
func _filmar_passagens() -> void:
	var assento := objeto("banco").get_node("Assento1") as Assento
	var de := _quem.rotation.y
	var cenas := {
		"virar": [func() -> void: _quem.passo.fixar_giro(de + PI / 2.0), func() -> void: _quem.passo.fixar_giro(de - PI / 2.0)],
		"agachar": [_quem.agachar, _quem.em_pe],
		"sentar": [assento.interagir.bind(_quem), _quem.ocupacao.deixar],
	}
	_quadros = 32
	for cena: String in cenas:
		await por(_quem, assento.lugar_de_uso() if cena == "sentar" else LUGAR)
		_enquadrar(DE_LONGE)
		camera.centralizar(_quem)
		camera._olhar = Vector2(-6, rad_to_deg(de) + (90.0 if cena == "sentar" else 35.0))
		await esperar(0.5 / Engine.time_scale)
		await _tira("passagens_" + cena, func(q: int) -> void:
			if q % (_quadros / 2) == 0:
				cenas[cena][q * 2 / _quadros].call())
	_quadros = 16


## O que acontece com ela muda o rosto: em cima, de perto, e embaixo, como o jogo abre.
func _filmar_expressoes() -> void:
	var acontece: Array[Callable] = [
		func() -> void: pass,
		func() -> void: _quem.fala.dizer("Olá, tudo bem com você hoje?"),
		func() -> void: _quem.gesticular("acenar"),
		func() -> void: _quem.gesticular("comemorar"),
		func() -> void: _quem.luta.alternar_guarda(),
		func() -> void: _quem.luta.golpear("direto"),
		func() -> void: _quem.vida.atual -= 1,
		func() -> void:
			_quem.luta.sair_da_guarda()
			_quem.vida.atual = 2,
	]
	var espera := [0.3, 0.4, 0.6, 0.6, 0.6, 0.15, 0.2, 2.5]
	_quadros = acontece.size() * 2
	_por_linha = acontece.size()
	var antes := _intervalo
	_intervalo = 0.0
	await _tira("expressoes", func(q: int) -> void:
		var qual := q % acontece.size()
		if qual == 0:
			_quem.vida.atual = Vida.TOTAL
		while _quem.animador.gesto() != "":
			await process_frame
		await por(_quem, LUGAR)
		_enquadrar(DO_ROSTO if q < acontece.size() else DE_LONGE)
		camera._olhar = Vector2(-6 if q < acontece.size() else -35, rad_to_deg(_quem.rotation.y) + 20.0)
		acontece[qual].call()
		await esperar(espera[qual]))
	_quem.vida.atual = Vida.TOTAL
	_quadros = 16
	_por_linha = 8
	_intervalo = antes


func _filmar_parado(movimento: String) -> void:
	var animacoes := _quem.aparencia.animacoes
	var animacao := _quem.aparencia.animacao(movimento)
	if not animacoes.has_animation(animacao):
		return
	_enquadrar(DE_LONGE)
	animacoes.play(animacao, 0.0)
	var passo := animacoes.get_animation(animacao).length / _quadros
	await _tira(movimento, func(q: int) -> void:
		# uma volta em torno da pessoa, para ver todos os lados
		camera._olhar = Vector2(-6, rad_to_deg(_quem.rotation.y) + q * 360.0 / _quadros)
		animacoes.seek(q * passo, true))


func _tira(nome: String, a_cada_quadro: Callable) -> void:
	var tira := Image.create(_por_linha * _tamanho.x, _quadros / _por_linha * _tamanho.y, false, Image.FORMAT_RGBA8)
	for q in _quadros:
		await a_cada_quadro.call(q)
		await esperar(_intervalo)
		await RenderingServer.frame_post_draw
		var quadro := root.get_texture().get_image()
		quadro.convert(Image.FORMAT_RGBA8)
		var largura := quadro.get_height() * _tamanho.x / _tamanho.y
		quadro = quadro.get_region(Rect2i((quadro.get_width() - largura) / 2, 0, largura, quadro.get_height()))
		quadro.resize(_tamanho.x, _tamanho.y, Image.INTERPOLATE_LANCZOS)
		tira.blit_rect(quadro, Rect2i(Vector2i.ZERO, _tamanho), Vector2i(q % _por_linha, q / _por_linha) * _tamanho)
	tira.save_png("%s/filme_%s_%s%s.png" % [OS.get_cmdline_user_args()[0], _nome, "" if Engine.time_scale == 1.0 else "devagar_", nome])
