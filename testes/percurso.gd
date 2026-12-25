extends "res://testes/base.gd"
## Uma pessoa passa por todas as estações da área de testes. Abre uma janela e usa o mapa do dono.
## Uso: node testes/rodar.mjs percurso npc39. Só uma estação: percurso npc39 Cerca.
## Entrega uma tira por estação, em _Docs/fotos/percurso_*.png, e diz o que falhou. O que se faz em cada uma está em testes/percurso.json.

const ROTEIRO := "res://testes/percurso.json"
const QUADRO := Vector2i(220, 300)
const POR_LINHA := 8
const LINHAS := 2
## Segundos entre um quadro e outro no começo. Quando a tira enche, sai um quadro sim, outro não, e o tempo dobra.
const INTERVALO := 0.1
## Segundos para um passo dar certo antes de desistir dele.
const PACIENCIA := 14.0
const CHEGOU := 0.2
## Pousar pode levar a pessoa um pouco além. A estação de golpes tem a sua "folga": da npc41 em diante, o golpe leva o corpo.
const FOLGA_NO_FIM := 0.6
## Metros por segundo. Mais rápido que isto entre dois quadros é um salto, e não um movimento.
const SALTO := 14.0

## Metros do ponto pedido até onde ficou o que ela pôs, e o que ela jogou no cesto.
const NO_LUGAR := 0.03
const NO_CESTO := 0.75

var _quem: Humano
var _placa: Placa
var _filme: Array[Image] = []
var _intervalo := INTERVALO
var _filmando := false
var _maior_salto := 0.0
var _antes := Vector3.INF


func testar() -> void:
	var pedido := OS.get_cmdline_user_args()
	var so := " ".join(pedido.slice(2))
	for item in mundo.itens:
		if item is Humano and mundo.tipo_de(item) == pedido[1]:
			_quem = item
	if _quem == null:
		conferir("%s está no mapa" % pedido[1], false)
		return
	relogio.hora = 11.0
	root.size = Vector2i(660, 900)
	mundo.definir_jogador(_quem)
	controle.set_physics_process(false)
	camera._zoom_alvo = 4.5
	camera.suavidade = 200.0
	physics_frame.connect(_medir)
	_fotografar()
	var estacoes: Dictionary = Tabela.ler(ROTEIRO).estacoes
	for placa: Placa in get_nodes_in_group(Placa.GRUPO):
		if so != "" and placa.nome != so:
			continue
		conferir("%s tem roteiro" % placa.nome, estacoes.has(placa.nome))
		if estacoes.has(placa.nome):
			_placa = placa
			await _passar(estacoes[placa.nome])


func _passar(estacao: Dictionary) -> void:
	_quem.reviver()
	await por(_quem, _ponto(estacao.comeca))
	var perto := get_nodes_in_group(Luta.ALVOS).filter(func(alvo: Node3D) -> bool:
		return alvo is Boneco and alvo.global_position.distance_to(_quem.global_position) < 4.0)
	_quem.olhar_para(perto[0].global_position if estacao.has("bate_em") else _ponto([estacao.passos[0][1], estacao.passos[0][2]]) if estacao.passos[0].size() == 3 else _quem.global_position + Vector3.RIGHT)
	await esperar(0.6)
	_filme.clear()
	_intervalo = INTERVALO
	_antes = Vector3.INF
	_maior_salto = 0.0
	_filmando = true
	var inicio := Engine.get_physics_frames()
	var preso := ""
	for passo: Array in estacao.passos:
		if not await _dar(passo):
			preso = str(passo)
			break
	_filmando = false
	var segundos := float(Engine.get_physics_frames() - inicio) / Engine.physics_ticks_per_second
	var fim := _ponto([estacao.fim[0], estacao.fim[2]]) + Vector3.UP * float(estacao.fim[1])
	var falta := _quem.global_position.distance_to(fim)
	conferir("%s: faz todos os passos" % _placa.nome, preso == "", preso)
	conferir("%s: acaba onde devia" % _placa.nome, falta < estacao.get("folga", FOLGA_NO_FIM), _quem.global_position - _placa.global_position)
	conferir("%s: sem salto de um quadro para o outro" % _placa.nome, _maior_salto < SALTO, _maior_salto)
	if estacao.has("bate_em"):
		conferir("%s: os golpes acertam" % _placa.nome, perto.any(func(alvo: Boneco) -> bool: return alvo.vida.atual < Vida.TOTAL))
	print("MEDIDA %-18s %4.1f s, faltou %.2f m, maior rapidez %.1f m/s" % [_placa.nome, segundos, falta, _maior_salto])
	_guardar_filme()


func _ponto(onde: Array) -> Vector3:
	return _placa.global_position + Vector3(onde[0], 0, onde[1])


