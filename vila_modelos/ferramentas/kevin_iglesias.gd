extends SceneTree
## Junta os pacotes grátis do Kevin Iglesias (09, da biblioteca de animações) em um corpo e uma biblioteca de movimentos por sexo, para os visitantes npc_z09 e npc_z10.
## Roda fora do projeto do jogo, em uma pasta com um project.godot, os movimentos em a/ e os modelos em m/, já importados com remove_immutable_tracks desligado:
##   godot --headless --path PASTA -s kevin_iglesias.gd
## O resultado sai em s/ e vai para visitantes/kevin_iglesias/.

const OSSOS := "Rig/Skeleton3D"
## A cor de todos os modelos do autor vem desta imagem, que os .fbx não ligam.
const CORES := "res://m/HumanAnimations_ColorPalette.png"
## O objeto do autor e o osso que o segura.
const OBJETOS := {
	"arco": ["HumanArcher_Bow", "B-handProp.L"],
	"flecha": ["HumanArcher_Arrow", "B-handProp.R"],
	"aljava": ["HumanArcher_Quiver", "B-spineProxy"],
	"arado": ["Human_Plow", "B-handProp.R"],
	"vara": ["Human_FishingPole", "B-handProp.R"],
	"martelo_d": ["Human_Hammer", "B-handProp.R"],
	"martelo_e": ["Human_Hammer", "B-handProp.L"],
	"picareta_d": ["Human_Pickaxe", "B-handProp.R"],
	"picareta_e": ["Human_Pickaxe", "B-handProp.L"],
}
## Começo do nome do movimento → objetos à vista. "_L" e "_R" no nome dizem a mão.
const USA := {
	"BowIdle": ["arco", "aljava"], "BowShot": ["arco", "aljava", "flecha"], "Farming": ["arado"], "Fishing": ["vara"],
	"HammeringGround01_L": ["martelo_e"], "HammeringGround01_R": ["martelo_d"], "MiningOneHand01_L": ["picareta_e"], "MiningOneHand01_R": ["picareta_d"],
}
## Movimentos em partes, que viram um só: a parte do meio toca duas vezes.
const PARTES := {"Begin": 0, "Load": 0, "Loop": 1, "Hold": 1, "Stop": 2, "Release": 2}
const REPETE := ["^Idle\\d+$", "^BowIdle", "^(Walk|Run|Sprint|StrafeRun)\\d", "^FishingFighting", "^Mining", "^Gathering", "^Fall", "^Talk", "^Turn"]

var _tinta := StandardMaterial3D.new()


func _initialize() -> void:
	_tinta.albedo_texture = ImageTexture.create_from_image(Image.load_from_file(CORES)) # a importada não se grava dentro da cena
	_tinta.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	DirAccess.make_dir_recursive_absolute("res://s")
	for sexo: String in ["M", "F"]:
		_corpo(sexo)
		_movimentos(sexo)
	quit()


## O corpo do homem vem sem o osso da raiz: a pele vai para o esqueleto dos movimentos, que tem os mesmos ossos e o mesmo descanso.
func _corpo(sexo: String) -> void:
	var cena: Node3D = load("res://a/Human%s@Idle01.fbx" % sexo).instantiate()
	cena.name = "Corpo"
	var tocador := cena.find_child("AnimationPlayer")
	cena.remove_child(tocador)
	tocador.free()
	var esqueleto: Skeleton3D = cena.get_node(OSSOS)
	var modelo: Node = load("res://m/Human%s_Model.fbx" % sexo).instantiate()
	_por_malha(modelo.find_children("*", "MeshInstance3D", true, false)[0], esqueleto, cena)
	modelo.free()
	for nome: String in OBJETOS:
		var preso := BoneAttachment3D.new()
		preso.name = nome
		preso.bone_name = OBJETOS[nome][1]
		esqueleto.add_child(preso)
		preso.owner = cena
		var objeto: Node = load("res://m/%s.fbx" % OBJETOS[nome][0]).instantiate()
		for malha: MeshInstance3D in objeto.find_children("*", "MeshInstance3D", true, false):
			_por_malha(malha, preso, cena, false)
		objeto.free()
		preso.visible = false
	var junta := PackedScene.new()
	junta.pack(cena)
	ResourceSaver.save(junta, "res://s/corpo_%s.scn" % _nome(sexo), ResourceSaver.FLAG_COMPRESS | ResourceSaver.FLAG_BUNDLE_RESOURCES)
	cena.free()


