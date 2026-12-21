extends SceneTree
## Diminui os triângulos da primeira malha de um .glb, sem mexer nos pontos. Chamado pelo arrumar_malha.mjs.
## Uso: -- entrada saida quantos. A saída é a lista de índices, com quatro bytes cada. Fica a versão mais próxima do pedido.


func _initialize() -> void:
	var pedido := OS.get_cmdline_user_args()
	var documento := GLTFDocument.new()
	var lido := GLTFState.new()
	documento.append_from_file(pedido[0], lido)
	var malha := (lido.meshes[0] as GLTFMesh).mesh
	var melhor: PackedInt32Array = malha.get_surface_arrays(0)[Mesh.ARRAY_INDEX]
	malha.generate_lods(25.0, 60.0, [])
	var quantos := int(pedido[2]) * 3
	for i in malha.get_surface_lod_count(0):
		var menor := malha.get_surface_lod_indices(0, i)
		if absi(menor.size() - quantos) < absi(melhor.size() - quantos):
			melhor = menor
	# a Godot lista os cantos no sentido contrário do arquivo. Sem desfazer isso, a pessoa sai do avesso
	for i in range(0, melhor.size(), 3):
		var canto := melhor[i + 1]
		melhor[i + 1] = melhor[i + 2]
		melhor[i + 2] = canto
	FileAccess.open(pedido[1], FileAccess.WRITE).store_buffer(melhor.to_byte_array())
	quit()
