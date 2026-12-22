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
