extends "res://testes/base.gd"
## O estúdio: fotografa pessoas na mesma pose, luz, distância e ângulo, uma por linha, com régua de 10 cm na parede. É feito para achar defeito de corpo.
## Pôr primeiro a pessoa aprovada e depois a nova. As folhas vão para _Docs/fotos/estudio_*.png.
##   node testes/rodar.mjs estudio npc31 npc33                        a ronda: todas as poses de LISTAS.ronda, de corpo inteiro, já com os defeitos contados
##   node testes/rodar.mjs estudio npc31 npc33 ombros comemorar:0.5   uma zona e uma pose. O número é o instante, de 0 a 1
##   ... defeitos     pinta a pele: vermelho estica, azul esmaga, amarelo vira do avesso
##   ... outros       os outros 4 ângulos: o outro lado, três quartos do outro lado, do alto e de cima
##   ... angulo=303,-25   em vez dos ângulos de sempre: quanto a pessoa gira e quanto a câmera sobe. Serve para refazer a foto do dono; pode haver vários
##   npc33+coque      prova um cabelo sem mudar a NPC
##   npc33=dor        com uma expressão de dados/expressoes.json. Com a zona "rosto", de perto
##   npc61=neutra@0.24,0  e com a íris para um lado e para cima, em metades da largura do olho
##   node testes/rodar.mjs estudio npc34 npc36 amplitude      cada junta no limite, sem movimento nenhum: acha defeito de pele antes de haver animação. As poses estão em LISTAS.amplitude
##   node testes/rodar.mjs estudio npc34 npc36 piores         mede todos os movimentos em 8 instantes, e fotografa os 8 em que a última pessoa está pior que a primeira
##   node testes/rodar.mjs estudio npc34 npc36 vivo           a pessoa de verdade, com os comandos e os obstáculos: todas as cenas de LISTAS.vivo
##   node testes/rodar.mjs estudio npc34 npc36 vivo muro_alto  uma cena. É o único jeito de ver a defesa, o punho e a pista, que o jogo monta na hora

const ContatoDaMao := preload("res://testes/contato_da_mao.gd")
## As poses, zonas e cenas, em testes/estudio.json. Uma nova é só mais uma linha lá.
## "zonas": o osso no meio da foto, quanto acima dele, e quantos metros cabem no quadro. Sem osso, a altura é fixa.
## "amplitude": para onde aponta cada osso do lado esquerdo, com +X para a esquerda da pessoa e +Z para a frente; o direito é o espelho, menos em "so_esquerda". "vira" é a torção, em graus.
## "vivo": "peca" é o obstáculo, "longe" é de onde a pessoa sai, "dura" é quanto se fotografa, e "largo", quantos metros cabem no quadro. "na_mao" é o que a pessoa já leva. "mesa" põe a peça em cima de uma mesa dessa altura. "pula_a" é a quantos metros do obstáculo, vindo de "longe", ela pula, e "rola_a", rola. "rival" é quem fica na frente, a "rival_a" metros, e "golpe", qual. "rival_sobe" o põe em cima da peça, a tantos metros. "com" é quem ela leva pela mão, e "jeito", como. "foco" é o osso no meio da foto: em uma mão, mede também o contato dela com o objeto.
static var LISTAS: Dictionary = Tabela.ler("res://testes/estudio.json")
## Quanto a pessoa gira, e quanto a câmera sobe, em graus.
const LADOS := [[0.0, 0.0], [45.0, 0.0], [90.0, 0.0], [180.0, 0.0]]
const OUTROS := [[270.0, 0.0], [315.0, 0.0], [30.0, 35.0], [0.0, 89.0]]
const QUADRO := Vector2i(500, 620)
const DISTANCIA := 3.0
## Partes da área de repouso: acima estica, abaixo esmaga. Triângulo menor que MENOR, em m², não se vê.
const ESTICA := 2.2
const ESMAGA := 0.4
const MENOR := 0.0001
const SEGUINTE := {"UpperArm": "Forearm", "Forearm": "Hand", "Thigh": "Shin", "Shin": "Foot"}
const MEIAS := {"Ombro": "UpperArm", "Cotovelo": "Forearm", "Virilha": "Thigh", "Joelho": "Shin"}
const PALCO := Vector3(-20, 0, 20)
const INSTANTES := 8
const CAMADA := 1 << 18
const QUADRO_VIVO := Vector2i(330, 400)
const LISA := Color(0.38, 0.38, 0.38)
const CORES := {"estica": Color(0.95, 0.1, 0.05), "esmaga": Color(0.1, 0.25, 1.0), "avesso": Color(1.0, 0.85, 0.0)}

