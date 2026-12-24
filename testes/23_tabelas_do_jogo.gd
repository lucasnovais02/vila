extends "res://testes/base.gd"
## As tabelas de verdade, e não as dos testes: todo molde e toda pessoa têm de poder nascer. Pega nome escrito errado.

const DO_JOGO := "res://dados_do_jogo/"
const ROTINAS := "res://scripts/rotinas/%s.gd"
## Linhas com texto que o jogador não lê: avisos a quem programa, nomes de nós e do tema.
const SO_DO_CODIGO := "push_error|push_warning|print\\(|assert\\(|create_action|@export_group|\\bname = |find_children|_achar\\(|get_theme_|theme_type_variation|\\.replace\\("
## Uma frase: tem acento, duas palavras, ou acaba em pontuação ou espaço.
const FRASE := "[À-ÿ]|\\p{L} +\\p{L}|\\p{L}([.!?…:]\\s*)$|(?<!%)\\p{L} +$"
## Uma palavra só, como "Pegue". Em pessoas/ não se procura, porque lá são os nomes dos ossos.
const PALAVRA := "^\\p{Lu}[\\p{L}-]+$"


func testar() -> void:
	_conferir_textos()
	Pessoas.moldes = Tabela.ler(DO_JOGO + "moldes.json")
	Pessoas.npcs = Tabela.ler(DO_JOGO + "npcs.json")
	for molde: String in Pessoas.moldes:
		Pessoas.npcs["molde " + molde] = {"molde": molde}
	for npc: String in Pessoas.npcs:
		var dados := Pessoas.dados_de(npc)
		var corpo := Pessoas.criar(npc)
		conferir("%s nasce" % npc, corpo != null)
		if corpo != null:
			corpo.free()
		var rotina: String = dados.get("rotina", "")
		conferir("%s tem uma rotina que existe" % npc, rotina == "" or ResourceLoader.exists(ROTINAS % rotina), rotina)
		if dados.has("pecas"):
			_conferir_nomes(npc, dados)
			conferir("%s pisca" % npc, Montagem.medidas_de(dados.pecas.cabeca).has("pisca"))


## Só o que a própria linha diz: as cores do molde podem ser de um tecido que o corpo trocado não tem.
func _conferir_nomes(npc: String, dados: Dictionary) -> void:
	var do_corpo := Montagem.medidas_de(dados.pecas.corpo)
	var tecidos := []
	for parte: String in dados.pecas:
		if parte != "cabeca":
			tecidos.append_array(Montagem.medidas_de(dados.pecas[parte]).tecidos)
	for cor: String in Pessoas.npcs[npc].get("cores", {}):
		conferir("%s: %s é uma cor que muda" % [npc, cor], cor == "cabelo" or cor in tecidos, tecidos)
	for medida: String in Pessoas.npcs[npc].get("medidas", {}):
		conferir("%s: %s é uma medida do corpo" % [npc, medida], do_corpo.limites.has(medida), do_corpo.limites.keys())


## Toda chave usada existe, toda chave da tabela é usada, e nenhuma frase ficou fora dela.
func _conferir_textos() -> void:
	var textos := Tabela.ler(DO_JOGO + "textos.json")
	var chave := RegEx.create_from_string("^(%s)\\.\\w+$" % "|".join(textos.keys()))
	var usadas := {}
	var faltam := []
	var soltas := _frases_soltas("res://scripts", "gd", chave, usadas) + _frases_soltas("res://cenas", "tscn", chave, usadas)
	for usada: String in usadas:
		if not textos[usada.get_slice(".", 0)].has(usada.get_slice(".", 1)):
			faltam.append("%s em %s" % [usada, usadas[usada]])
	var sobram := []
	for assunto: String in textos:
		for nome: String in textos[assunto]:
			if not usadas.has(assunto + "." + nome):
				sobram.append(assunto + "." + nome)
	conferir("todo texto pedido está em textos.json", faltam.is_empty(), faltam)
	conferir("todo texto de textos.json é usado", sobram.is_empty(), sobram)
	conferir("nenhuma frase ficou solta no código ou nas cenas", soltas.is_empty(), soltas)


## Guarda em "usadas" as chaves achadas, e devolve as frases que deviam ser uma chave.
func _frases_soltas(pasta: String, tipo: String, chave: RegEx, usadas: Dictionary) -> Array:
	var soltas := []
	for outra in DirAccess.get_directories_at(pasta):
		soltas.append_array(_frases_soltas(pasta.path_join(outra), tipo, chave, usadas))
	var so_do_codigo := RegEx.create_from_string(SO_DO_CODIGO)
	var literal := RegEx.create_from_string("(?<![&^$%])\"((?:[^\"\\\\]|\\\\.)*)\"")
	# em cena, "0,5 m" é medida, e não frase
	var frase := RegEx.create_from_string(FRASE if tipo == "gd" else "\\p{L}{2}")
	var palavra := RegEx.create_from_string(PALAVRA)
	var de_cena := RegEx.create_from_string("^(text|placeholder_text|tooltip_text|title|acao|aviso) = ")
	for arquivo in DirAccess.get_files_at(pasta):
		if arquivo.get_extension() != tipo:
			continue
		var numero := 0
		for linha in FileAccess.get_file_as_string(pasta.path_join(arquivo)).split("\n"):
			numero += 1
			if linha.strip_edges().begins_with("#") or tipo == "tscn" and de_cena.search(linha) == null:
				continue
			for achado in literal.search_all(linha.get_slice(" # ", 0)):
				var texto := achado.get_string(1)
				if linha.substr(achado.get_end(), 1) == ":":
					continue # o nome de uma coluna
				if chave.search(texto) != null:
					usadas[texto] = "%s:%d" % [arquivo, numero]
				elif so_do_codigo.search(linha) == null and (frase.search(texto) != null \
						or tipo == "gd" and not pasta.ends_with("pessoas") and palavra.search(texto) != null):
					soltas.append("%s:%d %s" % [arquivo, numero, texto])
	return soltas
