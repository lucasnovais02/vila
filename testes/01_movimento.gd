extends "res://testes/base.gd"


func testar() -> void:
	var meio := camera.unproject_position(jogador.global_position)
	var norte := camera.unproject_position(jogador.global_position + Medidas.NORTE) - meio
	var leste := camera.unproject_position(jogador.global_position + Medidas.LESTE) - meio
	conferir("norte é para cima na tela, e leste para a direita", absf(norte.x) < 1.0 and norte.y < -10.0 and absf(leste.y) < 1.0 and leste.x > 10.0, [norte, leste])

	var quem := jogador
	await por(quem, Vector3(14, 0, 14))
	conferir("começa parado", animacao(quem) == "parado")

	await segurar(KEY_S)
	await esperar(0.6)
	conferir("anda", animacao(quem) == "andar" and absf(rapidez(quem) - quem.velocidade_andando) < 0.02, rapidez(quem))
	await segurar(KEY_SHIFT)
	await esperar(0.7)
	conferir("corre", animacao(quem) == "correr" and absf(rapidez(quem) - quem.velocidade_correndo) < 0.02, rapidez(quem))
	await teclar(KEY_SPACE)
	await esperar(0.15)
	conferir("pula correndo", animacao(quem) == "pular" and not quem.is_on_floor())
	await esperar(0.9)
	conferir("volta a correr", animacao(quem) == "correr")
	await teclar(KEY_G)
	await esperar(0.5)
	conferir("acena sem parar as pernas", quem.animador.is_processing() and animacao(quem) == "correr")
	await soltar(KEY_S)
	await soltar(KEY_SHIFT)
	await esperar(1.5)
	conferir("para", animacao(quem) == "parado" and rapidez(quem) < 0.01)

	var topo := 0.0
	quem.pular()
	for i in 60:
		await physics_frame
		topo = maxf(topo, quem.global_position.y)
	conferir("altura do pulo", absf(topo - quem.altura_do_pulo) < 0.06, topo)
	await segurar(KEY_SPACE)
	await esperar(1.2)
	var no_ar := 0
	for i in 60:
		await physics_frame
		no_ar += int(not quem.is_on_floor())
	conferir("segurar espaço não repete o pulo", no_ar == 0)
	await soltar(KEY_SPACE)

	teclado(false)
	for z: float in [8.0, -8.0]:
		await por(quem, Vector3(-1.5, 0, z))
		await andar(quem, Vector3(0, 0, -z), 1.2, true)
		conferir("passa pelo degrau da praça", absf(quem.global_position.z) < 5.5, quem.global_position)
	await por(quem, Vector3(43, 0, -43))
	await andar(quem, Vector3.RIGHT, 3.0, true)
	conferir("não sai do mapa", quem.global_position.x < 45.0 and quem.global_position.y > -0.1, quem.global_position)
	await por(quem, Vector3(1.6, 0, 1.6))
	await andar(quem, Vector3(-1, 0, -1), 2.0)
	conferir("o poço segura", quem.global_position.length() > 0.9, quem.global_position.length())
	teclado(true)
	await _porta()


## Vão padrão de porta: 1,0 x 2,1 m.
func _porta() -> void:
	var porta := StaticBody3D.new()
	cena.add_child(porta)
	porta.global_position = Vector3(30, 0, -30)
	for parte: Array in [[Vector3(-1.5, 1.25, 0), Vector3(2, 2.5, 0.2)], [Vector3(1.5, 1.25, 0), Vector3(2, 2.5, 0.2)], [Vector3(0, 2.3, 0), Vector3(1, 0.4, 0.2)]]:
		var forma := CollisionShape3D.new()
		forma.shape = BoxShape3D.new()
		forma.shape.size = parte[1]
		forma.position = parte[0]
		porta.add_child(forma)
	var quem := pessoa(3)
	var caixa := objeto("caixa") as Carregavel
	for desvio: float in [0.0, 0.2]:
		await por(quem, Vector3(30 + desvio, 0, -28))
		await andar(quem, Vector3.FORWARD, 1.6, true)
		conferir("passa pela porta correndo", quem.global_position.z < -31, quem.global_position)
		await por(quem, Vector3(30 + desvio, 0, -28))
		quem.carregador.pegar(caixa)
		await andar(quem, Vector3.FORWARD, 4.3)
		conferir("passa pela porta carregando", quem.global_position.z < -31, quem.global_position)
		quem.carregador.soltar()
		await esperar(0.5)
		await por_objeto(caixa, Vector3(20, 0, 20))
