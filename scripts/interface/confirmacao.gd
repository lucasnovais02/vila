class_name Confirmacao
## O botão que apaga ou perde algo pergunta no próprio texto, e só vale no segundo clique.

## O que espera o segundo clique, ou null.
var _botao: Button
var _texto := ""


func confirmou(botao: Button, pergunta: String) -> bool:
	if _botao == botao:
		return true
	esquecer()
	_botao = botao
	_texto = botao.text
	botao.text = pergunta
	return false


func esquecer() -> void:
	if _botao != null:
		_botao.text = _texto
	_botao = null
