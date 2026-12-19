extends "res://testes/base.gd"
## Modelos que não são nossos: esqueleto, nomes em inglês, animações faltando.

const OSSOS := [
	["Hips", -1, Vector3(0, 0.5, 0), Vector3(0.3, 0.45, 0.2), Vector3(0, 0.2, 0), Color.CYAN],
	["Head", 0, Vector3(0, 0.45, 0), Vector3(0.5, 0.45, 0.45), Vector3(0, 0.25, 0), Color.SANDY_BROWN],
	["ArmR", 0, Vector3(-0.2, 0.38, 0), Vector3(0.12, 0.35, 0.12), Vector3(0, -0.17, 0), Color.SANDY_BROWN],
	["ArmL", 0, Vector3(0.2, 0.38, 0), Vector3(0.12, 0.35, 0.12), Vector3(0, -0.17, 0), Color.WHITE],
	["LegR", 0, Vector3(-0.08, 0, 0), Vector3(0.13, 0.5, 0.15), Vector3(0, -0.25, 0), Color.CYAN],
	["LegL", 0, Vector3(0.08, 0, 0), Vector3(0.13, 0.5, 0.15), Vector3(0, -0.25, 0), Color.WHITE],
]
const ANIMACOES := [["Idle", 0.05, 1.5], ["Walking_A", 0.6, 0.8], ["Wave", 0.0, 1.2]]


func testar() -> void:
	var quem := de_fora(true)
	cena.add_child(quem)
	await por(quem, Vector3(15, 0, 15))
	var tocador := quem.aparencia.animacoes
	conferir("parado usa Idle, em loop", tocador.current_animation == "Idle" and tocador.get_animation("Idle").loop_mode == Animation.LOOP_LINEAR)
	quem.direcao = Vector3.BACK
	await esperar(0.7)
	conferir("andar usa Walking_A", tocador.current_animation == "Walking_A")
	quem.correndo = true
	await esperar(0.8)
	conferir("sem corrida própria, anda mais rápido", tocador.current_animation == "Walking_A" and rapidez(quem) > 3.0, rapidez(quem))
	quem.gesticular("acenar")
	await esperar(0.5)
	var esqueleto: Skeleton3D = quem.find_child("Armature", true, false)
	var braco := esqueleto.get_bone_pose_rotation(esqueleto.find_bone("ArmR")).get_euler().z
	conferir("acena com osso, sem parar de andar", absf(braco) > 1.5 and tocador.current_animation == "Walking_A", braco)
	quem.pular()
	await esperar(0.2)
	conferir("pula", quem.global_position.y > 0.25)
	await esperar(1.0)
	quem.direcao = Vector3.ZERO
	var caixa := objeto("caixa") as Carregavel
	await por(quem, Vector3(14, 0, 14))
	quem.carregador.pegar(caixa)
	await esperar(0.6)
	conferir("carrega sem ponto de carga no modelo", absf(caixa.global_position.y - 1.02) < 0.05, caixa.global_position)
	quem.carregador.soltar()

	var mudo := de_fora(false)
	cena.add_child(mudo)
	await por(mudo, Vector3(20, 0, 15))
	await andar(mudo, Vector3.BACK, 1.0, true)
	mudo.gesticular("acenar")
	mudo.pular()
	await esperar(1.0)
	conferir("modelo sem animação anda e pula", mudo.global_position.z > 17.0, mudo.global_position)
	await _todas_do_jogo()
	await _trocar_colecao()



## Trocar a vila inteira com o jogo aberto não pode mudar mais nada.
func _trocar_colecao() -> void:
	var caixa := objeto("caixa") as Carregavel
	await por(jogador, Vector3(10, 0, 10))
	jogador.carregador.pegar(caixa)
	pessoa(2).ocupacao.ocupar(objeto("banco").get_node("Assento2"))
	await esperar(0.8)
	var onde := jogador.global_position
	mundo.mudar_colecao("prontas")
	await esperar(0.3)
	conferir("troca com a caixa nas mãos, sem soltar nem sair do lugar", jogador.carregador.item == caixa and caixa.global_position.y > 0.6
			and jogador.global_position.distance_to(onde) < 0.05 and animacao(jogador).begins_with("carregar_parado"), [animacao(jogador), caixa.global_position])
	conferir("quem estava sentado continua", pessoa(2).ocupacao.ativa() and animacao(pessoa(2)).begins_with("sentado"))
	mundo.mudar_colecao("vanilla")
	await teclar(KEY_F1)
	await teclar(KEY_V)
	conferir("V só mostra coleções com o elenco", not Pessoas.colecoes().has("vault") and Pessoas.colecoes().has("prontas"), Pessoas.colecoes())
	conferir("V troca para a próxima coleção", Pessoas.colecao != "vanilla" or Pessoas.colecoes().size() == 1, Pessoas.colecao)
	mundo.mudar_colecao("prontas")
	await teclar(KEY_F1)
	await esperar(0.5)
	conferir("o visual muda", _modelo(jogador).contains("esqueleto") and _modelo(pessoa(3)).contains("esqueleto"), _modelo(jogador))
	await abrir()
	conferir("ao reabrir, lembra a coleção", _modelo(jogador).contains("esqueleto"))
	mundo.mudar_colecao("não existe")
	conferir("coleção sem o modelo usa o vanilla", not _modelo(jogador).contains("esqueleto"))
	mundo.mudar_colecao("vanilla")


