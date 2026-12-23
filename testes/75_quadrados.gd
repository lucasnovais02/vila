extends "res://testes/base.gd"
## O mapa em quadrados: acrescentar um é uma linha na tabela e rodar o script, a emenda não atrapalha ninguém, e mudar um objeto só refaz os caminhos do quadrado dele.

## Ele gera e importa modelos: no "rodar.mjs tudo", não pode dividir a pasta deles com os outros.
const COPIA_PROPRIA := true
## Em T: um no meio, e vizinhos ao leste, ao oeste e ao sul. Os nomes são outros para não mexer nos arquivos do mapa de verdade.
const EM_T := [{"nome": "prova_meio", "x": 0, "z": 0}, {"nome": "prova_leste", "x": 1, "z": 0}, {"nome": "prova_oeste", "x": -1, "z": 0}, {"nome": "prova_sul", "x": 0, "z": 1}]
const GERADOR := "res://vila_modelos/ferramentas/gerar_modelos.mjs"
const VEZES := 3

var caminhos: Caminhos
var moca: Humano
var velho: Humano


func testar() -> void:
	var de_antes := FileAccess.get_file_as_string(Quadrados.ARQUIVO)
	await _preparar()
	var lado := Quadrados.lado
	conferir("um quadrado de 90 m", is_equal_approx(lado, 89.98) and Quadrados.casas() == [Vector2i.ZERO], lado)
	_limites_de_um()
	await _ate_a_parede("leste", Vector3(42, 0, 20), Vector3.RIGHT, 44.8)
	await _ate_a_parede("norte", Vector3(-20, 0, -42), Vector3.FORWARD, 44.8)
	var com_um := await _custo(Vector3(-20, 0, -30))

	_acrescentar(de_antes)
	await abrir()
	await _preparar()
	conferir("cada linha da tabela virou um quadrado", cena.get_node("Cenario/Chao").get_child_count() == 4 and cena.get_node("Cenario/Limites").get_child_count() == 4 + 10)
	_limites_em_t()
	await _ate_a_parede("leste do quadrado novo", Vector3(lado + 42, 0, 20), Vector3.RIGHT, lado + 44.8)
	await _ate_a_parede("sul do quadrado novo", Vector3(60, 0, 42), Vector3.BACK, 44.8)
	_emenda_do_chao()
	await _so_o_quadrado_dele()
	await _pessoa_atravessa()
	await _grupo_atravessa()
	await _na_emenda()
	print("MEDIDA refazer com 1 quadrado %.0f ms, com 4 %.0f ms" % [com_um, await _custo(Vector3(-20, 0, -30))])

	FileAccess.open(Quadrados.ARQUIVO, FileAccess.WRITE).store_string(de_antes)


func _preparar() -> void:
	caminhos = get_first_node_in_group(Caminhos.GRUPO)
	await esperar_caminhos()
	await _pronto()
	moca = pessoa(2)
	velho = pessoa(3)
	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
	teclado(false)


func _pronto() -> void:
	while caminhos.calculando() or not caminhos.sabe_do_grupo():
		OS.delay_msec(5)
		await physics_frame
	await esperar(0.2)


## O que o dono faria: as linhas na tabela, o script, e a Godot importar.
func _acrescentar(tabela: String) -> void:
	var nova: Dictionary = JSON.parse_string(tabela)
	nova.quadrados = EM_T
	FileAccess.open(Quadrados.ARQUIVO, FileAccess.WRITE).store_string(JSON.stringify(nova))
	conferir("o script faz os quadrados novos", OS.execute("node", [ProjectSettings.globalize_path(GERADOR)]) == 0)
	OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--import"])


# ---------- o limite

func _limites_de_um() -> void:
	conferir("o limite é o de sempre", Quadrados.dentro(Vector3(44, 0, -44)) and not Quadrados.dentro(Vector3(44.01, 0, 0)) and not Quadrados.dentro(Vector3(0, 0, -44.01)))
	conferir("quem passa do limite volta para ele", Quadrados.prender(Vector3(60, 0, -99)).is_equal_approx(Vector3(44, 0, -44)), Quadrados.prender(Vector3(60, 0, -99)))
	var juntos := editor._mira.levar_juntos([Vector3(40, 0, 0), Vector3(43, 0, 5)], Vector3(9, 0, 2))
	conferir("no editor, o grupo para na beira sem se desarrumar", absf(juntos[1].x - 44.0) < 0.01 and absf(juntos[0].x - 41.0) < 0.01 and absf(juntos[0].z - 2.0) < 0.01, juntos)


