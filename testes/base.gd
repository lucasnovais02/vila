extends SceneTree
## O que todos os testes usam. Cada teste estende este script e escreve "testar".

const CENA := "res://cenas/principal.tscn"

var cena: Node
var mundo: Mundo
var camera: CameraIsometrica
var controle: ControleJogador
var editor: ModoEditor
var menu: MenuPausa
var jogador: Humano
var progresso: Progresso
var relogio: Relogio

var _conferencias := 0


func _initialize() -> void:
	_rodar()


func testar() -> void:
	pass


func _rodar() -> void:
	root.size = Vector2i(1600, 900)
	if ProjectSettings.get_setting("application/config/name") == "Vila": # o progresso do dono mora na pasta com este nome
		push_error("Teste só roda em cópia: node testes/rodar.mjs")
		quit(1)
		return
	for arquivo in DirAccess.get_files_at("user://"):
		if arquivo.begins_with("progresso") or arquivo.begins_with("opcoes"):
			DirAccess.remove_absolute("user://" + arquivo)
	await abrir()
	await testar()
	print("FIM ", _conferencias)
	quit()


## Abre o jogo do zero, como um F5.
func abrir() -> void:
	change_scene_to_file(CENA)
	await _pegar_a_cena()


## Espera o jogo, aberto aqui ou pela tela inicial, e guarda as peças dele.
func _pegar_a_cena() -> void:
	await process_frame
	await process_frame
	cena = current_scene
	mundo = cena.get_node("Mundo")
	camera = cena.get_node("Camera")
	controle = cena.get_node("ControleJogador")
	editor = cena.get_node("ModoEditor")
	menu = cena.get_node("MenuPausa")
	progresso = cena.get_node("Progresso")
	relogio = cena.get_node("Relogio")
	jogador = mundo.jogador
	await esperar(0.5)


func conferir(nome: String, certo: bool, detalhe: Variant = "") -> void:
	_conferencias += 1
	print("ok    " if certo else "FALHA ", nome, "  ", detalhe)


func esperar(segundos: float) -> void:
	for i in ceili(segundos * Engine.physics_ticks_per_second):
		await physics_frame


func quadros(quantos := 2) -> void:
	for i in quantos:
		await process_frame


## O mapa de caminhos é calculado em tempo real, e o teste roda acelerado.
func esperar_caminhos() -> bool:
	var inicio := Time.get_ticks_msec()
	var mapa := jogador.cabeca.pernas.caminho.get_navigation_map()
	while NavigationServer3D.map_get_path(mapa, Vector3(0, 0, 3), Vector3(20, 0, 20), true).is_empty():
		if Time.get_ticks_msec() - inicio > 20000:
			return false
		await physics_frame
	return true


## Refaz o que mudou nos caminhos e espera os dois mapas, o normal e o largo.
func refazer_caminhos() -> Caminhos:
	var caminhos := get_first_node_in_group(Caminhos.GRUPO) as Caminhos
	caminhos.refazer()
	var inicio := Time.get_ticks_msec()
	while caminhos.calculando() and Time.get_ticks_msec() - inicio < 20000:
		OS.delay_msec(5)
		await physics_frame
	await esperar(0.2)
	return caminhos


## O miolo de um objeto, de ponta a ponta, visto por ele: ao longo do cabo, se é comprido, ou de cima a baixo pelo meio, como o balde.
func miolo(item: Carregavel) -> Array[Vector3]:
	var caixa := Formas.caixa(item)
	var eixo := caixa.size.max_axis_index()
	var meio := caixa.get_center()
	var de_mao := item as ObjetoDeMao
	if de_mao != null and absf(de_mao.cabo.transform.basis.y.normalized()[eixo]) > 0.9:
		meio = de_mao.cabo.position
	var pontas: Array[Vector3] = [meio, meio]
	pontas[0][eixo] = caixa.position[eixo]
	pontas[1][eixo] = caixa.end[eixo]
	return pontas


# ---------- fatias

## Os itens da lista que cabem a esta Godot. Um teste demorado com "const FATIAS := 3" roda em três ao mesmo tempo, no "rodar.mjs tudo". Rodado sozinho, faz todos.
func da_fatia(lista: Array) -> Array:
	var fatia := _fatia()
	return range(fatia.x, lista.size(), fatia.y).map(func(i: int) -> Variant: return lista[i])


## O que não se divide é conferido só por uma das fatias.
func primeira_fatia() -> bool:
	return _fatia().x == 0


