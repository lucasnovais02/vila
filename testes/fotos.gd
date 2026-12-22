extends "res://testes/base.gd"
## Tira as fotos que o dono vê pelo celular. Usa o mapa de verdade, em uma cópia.
## Só algumas, pelo número: node testes/rodar.mjs fotos 26 28


## Cada parte e os números das fotos dela, na ordem em que são tiradas.
const PARTES := {
	"_horas": [1, 2, 3, 4], "_conversa": [5, 6, 9, 10, 11, 12], "_puxar": [26, 27], "_pedidos": [13, 14, 15, 16, 17, 18], "_caixa_grande": [19, 20],
	"_desistir_e_avisar": [21, 22], "_levar_os_dois": [23, 24, 25], "_editor_e_menu": [7, 8], "_area_de_testes": [28, 29],
}

## Os números pedidos. Vazio é todas.
var _so: Array = []


func testar() -> void:
	_so = Array(OS.get_cmdline_user_args().slice(1)).map(func(numero: String) -> int: return numero.to_int())
	await esperar_caminhos()
	for parte: String in PARTES:
		if _so.is_empty() or PARTES[parte].any(func(numero: int) -> bool: return numero in _so):
			relogio.hora = 10.0
			_aproximar(7.0)
			await call(parte, pessoa(2))


func foto(nome: String) -> void:
	if _so.is_empty() or nome.to_int() in _so:
		await super(nome)


func _aproximar(metros: float) -> void:
	camera.size = metros
	camera._zoom_alvo = metros


func _horas(_quem: Humano) -> void:
	for momento: Array in [["1_manha", 8.0], ["2_tarde", 17.0], ["3_por_do_sol", 18.6], ["4_noite", 22.0]]:
		relogio.hora = momento[1]
		_aproximar(12.0)
		await esperar(0.3)
		await foto(momento[0])
	camera.centralizar(pessoa(3))
	_aproximar(5.0)
	await quadros()
	await foto("4_noite_de_perto")


func _conversa(quem: Humano) -> void:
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
	await andar(jogador, Vector3.LEFT, 6.0)
	jogador.direcao = Vector3.LEFT
	await esperar(1.0)
	camera.centralizar(jogador)
	await foto("12_dois_seguindo")
	jogador.direcao = Vector3.ZERO
	teclado(true)


func _editor_e_menu(_quem: Humano) -> void:
	await teclar(KEY_F1)
	await foto("7_lista_do_editor")
	await teclar(KEY_F1)
	await teclar(KEY_ESCAPE)
	await foto("8_menu")
	await teclar(KEY_ESCAPE)


## O leste inteiro, visto como no jogo, e o "Ir para..." do menu.
func _area_de_testes(_quem: Humano) -> void:
	relogio.hora = 11.0
	camera.livre = true
	camera._foco = Vector3(26, 0, -4)
	_aproximar(24.0)
	await quadros()
	await foto("28_area_de_testes")
	camera.livre = false
	await teclar(KEY_ESCAPE)
	menu._mostrar_placas()
	await foto("29_ir_para")
	await teclar(KEY_ESCAPE)


func _puxar(quem: Humano) -> void:
	quem.cabeca.definir_rotina("")
	pessoa(3).cabeca.definir_rotina("")
	await por(pessoa(3), Vector3(8, 0, -8))
	await por(quem, Vector3(-3, 0, 2.6))
	await por(jogador, Vector3(-3, 0, 1.8), quem.global_position)
	await teclar(KEY_E)
	teclado(false)
	await andar(jogador, Vector3.BACK, 3.0)
	jogador.direcao = Vector3.BACK
	await esperar(0.5)
	camera.centralizar(jogador)
	_aproximar(4.0)
	await quadros()
	await foto("26_puxar_andando")
	jogador.direcao = Vector3.ZERO
	await esperar(1.5)
	await foto("27_puxar_parados")
	_aproximar(7.0)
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
