extends SceneTree
## Passa movimentos de uma biblioteca da Godot (.res) para um .glb, que as ferramentas de vila_modelos leem. Só copia: não muda o original.
##   Godot --headless --path . -s vila_modelos/ferramentas/tirar_da_biblioteca.gd -- boneco.glb biblioteca.res saida.glb Movimento1 Movimento2 ...

func _initialize() -> void:
	var pedido := OS.get_cmdline_user_args()
	var cena: Node = load(pedido[0]).instantiate()
	root.add_child(cena)
	var esqueleto: Skeleton3D = cena.find_children("*", "Skeleton3D", true, false)[0]
	esqueleto.reset_bone_poses()
	var de: AnimationLibrary = load(pedido[1])
	var para := AnimationLibrary.new()
	for nome in pedido.slice(3):
		para.add_animation(nome, _so_dos_ossos(de.get_animation(nome), esqueleto, cena))
	for velho in cena.find_children("*", "AnimationPlayer", true, false):
		velho.free()
	for malha in cena.find_children("*", "MeshInstance3D", true, false):
		malha.free()
	var toca := AnimationPlayer.new()
	cena.add_child(toca)
	toca.owner = cena
	toca.add_animation_library("", para)
	var documento := GLTFDocument.new()
	var estado := GLTFState.new()
	print("SAIU ", documento.append_from_scene(cena, estado), " ", documento.write_to_filesystem(estado, pedido[2]), " ", para.get_animation_list().size(), " movimentos")
	quit()


## As trilhas dos ossos que o boneco tem, com o caminho escrito por inteiro.
func _so_dos_ossos(movimento: Animation, esqueleto: Skeleton3D, cena: Node) -> Animation:
	var novo: Animation = movimento.duplicate(true)
	for trilha in range(novo.get_track_count() - 1, -1, -1):
		var osso := novo.track_get_path(trilha).get_concatenated_subnames()
		if esqueleto.find_bone(osso) < 0 or not novo.track_get_type(trilha) in [Animation.TYPE_ROTATION_3D, Animation.TYPE_POSITION_3D]:
			novo.remove_track(trilha)
		else:
			novo.track_set_path(trilha, NodePath("%s:%s" % [cena.get_path_to(esqueleto), osso]))
	return novo
