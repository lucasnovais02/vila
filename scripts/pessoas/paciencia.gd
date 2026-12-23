class_name Paciencia
extends RefCounted
## Decide se a pessoa está avançando no que a rotina quer, e não só se ela se mexe: rodear alguém é não avançar.
## A rotina diz a etapa, com o que ela é e quanto falta. Cada etapa tem uma linha em dados/paciencia.json:
## os "segundos" sem avançar, um número ou dois para sortear entre eles; quantas "vezes" isso pode acontecer, com uma
## nova tentativa entre elas, antes de desistir; e o "avanco", quanto o que falta precisa diminuir para contar.

enum Andamento { AVANCA, TENTA_DE_NOVO, DESISTE }

static var tabela: Dictionary = Tabela.ler("res://dados/paciencia.json")

## Uma conta por etapa e alvo. Quem fica indo e voltando entre duas etapas não começa do zero em cada uma.
var _contas: Dictionary[String, Dictionary] = {}


## Quanto tempo se espera em uma etapa.
static func segundos_de(etapa: String) -> float:
	var quanto: Variant = tabela[etapa].segundos
	return randf_range(quanto[0], quanto[1]) if quanto is Array else float(quanto)


func esquecer() -> void:
	_contas.clear()


## "espera" é o que Rotina.o_que_falta devolve. Vazio quer dizer que não falta nada, e as contas recomeçam.
func passar(segundos: float, espera: Array) -> Andamento:
	if espera.is_empty():
		esquecer()
		return Andamento.AVANCA
	var linha: Dictionary = tabela[espera[0]]
	var falta: float = espera[2]
	if falta == INF: # os caminhos ainda estão sendo calculados
		return Andamento.AVANCA
	var nome := "%s %s" % [espera[0], espera[1]]
	if not _contas.has(nome):
		_contas[nome] = {"parada": 0.0, "vezes": 0, "menor": falta, "menor_de_todas": falta,
				"limite": espera[3] if espera.size() > 3 else segundos_de(espera[0])}
		return Andamento.AVANCA
	var conta := _contas[nome]
	conta.parada += segundos
	if falta < conta.menor - linha.get("avanco", 0.0):
		conta.menor = falta
		conta.parada = 0.0
		if falta < conta.menor_de_todas:
			conta.menor_de_todas = falta
			conta.vezes = 0
	if conta.parada <= conta.limite:
		return Andamento.AVANCA
	conta.parada = 0.0
	conta.vezes += 1
	conta.menor = falta # a nova tentativa pode ser por um caminho mais comprido
	if conta.vezes < linha.get("vezes", 1):
		return Andamento.TENTA_DE_NOVO
	esquecer()
	return Andamento.DESISTE
