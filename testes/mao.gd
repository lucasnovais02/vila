extends "res://testes/estudio.gd"
## A mão direita bem de perto, em 8 ângulos, e a esquerda na linha de baixo, em cada pegada: é onde se vê dedo solto, dedo atravessado e buraco no punho.
##   node testes/rodar.mjs mao npc54 punho espada     as pegadas de dados/encaixes.json. A folha vai para _Docs/fotos/mao_*.png
##   node testes/rodar.mjs mao npc54 C:/x/ideias.json     uma lista de pegadas escritas à mão, para comparar antes de escolher

## De onde a câmera olha: para longe da mão pelos dedos, pelo polegar e pelas costas dela.
const RUMOS := [[1, 0, 0], [1, 0, 1], [0, 0, 1], [0, 1, 0], [0, 1, -1], [0, 0, -1], [0, -1, 0.3], [1, 1, 1]]
const QUADRO_DA_MAO := Vector2i(330, 330)
const LARGO := 0.17


func testar() -> void:
	var pedido := OS.get_cmdline_user_args()
	var pessoa_pedida := pedido[1]
	_montar_sala()
	_sala.size = QUADRO_DA_MAO
	var pessoa := _pessoa(pessoa_pedida)
	var corpo: String = Tabela.ler("res://dados_do_jogo/npcs.json")[pessoa_pedida].pecas.corpo
	var pegadas := []
	for nome in pedido.slice(2):
		pegadas.append_array(JSON.parse_string(FileAccess.get_file_as_string(nome)) if nome.ends_with(".json") else [Pegadas.da_mao(nome, corpo)])
	var esqueleto: Skeleton3D = pessoa.find_children("*", "Skeleton3D", true, false)[0]
	var folha := Image.create(QUADRO_DA_MAO.x * RUMOS.size(), QUADRO_DA_MAO.y * pegadas.size() * 2, false, Image.FORMAT_RGBA8)
	_camera.size = LARGO
	_camera.near = 0.01
	await quadros(5)
	for i in pegadas.size() * 2:
		var lado: String = [".R", ".L"][i % 2]
		_esticar(pessoa, {"UpperArm": [1, 0, 0], "Forearm": [1, 0, 0]})
		var juntas := Dedos.juntas(esqueleto, lado)
		Dedos.dobrar(esqueleto, juntas, Dedos.dobras(juntas, pegadas[i / 2]))
		await quadros(2)
		var solta := Braco.direcoes_soltas(esqueleto, lado)
		var osso := esqueleto.find_bone("Hand" + lado)
		var giro := esqueleto.global_basis.orthonormalized() * esqueleto.get_bone_global_pose(osso).basis.orthonormalized() * esqueleto.get_bone_global_rest(osso).basis.orthonormalized().inverse()
		var meio: Vector3 = _osso(pessoa, "Fingers" + lado) + giro * (solta.palma * 0.02 - solta.dedos * 0.015)
		for k in RUMOS.size():
			var r: Array = RUMOS[k]
			_camera.global_position = meio + giro * (solta.dedos * r[0] + solta.polegar * r[1] - solta.palma * r[2]).normalized() * 0.6
			_camera.look_at(meio, giro * (solta.dedos if r[0] == 0 and r[2] != 0.3 and absf(r[1]) == 1 and r[2] == 0 else solta.polegar if r[1] != -1 else solta.dedos))
			await quadros()
			await RenderingServer.frame_post_draw
			var foto := _sala.get_texture().get_image()
			foto.convert(Image.FORMAT_RGBA8)
			folha.blit_rect(foto, Rect2i(Vector2i.ZERO, QUADRO_DA_MAO), Vector2i(k, i) * QUADRO_DA_MAO)
	folha.save_png(pedido[0].path_join("mao_%s.png" % pessoa_pedida))
	conferir("fotografou a mão", true)
