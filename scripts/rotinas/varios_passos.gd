extends Rotina
## Uma ordem com vários passos, cada um uma rotina que já existe: "pegue a enxada, vá até Z e use".
## Quem cumpre é a Cabeca: ela faz um passo por vez, vai ao próximo quando ele dá certo, e para se ele não der.

## Os que faltam, a começar pelo que está sendo feito.
var passos: Array[Rotina] = []
var feitos := 0


func decidir(cabeca: Cabeca) -> void:
	cabeca.seguir_lista(self)


## "Parei no passo 2 de 3."
func onde_parou() -> String:
	return Textos.de("falas.parei_no_passo", [feitos + 1, feitos + passos.size()])


## Só dura até a primeira decisão. Depois quem responde às perguntas da Paciencia é o passo.
func o_que_falta(_cabeca: Cabeca) -> Array:
	return []


func pausa(_humano: Humano) -> float:
	return 0.0


## O resto se confere na hora de cada passo: um pode depender do que o outro fez.
func impedimento(quem: Humano) -> String:
	return passos[0].impedimento(quem)


func pedido() -> String:
	return (" %s " % Textos.de("falas.depois")).join(passos.map(func(passo: Rotina) -> String: return passo.pedido()))


func resposta() -> String:
	return Textos.de("falas.certo_passos", [passos.size()])


func guardar(mundo: Mundo) -> Dictionary:
	return {"feitos": feitos, "passos": passos.map(func(passo: Rotina) -> Dictionary: return passo.para_guardar(mundo))}


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	feitos = int(estado.feitos)
	for guardado: Dictionary in estado.passos:
		passos.append(Rotina.de_guardada(guardado, mundo))
	return not null in passos
