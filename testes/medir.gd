extends "res://testes/base.gd"
## Mede quanto o jogo pesa com muita gente passeando. Rodar: node testes/rodar.mjs medir
## Com "pecas" (node testes/rodar.mjs medir pecas): 100 pessoas iguais com 2 peças, com 5 e com as 5 juntadas em uma malha. Tarefa 64.
## Com "regua": 20, 50 e 100 do corpo atual, paradas, com objeto na mão e andando, todas na tela, e andando fora dela. Tarefas 133 e 55.
## Com "leves": 100 pessoas com e sem o passo leve (Passo.andar_leve), em blocos alternados. Serve com o computador ocupado.
## Com "corpos" e dois nomes (medir corpos homem_p12 homem_p13): 100 pessoas de um e de outro, no mesmo lugar, duas vezes cada, para comparar o peso. Com o nome de um NPC (medir corpos npc60 npc61), são 100 dele, com tudo o que ele sabe. Com "npc60:80", são 80.

const PECAS_2 := {"cabeca": "careca_mulher", "corpo": "mulher_p2"}
const PECAS_5 := {"cabeca": "careca_mulher", "corpo": "mulher_p2", "cabelo": "coque", "calca": "calca_larga", "pes": "pes_rodin"}
const QUANTAS := 100
## A régua: o corpo atual, meio homem e meio mulher, em uma praça que cabe inteira no zoom longe.
const ATUAIS := [{"molde": "homem"}, {"molde": "feminino", "pecas": {"cabeca": "careca_mulher", "corpo": "mulher_p5"}}]
const TURMAS := [20, 50, 100]
const FERRAMENTAS := ["graveto", "caneca", "enxada", "espada"]
const MEIO := Vector3(-20, 0, 20)
const ENTRE := 1.4
## Para onde a câmera vai, para ninguém aparecer.
const FORA := Vector3(500, 0, 500)


func testar() -> void:
	await esperar_caminhos()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if "pecas" in OS.get_cmdline_user_args():
		await _medir_pecas()
		return
	if "regua" in OS.get_cmdline_user_args():
		await _medir_regua()
		return
	if "corpos" in OS.get_cmdline_user_args():
		await _medir_corpos(OS.get_cmdline_user_args().slice(OS.get_cmdline_user_args().find("corpos") + 1))
		return
	if "leves" in OS.get_cmdline_user_args():
		await _medir_leves()
		return
	await _medir("só as pessoas do mapa")
	for quantas: int in [50, 100]:
		while mundo.itens.filter(func(item: Node3D) -> bool: return item is Humano).size() < quantas:
			var lugar := Vector3(randf_range(-25, 25), 0.05, randf_range(-25, 25))
			mundo.adicionar(mundo.criar(Pessoas.nova({"molde": Pessoas.moldes.keys().pick_random()}), Transform3D(Basis.IDENTITY, lugar)))
		await esperar(12.0)
		await _medir("%d pessoas passeando" % quantas)
	camera.size = 16.0
	camera._zoom_alvo = 16.0
	await esperar(0.5)
	await _medir("100 pessoas, zoom longe")


## Só a turma existe: quem já estava no mapa sai antes.
func _medir_regua() -> void:
	esvaziar(MEIO, jogador)
	await por(jogador, MEIO)
	camera.size = 16.0
	camera._zoom_alvo = 16.0
	await esperar(1.0)
	await _medir("ninguém")
	var gente: Array[Humano] = []
	for quantas: int in TURMAS:
		while gente.size() < quantas:
			var pessoa := mundo.criar(Pessoas.nova(ATUAIS[gente.size() % 2]), Transform3D(Basis.IDENTITY, _vaga(gente.size()))) as Humano
			mundo.adicionar(pessoa)
			gente.append(pessoa)
		for pessoa in gente:
			pessoa.cabeca.definir_rotina("")
			await por(pessoa, _vaga(gente.find(pessoa)))
		await esperar(2.0)
		await _medir("%d paradas" % quantas)
		for i in gente.size():
			var item := mundo.criar(FERRAMENTAS[i % FERRAMENTAS.size()], gente[i].global_transform) as Carregavel
			mundo.adicionar(item)
			gente[i].carregador.pegar(item, true)
		await esperar(2.0)
		await _medir("%d paradas, objeto na mão" % quantas)
		for pessoa in gente:
			pessoa.cabeca.definir_rotina("passear")
		await esperar(8.0)
		await _medir("%d andando, objeto na mão" % quantas)
		camera.alvo = null
		camera._foco = FORA
		await esperar(3.0)
		await _medir("%d andando, fora da tela" % quantas)
		camera.seguir(jogador)
		for pessoa in gente:
			var item := pessoa.carregador.entregar()
			mundo.itens.erase(item) # estava nas mãos
			item.queue_free()


func _medir_corpos(corpos: PackedStringArray) -> void:
	esvaziar(MEIO, jogador)
	await por(jogador, MEIO)
	camera.size = 16.0
	camera._zoom_alvo = 16.0
	for pedido: String in corpos + corpos:
		var corpo := pedido.get_slice(":", 0)
		var quantas := int(pedido.get_slice(":", 1)) if ":" in pedido else QUANTAS
		var gente: Array[Humano] = []
		for i in quantas:
			var tipo := corpo if corpo.begins_with("npc") else Pessoas.nova({"molde": "homem", "pecas": {"cabeca": "careca_homem_2", "corpo": corpo}})
			var pessoa := mundo.criar(tipo, Transform3D(Basis.IDENTITY, _vaga(i))) as Humano
			mundo.adicionar(pessoa)
			pessoa.cabeca.definir_rotina("passear")
			gente.append(pessoa)
		await esperar(6.0)
		await _medir("%d de %s, andando" % [quantas, corpo])
		for pessoa in gente:
			mundo.retirar(pessoa)
			pessoa.queue_free()
		await esperar(1.0)


