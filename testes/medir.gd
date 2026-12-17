extends "res://testes/base.gd"
## Mede quanto o jogo pesa com muita gente passeando. Rodar: node testes/rodar.mjs medir


func testar() -> void:
	await esperar_caminhos()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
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


func _medir(nome: String) -> void:
	var fisica := 0.0
	var inicio := Time.get_ticks_usec()
	for i in 300:
		await process_frame
		fisica += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	print("MEDIDA  %-26s quadro %.2f ms, física %.2f ms" % [nome, (Time.get_ticks_usec() - inicio) / 300000.0, fisica / 300.0])