var _sala: SubViewport
var _camera: Camera3D
var _pintada: MeshInstance3D


func testar() -> void:
	var pedido := OS.get_cmdline_user_args()
	var pasta: String = pedido[0]
	var nomes: Array[String] = []
	var poses: Array[String] = []
	var zona := "corpo"
	var pintar := false
	var angulos := LADOS
	for p in pedido.slice(1):
		if p.begins_with("npc"):
			nomes.append(p)
		elif LISTAS.zonas.has(p):
			zona = p
		elif p == "defeitos":
			pintar = true
		elif p == "outros":
			angulos = OUTROS
		elif p.begins_with("angulo="):
			angulos = angulos if angulos != LADOS else []
			angulos.append(Array(p.trim_prefix("angulo=").split_floats(",")))
		else:
			poses.append(p)
	if "vivo" in poses:
		poses.erase("vivo")
		await _ao_vivo(pasta, nomes, poses)
		return
	_montar_sala()
	var pessoas: Array[Aparencia] = []
	for nome in nomes:
		pessoas.append(_pessoa(nome))
	await quadros()
	if "amplitude" in poses:
		poses.assign(LISTAS.amplitude.keys())
	elif "piores" in poses:
		poses = await _piores(nomes, pessoas)
	for pose: String in (LISTAS.ronda if poses.is_empty() else poses):
		var folha := Image.create(QUADRO.x * angulos.size(), QUADRO.y * pessoas.size(), false, Image.FORMAT_RGBA8)
		for i in pessoas.size():
			for outra in pessoas:
				outra.visible = outra == pessoas[i]
			_posar(pessoas[i], pose)
			await quadros()
			var achados := _pintar(pessoas[i], pintar)
			print("MEDIDA %-20s %-18s estica %3d  esmaga %3d  avesso %3d  %s" % [pose, nomes[i], achados.estica, achados.esmaga, achados.avesso, achados.pecas])
			for k in angulos.size():
				await _fotografar(pessoas[i], LISTAS.zonas[zona], angulos[k], folha, Vector2i(k, i) * QUADRO)
			_pintada.visible = false
		var partes := ["estudio", "_".join(nomes), zona, pose.replace(":", "_").replace(".", "")]
		if angulos == OUTROS:
			partes.append("outros")
		elif angulos != LADOS:
			partes.append("angulo")
		if pintar:
			partes.append("defeitos")
		folha.save_png(pasta.path_join("_".join(partes) + ".png"))
	conferir("fotografou", not pessoas.is_empty())


## Um mundo à parte, só com o estúdio e a luz dele: a hora, as árvores e as outras pessoas não entram na foto.
func _montar_sala() -> void:
	_sala = SubViewport.new()
	_sala.own_world_3d = true
	_sala.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF # senão a câmera e a pessoa ainda estão girando na hora da foto
	_sala.size = QUADRO
	_sala.msaa_3d = Viewport.MSAA_4X
	_sala.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_sala)
	_sala.add_child((load("res://cenas/objetos/estudio.tscn") as PackedScene).instantiate())
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR
	ambiente.environment.background_color = Color(0.55, 0.55, 0.55)
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color.WHITE
	ambiente.environment.ambient_light_energy = 0.45
	_sala.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-40, 35, 0)
	luz.light_energy = 0.8
	luz.shadow_enabled = true
	_sala.add_child(luz)
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_sala.add_child(_camera)
	_pintada = MeshInstance3D.new()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_pintada.material_override = material
	_sala.add_child(_pintada)


