@tool
class_name Pessoas
## Cria as pessoas a partir de duas tabelas:
## dados/npcs.json diz quem a pessoa é, e dados/moldes.json diz como ela é.
## O NPC aponta para um molde, e o que estiver na linha dele vale por cima.

const MOLDES := "res://dados/moldes.json"
const NPCS := "res://dados/npcs.json"
const CORPO := "res://cenas/pessoas/humano.tscn"
## Cada pasta daqui é uma coleção: o mesmo elenco com outro visual. Trocar a palavra em visual.json troca a vila toda.
const COLECOES := "res://cenas/aparencias/"
const VISUAL := "res://dados/visual.json"
## Completa as outras: o que faltar em uma coleção usa o visual daqui.
const COLECAO_BASE := "vanilla"

static var moldes: Dictionary = {}
static var npcs: Dictionary = {}
static var colecao := COLECAO_BASE


## Lê as tabelas de novo. O Mundo chama ao abrir.
static func carregar() -> void:
	moldes = Tabela.ler(MOLDES)
	npcs = Tabela.ler(NPCS)
	colecao = Tabela.ler(VISUAL).get("colecao", COLECAO_BASE)


static func gravar() -> bool:
	return Tabela.gravar(NPCS, npcs)


static func existe(npc: String) -> bool:
	return npcs.has(npc)


## As coleções que vestem a vila: têm o visual de algum molde. As outras pastas são de pessoas avulsas.
static func colecoes() -> PackedStringArray:
	var nomes := PackedStringArray()
	for pasta in ResourceLoader.list_directory(COLECOES):
		if moldes.values().any(func(molde: Dictionary) -> bool: return ResourceLoader.exists("%s%s%s.tscn" % [COLECOES, pasta, molde.aparencia])):
			nomes.append(pasta.trim_suffix("/"))
	nomes.sort()
	return nomes


static func mudar_colecao(nova: String) -> bool:
	colecao = nova
	return Tabela.gravar(VISUAL, {"colecao": nova})


## A aparência da pessoa na coleção atual. A coluna "colecao" da tabela faz uma exceção só para ela.
static func aparencia_de(npc: String) -> Node3D:
	var dados := dados_de(npc)
	for pasta: String in [dados.get("colecao", colecao), COLECAO_BASE]:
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
		dados.erase("aparencia")
		dados.erase("colecao")
		dados.erase("molde")
		Tabela.aplicar(dados, corpo)
	return corpo


## Os valores do molde, com os da pessoa por cima. Quem não tem nome próprio usa o do molde com o número.
static func dados_de(npc: String) -> Dictionary:
	var proprios: Dictionary = npcs[npc]
	if not moldes.has(proprios.molde):
		push_error("%s usa um molde que não existe: %s" % [npc, proprios.molde])
		return {}
	var dados := (moldes[proprios.molde] as Dictionary).merged(proprios, true)
	if not proprios.has("nome"):
		dados["nome"] = "%s %s" % [dados.get("nome", "Pessoa"), npc.trim_prefix("npc")]
	return dados


## Acrescenta uma pessoa nova à tabela e devolve o nome dela.
## Uma linha nunca é apagada, então um número nunca é usado duas vezes.
static func nova(dados: Dictionary) -> String:
	var npc := "npc%02d" % (npcs.size() + 1)
	npcs[npc] = dados
	return npc
