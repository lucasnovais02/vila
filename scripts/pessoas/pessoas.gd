@tool
class_name Pessoas
## Cria as pessoas a partir de três tabelas:
## dados/npcs.json diz quem a pessoa é, dados/moldes.json diz como ela é, e dados/pacotes.json, o que ela sabe fazer.
## A ordem é uma só: a pessoa ganha do pacote, e o pacote ganha do molde.

const MOLDES := "res://dados/moldes.json"
const NPCS := "res://dados/npcs.json"
const PACOTES := "res://dados/pacotes.json"
const CORPO := "res://cenas/pessoas/humano.tscn"
## Cada pasta daqui é uma coleção: o mesmo elenco com outro visual. Trocar a palavra em visual.json troca a vila toda.
const COLECOES := "res://cenas/aparencias/"
const VISUAL := "res://dados/visual.json"
## Completa as outras: o que faltar em uma coleção usa o visual daqui.
const COLECAO_BASE := "vanilla"
const ROTINA_COMUM := "passear"
## Colunas que dizem como a pessoa é por fora. As outras são propriedades do corpo, em humano.gd.
const DO_VISUAL: Array[String] = ["aparencia", "cores", "medidas", "molde", "pacotes", "pecas"]
## No pacote, os movimentos que o corpo precisa saber. É para o teste 61, e não chega à pessoa.
const PEDE := "pede"
## De onde vem um valor, em origem_de. O resto é o nome de um pacote.
const DELA := "dela"
const DO_MOLDE := "molde"

static var moldes: Dictionary = {}
static var npcs: Dictionary = {}
static var pacotes: Dictionary = {}
static var colecao := COLECAO_BASE


## Lê as tabelas de novo. O Mundo chama ao abrir.
static func carregar() -> void:
	moldes = Tabela.ler(MOLDES)
	npcs = Tabela.ler(NPCS)
	pacotes = Tabela.ler(PACOTES)
	colecao = Tabela.ler(VISUAL).get("colecao", COLECAO_BASE)


static func gravar() -> bool:
	return Tabela.gravar(NPCS, npcs)


static func existe(npc: String) -> bool:
	return npcs.has(npc)


## Só vestem quem usa a coluna "aparencia". Quem é feito por peças fica igual em todas.
static func colecoes() -> PackedStringArray:
	var nomes := PackedStringArray()
	for pasta in ResourceLoader.list_directory(COLECOES):
		nomes.append(pasta.trim_suffix("/"))
	nomes.sort()
	return nomes


static func mudar_colecao(nova: String) -> bool:
	colecao = nova
	return Tabela.gravar(VISUAL, {"colecao": nova})


## A coluna "pecas" monta a pessoa com partes de modelos diferentes. Sem ela, vale a "aparencia", na coleção atual.
static func aparencia_de(npc: String) -> Node3D:
	var dados := dados_de(npc)
	if dados.has("pecas"):
		var montada := Montagem.montar(dados.pecas, dados.get("cores", {}), dados.get("medidas", {}))
		montada.name = "Aparencia"
		return montada
	for pasta: String in [colecao, COLECAO_BASE]:
		var caminho := "%s%s/%s.tscn" % [COLECOES, pasta, dados.get("aparencia", "")]
		if ResourceLoader.exists(caminho):
			var aparencia := (load(caminho) as PackedScene).instantiate() as Node3D
			aparencia.name = "Aparencia"
			return aparencia
	push_error("%s está sem aparência" % npc)
	return null


## Corpo, molde e aparência, pronto para entrar no mapa.
static func criar(npc: String) -> Node3D:
	var dados := dados_de(npc)
	var aparencia := aparencia_de(npc)
	if aparencia == null:
		return null
	var corpo := (load(CORPO) as PackedScene).instantiate() as Node3D
	corpo.name = npc
	corpo.add_child(aparencia)
	if not Engine.is_editor_hint():
		for coluna in DO_VISUAL:
			dados.erase(coluna)
		Tabela.aplicar(dados, corpo)
	return corpo


## Os valores do molde, os dos pacotes por cima, e os da pessoa por cima de todos. Em peças, cores e medidas, ela diz só o que muda, e o resto vem do molde. Quem não tem nome próprio usa o do molde com o número.
static func dados_de(npc: String) -> Dictionary:
	var proprios: Dictionary = npcs[npc]
	if not moldes.has(proprios.molde):
		push_error("%s usa um molde que não existe: %s" % [npc, proprios.molde])
		return {}
	var dados := (moldes[proprios.molde] as Dictionary).duplicate()
	for pacote in pacotes_de(npc):
		dados.merge(pacotes[pacote], true)
	dados.erase(PEDE)
	for coluna: String in proprios:
		if dados.get(coluna) is Dictionary and proprios[coluna] is Dictionary:
			dados[coluna] = (dados[coluna] as Dictionary).merged(proprios[coluna], true)
		else:
			dados[coluna] = proprios[coluna]
	if not proprios.has("nome"):
		dados["nome"] = "%s %s" % [dados.get("nome", Textos.de("mundo.pessoa")), npc.trim_prefix("npc")]
	return dados


## Os do molde e os dela, somados: ter um pacote a mais não tira os outros.
static func pacotes_de(npc: String) -> Array[String]:
	var nomes: Array[String] = []
	for linha: Dictionary in [moldes[npcs[npc].molde], npcs[npc]]:
		for pacote: String in linha.get("pacotes", []):
			if not pacotes.has(pacote):
				push_error("%s usa um pacote que não existe: %s" % [npc, pacote])
			elif pacote not in nomes:
				nomes.append(pacote)
	return nomes


## De onde vem cada coluna dela: DELA, o nome do pacote ou DO_MOLDE.
static func origem_de(npc: String) -> Dictionary:
	var origem := {}
	for coluna: String in moldes[npcs[npc].molde]:
		origem[coluna] = DO_MOLDE
	for pacote in pacotes_de(npc):
		for coluna: String in pacotes[pacote]:
			origem[coluna] = pacote
	for coluna: String in npcs[npc]:
		origem[coluna] = DELA
	return origem


## A rotina de quem anda por conta própria, ou vazio para ficar parado. Quem nunca teve uma passeia.
static func rotina_de(npc: String, anda: bool) -> String:
	if not anda:
		return ""
	var do_molde: String = moldes[npcs[npc].molde].get("rotina", "")
	return do_molde if do_molde != "" else ROTINA_COMUM


## Só escreve na linha da pessoa o que for diferente do molde.
static func mudar_rotina(npc: String, rotina: String) -> void:
	npcs[npc].erase("rotina")
	if rotina != moldes[npcs[npc].molde].get("rotina", ""):
		npcs[npc]["rotina"] = rotina


## Só escreve na linha da pessoa a peça que for diferente da do molde. Vazio é ficar sem ela.
static func mudar_peca(npc: String, parte: String, modelo: String) -> void:
	var proprias: Dictionary = npcs[npc].get("pecas", {})
	proprias.erase(parte)
	if modelo != moldes[npcs[npc].molde].get("pecas", {}).get(parte, ""):
		proprias[parte] = modelo
	npcs[npc]["pecas"] = proprias
	if proprias.is_empty():
		npcs[npc].erase("pecas")


## Acrescenta uma pessoa nova à tabela e devolve o nome dela.
## Uma linha nunca é apagada, então um número nunca é usado duas vezes.
static func nova(dados: Dictionary) -> String:
	var npc := "npc%02d" % (npcs.size() + 1)
	npcs[npc] = dados
	return npc