func _pessoa(nome: String) -> Aparencia:
	var expressao := nome.get_slice("=", 1).get_slice("@", 0) if "=" in nome else Expressao.NEUTRA
	var pedaco := nome.get_slice("=", 0).split("+")
	var dados: Dictionary = Tabela.ler("res://dados_do_jogo/npcs.json")[pedaco[0]]
	var pecas: Dictionary = Tabela.ler("res://dados_do_jogo/moldes.json")[dados.molde].get("pecas", {}).merged(dados.get("pecas", {}), true)
	if pedaco.size() > 1:
		pecas.cabelo = pedaco[1]
	var pessoa := Montagem.montar(pecas, dados.get("cores", {}), dados.get("medidas", {}))
	_sala.add_child(pessoa)
	for malha: MeshInstance3D in pessoa.find_children("*", "MeshInstance3D", true, false):
		malha.set_instance_shader_parameter("pisca", 0.0) # de olhos abertos
	Expressao.mostrar(pessoa.find_child("cabeca", true, false), Expressao.forma(expressao))
	if "@" in nome:
		var para := nome.get_slice("@", 1).split_floats(",")
		pessoa.mover_os_olhos(Vector2(para[0], para[1]))
	return pessoa


func _posar(pessoa: Aparencia, pose: String) -> void:
	if LISTAS.amplitude.has(pose):
		_esticar(pessoa, LISTAS.amplitude[pose])
		return
	var partes := pose.split(":")
	var nome := pessoa.animacao(partes[0])
	conferir("%s existe" % partes[0], pessoa.animacoes.has_animation(nome))
	pessoa.rotation = Vector3.ZERO
	pessoa.animacoes.play(nome, 0.0)
	pessoa.animacoes.seek(pessoa.animacoes.get_animation(nome).length * minf(float(partes[1]) if partes.size() > 1 else 0.0, 0.999), true)
	pessoa.animacoes.pause()


func _esticar(pessoa: Aparencia, pose: Dictionary) -> void:
	var esqueleto: Skeleton3D = pessoa.find_children("*", "Skeleton3D", true, false)[0]
	pessoa.rotation = Vector3.ZERO
	pessoa.animacoes.stop(true)
	esqueleto.reset_bone_poses()
	var da_pessoa := (pessoa.global_basis.inverse() * esqueleto.global_basis).orthonormalized()
	for osso: String in pose.get("vira", {}):
		_girar_osso(esqueleto, osso, Quaternion(da_pessoa.inverse() * Vector3.UP, deg_to_rad(pose.vira[osso])))
	for lado: String in [".L", ".R"]:
		if lado == ".R" and pose.get("so_esquerda", false):
			break
		for osso: String in SEGUINTE:
			if pose.has(osso):
				var v: Array = pose[osso]
				var alvo := da_pessoa.inverse() * Vector3(v[0] * (1.0 if lado == ".L" else -1.0), v[1], v[2]).normalized()
				var i := esqueleto.find_bone(osso + lado)
				var agora := esqueleto.get_bone_global_pose(esqueleto.find_bone(SEGUINTE[osso] + lado)).origin - esqueleto.get_bone_global_pose(i).origin
				_girar_osso(esqueleto, osso + lado, Quaternion(agora.normalized(), alvo))
		for meia: String in MEIAS:
			var i := esqueleto.find_bone(meia + lado)
			if i >= 0:
				esqueleto.set_bone_pose_rotation(i, esqueleto.get_bone_rest(i).basis.get_rotation_quaternion().slerp(esqueleto.get_bone_pose_rotation(esqueleto.find_bone(MEIAS[meia] + lado)), 0.5))


func _girar_osso(esqueleto: Skeleton3D, osso: String, giro: Quaternion) -> void:
	var i := esqueleto.find_bone(osso)
	var do_pai := esqueleto.get_bone_global_pose(esqueleto.get_bone_parent(i)).basis.get_rotation_quaternion()
	esqueleto.set_bone_pose_rotation(i, do_pai.inverse() * giro * esqueleto.get_bone_global_pose(i).basis.get_rotation_quaternion())


## O pior instante de cada movimento, na última pessoa, descontado o que a primeira tem no mesmo instante.
func _piores(nomes: Array[String], pessoas: Array[Aparencia]) -> Array[String]:
	var lista: Array[Dictionary] = []
	for animacao: String in pessoas[-1].animacoes.get_animation_list():
		var pior := {"pose": "", "a_mais": -9999, "seus": 0, "dela": 0}
		for k in 8:
			var pose := "%s:%.2f" % [animacao, k / 8.0]
			var notas: Array[int] = []
			for pessoa: Aparencia in [pessoas[0], pessoas[-1]]:
				_posar(pessoa, pose)
				await quadros()
				var a := _pintar(pessoa, false)
				notas.append(a.estica + a.esmaga + a.avesso)
			if notas[1] - notas[0] > pior.a_mais:
				pior = {"pose": pose, "a_mais": notas[1] - notas[0], "seus": notas[1], "dela": notas[0]}
		lista.append(pior)
	lista.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.a_mais > b.a_mais)
	var poses: Array[String] = []
	for item in lista.slice(0, 8):
		print("MEDIDA pior: %-24s %s tem %d, %s tem %d" % [item.pose, nomes[-1], item.seus, nomes[0], item.dela])
		poses.append(item.pose)
	return poses