func _limites_em_t() -> void:
	var lado := Quadrados.lado
	conferir("na emenda não há limite", Quadrados.dentro(Vector3(lado / 2.0, 0, 0)) and Quadrados.dentro(Vector3(0, 0, lado / 2.0)))
	conferir("fora do T não é mapa", not Quadrados.dentro(Vector3(60, 0, 60)) and not Quadrados.dentro(Vector3(0, 0, -44.5)))
	conferir("nem encostado no canto de dentro dele", not Quadrados.dentro(Vector3(lado / 2.0 - 0.1, 0, lado / 2.0 - 0.1)) and Quadrados.dentro(Vector3(44, 0, 44)))
	for lugar: Vector3 in [Vector3(60, 0, 60), Vector3(300, 0, 0), Vector3(47, 0, 45.2), Vector3(0, 0, 500), Vector3(-90, 0, 80)]:
		var preso := Quadrados.prender(lugar)
		var perto := true
		for giro in 32: # nenhum lugar do mapa em volta está mais perto
			perto = perto and not Quadrados.dentro(lugar.move_toward(preso, 0.05) + Vector3.RIGHT.rotated(Vector3.UP, giro * TAU / 32.0) * (preso.distance_to(lugar) - 0.1))
		conferir("%s volta para o lugar mais perto do mapa" % lugar, Quadrados.dentro(preso) and perto, preso)
	conferir("o editor põe coisas no quadrado novo, até o limite dele", absf(editor._mira.encaixar(Vector3(500, 0, 3)).x - (lado + 44.0)) < 0.01, editor._mira.encaixar(Vector3(500, 0, 3)))
	var juntos := editor._mira.levar_juntos([Vector3(80, 0, 40), Vector3(30, 0, 40)], Vector3(0, 0, 30))
	conferir("e o grupo não sai do T", juntos.all(editor._mira.cabe_no_mapa) and absf(juntos[0].x - juntos[1].x - 50.0) < 0.01, juntos)


func _ate_a_parede(nome: String, de: Vector3, rumo: Vector3, onde: float) -> void:
	await por(jogador, de)
	await andar(jogador, rumo, 6.0)
	var chegou := jogador.global_position.dot(rumo)
	conferir("a parede do %s segura no lugar certo" % nome, chegou < onde and chegou > onde - 0.4, chegou)


# ---------- a emenda

func _emenda_do_chao() -> void:
	var meio := Quadrados.lado / 2.0
	var buracos := range(-40, 41).filter(func(z: int) -> bool:
		return [-0.02, 0.02].any(func(x: float) -> bool: return absf(_altura(Vector3(meio + x, 1, z + 0.02))) > 0.06))
	conferir("o chão continua do outro lado, sem buraco", buracos.is_empty(), buracos)
	conferir("e a estrada também", not _toque_na_praca("prova_leste", Vector3(meio + 1.0, 1, 0)).is_empty() and not _toque_na_praca("prova_meio", Vector3(meio - 1.0, 1, 0)).is_empty())


func _altura(de: Vector3) -> float:
	var toque := root.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, de + Vector3.DOWN * 1.04))
	return toque.position.y if not toque.is_empty() else -9.0


func _toque_na_praca(quadrado: String, de: Vector3) -> Dictionary:
	return Formas.toque(cena.get_node("Cenario/Chao/%s/raiz/praca" % quadrado) as MeshInstance3D, de, Vector3.DOWN)


func _pessoa_atravessa() -> void:
	await por(jogador, Vector3(40, 0, 24))
	for destino: Vector3 in [Vector3(50, 0, 26), Vector3(40, 0, 18), Vector3(38, 0, 50)]:
		var de := moca.global_position if destino.x != 50.0 else Vector3(40, 0, 20)
		if destino.x == 50.0:
			await por(moca, de)
		moca.cabeca.ir_ate(destino)
		var resultado: Cabeca.Resultado = await moca.cabeca.terminou
		conferir("a pessoa atravessa até %s" % destino, resultado == Cabeca.Resultado.FEZ and moca.global_position.distance_to(destino) < 0.6, moca.global_position)


func _grupo_atravessa() -> void:
	var grande := objeto("caixa_grande") as CargaPesada
	var destino := mundo.criar("lugar", Transform3D(Basis.IDENTITY, Vector3(51, 0, 36))) as Lugar
	mundo.adicionar(destino)
	var de := Vector3(39, 0, 34)
	var rota := caminhos.rota_larga(de, destino.global_position)
	var tamanho := 0.0
	for i in range(1, rota.size()):
		tamanho += rota[i].distance_to(rota[i - 1])
	conferir("o caminho largo passa reto pela emenda", rota.size() > 1 and tamanho < de.distance_to(destino.global_position) * 1.02, rota)
	await por_objeto(grande, de)
	await por(moca, de + Vector3(2, 0, 2))
	await por(velho, de + Vector3(-2, 0, 2))
	var ajudar := Rotina.criar("ajudar")
	Tabela.aplicar({"carga": grande}, ajudar)
	var levar := Rotina.criar("levar_pesada")
	Tabela.aplicar({"carga": grande, "quem_pediu": jogador, "para": destino, "paciencia": 25.0}, levar)
	moca.cabeca.obedecer(ajudar)
	velho.cabeca.obedecer(levar)
	await ate(grande.erguida, 30)
	await ate(func() -> bool: return not grande.erguida(), 60)
	conferir("o grupo leva a caixa grande para o outro quadrado", destino.contem(grande.global_position), grande.global_position)


