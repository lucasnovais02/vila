@tool
class_name Textos
## Tudo o que o jogador lê, de dados/textos.json. A chave é "assunto.nome". Quem fala, pergunta ou mostra algo guarda a chave, e não a frase.
## Nas cenas, o texto do botão é a própria chave, e "preencher" a troca pela frase.

const ARQUIVO := "res://dados/textos.json"

static var _tabela: Dictionary = Tabela.ler(ARQUIVO)


static func tem(chave: String) -> bool:
	return _tabela.get(chave.get_slice(".", 0), {}).has(chave.get_slice(".", 1))


## "valores" entram no lugar dos %s e %d, na ordem.
static func de(chave: String, valores := []) -> String:
	if not tem(chave):
		push_error("Falta o texto %s em %s" % [chave, ARQUIVO])
		return chave
	var texto: String = _tabela[chave.get_slice(".", 0)][chave.get_slice(".", 1)]
	return texto if valores.is_empty() else texto % valores


## Põe as frases nos botões e textos de uma cena.
static func preencher(raiz: Node) -> void:
	for no in raiz.find_children("*", "Control", true, false):
		for propriedade: String in ["text", "placeholder_text"]:
			if propriedade in no and tem(no.get(propriedade)):
				no.set(propriedade, de(no.get(propriedade)))