func _fotografar(pessoa: Aparencia, zona: Array, angulo: Array, folha: Image, canto: Vector2i) -> void:
	pessoa.rotation.y = deg_to_rad(angulo[0])
	_pintada.global_transform = pessoa.global_transform
	var quadril := _osso(pessoa, "Hips")
	var meio := Vector3(quadril.x, zona[1], quadril.z) if zona[0] == "" else _osso(pessoa, zona[0]) + Vector3(0, zona[1], 0)
	var sobe := deg_to_rad(angulo[1])
	_camera.size = zona[2]
	_camera.global_position = meio + Vector3(0, sin(sobe), cos(sobe)) * DISTANCIA
	_camera.look_at(meio)
	await quadros()
	await RenderingServer.frame_post_draw
	var foto := _sala.get_texture().get_image()
	foto.convert(Image.FORMAT_RGBA8)
	folha.blit_rect(foto, Rect2i(Vector2i.ZERO, QUADRO), canto)


func _osso(pessoa: Aparencia, nome: String) -> Vector3:
	var esqueleto: Skeleton3D = pessoa.find_children("*", "Skeleton3D", true, false)[0]
	return esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(nome)).origin


## Compara cada triângulo da pele, na pose, com ele em repouso. Se "mostrar", põe no lugar da pessoa um boneco cinza com os defeitos coloridos.
func _pintar(pessoa: Aparencia, mostrar: bool) -> Dictionary:
	var achados := {"estica": 0, "esmaga": 0, "avesso": 0, "pecas": {}}
	var tinta := SurfaceTool.new()
	tinta.begin(Mesh.PRIMITIVE_TRIANGLES)
	for malha: MeshInstance3D in pessoa.find_children("*", "MeshInstance3D", true, false):
		if malha.skin == null or malha.mesh == null or not malha.is_visible_in_tree():
			continue
		var posta := malha.bake_mesh_from_current_skeleton_pose()
		var para_pessoa := pessoa.global_transform.affine_inverse() * malha.global_transform
		for s in malha.mesh.get_surface_count():
			var antes: PackedVector3Array = malha.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			var indices: PackedInt32Array = malha.mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX]
			var agora: PackedVector3Array = posta.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			var normais: PackedVector3Array = posta.surface_get_arrays(s)[Mesh.ARRAY_NORMAL]
			for t in range(0, indices.size(), 3):
				var i := [indices[t], indices[t + 1], indices[t + 2]]
				var era := (antes[i[1]] - antes[i[0]]).cross(antes[i[2]] - antes[i[0]]).length()
				var face := (agora[i[1]] - agora[i[0]]).cross(agora[i[2]] - agora[i[0]])
				var defeito := ""
				if era > MENOR * 2.0:
					var parte := face.length() / era
					# na Godot, a frente do triângulo é no sentido do relógio: a normal aponta para o outro lado do produto
					if face.dot(normais[i[0]] + normais[i[1]] + normais[i[2]]) > 0.0:
						defeito = "avesso"
					elif parte > ESTICA:
						defeito = "estica"
					elif parte < ESMAGA:
						defeito = "esmaga"
				if defeito != "":
					achados[defeito] += 1
					achados.pecas[malha.name] = achados.pecas.get(malha.name, 0) + 1
				if mostrar:
					for v: int in i:
						tinta.set_color(CORES.get(defeito, LISA))
						tinta.set_normal(para_pessoa.basis * normais[v])
						tinta.add_vertex(para_pessoa * agora[v])
	if mostrar:
		_pintada.mesh = tinta.commit()
		_pintada.visible = true
		pessoa.visible = false
	return achados


# ---------- ao vivo

