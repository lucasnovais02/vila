extends "res://testes/base.gd"


func testar() -> void:
	var caixa := objeto("caixa") as Carregavel
	await por_objeto(caixa, Vector3(14.6, 0, 14))
	await por(jogador, Vector3(14, 0, 14), caixa.global_position)
	await teclar(KEY_E)
	await esperar(0.5)
	conferir("pega", jogador.carregador.item == caixa and caixa.global_position.y > 0.8, caixa.global_position)
	await teclar(KEY_SPACE)
	await teclar(KEY_G)
	conferir("carregando não pula nem acena", jogador.is_on_floor() and not jogador.animador.is_processing())
	await segurar(KEY_SHIFT)
	await segurar(KEY_S)
	await esperar(0.6)
	conferir("carregando não corre", absf(rapidez(jogador) - jogador.velocidade_carregando) < 0.02 and animacao(jogador) == "carregar_andar")
	await soltar(KEY_S)
	await soltar(KEY_SHIFT)
	await teclar(KEY_E)
	await esperar(1.5)
	conferir("solta e cai no chão", jogador.carregador.item == null and absf(caixa.global_position.y) < 0.03, caixa.global_position)
	await _arremesso(caixa)


## Espremer a caixa contra as coisas não pode arremessá-la.
func _arremesso(caixa: Carregavel) -> void:
	seed(7)
	teclado(false)
	var longe := 0.0
	var fundo := 0.0
	for vez in 24:
		var alvo: Vector3 = [objeto("banco").global_position, objeto("poco").global_position, pessoa(2).global_position][vez % 3]
		var lado := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
		await por_objeto(caixa, alvo + lado * 1.15)
		await por(jogador, alvo + lado * 2.6)
		var antes := caixa.global_position
		for i in 120:
			jogador.direcao = (alvo - jogador.global_position).slide(Vector3.UP).normalized()
			jogador.correndo = true
			if randi() % 20 == 0:
				jogador.pular()
			await physics_frame
			fundo = minf(fundo, caixa.global_position.y)
		jogador.direcao = Vector3.ZERO
		await esperar(0.4)
		longe = maxf(longe, caixa.global_position.distance_to(antes))
	conferir("caixa espremida não é arremessada", longe < 2.5, longe)
	conferir("caixa não atravessa o chão", fundo > -0.3, fundo)
	teclado(true)
