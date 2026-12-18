extends "res://testes/base.gd"
## Tira as fotos que o dono vê pelo celular. Usa o mapa de verdade, em uma cópia.


func testar() -> void:
	await esperar_caminhos()
	for momento: Array in [["1_manha", 8.0], ["2_tarde", 17.0], ["3_por_do_sol", 18.6], ["4_noite", 22.0]]:
		relogio.hora = momento[1]
		camera.size = 12.0
		camera._zoom_alvo = 12.0
		await esperar(0.3)
		await foto(momento[0])
	camera.centralizar(pessoa(3))
	camera.size = 5.0
	camera._zoom_alvo = 5.0
	await quadros()
	await foto("4_noite_de_perto")

	relogio.hora = 10.0
	camera.size = 7.0
	camera._zoom_alvo = 7.0
	var quem := pessoa(2)
	quem.cabeca.definir_rotina("")
	pessoa(3).cabeca.definir_rotina("")
	await por(quem, Vector3(-1.2, 0, 3.2))
	await por(jogador, Vector3(-0.2, 0, 3.6), quem.global_position)
	jogador.usar()
	await esperar(0.6)
	await foto("5_fala")

	quem.cabeca._atencao = 0.0
	quem.cabeca.usar(objeto("caixa").get_node("Pegar"))
	await quem.cabeca.terminou
	quem.cabeca.ir_ate(Vector3(-4, 0, -4))
	await esperar(3.5)
	camera.centralizar(quem)
	await foto("6_npc_leva_caixa")

	quem.cabeca.parar()
	quem.carregador.soltar()
	await por(quem, Vector3(-1.2, 0, 3.2))
	await por(jogador, Vector3(-0.2, 0, 3.6), quem.global_position)
	camera.centralizar(jogador)
	await _foto_da_roda(KEY_F, 2, "9_roda_da_pessoa")
	await _foto_da_roda(KEY_G, 3, "10_roda_de_gestos")
	await esperar(0.4)
	await foto("11_comemorando")
	mandar_seguir(quem)
	mandar_seguir(pessoa(3))
	teclado(false)
	await andar(jogador, Vector3(-1, 0, 1), 6.0)
	jogador.direcao = Vector3(-1, 0, 1).normalized()
	await esperar(1.0)
	camera.centralizar(jogador)
	await foto("12_dois_seguindo")
	jogador.direcao = Vector3.ZERO
	teclado(true)

	await _puxar(quem)
	await _pedidos(quem)
	await _caixa_grande(quem)
	await _desistir_e_avisar(quem)
	await _levar_os_dois(quem)
	await teclar(KEY_F1)
	await foto("7_lista_do_editor")
	await teclar(KEY_F1)
	await teclar(KEY_ESCAPE)
	await foto("8_menu")


func _puxar(quem: Humano) -> void:
	quem.cabeca.definir_rotina("")
	pessoa(3).cabeca.definir_rotina("")
	await por(pessoa(3), Vector3(8, 0, -8))
	await por(quem, Vector3(-3, 0, 2.6))
	await por(jogador, Vector3(-3, 0, 1.8), quem.global_position)
	await teclar(KEY_E)
	teclado(false)
	await andar(jogador, Vector3(1, 0, 1), 3.0)
	jogador.direcao = Vector3(1, 0, 1).normalized()
	await esperar(0.5)
	camera.centralizar(jogador)
	camera.size = 4.0
	camera._zoom_alvo = 4.0
	await quadros()
	await foto("26_puxar_andando")
	jogador.direcao = Vector3.ZERO
	await esperar(1.5)
	await foto("27_puxar_parados")
	camera.size = 7.0
	camera._zoom_alvo = 7.0
	jogador.carregador.soltar_mao()
	teclado(true)


## Segura a tecla, aponta para a fatia e fotografa antes de soltar.
func _foto_da_roda(tecla: Key, fatia: int, nome: String) -> void:
	var roda: Roda = controle.get_node("%Roda")
	await segurar(tecla)
	await esperar(0.5)
	var evento := InputEventMouseMotion.new()
	evento.relative = Vector2.from_angle(fatia * TAU / roda._opcoes.size() - PI / 2.0) * 120.0
	Input.parse_input_event(evento)
	await quadros()
	await foto(nome)
	await soltar(tecla)


