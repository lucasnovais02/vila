@tool
class_name Quadrados
## O mapa é uma lista de quadrados iguais, lado a lado, em quadrados.json. Aqui se pergunta onde cada um fica e o que está dentro do mapa.
## A casa é a posição do quadrado na grade: (1, 0) é o vizinho do leste, e (0, -1), o do norte.

const ARQUIVO := "res://dados/quadrados.json"
const MODELOS := "res://vila_modelos/cenario/quadrados/"
const VIZINHOS: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
## Metros da beira do mapa até onde dá para ir ou colocar coisas. As paredes ficam logo depois.
const MARGEM := 0.99
## Para a conta com vírgula não deixar de fora o que está bem no limite.
const TOLERANCIA := 0.001

## Metros.
static var lado := 0.0
## Casa → a linha da tabela.
static var _linhas: Dictionary[Vector2i, Dictionary] = {}


static func carregar() -> void:
	var tabela := Tabela.ler(ARQUIVO)
	lado = tabela.lado * Medidas.CUBO_DO_CENARIO
	_linhas.clear()
	for linha: Dictionary in tabela.quadrados:
		_linhas[Vector2i(int(linha.x), int(linha.z))] = linha


static func casas() -> Array[Vector2i]:
	return _linhas.keys()


static func existe(casa: Vector2i) -> bool:
	return _linhas.has(casa)


static func nome(casa: Vector2i) -> String:
	return _linhas[casa].nome


## A cena do chão deste quadrado.
static func chao(casa: Vector2i) -> String:
	return _linhas[casa].get("chao", MODELOS + nome(casa) + ".glb")


## O arquivo de capim, flores e pedrinhas. Um chão feito à mão pode não ter.
static func enfeites(casa: Vector2i) -> String:
	return MODELOS + nome(casa) + ".json"


static func centro(casa: Vector2i) -> Vector3:
	return Vector3(casa.x, 0.0, casa.y) * lado


static func casa_de(lugar: Vector3) -> Vector2i:
	return Vector2i(roundi(lugar.x / lado), roundi(lugar.z / lado))


## Se o lugar está no mapa, a pelo menos esta distância da beira.
static func dentro(lugar: Vector3, margem := MARGEM) -> bool:
	for canto: Vector3 in [Vector3(1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, 1), Vector3(-1, 0, -1)]:
		if not existe(casa_de(lugar + canto * (margem - TOLERANCIA))):
			return false
	return true


## O lugar mais perto deste que está dentro do mapa.
static func prender(lugar: Vector3, margem := MARGEM) -> Vector3:
	if dentro(lugar, margem):
		return lugar
	var preso := lugar
	var menor := INF
	for casa in _linhas:
		var meio := centro(casa)
		# em um canto por onde o mapa faz a curva, os dois vizinhos existem e o da diagonal não: aí é um lado ou o outro que recua
		for recuo: Vector2 in [Vector2.ZERO, Vector2(margem, 0), Vector2(0, margem)]:
			var de := Vector2(maxf(recuo.x, _recuo(casa + Vector2i.LEFT, margem)), maxf(recuo.y, _recuo(casa + Vector2i.UP, margem)))
			var ate := Vector2(maxf(recuo.x, _recuo(casa + Vector2i.RIGHT, margem)), maxf(recuo.y, _recuo(casa + Vector2i.DOWN, margem)))
			var ponto := Vector3(
					clampf(lugar.x, meio.x - lado / 2.0 + de.x, meio.x + lado / 2.0 - ate.x), lugar.y,
					clampf(lugar.z, meio.z - lado / 2.0 + de.y, meio.z + lado / 2.0 - ate.y))
			if ponto.distance_to(lugar) < menor and dentro(ponto, margem):
				menor = ponto.distance_to(lugar)
				preso = ponto
	return preso


static func _recuo(vizinho: Vector2i, margem: float) -> float:
	return 0.0 if existe(vizinho) else margem