func _ao_vivo(pasta: String, nomes: Array[String], cenas: Array[String]) -> void:
	Pessoas.npcs.merge(Tabela.ler("res://dados_do_jogo/npcs.json"), true)
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"), true)
	teclado(false)
	relogio.hora = 11.0
	root.size = QUADRO_VIVO
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.cull_mask = CAMADA
	_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF # senão ela desliza de um ângulo ao outro e entorta a foto
	_camera.environment = Environment.new()
	_camera.environment.background_mode = Environment.BG_COLOR
	_camera.environment.background_color = Color(0.55, 0.55, 0.55)
	_camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_camera.environment.ambient_light_color = Color.WHITE
	_camera.environment.ambient_light_energy = 0.7
	root.add_child(_camera)
	_camera.make_current()
	var chao := MeshInstance3D.new()
	chao.mesh = BoxMesh.new()
	chao.mesh.size = Vector3(12, 0.01, 12)
	chao.material_override = ShaderMaterial.new()
	chao.material_override.shader = load("res://shaders/grade.gdshader")
	chao.layers = CAMADA
	mundo.add_child(chao)
	chao.global_position = PALCO + Vector3.DOWN * 0.004
	for cena_viva: String in (LISTAS.vivo.keys() if cenas.is_empty() else cenas):
		var c: Dictionary = LISTAS.vivo[cena_viva]
		var folha := Image.create(QUADRO_VIVO.x * INSTANTES, QUADRO_VIVO.y * nomes.size() * 2, false, Image.FORMAT_RGBA8)
		for i in nomes.size():
			# as duas filas de cada pessoa são duas passagens: de lado e de três quartos
			for vista in 2:
				await _passagem(nomes[i], c, vista, folha, QUADRO_VIVO.y * (i * 2 + vista), cena_viva)
		folha.save_png(pasta.path_join("estudio_vivo_%s_%s.png" % ["_".join(nomes), cena_viva]))
	conferir("fotografou ao vivo", true)