## Uma parede bem em cima da emenda.
func _na_emenda() -> void:
	var meio := Quadrados.lado / 2.0
	var mapa := caminhos.get_world_3d().navigation_map
	var lados: Array[Vector3] = [Vector3(meio - 0.5, 0, -30), Vector3(meio + 0.5, 0, -30)]
	conferir("sem nada, os dois lados da emenda são de andar", lados.all(func(lugar: Vector3) -> bool: return _longe_do_caminho(mapa, lugar) < 0.1))
	var parede := _parede(Vector3(meio, 0.75, -30), Vector3(2, 1.5, 6))
	caminhos.refazer()
	conferir("objeto na emenda refaz os dois quadrados", _em_calculo() == [Vector2i.ZERO, Vector2i.RIGHT], _em_calculo())
	await _pronto()
	conferir("e bloqueia dos dois lados", lados.all(func(lugar: Vector3) -> bool: return _longe_do_caminho(mapa, lugar) > 0.5), lados.map(func(lugar: Vector3) -> Vector3: return NavigationServer3D.map_get_closest_point(mapa, lugar)))
	for largo: bool in [false, true]:
		var rota := caminhos.rota_larga(Vector3(40, 0, -30), Vector3(50, 0, -30)) if largo else NavigationServer3D.map_get_path(mapa, Vector3(40, 0, -30), Vector3(50, 0, -30), true)
		var volta: float = Array(rota).reduce(func(maior: float, ponto: Vector3) -> float: return maxf(maior, absf(ponto.z + 30.0)), 0.0)
		var folga := Caminhos.RAIO_DE_UM_GRUPO if largo else Caminhos.RAIO_DE_UMA_PESSOA
		conferir("%s dá a volta" % ("o grupo" if largo else "a pessoa"), volta > 3.0 + folga - 0.15 and volta < 3.0 + folga + 1.0, volta)
	await por(moca, Vector3(41, 0, -30))
	moca.cabeca.ir_ate(Vector3(49, 0, -30))
	await moca.cabeca.terminou
	conferir("e chega ao outro lado", moca.global_position.distance_to(Vector3(49, 0, -30)) < 0.6, moca.global_position)
	parede.free()
	await refazer_caminhos()
	conferir("sem a parede, volta a passar reto", _longe_do_caminho(mapa, lados[0]) < 0.1 and _longe_do_caminho(mapa, lados[1]) < 0.1)


func _longe_do_caminho(mapa: RID, lugar: Vector3) -> float:
	return (NavigationServer3D.map_get_closest_point(mapa, lugar) - lugar).slide(Vector3.UP).length()


func _parede(onde: Vector3, tamanho: Vector3) -> StaticBody3D:
	var corpo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = tamanho
	corpo.add_child(forma)
	corpo.position = onde
	mundo.add_child(corpo)
	return corpo


# ---------- o custo

func _em_calculo() -> Array:
	return caminhos._partes.keys().filter(func(casa: Vector2i) -> bool: return caminhos._partes[casa].em_calculo != null)


func _so_o_quadrado_dele() -> void:
	caminhos.refazer()
	conferir("sem nada mudar, nada é refeito", _em_calculo().is_empty(), _em_calculo())
	var pedra := mundo.criar("rocha_grande", Transform3D(Basis.IDENTITY, Vector3(-20, 0, -30)))
	for caso: Array in [["pôr", mundo.adicionar.bind(pedra), [Vector2i.ZERO]],
			["mudar de quadrado", mundo.mover.bind(pedra, Transform3D(Basis.IDENTITY, Vector3(90, 0, 10))), [Vector2i.ZERO, Vector2i.RIGHT]],
			["tirar", mundo.retirar.bind(pedra), [Vector2i.RIGHT]]]:
		caso[1].call()
		caminhos.refazer()
		conferir("%s um objeto refaz só o quadrado dele" % caso[0], _em_calculo() == caso[2], _em_calculo())
		await _pronto()
	pedra.free()
	moca.global_position += Vector3.RIGHT
	caminhos.refazer()
	conferir("quem anda não refaz nada", _em_calculo().is_empty(), _em_calculo())


## Milésimos de segundo até os dois mapas ficarem prontos, depois de mudar uma rocha de lugar. O menor, porque outros programas atrapalham.
func _custo(onde: Vector3) -> float:
	var pedra := mundo.criar("rocha_grande", Transform3D(Basis.IDENTITY, onde))
	mundo.adicionar(pedra)
	await refazer_caminhos()
	var menor := INF
	for i in VEZES:
		mundo.mover(pedra, Transform3D(Basis.IDENTITY, onde + Vector3.RIGHT * (i + 1)))
		var inicio := Time.get_ticks_usec()
		caminhos.refazer()
		while caminhos.calculando():
			OS.delay_msec(1)
			await process_frame
		menor = minf(menor, (Time.get_ticks_usec() - inicio) / 1000.0)
	mundo.retirar(pedra)
	pedra.free()
	await refazer_caminhos()
	return menor
