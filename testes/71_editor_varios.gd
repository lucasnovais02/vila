extends "res://testes/base.gd"
## O Modo Editor com vários selecionados: mover, girar, duplicar e apagar juntos, e um Ctrl + Z só para cada.

const MEIO := Vector3(20, 0, 20)

var grupo: Array[Node3D] = []


func testar() -> void:
	root.size = Vector2i(1600, 900) # na janela pequena, a primeira pedra cobre o canto do retângulo
	await teclar(KEY_F1)
	# cinco pedras longe de tudo, com vão entre elas
	for lugar: Vector3 in [Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(-1, 0, 1), Vector3(1, 0, 1), Vector3(0, 0, 0)]:
		var pedra := mundo.criar("rocha_pequena", Transform3D(Basis.IDENTITY, editor._mira.encaixar(MEIO + lugar)))
		editor._colocar([pedra] as Array[Node3D])
		grupo.append(pedra)
	editor._selecionar(null)
	camera.centralizar(grupo[4])
	await quadros(3)
	var total := mundo.itens.size()

	await _com_shift(grupo[0])
	await _com_shift(grupo[1])
	conferir("Shift e clique junta", editor.selecionados() == [grupo[0], grupo[1]], editor.selecionados().size())
	await _com_shift(grupo[0])
	conferir("e tira", editor.selecionados() == [grupo[1]])

	await _laco()
	conferir("o retângulo pega as cinco", _iguais(editor.selecionados(), grupo), editor.selecionados().size())
	conferir("todas em amarelo", grupo.all(func(item: Node3D) -> bool: return Formas.malhas(item)[0].material_overlay != null))
	conferir("o título conta", editor._titulo.text.contains("5 selecionados"), editor._titulo.text)

	# mover
	var antes := _lugares()
	await arrastar(_topo(grupo[4]), _topo(grupo[4]) + Vector3(1.5, 0, 0.8))
	var andou := grupo[4].global_position - antes[4]
	conferir("move", andou.distance_to(Vector3(1.5, andou.y, 0.8)) < 0.1, andou)
	conferir("todas andam igual", _todas(func(i: int) -> bool: return _no_plano(grupo[i].global_position - antes[i]).distance_to(_no_plano(andou)) < 0.001))
	conferir("continuam selecionadas", editor.selecionados().size() == 5)
	await teclar(KEY_Z, true)
	conferir("um Ctrl + Z volta as cinco", _voltaram(antes))
	await teclar(KEY_Y, true)
	conferir("e Ctrl + Y leva de novo", not _voltaram(antes))
	await teclar(KEY_Z, true)

	# clique sem arrastar em uma do grupo fica só com ela
	await _laco()
	await clicar_no_mundo(_topo(grupo[2]))
	conferir("clicar em uma do grupo seleciona só ela", editor.selecionados() == [grupo[2]])

	# girar
	await _laco()
	var distancia := grupo[0].global_position.distance_to(grupo[3].global_position)
	await teclar(KEY_Q)
	conferir("giram em volta do meio", _no_plano(grupo[4].global_position - antes[4]).length() < 0.06 and grupo[0].global_position.distance_to(antes[0]) > 0.2)
	conferir("sem mudar a distância entre elas", absf(grupo[0].global_position.distance_to(grupo[3].global_position) - distancia) < 0.01)
	conferir("e cada uma gira também", _todas(func(i: int) -> bool: return absf(angle_difference(grupo[i].rotation.y, deg_to_rad(15))) < 0.01))
	for i in 23:
		await teclar(KEY_Q)
	conferir("uma volta inteira cai no mesmo lugar", _voltaram(antes))
	for i in 24:
		editor._desfazer()

	# duplicar
	await _laco()
	await teclar(KEY_D, true)
	var copias := editor.selecionados().duplicate()
	conferir("duplica as cinco, e seleciona as cópias", mundo.itens.size() == total + 5 and copias.size() == 5 and not copias.any(func(c: Node3D) -> bool: return c in grupo))
	await teclar(KEY_Z, true)
	conferir("um Ctrl + Z tira as cinco cópias", mundo.itens.size() == total)

	# apagar
	await _laco()
	await teclar(KEY_DELETE)
	conferir("apaga as cinco", mundo.itens.size() == total - 5)
	await teclar(KEY_Z, true)
	conferir("um Ctrl + Z devolve as cinco", mundo.itens.size() == total and _voltaram(antes))
	editor._selecionar_varios([grupo[0], jogador] as Array[Node3D])
	await teclar(KEY_DELETE)
	conferir("o jogador fica, mesmo no meio do grupo", mundo.itens.size() == total - 1 and jogador.is_inside_tree())
	await teclar(KEY_Z, true)

	# beira do mapa
	editor._selecionar_varios(grupo)
	var perto := editor._mira.levar_juntos(_lugares(), Vector3(500, 0, 0))
	conferir("na beira do mapa param juntas", _todas(func(i: int) -> bool:
		return editor._mira.cabe_no_mapa(perto[i]) and is_equal_approx(perto[i].x - perto[4].x, antes[i].x - antes[4].x)))

	# M vale só para as pessoas selecionadas
	for quem: Humano in [pessoa(1), pessoa(2), pessoa(3)]:
		editor._pessoas.mudar_movimento([quem] as Array[Humano], true)
	editor._selecionar_varios([pessoa(2), grupo[0], pessoa(3)] as Array[Node3D])
	await teclar(KEY_M)
	conferir("M para só as pessoas selecionadas", not pessoa(2).anda_sozinho() and not pessoa(3).anda_sozinho() and pessoa(1).anda_sozinho())

	# salvar e reabrir
	await _laco()
	await arrastar(_topo(grupo[4]), _topo(grupo[4]) + Vector3(-1, 0, 0))
	var ficaram := _lugares()
	await teclar(KEY_S, true)
	await teclar(KEY_ESCAPE)
	await abrir()
	var pedras := mundo.itens.filter(func(item: Node3D) -> bool: return mundo.tipo_de(item) == "rocha_pequena")
	conferir("reabre com as cinco onde ficaram", ficaram.all(func(l: Vector3) -> bool:
		return pedras.any(func(p: Node3D) -> bool: return p.global_position.distance_to(l) < 0.01)))