func _passagem(nome: String, c: Dictionary, vista: int, folha: Image, y: int, cena_viva: String) -> void:
	var peca: Node3D
	if c.has("peca"):
		peca = mundo.criar(c.peca, Transform3D(Basis.IDENTITY, PALCO))
		mundo.adicionar(peca)
		_so_na_foto(peca)
	var mesa := _mesa(peca, c.mesa) if c.has("mesa") else null
	var quem := mundo.criar(nome, Transform3D(Basis.IDENTITY, PALCO + Vector3(0, 0, -3))) as Humano
	mundo.adicionar(quem)
	quem.cabeca.definir_rotina("")
	_so_na_foto(quem)
	var face := Formas.caixa(peca).position.z if peca != null else 0.0
	await por(quem, PALCO + Vector3(0, 0, face - c.get("longe", 0.0)), PALCO + Vector3(0, 0, 9))
	var levado: Carregavel
	if c.has("na_mao"):
		levado = mundo.criar(c.na_mao, Transform3D(Basis.IDENTITY, quem.global_position)) as Carregavel
		mundo.adicionar(levado)
		_so_na_foto(levado)
		quem.carregador.pegar(levado, true)
		quem.virar_ja(PALCO + Vector3(0, 0, 9))
		await esperar(0.6)
	var rival: Humano
	if c.has("rival"):
		rival = mundo.criar(c.rival, Transform3D(Basis.IDENTITY, PALCO + Vector3(0, c.get("rival_sobe", 0.0), c.get("rival_a", 1.0)))) as Humano
		mundo.adicionar(rival)
		rival.cabeca.definir_rotina("")
		_so_na_foto(rival)
		await por(rival, rival.global_position, PALCO)
	var par: Humano
	if c.has("com"):
		par = mundo.criar(c.com, Transform3D(Basis.IDENTITY, quem.global_position + Vector3(0.45, 0, -0.55))) as Humano
		mundo.adicionar(par)
		_so_na_foto(par)
		par.get_node("Mao").jeito = c.jeito
		par.get_node("Mao").interagir(quem)
		await esperar(0.6)
	match c.faz:
		"agachar":
			quem.agachar()
			quem.direcao = Vector3.BACK if c.get("segue", false) else Vector3.ZERO
		"levar": # duas pessoas iguais, uma de cada lado da carga. "rumo" é para onde vão
			var alcas := peca.find_children("*", "Alca", false)
			par = mundo.criar(nome, Transform3D(Basis.IDENTITY, alcas[1].global_position)) as Humano
			mundo.adicionar(par)
			par.cabeca.definir_rotina("")
			_so_na_foto(par)
			quem.ocupacao.ocupar(alcas[0])
			par.ocupacao.ocupar(alcas[1])
			await ate(func() -> bool: return (peca as CargaPesada).erguida(), 5.0)
			await esperar(0.8)
			(peca as CargaPesada).guia = quem
			quem.direcao = Vector3(c.rumo[0], 0, c.rumo[1])
		"sentar":
			quem.ocupacao.ocupar(peca.find_children("*", "Assento", true, false)[0])
		"andar", "correr":
			quem.direcao = Vector3.BACK
			quem.correndo = c.faz == "correr"
			if c.has("pula_a"):
				await ate(func() -> bool: return quem.global_position.z > PALCO.z + face - c.pula_a, 5.0)
				quem.pular()
			if c.has("pula_em"):
				await esperar(c.pula_em)
				quem.pular()
			if c.has("rola_a"):
				await ate(func() -> bool: return quem.global_position.z > PALCO.z - c.rola_a, 5.0)
				quem.manobra.rolar()
		"golpear":
			quem.luta.alternar_guarda()
			await esperar(0.5)
			quem.luta.golpear(c.golpe) if c.has("golpe") else quem.luta.golpear_em_sequencia()
		"sequencia": # o botão apertado de novo a cada "aperta" segundos, enquanto se fotografa
			quem.luta.alternar_guarda()
			await esperar(0.5)
			_apertar(quem, c.aperta, c.dura)
		"defender", "guarda":
			quem.luta.alternar_guarda()
			await esperar(0.5)
			if c.faz == "defender":
				quem.luta.defender(true)
			elif c.has("rumo"): # para que lado anda, visto por ela
				quem.direcao = Vector3(c.rumo[0], 0, c.rumo[1])
		"esquivar":
			quem.luta.alternar_guarda()
			await esperar(0.5)
			quem.luta.esquivar()
		"apanhar": # quem está na frente bate com "golpe". "defende": ela se defende
			for luta: Luta in [quem.luta, rival.luta]:
				luta.alternar_guarda()
			await esperar(0.5)
			quem.luta.defender(c.get("defende", false))
			await esperar(0.2)
			rival.luta.golpear(c.golpe)
		"pegar":
			quem.pegar_ou_soltar()
		"pular":
			quem.pular()
		"rolar":
			quem.manobra.rolar()
		"usar":
			quem.usar()
		"usar_da_mao":
			quem.uso.usar()
	await esperar(c.get("espera", 0.0))
	for k in INSTANTES:
		await esperar(c.dura / INSTANTES)
		var meio := PALCO + Vector3(0, c.largo * 0.44, 0)
		if c.get("segue", false):
			meio.z = quem.global_position.z
		if c.get("perto", false):
			var esqueleto: Skeleton3D = quem.find_children("*", "Skeleton3D", true, false)[0]
			meio = esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(c.get("foco", "Neck"))).origin
			if c.get("foco", "") == "Hand.R" and quem.carregador.item is ObjetoDeMao:
				meio = quem.carregador.item.cabo.global_position # o braço em pose só está no lugar depois do movimento
			if quem.carregador._aperto != null:
				meio = quem.carregador._aperto.ponto
			if peca is CargaPesada:
				meio = (quem.ocupacao.posto as Alca).na_corda(".R", Vector3.ZERO).ponto
		var giro := deg_to_rad((k * 45.0 if c.get("perto", false) else [90.0, 145.0][vista]))
		if c.get("perto", false) and vista == 1:
			giro += deg_to_rad(22.5)
		_camera.size = c.largo
		_camera.global_position = meio + Vector3(sin(giro), 0.0 if vista == 0 else 0.25, cos(giro)) * 6.0
		_camera.look_at(meio)
		await RenderingServer.frame_post_draw
		await process_frame
		await RenderingServer.frame_post_draw
		if vista == 0 and peca != null: # medir a pele com as mãos em pose acumula o giro, e entorta as fotos seguintes
			_medir_dentro(nome, cena_viva, k, quem, peca)
		var foto := root.get_texture().get_image()
		foto.convert(Image.FORMAT_RGBA8)
		folha.blit_rect(foto, Rect2i(Vector2i.ZERO, QUADRO_VIVO), Vector2i(k * QUADRO_VIVO.x, y))
	if vista == 0 and c.has("foco") and quem.carregador.item != null:
		var medida: Dictionary = await ContatoDaMao.medir(quem, quem.carregador.item, c.foco.right(2))
		for parte: String in medida:
			print("MEDIDA %-16s %s %-8s falta %5.1f mm  entra %5.1f mm" % [cena_viva, nome, parte, medida[parte].falta, medida[parte].entra])
	if quem.carregador.item != null:
		quem.carregador.soltar()
		await esperar(1.0)
	if peca is CargaPesada:
		(peca as CargaPesada).guia = null
		for pessoa: Humano in [quem, par]:
			pessoa.ocupacao.soltar()
	quem.carregador.soltar_mao()
	for pessoa: Humano in [quem, par, rival]:
		if pessoa != null:
			mundo.retirar(pessoa)
			pessoa.free()
	if levado != null:
		mundo.retirar(levado)
		levado.free()
	if peca != null:
		mundo.retirar(peca)
		peca.free()
	if mesa != null:
		mesa.free()


