extends SceneTree
## Converte .fbx em .glb, e .jpg em .png. Chamado pelo godot.mjs. Uso: -- entrada saida


func _initialize() -> void:
	var arquivos := OS.get_cmdline_user_args()
	if arquivos[0].get_extension().to_lower() == "fbx":
		var fbx := FBXDocument.new()
		var lido := FBXState.new()
		if fbx.append_from_file(arquivos[0], lido) == OK:
			var glb := GLTFDocument.new()
			var escrito := GLTFState.new()
			glb.append_from_scene(fbx.generate_scene(lido), escrito)
			glb.write_to_filesystem(escrito, arquivos[1])
	else:
		var imagem := Image.load_from_file(arquivos[0])
		imagem.convert(Image.FORMAT_RGB8)
		imagem.save_png(arquivos[1])
	quit()
