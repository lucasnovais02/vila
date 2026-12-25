extends "res://testes/base.gd"
## A tabela pai das mãos: nenhum nome solto entre pegada, classe e objeto, e um objeto novo de uma classe que já existe funciona só com a linha dele.

const DA_PEGADA := ["braco", "correndo", "dedos", "defendendo", "em_guarda", "encolhido", "exemplo", "firme", "inclina", "meia_grossura", "pende", "polegar", "pontas", "pulando", "so_as_pontas", "trocas"]
const DA_CLASSE := ["crava", "golpes", "pegada", "usar"]
const DO_OBJETO := ["classe", "nome"]
const LUGAR := Vector3(-12, 0, -20)
## Do meio do cabo ao meio da mão fechada, em metros.
const NA_MAO := 0.012


func testar() -> void:
	_nomes()
	await _objeto_novo()


func _nomes() -> void:
	for nome: String in Pegadas.pegadas:
		var linha: Dictionary = Pegadas.pegadas[nome]
		_colunas(nome, linha, DA_PEGADA)
		conferir("%s: diz como a mão fecha" % nome, linha.has_all(["dedos", "pontas", "polegar"]))
		conferir("%s: não tem o nome de um objeto" % nome, not Pegadas.objetos.has(nome))
		if linha.has("exemplo"):
			conferir("%s: o exemplo é um objeto com esta pegada" % nome, Pegadas.objetos.get(linha.exemplo, {}).get("pegada", "") == nome, linha.exemplo)
		_poses(nome, linha)
	for nome: String in Pegadas.classes:
		var linha: Dictionary = Pegadas.classes[nome]
		_colunas(nome, linha, DA_CLASSE + DA_PEGADA)
		conferir("%s: a pegada existe" % nome, Pegadas.pegadas.has(linha.get("pegada", "")))
		_poses(nome, linha)
		for passo: Array in linha.get("usar", {}).get("poses", []):
			conferir("%s: a pose %s existe" % [nome, passo[0]], Aparencia.POSES_DAS_MAOS.has(passo[0]))
		for golpe: String in linha.get("golpes", {}).values():
			conferir("%s: o golpe %s existe" % [nome, golpe], Luta.golpes.has(golpe))
	var dos_objetos: Dictionary = Tabela.ler("res://dados/objetos_de_mao.json")
	for nome: String in dos_objetos:
		_colunas(nome, dos_objetos[nome], DO_OBJETO + DA_CLASSE + DA_PEGADA)
		conferir("%s: a classe existe" % nome, Pegadas.classes.has(dos_objetos[nome].get("classe", "")))
		conferir("%s: herda tudo de que precisa" % nome, Pegadas.objetos[nome].has_all(["nome", "pegada", "dedos", "meia_grossura", "inclina", "exemplo"]))
	for corpo: String in Pegadas.encaixes:
		for nome: String in Pegadas.encaixes[corpo]:
			conferir("%s: %s é objeto ou pegada" % [corpo, nome], nome in ["aberta", "pulso"] or Pegadas.objetos.has(nome) or Pegadas.pegadas.has(nome))


func _colunas(nome: String, linha: Dictionary, quais: Array) -> void:
	conferir("%s: só colunas conhecidas" % nome, linha.keys().all(func(coluna: String) -> bool: return coluna in quais), linha.keys())


func _poses(nome: String, linha: Dictionary) -> void:
	for quando: String in ["braco", "correndo", "defendendo", "em_guarda", "encolhido", "pulando"]:
		if linha.has(quando):
			conferir("%s: a pose %s existe" % [nome, linha[quando]], Aparencia.POSES_DAS_MAOS.has(linha[quando]))
	if linha.has("firme"):
		_poses(nome + " de quem pega_firme", linha.firme)


## Um bastão que nenhum corpo mediu: só a linha dele. E um que troca uma coisa da classe.
func _objeto_novo() -> void:
	Pegadas.objetos["bastao"] = Pegadas.completa({"nome": "o bastão", "classe": "vara"})
	conferir("herda a pegada e os golpes", Pegadas.objetos.bastao.pegada == "cabo" and Pegadas.objetos.bastao.golpes.primeiro == "graveto")
	var outra := Pegadas.completa({"nome": "o espadão", "classe": "espada", "pegada": "cabo_de_duas"})
	conferir("o objeto que fala outra pegada manda na classe", outra.pegada == "cabo_de_duas" and outra.braco == Pegadas.pegadas.cabo_de_duas.braco and outra.golpes == Pegadas.classes.espada.golpes, outra)
	conferir("e a classe fica como era", Pegadas.classes.espada.pegada == "cabo")
	for corpo: String in ["homem_p16", "mulher_p5"]:
		conferir("%s: segura o bastão como o exemplo" % corpo, Pegadas.da_mao("bastao", corpo) == Pegadas.da_mao("graveto", corpo).merged({"nome": "o bastão"}, true))
	Pessoas.npcs["npc88"] = {"molde": "homem", "pecas": {"cabeca": "careca_homem_2", "corpo": "homem_p16"}}
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	var quem := mundo.criar("npc88", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(quem)
	quem.cabeca.definir_rotina("")
	await quadros()
	var bastao := (load("res://cenas/objetos/graveto.tscn") as PackedScene).instantiate() as ObjetoDeMao
	bastao.tipo = "bastao"
	mundo.add_child(bastao)
	conferir("pega", quem.carregador.pegar(bastao, true))
	await esperar(0.8)
	conferir("está na mão, fechada", quem.carregador.na_mao() == bastao and quem.aparencia._dedos.fechada(".R") > 0.99)
	var na_mao := quem.aparencia.ponto_da_mao().global_transform * bastao.ate_o_cabo(quem.aparencia)
	var do_cabo := (bastao.global_transform * bastao.cabo.transform).affine_inverse() * na_mao
	conferir("o cabo está na palma", Vector2(do_cabo.x, do_cabo.z).length() < NA_MAO, do_cabo)
	conferir("usa", quem.uso.usar())
	await ate(func() -> bool: return not quem.uso.ativo(), 4.0)
	quem.luta.alternar_guarda()
	conferir("e luta com ele", quem.luta.em_guarda)
	quem.carregador.soltar()
	conferir("larga", quem.carregador.item == null)
	Pegadas.objetos.erase("bastao")