func _modelo(quem: Humano) -> String:
	return quem.aparencia.get_child(0).scene_file_path


## Toda aparência de cenas/aparencias precisa saber o básico.
func _todas_do_jogo() -> void:
	var banco := objeto("banco")
	var arquivos := []
	for pasta in ResourceLoader.list_directory(Pessoas.COLECOES):
		for arquivo in ResourceLoader.list_directory(Pessoas.COLECOES + pasta):
			arquivos.append(pasta + arquivo)
	for arquivo: String in arquivos:
		var quem: Humano = load(Pessoas.CORPO).instantiate()
		var aparencia: Aparencia = load(Pessoas.COLECOES + arquivo).instantiate()
		aparencia.name = "Aparencia"
		quem.add_child(aparencia)
		cena.add_child(quem)
		await por(quem, Vector3(25, 0, 14))
		quem.direcao = Vector3.BACK
		await esperar(0.6)
		var andou := animacao(quem).begins_with("andar")
		quem.correndo = true
		await esperar(0.8)
		var correu := animacao(quem).begins_with("correr")
		quem.direcao = Vector3.ZERO
		await esperar(0.6)
		quem.ocupacao.ocupar(banco.get_node("Assento1"))
		await esperar(0.8)
		var sentou := animacao(quem).begins_with("sentado")
		conferir("aparência %s: anda, corre, senta e tem gestos" % arquivo.get_basename(), andou and correu and sentou and not aparencia.gestos.is_empty())
		quem.ocupacao.soltar()
		quem.queue_free()


func de_fora(com_animacao: bool) -> Humano:
	var quem: Humano = load(Pessoas.CORPO).instantiate()
	var aparencia := Aparencia.new()
	aparencia.name = "Aparencia"
	aparencia.add_child(boneco(com_animacao))
	quem.add_child(aparencia)
	if com_animacao:
		aparencia.nomes = {"parado": "Idle", "andar": "Walking_A", "acenar": "Wave"} as Dictionary[String, String]
		aparencia.gestos = {"acenar": ["ArmR"]}
	return quem


func boneco(com_animacao: bool) -> Node3D:
	var raiz := Node3D.new()
	var esqueleto := Skeleton3D.new()
	esqueleto.name = "Armature"
	raiz.add_child(esqueleto)
	for osso: Array in OSSOS:
		var i := esqueleto.add_bone(osso[0])
		esqueleto.set_bone_parent(i, osso[1])
		esqueleto.set_bone_rest(i, Transform3D(Basis.IDENTITY, osso[2]))
		esqueleto.set_bone_pose_position(i, osso[2])
		var preso := BoneAttachment3D.new()
		preso.bone_name = osso[0]
		esqueleto.add_child(preso)
		var malha := MeshInstance3D.new()
		malha.mesh = BoxMesh.new()
		malha.mesh.size = osso[3]
		malha.mesh.material = StandardMaterial3D.new()
		malha.mesh.material.albedo_color = osso[5]
		malha.position = osso[4]
		preso.add_child(malha)
	if com_animacao:
		raiz.add_child(_tocador())
	return raiz


func _tocador() -> AnimationPlayer:
	var biblioteca := AnimationLibrary.new()
	for dados: Array in ANIMACOES:
		var animacao_nova := Animation.new()
		animacao_nova.length = dados[2]
		for parte: Array in [["LegR", 1.0], ["LegL", -1.0], ["ArmL", 1.0], ["ArmR", -1.0]]:
			var trilha := animacao_nova.add_track(Animation.TYPE_ROTATION_3D)
			animacao_nova.track_set_path(trilha, "Armature:" + parte[0])
			for i in 5:
				var giro := Quaternion(Vector3.RIGHT, sin(i / 4.0 * TAU) * dados[1] * parte[1])
				if dados[0] == "Wave" and parte[0] == "ArmR":
					giro = Quaternion(Vector3.BACK, -2.5)
				animacao_nova.rotation_track_insert_key(trilha, dados[2] * i / 4.0, giro)
		biblioteca.add_animation(dados[0], animacao_nova)
	var tocador := AnimationPlayer.new()
	tocador.add_animation_library("", biblioteca)
	return tocador
