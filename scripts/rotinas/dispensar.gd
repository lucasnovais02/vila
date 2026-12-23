extends Rotina
## "Pare de me seguir" e "Pode ir": a pessoa deixa de seguir alguém, ou de esperar, e volta a fazer o que quiser.

## Quem ela deve parar de seguir. Sem ninguém, é parar de esperar.
var lider: Humano


func cumprir_ja(cabeca: Cabeca) -> bool:
	cabeca.liberar()
	return true


## Quando o recado chega, ela já pode estar em outra coisa, e essa não se perde.
func impedimento(quem: Humano) -> String:
	if lider == null:
		return "" if quem.cabeca.esta_esperando() else "Não estou esperando."
	return "" if quem.cabeca.esta_seguindo(lider) else "Não estou seguindo %s." % lider.nome


func pedido() -> String:
	return "Pare de seguir %s." % lider.nome if lider != null else "Pode ir."


func resposta() -> String:
	return "Está bem."


func guardar(mundo: Mundo) -> Dictionary:
	return {"lider": mundo.id_de(lider)} if lider != null else {}


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	lider = mundo.item_de(int(estado.get("lider", 0))) as Humano
	return lider != null or not estado.has("lider")
