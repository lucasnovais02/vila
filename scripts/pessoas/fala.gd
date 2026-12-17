class_name Fala
extends Rotulo
## O que a pessoa diz, em cima da cabeça. Some sozinho, e frase comprida fica mais tempo.

const TEMPO := 1.5
const TEMPO_POR_LETRA := 0.05

var _proxima := 0


func dizer(o_que: String) -> void:
	text = o_que
	show()
	$Tempo.start(TEMPO + TEMPO_POR_LETRA * o_que.length())


func calar() -> void:
	hide()


func ativa() -> bool:
	return visible


## Diz a próxima das frases, e depois da última volta para a primeira.
func responder(frases: Array) -> void:
	if not frases.is_empty():
		dizer(frases[_proxima % frases.size()])
		_proxima += 1


func guardar() -> int:
	return _proxima


func restaurar(proxima: int) -> void:
	_proxima = proxima
