extends "res://testes/base.gd"
## F2 deixa em câmera lenta, e F3 congela sem deixar nada na tela. Os dois fora do Modo Editor.


func testar() -> void:
	var rapido := await _quanto_anda()
	await teclar(KEY_F2)
	conferir("F2 liga a câmera lenta", is_equal_approx(Engine.time_scale, Observador.LENTIDAO))
	var lento := await _quanto_anda()
	conferir("e a pessoa anda bem mais devagar", lento < rapido * 0.5 and lento > 0.0, [rapido, lento])
	await teclar(KEY_F2)
	conferir("F2 de novo volta ao normal", Engine.time_scale == 1.0)

	var dica := pessoa(2).find_children("*", "Label3D", true, false)[0] as Rotulo
	dica.show()
	await _tecla(KEY_F3)
	var onde := jogador.global_position
	conferir("F3 congela, sem abrir o menu", paused and Engine.time_scale == 0.0 and not menu.visible)
	conferir("e não fica nada na tela", not dica.visible)
	await _tecla(KEY_F4)
	await quadros(10)
	conferir("congelado, a terceira pessoa ainda funciona", camera.terceira_pessoa and jogador.global_position == onde)
	var zoom := camera.size
	for i in 6:
		await botao_do_mouse(Vector2(root.size) / 2.0, true, MOUSE_BUTTON_WHEEL_UP)
	await quadros(30)
	conferir("e o zoom também", camera.size < zoom * 0.9, [zoom, camera.size])
	await _tecla(KEY_F4)
	await _tecla(KEY_F3)
	conferir("F3 de novo solta, e o texto volta", not paused and Engine.time_scale == 1.0 and dica.visible)

	await _tecla(KEY_F3)
	await _tecla(KEY_ESCAPE)
	conferir("Esc só descongela", not paused and not menu.visible)
	await _tecla(KEY_6)
	var desenhos := (cena.get_node("Observador") as Observador).desenhos
	await quadros(3)
	conferir("6 liga os desenhos de conferência", is_instance_valid(desenhos) and desenhos.mesh.get_surface_count() > 0)
	await _tecla(KEY_6)
	await quadros(2)
	conferir("e 6 de novo desliga", not is_instance_valid(desenhos) or desenhos.is_queued_for_deletion())
	var antes := jogador
	await _tecla(KEY_8)
	conferir("jogando, 8 passa para a próxima pessoa", mundo.jogador != antes and controle.humano == mundo.jogador and camera.alvo == mundo.jogador)
	await _tecla(KEY_F3)
	await _tecla(KEY_F1)
	conferir("F1 descongela e abre o Modo Editor", editor.ativo and Engine.time_scale == 1.0)
	await _tecla(KEY_F3)
	conferir("nele, F3 não faz nada", not (cena.get_node("Observador") as Observador).congelado and editor.ativo)


func _quanto_anda() -> float:
	await por(jogador, Vector3(-14, 0, 8))
	var de := jogador.global_position
	jogador.direcao = Vector3.RIGHT
	controle.set_physics_process(false)
	await esperar(0.5)
	jogador.direcao = Vector3.ZERO
	controle.set_physics_process(true)
	return jogador.global_position.distance_to(de)


## Com o tempo parado não há passo da física para esperar.
func _tecla(tecla: Key) -> void:
	await segurar(tecla)
	await soltar(tecla)
