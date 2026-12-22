extends "res://testes/base.gd"
## Mede quanto o jogo pesa com muita gente passeando. Rodar: node testes/rodar.mjs medir
## Com "pecas" (node testes/rodar.mjs medir pecas): 100 pessoas iguais com 2 peças, com 5 e com as 5 juntadas em uma malha. Tarefa 64.

const PECAS_2 := {"cabeca": "careca_mulher", "corpo": "mulher_p2"}
const PECAS_5 := {"cabeca": "careca_mulher", "corpo": "mulher_p2", "cabelo": "coque", "calca": "calca_larga", "pes": "pes_rodin"}
const QUANTAS := 100


func testar() -> void:
	await esperar_caminhos()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if "pecas" in OS.get_cmdline_user_args():
		await _medir_pecas()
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
	for i in 300:
		await process_frame
		fisica += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		desenhos += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	print("MEDIDA  %-26s quadro %.2f ms, física %.2f ms, %d desenhos" % [nome, (Time.get_ticks_usec() - inicio) / 300000.0, fisica / 300.0, desenhos / 300.0])
