class_name Virada
extends RefCounted
## Virar no lugar, parada, pelo movimento gravado: os pés dão os passos, e o corpo gira junto com eles. Só para o modelo que sabe.
## É uma parte do Passo. Quem não sabe, ou tem pouco para virar, vira aos poucos com o pé firme, como antes.
## Tecla nova vale na hora: nada aqui espera acabar.

## Menos que isto, em radianos, não vale um passo.
const MENOR := deg_to_rad(50.0)
## O alvo mudou mais que isto no meio da virada: larga, e o resto se vira como der.
const MUDOU := deg_to_rad(20.0)

static var _tabela := Movimentos.viradas()

var _humano: Humano
var _nome := ""
var _de := 0.0
var _total := 0.0


func _init(humano: Humano) -> void:
	_humano = humano


## Vira mais um pouco, se a virada vale agora. "livre" é estar de pé, parada e sem mais nada a fazer.
func seguir(livre: bool) -> bool:
	var falta := _humano.passo.curva_que_falta()
	if _nome == "":
		if not livre or absf(falta) < MENOR or not _humano.animador.parada():
			return false
		_nome = _escolher(falta)
		if _nome == "":
			return false
		_de = _humano.rotation.y
		_total = falta
		_humano.animador.virando = true
		_humano.animador.comecar_passagem(_nome)
		return true
	var continua := _humano.animador.acao == _nome
	var acabou := continua and not _humano.animador.tocando()
	if acabou:
		_humano.rotation.y = _de + _total
	elif livre and continua and absf(angle_difference(_de + _total, _humano.rotation.y + falta)) < MUDOU:
		_humano.rotation.y = _de + _total * _humano.aparencia.virada(_nome, _humano.animador.instante() / _humano.aparencia.duracao(_nome))
		return true
	elif continua:
		_humano.animador.largar_passagem()
	_nome = ""
	_humano.animador.virando = false
	return acabou


## Das que o modelo sabe e viram para este lado, a de ângulo mais parecido.
func _escolher(falta: float) -> String:
	var melhor := ""
	for nome: String in _tabela:
		if signf(_tabela[nome]) == signf(falta) and _humano.aparencia.viram.has(nome) \
				and (melhor == "" or absf(_tabela[nome] - falta) < absf(_tabela[melhor] - falta)):
			melhor = nome
	return melhor
