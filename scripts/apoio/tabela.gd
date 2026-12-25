@tool
class_name Tabela
## Lê e grava as tabelas de dados/, em que cada linha tem um nome e seus valores.

## A linha com esta coluna existe só para outras dizerem "como": quem lê a tabela não a vê.
const SO_PAI := "so_pai"


static func ler(caminho: String) -> Dictionary:
	# Sem cache, para sempre ver o que está no disco agora.
	var arquivo := ResourceLoader.load(caminho, "", ResourceLoader.CACHE_MODE_IGNORE) as JSON
	if arquivo == null or not arquivo.data is Dictionary:
		push_error("Não consegui ler a tabela %s" % caminho)
		return {}
	var linhas: Dictionary = arquivo.data
	var so_pais := linhas.keys().filter(func(nome: String) -> bool: return linhas[nome] is Dictionary and linhas[nome].has(SO_PAI))
	for nome: String in linhas:
		linhas[nome] = _herdar(linhas, linhas[nome])
	for nome: String in so_pais:
		linhas.erase(nome)
	return linhas


## Uma linha com "como" é igual à do nome que está ali, e só diz o que muda: um corpo novo não copia a tabela do anterior. É a mesma regra do tabelas.mjs.
static func _herdar(linhas: Dictionary, linha: Variant) -> Variant:
	if not linha is Dictionary or not linha.has("como"):
		return linha
	var dele: Dictionary = (_herdar(linhas, linhas[linha.como]) as Dictionary).merged(linha, true)
	dele.erase("como")
	dele.erase(SO_PAI)
	return dele


## Uma linha por item, para o Git mostrar só o que mudou.
static func gravar(caminho: String, linhas: Dictionary) -> bool:
	var textos := PackedStringArray()
	for nome: String in linhas:
		textos.append("\t%s: %s" % [JSON.stringify(nome), JSON.stringify(linhas[nome], "", false)])
	return gravar_texto(caminho, "{\n" + ",\n".join(textos) + "\n}\n")


## Grava primeiro em um arquivo ao lado, para uma falha no meio não estragar o que já existia.
static func gravar_texto(caminho: String, texto: String) -> bool:
	var provisorio := caminho + ".tmp"
	var arquivo := FileAccess.open(provisorio, FileAccess.WRITE)
	var gravou := arquivo != null and arquivo.store_string(texto)
	if arquivo != null:
		arquivo.close()
	if not gravou or DirAccess.rename_absolute(provisorio, caminho) != OK:
		push_error("Não consegui gravar %s" % caminho)
		return false
	return true


## Passa os valores de uma linha para as propriedades de mesmo nome do objeto.
## Coluna nova na tabela funciona sozinha, desde que a propriedade exista.
static func aplicar(valores: Dictionary, objeto: Object) -> void:
	for nome: String in valores:
		if nome in objeto:
			objeto.set(nome, valores[nome])
		else:
			push_error("A tabela tem uma coluna desconhecida: %s" % nome)
