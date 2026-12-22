extends "res://testes/estudio.gd"
## As fotos que o dono aprovou e o gosto dele, na sala do estúdio. As listas são "aprovacao", "mudou" e "gosto" de testes/estudio.json.
##   node testes/rodar.mjs aprovar npc34        guarda como a npc34 está hoje, em _Docs/aprovadas/. SÓ quando o dono disser que ficou bom. A que mudou vai antes para _Docs/aprovadas/antigas/, com a data em que deixou de valer
##   node testes/rodar.mjs aprovar comparar     refaz todas as aprovadas e mostra só as que mudaram, em _Docs/fotos/mudou_*.png: a aprovada, a de agora e a diferença em vermelho
##   node testes/rodar.mjs aprovar gosto        a folha "assim não, assim sim": _Docs/gosto.png. O porquê de cada linha fica em _Docs/gosto.md

const APROVADAS := "../aprovadas"
const ANTIGAS := "antigas"
## A diferença é medida na foto deste tantas vezes menor: a borda serrilhada não conta.
const MENOS := 4
const VERMELHO := Color(1.0, 0.1, 0.05)
const VERDE := Color(0.1, 0.8, 0.2)
const BORDA := 10


func testar() -> void:
	var pedido := OS.get_cmdline_user_args()
	_montar_sala()
	if "comparar" in pedido:
		await _comparar(pedido[0])
	elif "gosto" in pedido:
		await _gosto(pedido[0])
	else:
		await _aprovar(pedido[0], pedido.slice(1))


func _aprovar(pasta: String, nomes: PackedStringArray) -> void:
	conferir("disse quem foi aprovado", not nomes.is_empty())
	var aqui := pasta.path_join(APROVADAS)
	DirAccess.make_dir_recursive_absolute(aqui.path_join(ANTIGAS))
	var quando := Time.get_datetime_string_from_system().replace(":", "h").left(16)
	for nome in nomes:
		for par: Array in LISTAS.aprovacao:
			var folha := await _folha(nome, par[0], par[1])
			# o nome do arquivo é o pedido inteiro: é por ele que a foto é refeita
			var foto := "%s-%s-%s" % [nome, par[0], par[1].replace(":", "@")]
			var arquivo := aqui.path_join(foto + ".webp")
			if FileAccess.file_exists(arquivo):
				var antes := Image.load_from_file(arquivo)
				antes.convert(Image.FORMAT_RGBA8)
				if _diferenca(antes, folha).parte <= LISTAS.mudou.passa_de:
					continue
				if DirAccess.rename_absolute(arquivo, aqui.path_join(ANTIGAS).path_join("%s (ate %s).webp" % [foto, quando])) != OK:
					conferir("%s: a antiga foi guardada" % foto, false)
					continue
				print("MEDIDA trocada: ", foto)
			folha.save_webp(arquivo, true, 0.95)


func _comparar(pasta: String) -> void:
	for velha in DirAccess.get_files_at(pasta):
		if velha.begins_with("mudou_"):
			DirAccess.remove_absolute(pasta.path_join(velha))
	var mudaram := 0
	var arquivos := DirAccess.get_files_at(pasta.path_join(APROVADAS))
	for arquivo in arquivos:
		var partes := arquivo.get_basename().split("-")
		var antes := Image.load_from_file(pasta.path_join(APROVADAS).path_join(arquivo))
		antes.convert(Image.FORMAT_RGBA8)
		var agora := await _folha(partes[0], partes[1], partes[2].replace("@", ":"))
		var achado := _diferenca(antes, agora)
		if achado.parte <= LISTAS.mudou.passa_de:
			continue
		mudaram += 1
		print("MEDIDA mudou %.2f%%  %s" % [achado.parte * 100.0, arquivo])
		var tira := Image.create(antes.get_width(), antes.get_height() * 3, false, Image.FORMAT_RGBA8)
		var tudo := Rect2i(Vector2i.ZERO, antes.get_size())
		tira.blit_rect(antes, tudo, Vector2i.ZERO)
		tira.blit_rect(agora, tudo, Vector2i(0, antes.get_height()))
		tira.blit_rect(achado.mapa, tudo, Vector2i(0, antes.get_height() * 2))
		tira.save_png(pasta.path_join("mudou_%s.png" % arquivo.get_basename()))
	print("MEDIDA %d aprovadas, %d mudaram" % [arquivos.size(), mudaram])
	conferir("comparou", true)