## Uma mesa desta altura, com a peça em cima, perto da beira.
func _mesa(peca: Node3D, altura: float) -> StaticBody3D:
	var mesa := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(1.6, altura, 0.9)
	mesa.add_child(forma)
	var tampo := MeshInstance3D.new()
	tampo.mesh = BoxMesh.new()
	tampo.mesh.size = forma.shape.size
	mesa.add_child(tampo)
	_so_na_foto(mesa)
	mundo.add_child(mesa)
	mesa.global_position = PALCO + Vector3(0, altura / 2.0, 0.2)
	peca.global_position.y += altura + 0.01
	peca.rotation.y = 0.4
	return mesa


func _so_na_foto(de: Node) -> void:
	for v: VisualInstance3D in de.find_children("*", "VisualInstance3D", true, false):
		v.layers = CAMADA


## Quanto da pele está dentro do obstáculo ou abaixo do chão, em centímetros, e que osso manda nela.
func _medir_dentro(nome: String, cena_viva: String, k: int, quem: Humano, peca: Node3D) -> void:
	var fundo := 0.0
	var onde := ""
	var chao := 0.0
	var no_chao := ""
	var formas := peca.find_children("*", "CollisionShape3D", true, false).filter(func(f: CollisionShape3D) -> bool: return f.shape is BoxShape3D and f.get_parent() is StaticBody3D) if peca != null else []
	for malha: MeshInstance3D in quem.aparencia.find_children("*", "MeshInstance3D", true, false):
		if malha.skin == null or malha.mesh == null or not malha.is_visible_in_tree():
			continue
		var posta := malha.bake_mesh_from_current_skeleton_pose()
		for s in posta.get_surface_count():
			var pontos: PackedVector3Array = posta.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			var de_repouso := malha.mesh.surface_get_arrays(s)
			for p in range(0, pontos.size(), 3):
				var g := malha.global_transform * pontos[p]
				if PALCO.y - g.y > chao:
					chao = PALCO.y - g.y
					no_chao = _dono(malha, de_repouso, p)
				for f: CollisionShape3D in formas:
					var l := (f.global_transform.affine_inverse() * g).abs()
					var falta: Vector3 = f.shape.size / 2.0 - l
					var d := minf(falta.x, minf(falta.y, falta.z))
					if d > fundo:
						fundo = d
						onde = _dono(malha, de_repouso, p)
	if fundo > 0.03 or chao > 0.03:
		print("MEDIDA %-10s %s foto %d  dentro do obstáculo %4.0f cm (%s)  abaixo do chão %4.0f cm (%s)" % [cena_viva, nome, k + 1, fundo * 100, onde, chao * 100, no_chao])


func _dono(malha: MeshInstance3D, dados: Array, p: int) -> String:
	var ossos: PackedInt32Array = dados[Mesh.ARRAY_BONES]
	var pesos: PackedFloat32Array = dados[Mesh.ARRAY_WEIGHTS]
	var n := pesos.size() / (dados[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var melhor := 0
	for i in n:
		if pesos[p * n + i] > pesos[p * n + melhor]:
			melhor = i
	return malha.skin.get_bind_name(ossos[p * n + melhor])


func _apertar(quem: Humano, cada: float, dura: float) -> void:
	var foi := 0.0
	while foi < dura:
		quem.luta.golpear_em_sequencia()
		await esperar(cada)
		foi += cada
