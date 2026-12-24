class_name Fala
extends Rotulo
## O que a pessoa diz, em cima da cabeça. Some sozinho, e frase comprida fica mais tempo.

const TEMPO := 1.5
## Quem está falando agora. Assim quem quer ouvir não precisa procurar em todo mundo.
const FALANDO := "falando"
const TEMPO_POR_LETRA := 0.05

var _proxima := 0


func dizer(o_que: String) -> void:
	text = o_que
	show()
	add_to_group(FALANDO)
	$Tempo.start(TEMPO + TEMPO_POR_LETRA * o_que.length())


func calar() -> void:
	hide()


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_VISIBILITY_CHANGED and not visible and is_inside_tree():
		remove_from_group(FALANDO)


func ativa() -> bool:
	return visible


## Falando mesmo: depois disso a frase só fica à vista mais um pouco.
func mexe_a_boca() -> bool:
	return visible and $Tempo.time_left > TEMPO


## Diz a próxima das frases, e depois da última volta para a primeira.
func responder(frases: Array) -> void:
	if not frases.is_empty():
		dizer(frases[_proxima % frases.size()])
		_proxima += 1


func guardar() -> int:
	return _proxima


func restaurar(proxima: int) -> void:
	_proxima = proxima