## Qual é esta, a partir de zero, e quantas são. Vem do rodar.mjs como "fatia=1/3".
func _fatia() -> Vector2i:
	for pedido in OS.get_cmdline_user_args():
		if pedido.begins_with("fatia="):
			var partes := pedido.trim_prefix("fatia=").split("/")
			return Vector2i(int(partes[0]) - 1, int(partes[1]))
	return Vector2i(0, 1)


# ---------- teclado e mouse

func segurar(tecla: Key, apertada := true) -> void:
	var evento := InputEventKey.new()
	evento.keycode = tecla
	evento.physical_keycode = tecla
	evento.pressed = apertada
	Input.parse_input_event(evento)
	await quadros()


func soltar(tecla: Key) -> void:
	await segurar(tecla, false)


func teclar(tecla: Key, com_ctrl := false) -> void:
	for apertada: bool in [true, false]:
		var evento := InputEventKey.new()
		evento.keycode = tecla
		evento.physical_keycode = tecla
		evento.ctrl_pressed = com_ctrl
		evento.pressed = apertada
		Input.parse_input_event(evento)
		await quadros()
	await esperar(0.05)


func mover_mouse(ponto: Vector2) -> void:
	var evento := InputEventMouseMotion.new()
	evento.position = root.get_final_transform() * ponto
	evento.global_position = evento.position
	Input.parse_input_event(evento)
	await quadros()


func botao_do_mouse(ponto: Vector2, apertado: bool, botao := MOUSE_BUTTON_LEFT) -> void:
	var evento := InputEventMouseButton.new()
	evento.button_index = botao
	evento.pressed = apertado
	evento.position = root.get_final_transform() * ponto
	evento.global_position = evento.position
	Input.parse_input_event(evento)
	await quadros()


func clicar(ponto: Vector2) -> void:
	await mover_mouse(ponto)
	await botao_do_mouse(ponto, true)
	await botao_do_mouse(ponto, false)


func clicar_no_mundo(ponto: Vector3) -> void:
	await clicar(camera.unproject_position(ponto))


func arrastar(de: Vector3, para: Vector3) -> void:
	var a := camera.unproject_position(de)
	var b := camera.unproject_position(para)
	await mover_mouse(a)
	await botao_do_mouse(a, true)
	for i in 10:
		await mover_mouse(a.lerp(b, (i + 1) / 10.0))
	await botao_do_mouse(b, false)
	await esperar(0.05)


# ---------- relatos

## Tira do mapa todas as pessoas, menos uma, e o que está perto do lugar.
func esvaziar(centro: Vector3, menos: Humano = null) -> void:
	for item: Node3D in mundo.itens.duplicate():
		if item != menos and (item is Humano or not item.is_inside_tree() or item.global_position.distance_to(centro) < Gravador.PERTO * 1.5):
			if item.get_parent() == mundo:
				mundo.retirar(item)
			else:
				mundo.itens.erase(item) # estava nas mãos de alguém
			item.queue_free()


## Tira o que está perto no mapa de hoje e põe o que havia no relato, no instante pedido. Devolve id → item.
func repor(dados: Dictionary, momento: Dictionary) -> Dictionary:
	Pessoas.npcs.merge(dados.npcs, true)
	var centro := Gravador.lugar(momento.pessoas.values()[0].onde).origin
	esvaziar(centro)
	var postos := {}
	for id: String in dados.tipos:
		var item := mundo.criar(dados.tipos[id], Gravador.lugar(momento.objetos[id]) if momento.objetos.has(id) else Transform3D.IDENTITY)
		if item != null:
			mundo.adicionar(item)
			postos[id] = item
	return postos


## O quanto o joelho dobra para trás, em metros. Negativo é para a frente, o certo. "frente" é a do quadril. Com a perna esticada para a frente, não dá para saber, e vale zero.
static func joelho_ao_contrario(coxa: Vector3, joelho: Vector3, pe: Vector3, frente: Vector3) -> float:
	var eixo := (pe - coxa).normalized()
	var para := frente.slide(eixo)
	return 0.0 if para.length() < 0.5 else -(joelho - coxa).slide(eixo).dot(para.normalized())


## Para onde o quadril aponta, no mundo.
static func frente_do_quadril(esqueleto: Skeleton3D) -> Vector3:
	var quadril := esqueleto.find_bone("Hips")
	return (esqueleto.global_basis * esqueleto.get_bone_global_pose(quadril).basis * esqueleto.get_bone_global_rest(quadril).basis.inverse() * Vector3.BACK).normalized()


# ---------- coisas do mapa

