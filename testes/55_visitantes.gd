extends "res://testes/base.gd"
## Os personagens prontos de outros autores, em visitantes/: entram no mapa como qualquer item, obedecem às teclas quando se troca para eles com o 8, e não mexem no jogador do mapa.

const CHAO := Vector3(-20, 0, 20)
## O chão de cubos tem sulcos, e o corpo assenta neles.
const SULCO := 0.06


func testar() -> void:
	var tabela: Dictionary = Tabela.ler(Visitante.TABELA).visitantes
	var no_mapa: Array = Tabela.ler("res://dados_do_jogo/mundo.json").objetos.map(func(item: Dictionary) -> String: return item.tipo)
	conferir("todos da tabela estão no mapa do jogo", tabela.keys().all(func(tipo: String) -> bool: return tipo in no_mapa))
	for tipo: String in tabela:
		mundo.adicionar(mundo.criar(tipo, Transform3D(Basis.IDENTITY, CHAO + Vector3.LEFT * 2.0 * (get_nodes_in_group(Visitante.GRUPO).size() + 1))))
	await quadros(3)
	Teclas.de_fabrica() # o jogo recarrega as teclas depois que todos nasceram
	var fila := get_nodes_in_group(Visitante.GRUPO)
	var dono := jogador
	await _apertar_8()
	conferir("o 8 começa pelas nossas pessoas", mundo.jogador != dono and controle.humano == mundo.jogador)
	var pessoas := mundo.itens.filter(func(item: Node3D) -> bool: return item is Humano)
	mundo.definir_jogador(pessoas.back())
	for visitante: CharacterBody3D in fila:
		await _apertar_8()
		conferir("%s: depois da última pessoa vêm eles, em ordem" % visitante.tipo(), camera.alvo == visitante and controle.humano == null, camera.alvo)
		conferir("%s: o jogador do mapa continua o mesmo" % visitante.tipo(), mundo.jogador == pessoas.back())
		await _jogar(visitante)
		mundo.mostrar_em(visitante, visitante.global_transform.translated(Vector3.LEFT * 2.5 * (fila.find(visitante) + 1)))
	await _apertar_8()
	conferir("depois do último, volta à primeira pessoa", controle.humano == pessoas[0] and camera.alvo == pessoas[0])
	var parado: Vector3 = fila.back().global_position
	await _segurar(["andar_baixo"], 0.5)
	conferir("o visitante largado não anda mais", fila.back().global_position.distance_to(parado) < 0.02)
	await _pelo_editor(fila[1])
	await _os_do_kirbycope(fila[5])
	for visitante: Node in fila:
		if visitante is Visitante:
			conferir("%s: todo movimento da tabela existe" % visitante.tipo(), _movimentos(visitante._acoes).all(func(nome: String) -> bool: return visitante._animacoes.has_animation(nome)))


func _jogar(quem: CharacterBody3D) -> void:
	mundo.mostrar_em(quem, Transform3D(Basis.IDENTITY, CHAO))
	quem.velocity = Vector3.ZERO
	await esperar(0.5)
	conferir("%s: parado, fica no lugar e no chão" % quem.tipo(), quem.global_position.distance_to(CHAO) < SULCO and quem.is_on_floor(), [quem.global_position, quem.velocity])
	var andou := await _segurar(["andar_baixo"], 1.0)
	var correu := await _segurar(["andar_baixo", "correr"], 1.0)
	var esqueleto: Skeleton3D = quem.find_children("*", "Skeleton3D", true, false)[0]
	var vestem := quem.find_children("*", "MeshInstance3D", true, false).filter(func(malha: MeshInstance3D) -> bool: return malha.skin != null)
	conferir("%s: a pele segue os ossos" % quem.tipo(), vestem.size() > 0 and vestem.all(func(malha: MeshInstance3D) -> bool: return malha.get_node_or_null(malha.skeleton) is Skeleton3D))
	var antes := _pose(esqueleto)
	await esperar(0.2)
	conferir("%s: os ossos se mexem" % quem.tipo(), antes != _pose(esqueleto))
	print("MEDIDA %s: andando %.2f m/s, correndo %.2f m/s" % [quem.tipo(), andou, correu])
	conferir("%s: anda, e corre bem mais depressa" % quem.tipo(), andou > 0.7 and correu > andou * 1.7, [andou, correu])
	var corpo: Node3D = quem.get_node_or_null("Hero") if quem.has_node("Hero") else quem # a Scarlet só vira o modelo
	var frente := corpo.global_basis.z.dot(camera.global_basis.z.slide(Vector3.UP).normalized())
	conferir("%s: vira a frente para onde anda" % quem.tipo(), frente > 0.99, frente)
	Input.action_press("pular")
	_mandar("pular")
	var alto := 0.0
	for i in 90:
		await physics_frame
		alto = maxf(alto, quem.global_position.y)
	Input.action_release("pular")
	print("MEDIDA %s: pula %.2f m" % [quem.tipo(), alto])
	conferir("%s: pula e volta ao chão" % quem.tipo(), alto > 0.7 and quem.is_on_floor(), alto)
	for acao: String in ["golpe", "agachar"]:
		await esperar(1.0)
		mundo.mostrar_em(quem, Transform3D(Basis.IDENTITY, CHAO))
		_mandar(acao)
		await esperar(2.0)
		conferir("%s: %s termina, e ele volta a obedecer" % [quem.tipo(), acao], await _segurar(["andar_baixo"], 0.6) > 0.5, quem.global_position)


