extends "res://testes/base.gd"


func testar() -> void:
	await esperar_caminhos()
	teclado(false)
	var quem := pessoa(2)
	pessoa(3).cabeca.definir_rotina("")
	await por(pessoa(3), Vector3(-30, 0, -30))
	await por(jogador, Vector3(14, 0, 14))
	await por(quem, Vector3(15.5, 0, 14))
	mandar_seguir(quem)

	await andar(jogador, Vector3.BACK, 6.0)
	await esperar(2.0)
	var distancia := quem.global_position.distance_to(jogador.global_position)
	conferir("acompanha andando e para a uma distância boa", distancia > 1.0 and distancia < 3.0, distancia)
	var parado_em := quem.global_position
	await esperar(2.0)
	conferir("não fica se mexendo à toa", quem.global_position.distance_to(parado_em) < 0.1)
	await andar(jogador, Vector3.FORWARD, 4.0, true)
	await esperar(3.0)
	conferir("acompanha correndo", quem.global_position.distance_to(jogador.global_position) < 3.0, quem.global_position.distance_to(jogador.global_position))

	# volta completa na praça, com poço e bancos no meio
	var pior := 0.0
	await por(jogador, Vector3(0, 0, 4.6))
	await por(quem, Vector3(1.6, 0, 5.0))
	for ponto: Vector3 in [Vector3(0, 0, 1.8), Vector3(-1.9, 0, 0), Vector3(0, 0, -1.9), Vector3(0, 0, -8), Vector3(7, 0, -8), Vector3(7, 0, 0.5), Vector3(1.9, 0, 0)]:
		for i in 400:
			jogador.direcao = (ponto - jogador.global_position).slide(Vector3.UP).limit_length(1.0)
			if jogador.global_position.distance_to(ponto) < 0.4:
				break
			await physics_frame
			pior = maxf(pior, quem.global_position.distance_to(jogador.global_position))
	jogador.direcao = Vector3.ZERO
	await esperar(3.0)
	conferir("contorna poço e bancos sem se perder", pior < 6.0 and quem.global_position.distance_to(jogador.global_position) < 3.2, pior)

	await _pular_caixas(quem)
	await _dar_passagem(quem)
	await _reaparecer(quem)

	mandar_seguir(quem)
	await esperar(0.3)
	progresso.guardar()
	await abrir()
	conferir("continua seguindo ao reabrir o jogo", pessoa(2).cabeca.esta_seguindo(jogador))


## Um corredor fechado por caixas: só dá para passar por cima.
func _pular_caixas(quem: Humano) -> void:
	for x: float in [-1.0, 1.0]:
		await _parede(Vector3(14 + x, 0.75, 14), Vector3(1.0, 1.5, 3.0))
	for x: float in [-0.33, 0.0, 0.33]:
		var caixa := mundo.criar("caixa", Transform3D(Basis.IDENTITY, Vector3(14 + x, 0.02, 14)))
		mundo.adicionar(caixa)
	await por(quem, Vector3(14, 0, 11.5))
	await por(jogador, Vector3(14, 0, 18))
	await esperar(9.0)
	conferir("pula as caixas que fecham o caminho", quem.global_position.z > 14.6, quem.global_position)


## Em um corredor de 1 m, quem está parado não pode prender o jogador.
func _dar_passagem(quem: Humano) -> void:
	for x: float in [-1.0, 1.0]:
		await _parede(Vector3(24 + x, 1.0, 14), Vector3(1.0, 2.0, 3.0))
	await _refazer_caminhos()
	quem.cabeca.obedecer(Rotina.criar("esperar"))
	await por(quem, Vector3(24, 0, 14))
	await por(jogador, Vector3(24, 0, 11.5))
	await andar(jogador, Vector3.BACK, 7.0)
	conferir("sai da frente em um corredor", jogador.global_position.z > 15.5, [jogador.global_position, quem.global_position])


func _reaparecer(quem: Humano) -> void:
	# preso em uma caixa de paredes, longe e fora da tela
	var centro := Vector3(-30, 0, 30)
	for lado: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		await _parede(centro + lado * 1.2 + Vector3.UP, Vector3(2.6, 2, 0.4) if lado.x == 0 else Vector3(0.4, 2, 2.6))
	await por(jogador, Vector3(14, 0, 24))
	await esperar(1.5)
	await por(quem, centro)
	mandar_seguir(quem)
	var visto := false
	var chegou := false
	var antes := quem.global_position
	for i in 60 * 40:
		await physics_frame
		if quem.global_position.distance_to(antes) > 1.0:
			visto = visto or quem.cabeca.pernas.esta_na_tela(quem.global_position) or quem.cabeca.pernas.esta_na_tela(antes)
		antes = quem.global_position
		chegou = quem.global_position.distance_to(jogador.global_position) < 3.0
		if chegou:
			break
	conferir("preso e longe, reaparece perto", chegou, quem.global_position)
	conferir("sem o jogador ver", not visto)


func _parede(onde: Vector3, tamanho: Vector3) -> void:
	var corpo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = tamanho
	corpo.add_child(forma)
	corpo.position = onde
	cena.get_node("Cenario/Chao").add_child(corpo)
	await physics_frame


func _refazer_caminhos() -> void:
	var caminhos: Caminhos = cena.get_node("Caminhos")
	var antes := caminhos.navigation_mesh
	caminhos.refazer()
	var inicio := Time.get_ticks_msec()
	while caminhos.navigation_mesh == antes and Time.get_ticks_msec() - inicio < 20000:
		await physics_frame
	await esperar(0.2)
