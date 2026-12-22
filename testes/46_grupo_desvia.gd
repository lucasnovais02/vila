extends "res://testes/base.gd"
## O grupo com a caixa grande: vira para passar um atrás do outro, dá a volta no que está no caminho e pergunta antes se há caminho.

## Metros. Ninguém se solta da alça, e nada dá um salto de um quadro para o outro.
const PRESO := 0.1
const SALTO := 0.1

var grande: CargaPesada
var moca: Humano
var velho: Humano


func testar() -> void:
	await esperar_caminhos()
	grande = objeto("caixa_grande") as CargaPesada
	moca = pessoa(2)
	velho = pessoa(3)
	await por(jogador, Vector3(-25, 0, -25))
	await _ate_calcular(get_first_node_in_group(Caminhos.GRUPO).sabe_do_grupo)
	await _sem_caminho()
	await _dar_a_volta("com nada no caminho", [])
	await _dar_a_volta("com uma caixa pequena no caminho", [Vector3(0, 0, 0)])
	await _dar_a_volta("com três caixas lado a lado", [Vector3(-0.5, 0, 0), Vector3(0, 0, 0), Vector3(0.5, 0, 0)])
	await _virar_com_o_jogador()


## "para" fica dentro de um cercado: ninguém sai do lugar à toa.
func _sem_caminho() -> void:
	var y := lugar("Y")
	var paredes := StaticBody3D.new()
	for lado in 4:
		var forma := CollisionShape3D.new()
		forma.shape = BoxShape3D.new()
		forma.shape.size = Vector3(8, 2, 0.3)
		forma.transform = Transform3D(Basis(Vector3.UP, lado * PI / 2.0), Vector3.ZERO).translated_local(Vector3(0, 1, 4))
		paredes.add_child(forma)
	cena.add_child(paredes)
	paredes.global_position = y.global_position
	paredes.reparent(mundo)
	var caminhos: Caminhos = get_first_node_in_group(Caminhos.GRUPO)
	caminhos.refazer()
	await _ate_calcular(func() -> bool: return caminhos.rota_larga(grande.global_position, y.global_position).is_empty())
	moca.cabeca.definir_rotina("")
	velho.cabeca.definir_rotina("")
	moca.fala.calar()
	velho.cabeca.obedecer(_chamar(y))
	conferir("sem caminho, diz antes de chamar alguém", velho.fala.text == "Não há caminho largo até Y.", velho.fala.text)
	await esperar(2.0)
	conferir("e não vai incomodar ninguém", moca.fala.text == "" and rapidez(velho) < 0.05, moca.fala.text)
	paredes.free()
	caminhos.refazer()
	await _ate_calcular(func() -> bool: return not caminhos.rota_larga(grande.global_position, y.global_position).is_empty())


## O mapa é calculado em tempo real, e o teste roda acelerado.
func _ate_calcular(condicao: Callable) -> void:
	var inicio := Time.get_ticks_msec()
	while not condicao.call() and Time.get_ticks_msec() - inicio < 20000:
		await physics_frame


func _chamar(para: Lugar) -> Rotina:
	return _ordem("chamar_ajuda", {
		"destinatario": moca,
		"ordem": _ordem("ajudar", {"carga": grande}),
		"depois": _ordem("levar_pesada", {"carga": grande, "quem_pediu": jogador, "para": para, "paciencia": 25.0}),
	})


