extends "res://testes/base.gd"
## Pessoas montadas com a cabeça de um modelo e o corpo de outro. Cada peça existe uma vez só, e serve em todos.

## Pedaços que rodam ao mesmo tempo no "rodar.mjs tudo".
const FATIAS := 3


func testar() -> void:
	teclado(false)
	var modelos: Array = Array(ResourceLoader.list_directory("res://vila_modelos/pessoas/")) \
			.filter(func(a: String) -> bool: return a.ends_with(".glb")).map(func(a: String) -> String: return a.get_basename())
	if primeira_fatia():
		conferir("há modelos para misturar", modelos.size() >= 3, modelos)
	# abertos durante as misturas: senão a Godot lê os dois arquivos do disco de novo em cada uma, metade do tempo do teste
	var abertos := modelos.map(func(modelo: String) -> Resource: return load("res://vila_modelos/pessoas/%s.glb" % modelo))
	for corpo: String in da_fatia(modelos):
		for cabeca: String in modelos:
			await _conferir_mistura(cabeca, corpo)
	abertos.clear() # daqui em diante, peça e movimento só são os mesmos se a Montagem os repartir
	if not primeira_fatia():
		return

	var a := _criar(modelos[0], modelos[1])
	var b := _criar(modelos[0], modelos[2])
	await quadros()
	conferir("duas pessoas com a mesma cabeça usam a mesma peça e a mesma imagem", _peca(a, "cabeca").mesh == _peca(b, "cabeca").mesh \
			and _peca(a, "cabeca").material_override == _peca(b, "cabeca").material_override)
	var c := _criar(modelos[2], modelos[1])
	await quadros()
	conferir("e duas com o mesmo corpo usam os mesmos movimentos", a.aparencia.animacoes.get_animation_library("") == c.aparencia.animacoes.get_animation_library(""))
	c.free()
	conferir("mas cada uma tem o seu tom de pele", _tom(a) != _tom(b), [_tom(a), _tom(b)])
	a.free()
	b.free()

	# uma peça a mais é só uma linha em partes.json: veste o esqueleto do corpo, e tem cor, pele e medidas como as outras
	Montagem.partes["roupa"] = {"malhas": ["sem_chapeu"], "pastas": ["pessoas"]}
	var vestida := Montagem.montar({"corpo": "guild_tailor", "cabeca": "golden_oracle", "roupa": "fazendeiro"}, {"cabelo": "#c9a24a"})
	mundo.add_child(vestida)
	var malhas := vestida.find_children("*", "MeshInstance3D", true, false)
	conferir("uma peça a mais entra sem mudar código", malhas.size() == 3, malhas)
	var roupa := vestida.find_child("sem_chapeu", true, false) as MeshInstance3D
	conferir("no mesmo esqueleto, com a sua cor e o tom do rosto", roupa.get_parent() is Skeleton3D and roupa.get_node(roupa.skeleton) == roupa.get_parent()
			and roupa.get_instance_shader_parameter("cor_0") != null and roupa.get_instance_shader_parameter("tom_da_pele") != null)
	vestida.free()
	Montagem.partes.erase("roupa")

	# cores, sem material nem imagem nova
	var comum := _criar("fazendeiro", "fazendeiro")
	var azul := _criar("fazendeiro", "fazendeiro", {"cabelo": "#c9a24a", "macacao": "#3d5573"})
	await quadros()
	conferir("a roupa muda de cor só em quem pediu", _cor(azul, "corpo", 2).w == 1.0 and _cor(comum, "corpo", 2).w == 0.0, _cor(azul, "corpo", 2))
	conferir("e o cabelo também, inclusive o de baixo do chapéu", _cor(azul, "cabeca", 0).w == 1.0 and _cor(azul, "sem_chapeu", 0).w == 1.0)
	conferir("com o mesmo material", _peca(azul, "corpo").material_override == _peca(comum, "corpo").material_override)
	for modelo: String in modelos:
		var medidas := Montagem.medidas_de(modelo)
		conferir("%s: tipo de corpo, cabelo (ou careca) e dois tecidos conhecidos" % modelo, medidas.tipo in ["masculino", "feminino"]
				and (medidas.brilhos[0] > 0.0 or medidas.has("careca")) and medidas.tecidos.size() >= 1 and medidas.brilhos[1] > 0.0, medidas.brilhos) # careca: o cabelo vem em peça separada

	# a cabeça do fazendeiro leva junto o lugar do chapéu
	var misto := _criar("fazendeiro", "guild_tailor")
	await por(misto, Vector3(-12, 0, -20))
	var chapeu := mundo.criar("chapeu_aba_curta", misto.global_transform) as Chapeu
	mundo.adicionar(chapeu)
	misto.vestuario.vestir(chapeu)
	await esperar(0.4)
	conferir("o chapéu assenta e esconde o alto do cabelo", not _peca(misto, "sem_chapeu").visible
			and chapeu.global_position.y > 1.5 and chapeu.global_position.y < 1.9, chapeu.global_position)
	mundo.itens.erase(chapeu) # sai junto com quem o usa
	for quem: Humano in [comum, azul, misto]:
		quem.free()

	# os corpos padrão: quem não diz nada já nasce completo, e quem diz muda só aquilo
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	for tipo: String in ["feminino", "masculino"]:
		Pessoas.npcs["npc91"] = {"molde": tipo}
		var sozinha := Pessoas.aparencia_de("npc91")
		conferir("%s: só com o molde a pessoa já nasce completa, e do tipo certo" % tipo, sozinha is Aparencia
				and Montagem.medidas_de(Pessoas.dados_de("npc91").pecas.corpo).tipo == tipo)
		sozinha.free()
	var padrao: Dictionary = Pessoas.moldes["feminino"].pecas.duplicate()
	Pessoas.npcs["npc91"] = {"molde": "feminino", "pecas": {"cabeca": "guild_tailor"}}
	conferir("trocar só a cabeça mantém o corpo padrão", Pessoas.dados_de("npc91").pecas == {"cabeca": "guild_tailor", "corpo": padrao.corpo})
	conferir("e não mexe no molde", Pessoas.moldes["feminino"].pecas == padrao)

	Pessoas.npcs["npc90"] = {"molde": "moca", "pecas": {"cabeca": modelos[0], "corpo": modelos[1]}, "cores": {"cabelo": "#b9b4ad"}}
	var pela_tabela := Pessoas.criar("npc90") as Humano
	mundo.add_child(pela_tabela)
	conferir("a tabela diz as peças e as cores de cada pessoa", _cor(pela_tabela, "cabeca", 0).w == 1.0 and pela_tabela.velocidade_andando > 0.0)