## Que parte da foto mudou, de 0 a 1, e onde.
func _diferenca(antes: Image, agora: Image) -> Dictionary:
	var tamanho := antes.get_size() / MENOS
	var a := antes.duplicate() as Image
	var b := agora.duplicate() as Image
	a.resize(tamanho.x, tamanho.y, Image.INTERPOLATE_TRILINEAR)
	b.resize(tamanho.x, tamanho.y, Image.INTERPOLATE_TRILINEAR)
	var mapa := b.duplicate() as Image
	var mudou := 0
	for y in tamanho.y:
		for x in tamanho.x:
			var de := a.get_pixel(x, y)
			var para := b.get_pixel(x, y)
			if maxf(absf(de.r - para.r), maxf(absf(de.g - para.g), absf(de.b - para.b))) > LISTAS.mudou.cor:
				mudou += 1
				mapa.set_pixel(x, y, VERMELHO)
			else:
				mapa.set_pixel(x, y, para.lerp(Color.WHITE, 0.6))
	mapa.resize(antes.get_width(), antes.get_height(), Image.INTERPOLATE_NEAREST)
	return {"parte": float(mudou) / (tamanho.x * tamanho.y), "mapa": mapa}


## Uma linha por assunto: à esquerda o que o dono recusou, à direita o que vale no lugar. Sem uma das duas, o lado fica vazio.
func _gosto(pasta: String) -> void:
	var linhas: Array = LISTAS.gosto
	var folha := Image.create(QUADRO.x * 2, QUADRO.y * linhas.size(), false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.55, 0.55, 0.55))
	var letreiro := Label.new()
	letreiro.add_theme_font_size_override("font_size", 26)
	letreiro.add_theme_constant_override("outline_size", 8)
	letreiro.add_theme_color_override("font_outline_color", Color.BLACK)
	letreiro.position = Vector2(20, 16)
	letreiro.size.x = QUADRO.x - 40
	letreiro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sala.add_child(letreiro)
	for i in linhas.size():
		var linha: Dictionary = linhas[i]
		for lado in 2:
			var qual: String = ["nao", "sim"][lado]
			if not linha.has(qual):
				continue
			letreiro.text = "%d. %s: %s" % [i + 1, ["NÃO", "SIM"][lado], linha["diz_" + qual]]
			var pessoa := _pessoa(linha[qual])
			await quadros()
			_posar(pessoa, linha.pose)
			await quadros()
			var canto := Vector2i(lado, i) * QUADRO
			await _fotografar(pessoa, LISTAS.zonas[linha.zona], [linha.lado, 0.0], folha, canto)
			_moldura(folha, Rect2i(canto, QUADRO), VERDE if lado == 1 else VERMELHO)
			pessoa.free()
	folha.save_png(pasta.path_join("../gosto.png"))


func _moldura(folha: Image, onde: Rect2i, cor: Color) -> void:
	for faixa: Rect2i in [Rect2i(onde.position, Vector2i(onde.size.x, BORDA)), Rect2i(onde.position + Vector2i(0, onde.size.y - BORDA), Vector2i(onde.size.x, BORDA)),
			Rect2i(onde.position, Vector2i(BORDA, onde.size.y)), Rect2i(onde.position + Vector2i(onde.size.x - BORDA, 0), Vector2i(BORDA, onde.size.y))]:
		folha.fill_rect(faixa, cor)


## Uma pessoa, em uma zona e uma pose, dos 4 lados.
func _folha(nome: String, zona: String, pose: String) -> Image:
	var folha := Image.create(QUADRO.x * LADOS.size(), QUADRO.y, false, Image.FORMAT_RGBA8)
	var pessoa := _pessoa(nome)
	await quadros()
	_posar(pessoa, pose)
	await quadros()
	for k in LADOS.size():
		await _fotografar(pessoa, LISTAS.zonas[zona], LADOS[k], folha, Vector2i(k, 0) * QUADRO)
	pessoa.free()
	return folha