## Faz um passo e devolve se deu certo.
func _dar(passo: Array) -> bool:
	match passo[0]:
		"andar", "correr", "saltar":
			var para := _ponto([passo[1], passo[2]])
			_quem.correndo = passo[0] == "correr"
			var chegou := [false]
			if passo[0] == "saltar":
				_quem.direcao = _quem.global_position.direction_to(para)
				await esperar(0.15)
				_quem.pular()
			await ate(func() -> bool:
				var falta := (para - _quem.global_position).slide(Vector3.UP)
				chegou[0] = falta.length() < CHEGOU
				_quem.direcao = falta.normalized()
				return chegou[0], PACIENCIA)
			_quem.direcao = Vector3.ZERO
			return chegou[0]
		"pular":
			_quem.pular()
			await _livre()
		"rolar":
			_quem.correndo = true
			_quem.agachar_ou_rolar()
			await _livre()
		"agachar":
			_quem.agachar()
			await esperar(0.3)
		"levantar":
			return _quem.em_pe()
		"usar":
			_quem.usar()
			await _livre()
		"guarda":
			_quem.luta.alternar_guarda()
			await esperar(0.4)
		"golpes":
			for i: int in passo[1]:
				_quem.luta.golpear_em_sequencia()
				await esperar(0.5)
			await _livre()
		"esperar":
			await esperar(passo[1])
		"pegar":
			var item := _mais_perto(_no_alto(passo))
			_quem.carregador.pegar(item)
			await _livre()
			return _quem.carregador.item == item
		"por":
			return await _por(_no_alto(passo), deg_to_rad(passo[4]))
		"jogar":
			return await _jogar(_no_alto(passo), passo[4])
	return true


## [ação, x, y, z], a partir da placa.
func _no_alto(passo: Array) -> Vector3:
	return _placa.global_position + Vector3(passo[1], passo[2], passo[3])


func _mais_perto(ponto: Vector3) -> Carregavel:
	var melhor: Carregavel = null
	for item: Carregavel in get_nodes_in_group(Carregavel.GRUPO):
		if item.dono == null and (melhor == null or item.global_position.distance_to(ponto) < melhor.global_position.distance_to(ponto)):
			melhor = item
	return melhor


func _por(ponto: Vector3, giro: float) -> bool:
	var item := _quem.carregador.item
	var pega := _quem.carregador.pega
	if item == null or not pega.por_conforme(pega.planos.plano_para(ponto, giro)):
		return false
	await _livre()
	await esperar(0.5)
	return (item.global_transform * Formas.caixa(item).get_center() - ponto).slide(Vector3.UP).length() < NO_LUGAR


func _jogar(ponto: Vector3, como: String) -> bool:
	var item := _quem.carregador.item
	var ate_la := (ponto - _quem.global_position).slide(Vector3.UP)
	if item == null or not _quem.arremesso.mirar():
		return false
	_quem.arremesso.apontar(ate_la, ate_la.length(), ponto if como != "dentro" else Vector3.INF)
	await esperar(1.0)
	_quem.arremesso.jogar()
	await ate(item.voando, 2.0)
	await ate(func() -> bool: return not item.voando(), PACIENCIA)
	await _livre()
	match como:
		"crava":
			return item.cravado()
		"dentro":
			return (item.global_position - ponto).slide(Vector3.UP).length() < NO_CESTO
	return not item.cravado()


func _livre() -> void:
	await physics_frame
	await ate(_quem.pode_interagir, PACIENCIA)


func _medir() -> void:
	if not _filmando:
		return
	if _antes != Vector3.INF:
		_maior_salto = maxf(_maior_salto, _quem.global_position.distance_to(_antes) * Engine.physics_ticks_per_second)
	_antes = _quem.global_position


func _fotografar() -> void:
	while true:
		await esperar(_intervalo)
		if not _filmando:
			continue
		await RenderingServer.frame_post_draw
		var quadro := root.get_texture().get_image()
		quadro.convert(Image.FORMAT_RGBA8)
		quadro.resize(QUADRO.x, QUADRO.y, Image.INTERPOLATE_BILINEAR)
		_filme.append(quadro)
		if _filme.size() == POR_LINHA * LINHAS * 2:
			_filme = _metade(_filme)
			_intervalo *= 2.0


func _metade(quadros_todos: Array[Image]) -> Array[Image]:
	var ficam: Array[Image] = []
	for q in range(0, quadros_todos.size(), 2):
		ficam.append(quadros_todos[q])
	return ficam


func _guardar_filme() -> void:
	var ficam := _filme if _filme.size() <= POR_LINHA * LINHAS else _metade(_filme)
	var tira := Image.create(POR_LINHA * QUADRO.x, LINHAS * QUADRO.y, false, Image.FORMAT_RGBA8)
	for q in ficam.size():
		tira.blit_rect(ficam[q], Rect2i(Vector2i.ZERO, QUADRO), Vector2i(q % POR_LINHA, q / POR_LINHA) * QUADRO)
	tira.save_png("%s/percurso_%s_%s.png" % [OS.get_cmdline_user_args()[0], OS.get_cmdline_user_args()[1], _placa.nome.to_lower().replace(" ", "_")])
