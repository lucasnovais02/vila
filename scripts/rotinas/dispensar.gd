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
		return "" if quem.cabeca.esta_esperando() else Textos.de("falas.nao_espero")
	return "" if quem.cabeca.esta_seguindo(lider) else Textos.de("falas.nao_sigo", [lider.nome])


func pedido() -> String:
	return Textos.de("ordens.pare_de_seguir", [lider.nome]) if lider != null else Textos.de("ordens.pode_ir")


func resposta() -> String:
	return Textos.de("falas.esta_bem")


func guardar(mundo: Mundo) -> Dictionary:
	return {"lider": mundo.id_de(lider)} if lider != null else {}


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	lider = mundo.item_de(int(estado.get("lider", 0))) as Humano
	return lider != null or not estado.has("lider")
