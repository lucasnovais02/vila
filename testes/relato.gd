extends "res://testes/base.gd"
## Refaz um relato da tecla 9 e o fotografa de quatro lados, com a pose exata de cada osso. Abre uma janela.
## Uso: node testes/rodar.mjs relato 2026-12-21_20-32-10 [npc31] [inteiro] [colisoes]. Sai em _Docs/fotos/relato_*.png. Sem o nome, o rodar.mjs lista os relatos.
## Com "colisoes", os corpos que batem aparecem por cima, transparentes: laranja no que não anda, azul em gente e no que se empurra.
## Colunas: os instantes, do mais antigo ao do relato. Linhas: como o dono via, de lado, de frente e por trás.

const COLUNAS := 8
const QUADRO := Vector2i(330, 400)
## Quantos dos últimos momentos, sem "inteiro": 1,6 segundo.
const ULTIMOS := 16
## Altura do que aparece, e a do ponto para onde a câmera olha, em metros.
const ALTURA := 2.6
const FOCO := 0.95
## Fora da vista do dono, o que está mais que isto na frente da pessoa é cortado, e some quem está mais longe que isto dela. Em metros.
const CORTA := 0.8
const JUNTO := 1.3
## Graus em volta da pessoa. INF é o lado da câmera do jogo.
const VISTAS: Array[float] = [INF, 90.0, 0.0, 215.0]

const PARADO := Color(1.0, 0.45, 0.0, 0.35)
const ANDA := Color(0.1, 0.5, 1.0, 0.3)

var _bonecos := {}
var _camera: Camera3D


func testar() -> void:
	var pedido := OS.get_cmdline_user_args()
	var pasta := pedido[0].path_join("../relatos").path_join(pedido[1])
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pasta.path_join("relato.json")))
	var foco: String = str(int(dados.centro))
	for id: String in dados.tipos:
		if dados.tipos[id] in pedido:
			foco = id
	var momentos: Array = dados.momentos if "inteiro" in pedido else dados.momentos.slice(-ULTIMOS)
	momentos = momentos.filter(func(m: Dictionary) -> bool: return m.pessoas.has(foco))
	conferir("a pessoa está no relato", not momentos.is_empty())
	if momentos.is_empty():
		return
	print("MEDIDA %s, às %s: %s" % [dados.tipos[foco], dados.hora, dados.frase if dados.frase != "" else "(sem frase)"])
	_preparar(dados, momentos)
	if "colisoes" in pedido:
		_desenhar_colisoes()
	var folha := Image.create(QUADRO.x * COLUNAS, QUADRO.y * VISTAS.size(), false, Image.FORMAT_RGBA8)
	var da_camera := Gravador.lugar(dados.camera).basis
	for c in COLUNAS:
		var momento: Dictionary = momentos[roundi(float(c) * (momentos.size() - 1) / (COLUNAS - 1))]
		_por_em_pose(momento)
		var p: Dictionary = momento.pessoas[foco]
		print("MEDIDA %d  %5.2f s  %s %s %.2f  %.1f m/s%s" % [c + 1, momento.tempo - dados.momentos[-1].tempo, p.acao, p.animacao, p.instante, p.rapidez, _estados(p)])
		var quem := Gravador.lugar(p.onde)
		var meio := quem.origin + Vector3.UP * FOCO
		for v in VISTAS.size():
			var para := da_camera.z if VISTAS[v] == INF else quem.basis.z.rotated(Vector3.UP, deg_to_rad(VISTAS[v]))
			_camera.global_position = meio + para * 6.0
			_camera.look_at(meio)
			_camera.near = 0.01 if VISTAS[v] == INF else 6.0 - CORTA
			for id: String in momento.pessoas:
				_bonecos[id].visible = VISTAS[v] == INF or _bonecos[id].global_position.distance_to(quem.origin) < JUNTO
			for i in 2:
				await RenderingServer.frame_post_draw
				await process_frame
			await RenderingServer.frame_post_draw
			var foto := root.get_texture().get_image()
			foto.convert(Image.FORMAT_RGBA8)
			folha.blit_rect(foto, Rect2i(Vector2i.ZERO, QUADRO), Vector2i(c, v) * QUADRO)
	folha.save_png(pedido[0].path_join("relato_%s_%s.png" % [pedido[1].get_file(), dados.tipos[foco]]))


func _desenhar_colisoes() -> void:
	for item: Node3D in _bonecos.values():
		for forma: CollisionShape3D in item.find_children("*", "CollisionShape3D", true, false):
			if forma.shape == null or forma.disabled or not forma.get_parent() is PhysicsBody3D:
				continue
			var desenho := MeshInstance3D.new()
			desenho.mesh = forma.shape.get_debug_mesh()
			desenho.material_override = StandardMaterial3D.new()
			desenho.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			desenho.material_override.no_depth_test = true
			desenho.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			desenho.material_override.albedo_color = PARADO if forma.get_parent() is StaticBody3D else ANDA
			desenho.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			forma.add_child(desenho)


func _estados(p: Dictionary) -> String:
	var texto := ""
	for nome: String in ["guarda", "defendendo", "manobra", "caindo", "ocupada"]:
		if p[nome]:
			texto += "  " + nome
	return texto + ("  com %s" % p.nas_maos if p.nas_maos != "" else "")


## Tira tudo o que está perto no mapa de hoje e põe o que havia no relato, parado.
func _preparar(dados: Dictionary, momentos: Array) -> void:
	_bonecos = repor(dados, momentos[-1])
	relogio.hora = 11.0
	for filho in cena.find_children("*", "CanvasLayer", true, false):
		filho.hide()
	mundo.process_mode = Node.PROCESS_MODE_DISABLED
	controle.process_mode = Node.PROCESS_MODE_DISABLED
	root.size = QUADRO
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.size = ALTURA
	_camera.near = 0.01
	_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF # senão ela ainda está chegando na hora da foto
	root.add_child(_camera)
	_camera.make_current()
	for id: String in _bonecos:
		var item: Node3D = _bonecos[id]
		item.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		for modificador: SkeletonModifier3D in item.find_children("*", "SkeletonModifier3D", true, false):
			modificador.active = false
		for texto: Label3D in item.find_children("*", "Label3D", true, false):
			texto.hide()


func _por_em_pose(momento: Dictionary) -> void:
	for id: String in _bonecos:
		var item: Node3D = _bonecos[id]
		item.visible = momento.pessoas.has(id) or momento.objetos.has(id)
		if momento.objetos.has(id):
			item.global_transform = Gravador.lugar(momento.objetos[id])
		elif item.visible:
			var p: Dictionary = momento.pessoas[id]
			item.global_transform = Gravador.lugar(p.onde)
			var aparencia: Aparencia = item.aparencia
			aparencia.global_transform = Gravador.lugar(p.aparencia)
			aparencia.animacoes.stop(true)
			for esqueleto: Skeleton3D in aparencia.find_children("*", "Skeleton3D", true, false):
				for nome: String in p.ossos:
					var i := esqueleto.find_bone(nome)
					if i >= 0:
						var n: Array = p.ossos[nome]
						esqueleto.set_bone_pose_rotation(i, Quaternion(n[0], n[1], n[2], n[3]).normalized())
						esqueleto.set_bone_pose_position(i, Vector3(n[4], n[5], n[6]))