## Agachar é segurar, e o G passa os movimentos da vitrine um a um.
func _os_do_kirbycope(quem: Visitante) -> void:
	mundo.mostrar_em(quem, Transform3D(Basis.IDENTITY, CHAO))
	quem.assumir(camera)
	camera.alvo = quem
	var agachado := await _segurar(["agachar", "andar_baixo"], 0.8)
	conferir("npc_z06: agachado, anda mais devagar", agachado > 0.5 and quem._animacoes.current_animation == "Idle", agachado)
	var lista: Array = quem._acoes.vitrine
	for nome: String in lista.slice(0, 2):
		_mandar("acenar")
		await quadros(4)
		conferir("npc_z06: o G mostra %s" % nome, quem._animacoes.current_animation == nome, quem._animacoes.current_animation)
	await _segurar(["andar_baixo"], 0.2)
	conferir("npc_z06: andar sai da vitrine", quem._unica == "", quem._unica)
	quem.largar()


## Os nomes de animação de qualquer parte da tabela.
func _movimentos(parte: Variant) -> Array:
	if parte is String:
		return [parte]
	if not (parte is Dictionary or parte is Array):
		return []
	return (parte.values() if parte is Dictionary else parte).reduce(func(todos: Array, uma: Variant) -> Array: return todos + _movimentos(uma), [])


func _pose(esqueleto: Skeleton3D) -> Array:
	return range(esqueleto.get_bone_count()).map(func(osso: int) -> Quaternion: return esqueleto.get_bone_pose_rotation(osso))


## Devolve a rapidez no fim.
func _segurar(teclas: Array[String], segundos: float) -> float:
	for tecla in teclas:
		Input.action_press(tecla)
	await esperar(segundos)
	var antes: Vector3 = camera.alvo.global_position
	await esperar(0.5)
	var rapidez: float = antes.distance_to(camera.alvo.global_position) / 0.5
	for tecla in teclas:
		Input.action_release(tecla)
	await esperar(0.5)
	return rapidez


func _mandar(acao: String) -> void:
	var evento := InputEventAction.new()
	evento.action = acao
	evento.pressed = true
	Input.parse_input_event(evento)
	await quadros(3)
	evento = evento.duplicate()
	evento.pressed = false
	Input.parse_input_event(evento)


func _apertar_8() -> void:
	var tecla := InputEventKey.new()
	tecla.keycode = KEY_8
	tecla.pressed = true
	Input.parse_input_event(tecla)
	await quadros(3)


## No Modo Editor, o 8 vai para o visitante selecionado.
func _pelo_editor(quem: CharacterBody3D) -> void:
	editor._alternar()
	editor._selecionar(quem)
	await _apertar_8()
	editor._alternar()
	conferir("pelo Modo Editor, joga com o visitante selecionado", camera.alvo == quem and controle.humano == null, camera.alvo)
	mundo.definir_jogador(jogador)
	conferir("e uma pessoa nossa retoma o teclado", controle.humano == jogador and camera.alvo == jogador)