func _topo(item: Node3D) -> Vector3:
	return item.global_transform * Formas.caixa(item).get_center()


func _com_shift(item: Node3D) -> void:
	for apertado: bool in [true, false]:
		var evento := InputEventMouseButton.new()
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.pressed = apertado
		evento.shift_pressed = true
		evento.position = root.get_final_transform() * camera.unproject_position(_topo(item))
		evento.global_position = evento.position
		Input.parse_input_event(evento)
		await quadros()


## Um retângulo na tela em volta das cinco, começando no chão vazio.
func _laco() -> void:
	var area := Rect2(camera.unproject_position(_topo(grupo[0])), Vector2.ZERO)
	for item in grupo:
		area = area.expand(camera.unproject_position(_topo(item)))
	area = area.grow(45.0)
	await mover_mouse(area.position)
	await botao_do_mouse(area.position, true)
	await mover_mouse(area.get_center())
	await mover_mouse(area.end)
	await botao_do_mouse(area.end, false)


func _lugares() -> Array[Vector3]:
	var lugares: Array[Vector3] = []
	lugares.assign(grupo.map(func(item: Node3D) -> Vector3: return item.global_position))
	return lugares


func _voltaram(lugares: Array[Vector3]) -> bool:
	return _todas(func(i: int) -> bool: return grupo[i].global_position.distance_to(lugares[i]) < 0.005)


func _todas(certo: Callable) -> bool:
	return range(grupo.size()).all(certo)


func _iguais(a: Array, b: Array) -> bool:
	return a.size() == b.size() and a.all(func(um: Node3D) -> bool: return um in b)


func _no_plano(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)
