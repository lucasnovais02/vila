extends SceneTree
## Converte um .fbx em .glb, que é o que os scripts daqui leem. Chamado pelo mixamo.mjs. Uso: -- entrada.fbx saida.glb


func _initialize() -> void:
	var arquivos := OS.get_cmdline_user_args()
	var fbx := FBXDocument.new()
	var lido := FBXState.new()
	if fbx.append_from_file(arquivos[0], lido) == OK:
		var glb := GLTFDocument.new()
		var escrito := GLTFState.new()
		glb.append_from_scene(fbx.generate_scene(lido), escrito)
		glb.write_to_filesystem(escrito, arquivos[1])
	quit()
