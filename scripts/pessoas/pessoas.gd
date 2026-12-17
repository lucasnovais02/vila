@tool
class_name Pessoas
## Cria as pessoas a partir de duas tabelas:
## dados/npcs.json diz quem a pessoa é, e dados/moldes.json diz como ela é.
## O NPC aponta para um molde, e o que estiver na linha dele vale por cima.

const MOLDES := "res://dados/moldes.json"
const NPCS := "res://dados/npcs.json"
const CORPO := "res://cenas/pessoas/humano.tscn"
const APARENCIAS := "res://cenas/aparencias/%s.tscn"

static var moldes: Dictionary = {}
static var npcs: Dictionary = {}


## Lê as tabelas de novo. O Mundo chama ao abrir.
static func carregar() -> void:
	moldes = Tabela.ler(MOLDES)
	npcs = Tabela.ler(NPCS)


static func gravar() -> bool:
	return Tabela.gravar(NPCS, npcs)


static func existe(npc: String) -> bool:
	return npcs.has(npc)


## Corpo, molde e aparência, pronto para entrar no mapa.
static func criar(npc: String) -> Node3D:
	var dados := dados_de(npc)
	var cena := load(APARENCIAS % dados.get("aparencia", "")) as PackedScene
	if cena == null:
		push_error("%s está sem aparência" % npc)
		return null
	var corpo := (load(CORPO) as PackedScene).instantiate() as Node3D
	corpo.name = npc
	var aparencia := cena.instantiate()
	aparencia.name = "Aparencia"
	corpo.add_child(aparencia)
	if not Engine.is_editor_hint():
		dados.erase("aparencia")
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