## Em blocos alternados, para valer mesmo com o computador ocupado: a mediana do quadro, à vista e fora da tela.
func _medir_leves() -> void:
	esvaziar(MEIO, jogador)
	await por(jogador, MEIO)
	Pausa.ligada = true
	camera.size = 16.0
	camera._zoom_alvo = 16.0
	camera.alvo = null
	for i in QUANTAS:
		var pessoa := mundo.criar("npc60", Transform3D(Basis.IDENTITY, _vaga(i))) as Humano
		mundo.adicionar(pessoa)
		pessoa.cabeca.definir_rotina("passear")
	await esperar(5.0)
	for lugar: Vector3 in [MEIO, FORA]:
		var tempos := {false: [], true: []}
		for bloco in 16:
			Pausa.passo_leve = bloco % 2 == 1
			camera._foco = lugar
			await esperar(0.5)
			for i in 45:
				var antes := Time.get_ticks_usec()
				await process_frame
				tempos[Pausa.passo_leve].append((Time.get_ticks_usec() - antes) / 1000.0)
		for com: bool in tempos:
			tempos[com].sort()
		print("MEDIDA  %d %s: passo inteiro %.2f ms, com o leve %.2f ms" % [QUANTAS, "à vista" if lugar == MEIO else "fora da tela", tempos[false][tempos[false].size() / 2], tempos[true][tempos[true].size() / 2]])


## Em espiral de quadrados, do meio para fora.
func _vaga(qual: int) -> Vector3:
	var lado := ceili(sqrt(float(TURMAS.back())))
	return MEIO + Vector3(qual % lado - lado / 2.0, 0, qual / lado - lado / 2.0) * ENTRE


func _medir_pecas() -> void:
	var perto := camera.size
	await _medir("só as pessoas do mapa")
	for caso: Array in [["com 2 peças", PECAS_2, false], ["com 5 peças", PECAS_5, false], ["com 5 juntadas", PECAS_5, true]]:
		var tipo := Pessoas.nova({"molde": "feminino", "pecas": caso[1]})
		var gente: Array[Node3D] = []
		seed(1)
		for i in QUANTAS:
			var pessoa := mundo.criar(tipo, Transform3D(Basis.IDENTITY, Vector3(randf_range(-25, 25), 0.05, randf_range(-25, 25))))
			mundo.adicionar(pessoa)
			gente.append(pessoa)
		if caso[2]:
			for pessoa in gente:
				_juntar(pessoa)
		await esperar(12.0)
		await _medir("%d %s" % [QUANTAS, caso[0]])
		camera.size = 16.0
		camera._zoom_alvo = 16.0
		await esperar(0.5)
		await _medir("%d %s, longe" % [QUANTAS, caso[0]])
		camera.size = perto
		camera._zoom_alvo = perto
		for pessoa in gente:
			mundo.retirar(pessoa)
			pessoa.queue_free()
		await esperar(1.0)


## Junta as malhas com pele de uma pessoa em uma só, com uma superfície por peça.
## Cada peça leva as próprias ligações com os ossos, então nada muda na tela: só o número de malhas.
## As versões simplificadas para longe (LOD) são refeitas, como a importação faz com as peças soltas.
func _juntar(pessoa: Node3D) -> void:
	var malhas := pessoa.find_children("*", "MeshInstance3D", true, false).filter(func(m: MeshInstance3D) -> bool: return m.skin != null and m.mesh != null and m.is_visible_in_tree())
	if malhas.size() < 2:
		return
	var nova := ImporterMesh.new()
	var pele := Skin.new()
	for m: MeshInstance3D in malhas:
		var antes := pele.get_bind_count()
		for b in m.skin.get_bind_count():
			pele.add_named_bind(m.skin.get_bind_name(b), m.skin.get_bind_pose(b))
		for s in m.mesh.get_surface_count():
			var dados := m.mesh.surface_get_arrays(s)
			var ossos: PackedInt32Array = dados[Mesh.ARRAY_BONES]
			for k in ossos.size():
				ossos[k] += antes
			dados[Mesh.ARRAY_BONES] = ossos
			nova.add_surface(Mesh.PRIMITIVE_TRIANGLES, dados, [], {}, m.get_active_material(s), "", m.mesh.surface_get_format(s) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
	var primeira: MeshInstance3D = malhas[0]
	var juntada := MeshInstance3D.new()
	nova.generate_lods(25.0, 60.0, [])
	juntada.mesh = nova.get_mesh()
	juntada.skin = pele
	primeira.get_parent().add_child(juntada)
	juntada.transform = primeira.transform
	juntada.skeleton = primeira.skeleton
	for m: MeshInstance3D in malhas:
		m.skin = null
		m.mesh = null


func _medir(nome: String) -> void:
	var fisica := 0.0
	var desenhos := 0.0
	var inicio := Time.get_ticks_usec()
	var antes := inicio
	var pior := 0
	var passos := Engine.get_physics_frames()
	for i in 300:
		await process_frame
		pior = maxi(pior, Time.get_ticks_usec() - antes)
		antes = Time.get_ticks_usec()
		fisica += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		desenhos += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	print("MEDIDA  %-26s quadro %.2f ms, pior %.2f ms, física %.2f ms, %.2f passos da física por quadro, %d desenhos" % [nome, (Time.get_ticks_usec() - inicio) / 300000.0, pior / 1000.0, fisica / 300.0, (Engine.get_physics_frames() - passos) / 300.0, desenhos / 300.0])