func _pedidos(moca: Humano) -> void:
	var velho := pessoa(3)
	_ver_do_alto(25.0)
	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
	await por(jogador, Vector3(1.5, 0, 2.5))
	await por(moca, Vector3(-9, 0, 2))
	await por(velho, Vector3(-9, 0, 4))
	await foto("13_mapa_de_teste")
	for quem: Humano in [moca, velho]:
		quem.cabeca.obedecer(ordem_de_levar("X", "Y"))
	await esperar(14.0)
	await foto("14_levando_de_x_para_y")
	await ate(func() -> bool: return lugar("Y").soltos("caixa").size() == 4, 200)
	await esperar(1.0)
	await foto("15_caixas_em_y")
	camera.current = true

	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
	await por(velho, Vector3(4, 0, 6))
	await por(moca, Vector3(2, 0, 7))
	await por(jogador, Vector3(1.1, 0, 7.3), moca.global_position)
	camera.centralizar(moca)
	await segurar(KEY_F)
	await esperar(0.5)
	await mirar_na_roda("Dê um recado...")
	await foto("16_pedir")
	await soltar(KEY_F)
	await mirar_na_roda("Velho 03")
	await teclar(KEY_F)
	await mirar_na_roda("Espere em...")
	await foto("17_dizer_o_que")
	await teclar(KEY_F)
	await mirar_na_roda("Z")
	await teclar(KEY_F)
	await ate(func() -> bool: return moca.fala.text.begins_with("Velho"), 20)
	await esperar(0.4)
	camera.centralizar(moca)
	await foto("18_dando_o_recado")
	await esperar(2.0)


func _caixa_grande(moca: Humano) -> void:
	var grande := objeto("caixa_grande") as CargaPesada
	var velho := pessoa(3)
	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
		quem.fala.calar()
	await por(velho, grande.global_position + Vector3(4, 0, -3))
	await por(moca, grande.global_position + Vector3(-3, 0, 1))
	await por(jogador, grande.global_position + Vector3(0, 0, 1.15), grande.global_position)
	camera.centralizar(grande)
	await teclar(KEY_E)
	await esperar(1.0)
	await foto("19_sozinho_nao_levanta")
	var ordem := Rotina.criar("ajudar")
	ordem.carga = grande
	moca.cabeca.obedecer(ordem)
	await ate(grande.erguida, 20)
	teclado(false)
	jogador.direcao = Vector3(-1, 0, -0.3).normalized()
	await esperar(3.0)
	camera.centralizar(grande)
	await foto("20_em_dupla")
	jogador.direcao = Vector3.ZERO
	teclado(true)
	await teclar(KEY_E)
	await esperar(1.0)


func _desistir_e_avisar(moca: Humano) -> void:
	var grande := objeto("caixa_grande") as CargaPesada
	moca.cabeca.definir_rotina("")
	await por(jogador, grande.global_position + Vector3(-5, 0, -2), grande.global_position + Vector3(-5, 0, 5))
	await por(moca, grande.global_position + Vector3(-2, 0, 1))
	var ordem := Rotina.criar("tentar_erguer")
	ordem.carga = grande
	ordem.quem_pediu = jogador
	moca.cabeca.obedecer(ordem)
	await ate(moca.ocupacao.chegou, 20)
	await esperar(0.8)
	camera.centralizar(moca)
	await foto("21_ela_tenta_sozinha")
	await ate(func() -> bool: return moca.fala.text.begins_with("Não consigo"), 30)
	await esperar(0.6)
	camera.centralizar(jogador)
	await foto("22_ela_volta_e_avisa")


func _levar_os_dois(moca: Humano) -> void:
	var grande := objeto("caixa_grande") as CargaPesada
	var velho := pessoa(3)
	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
		quem.fala.calar()
	await por_objeto(grande, Vector3(-6.5, 0, 6.5))
	await por(jogador, Vector3(-10, 0, 9))
	await por(moca, Vector3(-8.5, 0, 8), jogador.global_position)
	await por(velho, Vector3(-2, 0, 9))
	var ajudar := Rotina.criar("ajudar")
	ajudar.carga = grande
	var levar := Rotina.criar("levar_pesada")
	levar.carga = grande
	levar.quem_pediu = jogador
	levar.paciencia = 25.0
	levar.para = lugar("Y")
	var chamar := Rotina.criar("chamar_ajuda")
	chamar.destinatario = velho
	chamar.ordem = ajudar
	chamar.depois = levar
	moca.cabeca.obedecer(chamar)
	await ate(func() -> bool: return moca.fala.text.begins_with("Velho"), 20)
	await esperar(0.5)
	camera.centralizar(moca)
	await foto("23_ela_chama_o_velho")
	await ate(grande.erguida, 40)
	await esperar(9.0)
	camera.centralizar(grande)
	await foto("24_os_dois_levam")
	_ver_do_alto(22.0)
	await ate(func() -> bool: return not grande.erguida(), 90)
	await esperar(1.2)
	await foto("25_caixa_grande_em_y")
	camera.current = true


func _ver_do_alto(tamanho: float) -> void:
	var alto := Camera3D.new()
	alto.projection = Camera3D.PROJECTION_ORTHOGONAL
	alto.size = tamanho
	alto.far = 120.0
	cena.add_child(alto)
	alto.global_transform = Transform3D(camera.global_basis, camera.global_basis.z * 50.0)
	alto.current = true