func _por_malha(de: MeshInstance3D, em: Node, dono: Node, veste := true) -> void:
	var nova := MeshInstance3D.new()
	nova.name = de.name
	nova.mesh = de.mesh.duplicate()
	for parte in nova.mesh.get_surface_count():
		nova.mesh.surface_set_material(parte, _tinta)
	if veste:
		nova.skin = de.skin
	em.add_child(nova)
	nova.owner = dono
	if veste:
		nova.skeleton = NodePath("..")


func _movimentos(sexo: String) -> void:
	var livro := AnimationLibrary.new()
	var em_partes := {}
	for arquivo in Array(DirAccess.get_files_at("res://a")).filter(func(nome: String) -> bool: return nome.begins_with("Human%s@" % sexo) and nome.ends_with(".fbx")):
		var nome: String = arquivo.get_basename().get_slice("@", 1)
		var pulo := nome.begins_with("Jump") # quem sobe é o visitante, e não a animação
		if "ObjectGrip" in nome or (pulo and "[RM]" in nome) or (not pulo and FileAccess.file_exists("res://a/%s [RM].fbx" % arquivo.get_basename())):
			continue
		var cena: Node = load("res://a/" + arquivo).instantiate()
		var tocador: AnimationPlayer = cena.find_child("AnimationPlayer")
		var movimento: Animation = tocador.get_animation(tocador.get_animation_list()[0]).duplicate(true)
		cena.free()
		for trilha in movimento.get_track_count(): # o pacote de trabalho não tem o nó do meio
			movimento.track_set_path(trilha, "%s:%s" % [OSSOS, movimento.track_get_path(trilha).get_concatenated_subnames()])
		nome = nome.replace(" [RM]", "")
		var parte := nome.get_slice(" - ", 1)
		if PARTES.has(parte) and not pulo:
			em_partes.get_or_add(nome.get_slice(" - ", 0), {})[PARTES[parte]] = movimento
		else:
			_guardar(livro, nome.replace(" - ", "_"), movimento)
	for nome: String in em_partes:
		_guardar(livro, nome, _juntar(em_partes[nome]))
	ResourceSaver.save(livro, "res://s/movimentos_%s.res" % _nome(sexo), ResourceSaver.FLAG_COMPRESS)
	print(sexo, " ", livro.get_animation_list_size(), " ", ", ".join(Array(livro.get_animation_list()).map(func(nome: String) -> String: return "%s %.1f" % [nome, livro.get_animation(nome).length])))


func _guardar(livro: AnimationLibrary, nome: String, movimento: Animation) -> void:
	movimento.loop_mode = Animation.LOOP_LINEAR if REPETE.any(func(regra: String) -> bool: return RegEx.create_from_string(regra).search(nome) != null and not "-" in nome) else Animation.LOOP_NONE
	var vistos: Array = []
	for comeco: String in USA:
		if nome.begins_with(comeco):
			vistos = USA[comeco]
	for objeto: String in OBJETOS:
		var trilha := movimento.add_track(Animation.TYPE_VALUE)
		movimento.track_set_path(trilha, "%s/%s:visible" % [OSSOS, objeto])
		movimento.value_track_set_update_mode(trilha, Animation.UPDATE_DISCRETE)
		movimento.track_insert_key(trilha, 0.0, objeto in vistos)
		if objeto == "flecha" and movimento.has_meta("solta"):
			movimento.track_insert_key(trilha, movimento.get_meta("solta"), false)
	if movimento.has_meta("solta"):
		movimento.remove_meta("solta")
	livro.add_animation(nome, movimento)


func _juntar(partes: Dictionary) -> Animation:
	var inteiro: Animation = partes[0].duplicate(true)
	for qual: int in [1, 1, 2]:
		if qual == 2:
			inteiro.set_meta("solta", inteiro.length)
		var parte: Animation = partes[qual]
		for trilha in parte.get_track_count():
			var la := inteiro.find_track(parte.track_get_path(trilha), parte.track_get_type(trilha))
			if la < 0:
				continue
			for chave in parte.track_get_key_count(trilha):
				inteiro.track_insert_key(la, inteiro.length + parte.track_get_key_time(trilha, chave), parte.track_get_key_value(trilha, chave))
		inteiro.length += parte.length
	return inteiro


func _nome(sexo: String) -> String:
	return "homem" if sexo == "M" else "mulher"