## O objeto deste tipo no mapa. "qual" escolhe entre vários iguais.
func objeto(tipo: String, qual := 0) -> Node3D:
	return mundo.itens.filter(func(item: Node3D) -> bool: return mundo.tipo_de(item) == tipo)[qual]


func pessoa(qual: int) -> Humano:
	return mundo.itens.filter(func(item: Node3D) -> bool: return item is Humano)[qual - 1]


func por(quem: Humano, lugar: Vector3, olhando: Variant = null) -> void:
	quem.global_position = lugar + Vector3.UP * 0.03
	quem.ao_ser_posicionado()
	quem.reset_physics_interpolation()
	if olhando != null:
		quem.olhar_para(olhando)
	await esperar(0.7)


func por_objeto(qual: Node3D, lugar: Vector3) -> void:
	qual.global_transform = Transform3D(Basis.IDENTITY, lugar + Vector3.UP * 0.05)
	qual.reset_physics_interpolation()
	await esperar(0.4)


func lugar(nome: String) -> Lugar:
	for achado: Lugar in get_nodes_in_group(Lugar.GRUPO):
		if achado.nome == nome:
			return achado
	return null


func mandar_seguir(quem: Humano) -> void:
	var rotina := Rotina.criar("seguir")
	rotina.lider = jogador
	quem.cabeca.obedecer(rotina)


func ordem_de_levar(de: String, para: String) -> Rotina:
	var ordem := Rotina.criar("levar")
	ordem.de = lugar(de)
	ordem.para = lugar(para)
	return ordem


## Espera a condição valer, ou o tempo acabar.
func ate(condicao: Callable, segundos: float) -> void:
	for i in int(segundos * Engine.physics_ticks_per_second):
		if condicao.call():
			return
		await physics_frame


func opcoes_da_roda() -> Array:
	return (controle.get_node("%Roda") as Roda)._opcoes.map(func(opcao: Opcao) -> String: return opcao.nome)


func mirar_na_roda(opcao: String) -> void:
	var nomes := opcoes_da_roda()
	var evento := InputEventMouseMotion.new()
	evento.relative = Vector2.from_angle(nomes.find(opcao) * TAU / nomes.size() - PI / 2.0) * 120.0
	Input.parse_input_event(evento)
	await quadros()


## Anda em linha reta, sem teclado.
func andar(quem: Humano, direcao: Vector3, segundos: float, correndo := false) -> void:
	quem.direcao = direcao.normalized()
	quem.correndo = correndo
	await esperar(segundos)
	quem.direcao = Vector3.ZERO
	quem.correndo = false


func rapidez(quem: Humano) -> float:
	return Vector2(quem.velocity.x, quem.velocity.z).length()


func animacao(quem: Humano) -> String:
	return quem.aparencia.animacoes.current_animation


## Liga ou desliga o teclado, para o teste mandar no jogador.
func teclado(ligado: bool) -> void:
	controle.process_mode = Node.PROCESS_MODE_INHERIT if ligado else Node.PROCESS_MODE_DISABLED


func foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var imagem := root.get_texture().get_image()
	imagem.save_png(OS.get_cmdline_user_args()[0].path_join(nome + ".png"))
	print("MEDIDA  %-24s brilho %d" % [nome, _brilho(imagem)])


## Média de 0 a 255, olhando um ponto a cada 16.
func _brilho(imagem: Image) -> float:
	var soma := 0.0
	var pontos := 0
	for x in range(0, imagem.get_width(), 16):
		for y in range(0, imagem.get_height(), 16):
			soma += imagem.get_pixel(x, y).get_luminance()
			pontos += 1
	return soma / pontos * 255.0


## m/s que anda o pé mais parado entre os que tocam o chão, na média de dois segundos.
func escorregar(quem: Humano) -> float:
	var esqueleto := quem.aparencia.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var pes: Array[int] = [esqueleto.find_bone("Toe.L"), esqueleto.find_bone("Toe.R")]
	var antes: Array[Vector3] = []
	for pe in pes:
		antes.append(esqueleto.global_transform * esqueleto.get_bone_global_pose(pe).origin)
	var soma := 0.0
	var vezes := 0
	for q in 120:
		await physics_frame
		var menor := INF
		for i in pes.size():
			var agora := esqueleto.global_transform * esqueleto.get_bone_global_pose(pes[i]).origin
			if agora.y - quem.global_position.y < 0.05:
				menor = minf(menor, Vector2(agora.x - antes[i].x, agora.z - antes[i].z).length() * Engine.physics_ticks_per_second)
			antes[i] = agora
		if menor < INF:
			soma += menor
			vezes += 1
	return soma / maxi(vezes, 1)