func _conferir_mistura(cabeca: String, corpo: String) -> void:
	var nome := "%s em %s" % [cabeca, corpo]
	var quem := _criar(cabeca, corpo)
	await por(quem, Vector3(-12, 0, -20))
	var esqueleto := quem.aparencia.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var altura := func(osso: String) -> float: return (esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(osso))).origin.y
	conferir("%s: pés no chão e cabeça no alto" % nome, absf(minf(altura.call("Toe.L"), altura.call("Toe.R"))) < 0.09 and altura.call("Head") > 1.3,
			[altura.call("Toe.L"), altura.call("Toe.R"), altura.call("Head")])
	quem.direcao = Vector3.BACK
	await esperar(0.6)
	conferir("%s: anda" % nome, (animacao(quem).begins_with("andar") or Arranque.tabela.has(animacao(quem))) and quem.aparencia.gestos.has("acenar"), animacao(quem))
	quem.free()


func _criar(cabeca: String, corpo: String, cores := {}) -> Humano:
	var quem := (load(Pessoas.CORPO) as PackedScene).instantiate() as Humano
	var aparencia := Montagem.montar({"cabeca": cabeca, "corpo": corpo}, cores)
	aparencia.name = "Aparencia"
	quem.add_child(aparencia)
	mundo.add_child(quem)
	return quem


func _peca(quem: Humano, nome: String) -> MeshInstance3D:
	return quem.aparencia.find_child(nome, true, false) as MeshInstance3D


func _cor(quem: Humano, malha: String, qual: int) -> Vector4:
	var cor: Variant = _peca(quem, malha).get_instance_shader_parameter("cor_%d" % qual)
	return cor if cor != null else Vector4.ZERO


func _tom(quem: Humano) -> Variant:
	return _peca(quem, "corpo").get_instance_shader_parameter("tom_da_pele")
