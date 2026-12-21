extends "res://testes/base.gd"


func testar() -> void:
	var total := mundo.itens.size()
	await teclar(KEY_F1)
	conferir("F1 liga e pausa", editor.ativo and paused)

	var quem := pessoa(3)
	var antes := quem.global_position
	await arrastar(antes + Vector3.UP, antes + Vector3(-1.5, 1, 1.5))
	conferir("arrasta", quem.global_position.distance_to(antes + Vector3(-1.5, 0, 1.5)) < 0.1, quem.global_position)
	var giro := quem.rotation.y
	await teclar(KEY_Q)
	conferir("gira", absf(angle_difference(giro, quem.rotation.y) - deg_to_rad(15)) < 0.01)
	await teclar(KEY_Z, true)
	await teclar(KEY_Z, true)
	conferir("desfaz", quem.global_position.distance_to(antes) < 0.01)
	await teclar(KEY_Y, true)
	conferir("refaz", quem.global_position.distance_to(antes) > 1.0)

	await clicar_no_mundo(objeto("poco").global_position + Vector3(0, 2.3, 0))
	conferir("seleciona pelo telhado do poço", editor._selecionado == objeto("poco"))
	var banco := objeto("banco")
	await clicar_no_mundo(banco.global_position + Vector3(0, 0.42, 0))
	await teclar(KEY_D, true)
	conferir("duplica", mundo.itens.size() == total + 1)
	await teclar(KEY_DELETE)
	conferir("apaga", mundo.itens.size() == total)
	await teclar(KEY_Z, true)
	conferir("desfaz o apagar", mundo.itens.size() == total + 1)

	editor._selecionar(jogador)
	await teclar(KEY_DELETE)
	conferir("o jogador não pode ser apagado", jogador.is_inside_tree())
	editor._selecionar(quem)
	await teclar(KEY_8)
	conferir("8 joga com quem está selecionado", mundo.jogador == quem and controle.humano == quem and camera.alvo == quem)

	var onde := camera.global_position
	Input.action_press("andar_direita")
	await esperar(0.5)
	Input.action_release("andar_direita")
	conferir("câmera livre", camera.global_position.distance_to(onde) > 2.0)

	var caixa := objeto("caixa")
	camera.centralizar(caixa)
	await quadros()
	await arrastar(caixa.global_position + Vector3(0, 0.15, 0), caixa.global_position + Vector3(-0.8, 0.15, 1.3))
	var caixa_em := caixa.global_position
	await teclar(KEY_S, true)
	conferir("salva", not editor.tem_mudancas())
	await teclar(KEY_ESCAPE)
	conferir("Esc sai do modo, sem abrir o menu", not editor.ativo and not paused and not menu.visible)
	await esperar(1.0)
	conferir("a caixa fica onde foi posta", caixa.global_position.distance_to(caixa_em) < 0.1)
	var plantas := _plantas()
	await abrir()
	conferir("reabre igual", _plantas() == plantas, mundo.itens.size())
	conferir("lembra quem é o jogador", jogador == pessoa(3))


func _plantas() -> Array:
	return mundo.itens.map(func(item: Node3D) -> Array:
		var planta := mundo.planta_de(item)
		return [mundo.tipo_de(item), planta.origin.snappedf(0.01), roundi(rad_to_deg(planta.basis.get_euler().y))])