## As caixas ficam no meio do caminho reto da caixa grande até o lugar.
func _dar_a_volta(nome: String, onde: Array) -> void:
	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
	var destino := lugar("Y")
	var caminhos: Caminhos = get_first_node_in_group(Caminhos.GRUPO)
	var saida: Vector3 = destino.global_position + Vector3(-7, 0, 0)
	for lado: Vector3 in [Vector3(-7, 0, 0), Vector3(0, 0, 7), Vector3(0, 0, -7), Vector3(7, 0, 0)]: # um lado sem nada fixo
		if caminhos.rota_larga(destino.global_position + lado, destino.global_position).size() == 2:
			saida = destino.global_position + lado
	await por_objeto(grande, saida)
	grande.rotation.y = 0.0
	var rumo := saida.direction_to(destino.global_position)
	var caixas: Array[Node3D] = []
	for ponto: Vector3 in onde:
		var caixa := mundo.criar("caixa", Transform3D(Basis.IDENTITY, (saida + destino.global_position) / 2.0 + rumo.cross(Vector3.UP) * ponto.x + Vector3.UP * 0.02))
		mundo.adicionar(caixa)
		caixas.append(caixa)
	var antes: Array = caixas.map(func(c: Node3D) -> Vector3: return c.global_position)
	await por(moca, saida + Vector3(2, 0, 2))
	await por(velho, saida + Vector3(-2, 0, 2))
	moca.cabeca.obedecer(_ordem("ajudar", {"carga": grande}))
	velho.cabeca.obedecer(_ordem("levar_pesada", {"carga": grande, "quem_pediu": jogador, "para": destino, "paciencia": 25.0}))
	await ate(grande.erguida, 30)
	conferir("%s: erguem" % nome, grande.erguida())
	var solto := 0.0
	var salto := 0.0
	var em_fila := 0.0
	var tempo := 0.0
	var onde_estava := {}
	while grande.erguida() and tempo < 60.0:
		await physics_frame
		tempo += 1.0 / 60.0
		for quem: Humano in [moca, velho]:
			if quem.ocupacao.chegou():
				solto = maxf(solto, Pernas.distancia_entre(quem.global_position, quem.ocupacao.posto.global_position))
			if onde_estava.has(quem):
				salto = maxf(salto, quem.global_position.distance_to(onde_estava[quem]))
			onde_estava[quem] = quem.global_position
		var entre := moca.global_position.direction_to(velho.global_position).slide(Vector3.UP).normalized()
		if grande.rapidez() > 0.3:
			em_fila = maxf(em_fila, absf(entre.dot(grande.velocity.normalized())))
	conferir("%s: chegam a Y" % nome, destino.contem(grande.global_position), [grande.global_position, tempo])
	conferir("%s: sem perder tempo" % nome, tempo < 25.0, tempo)
	conferir("%s: um vai atrás do outro" % nome, em_fila > 0.95, em_fila)
	conferir("%s: ninguém se solta nem dá um salto" % nome, solto < PRESO and salto < SALTO, [solto, salto])
	for i in caixas.size():
		conferir("%s: a caixa %d nem é tocada" % [nome, i + 1], caixas[i].global_position.distance_to(antes[i]) < 0.05, caixas[i].global_position.distance_to(antes[i]))
		mundo.retirar(caixas[i])
		caixas[i].free()
	await esperar(2.0)


func _virar_com_o_jogador() -> void:
	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
	await por_objeto(grande, Vector3(14, 0, 14))
	grande.rotation.y = 0.0
	await por(jogador, Vector3(14, 0, 12.85), grande.global_position)
	jogador.pegar_ou_soltar()
	moca.cabeca.obedecer(_ordem("ajudar", {"carga": grande}))
	await ate(grande.erguida, 30)
	teclado(false)
	jogador.direcao = Vector3.RIGHT
	await esperar(3.5)
	jogador.direcao = Vector3.ZERO
	var entre := jogador.global_position.direction_to(moca.global_position)
	conferir("com o jogador mandando, o grupo também vira", absf(entre.x) > 0.95 and grande.erguida(), entre)
	conferir("e cada um continua olhando para a caixa", jogador.global_basis.z.dot(jogador.global_position.direction_to(grande.global_position).slide(Vector3.UP).normalized()) > 0.99)
	teclado(true)


func _ordem(nome: String, valores: Dictionary) -> Rotina:
	var rotina := Rotina.criar(nome)
	Tabela.aplicar(valores, rotina)
	return rotina
