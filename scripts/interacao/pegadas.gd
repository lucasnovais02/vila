@tool
class_name Pegadas
## Como cada coisa se segura. É a tabela pai das mãos, em três andares, e cada um só diz o que muda no de baixo:
##   a pegada, em dados/pegadas.json: como a mão fecha e onde o braço fica;
##   a classe do item, em dados/classes_de_item.json: a pegada dela, como se usa e os golpes;
##   o objeto, em dados/objetos_de_mao.json: a classe dele e, se for diferente, o que muda.
## Por cima vem o corpo: dados/encaixes.json diz os graus com que cada um encosta em cada coisa.

static var pegadas: Dictionary = Tabela.ler("res://dados/pegadas.json")
static var classes: Dictionary = Tabela.ler("res://dados/classes_de_item.json")
## Cada objeto já com o que vem da classe e da pegada.
static var objetos: Dictionary = _completar(Tabela.ler("res://dados/objetos_de_mao.json"))
## Quem grava é "rodar.mjs encaixar".
static var encaixes: Dictionary = Tabela.ler("res://dados/encaixes.json")


static func _completar(linhas: Dictionary) -> Dictionary:
	for tipo: String in linhas:
		linhas[tipo] = completa(linhas[tipo])
	return linhas


## A linha de um objeto com o que ele herda.
static func completa(linha: Dictionary) -> Dictionary:
	if not classes.has(linha.get("classe", "")):
		push_error("Classe de item desconhecida: %s" % linha)
		return linha
	var dele := linha.merged(classes[linha.classe])
	if not pegadas.has(dele.get("pegada", "")):
		push_error("Pegada desconhecida: %s" % dele)
		return dele
	return dele.merged(pegadas[dele.pegada])


## Os graus de cada junta para este corpo segurar um objeto, ou fazer uma pegada sem objeto, como o punho, e o "pulso", até onde ele dobra.
## Objeto que este corpo ainda não mediu usa a medida do que serve de "exemplo" da pegada.
static func da_mao(nome: String, corpo: String) -> Dictionary:
	var comum: Dictionary = objetos.get(nome, pegadas.get(nome, {}))
	var do_corpo: Dictionary = encaixes.get(corpo, {})
	var exemplo: String = comum.get("exemplo", nome)
	var dele: Dictionary = do_corpo.get(nome, do_corpo.get(exemplo, {}))
	var pulsos: Dictionary = do_corpo.get("pulso", {})
	var pulso: Variant = pulsos.get(nome, pulsos.get(exemplo))
	return dele.merged({"pulso": pulso} if pulso != null else {}).merged(comum)
