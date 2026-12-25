class_name Arranque
extends RefCounted
## Os movimentos entre estar parada e andar ou correr: começar e parar. Só para o modelo que os sabe, e enquanto duram a pessoa anda na rapidez deles: ver Passo.
## É uma parte do AnimadorHumano, que toca o movimento. Tecla nova vale na hora: nada aqui espera acabar.

## Quem não saiu do lugar neste tempo, em segundos, está contra uma parede.
const TEMPO_DE_SAIR := 0.15
## Abaixo desta parte do passo andando, quem para já não tem embalo para o movimento, e quem volta a andar começa de novo.
const COM_EMBALO := 0.5
## Em que pedaço do movimento, em segundos, se mede a rapidez.
const PEDACO := 0.05

## "passo": "andar" ou "correr". "quando": "comecar" ou "parar". "desde": em que ponto começa, de 0 a 1. "fase_no_fim": em que ponto desse passo o pé está quando ele acaba.
static var tabela: Dictionary = Tabela.ler("res://dados/arranques.json")

## Se vale agora, e o passo que a pessoa quer dar, ou vazio para parar. Quem diz é o Humano.
var livre := false
var quer := ""

var _animador: AnimadorHumano


func _init(animador: AnimadorHumano) -> void:
	_animador = animador


func ativo() -> bool:
	return tabela.has(_animador.acao)


func sabe(passo: String) -> bool:
	return tabela.keys().any(func(nome: String) -> bool: return tabela[nome].passo == passo and _animador.aparencia.sabe(nome))


## A do corpo neste ponto do movimento, em m/s.
func rapidez() -> float:
	var acao := _animador.acao
	var dura := _animador.aparencia.duracao(acao)
	var ate := minf(_animador.instante() + PEDACO, dura)
	return (_animador.aparencia.caminho(acao, ate / dura).x - _animador.aparencia.caminho(acao, (ate - PEDACO) / dura).x) / PEDACO * _linha(acao).ritmo


## Começa, continua ou larga o movimento. Devolve se o corpo está nele.
func seguir(rapidez_do_corpo: float) -> bool:
	if not livre:
		return false
	var parada := rapidez_do_corpo <= AnimadorHumano.PARADA
	if not ativo():
		var passo := _animador.acao
		if quer != "" and (_animador.parada() and rapidez_do_corpo > 0.0 or _animador.acao == "andar" and parada): # a meia-volta para no meio, e sai de novo
			return _tocar("comecar", quer)
		return quer == "" and passo in ["andar", "correr"] and _embalada(rapidez_do_corpo, passo) and _tocar("parar", passo)
	if not _animador.tocando():
		return false
	var linha: Dictionary = tabela[_animador.acao]
	var comecando: bool = linha.quando == "comecar"
	if comecando and quer != "" and quer != linha.passo:
		return false
	if comecando == (quer != ""):
		return not comecando or not parada or _animador.instante() < TEMPO_DE_SAIR
	if comecando:
		return _embalada(rapidez_do_corpo, linha.passo) and _tocar("parar", linha.passo)
	return not _embalada(rapidez_do_corpo, quer) and _tocar("comecar", quer)


func _embalada(rapidez_do_corpo: float, passo: String) -> bool:
	return rapidez_do_corpo > (_animador.aparencia.passo_correndo if passo == "correr" else _animador.aparencia.passo_andando) * COM_EMBALO


## Em que ponto do passo o pé está neste segundo do movimento, de 0 a 1.
func fase(nome: String, segundo: float) -> float:
	return fposmod(_linha(nome).fase_no_fim - (_animador.aparencia.duracao(nome) - segundo) / _animador.aparencia.duracao(tabela[nome].passo), 1.0)


## Dos movimentos deste tipo que o modelo sabe, o do pé mais perto de onde ele está.
func _tocar(quando: String, passo: String) -> bool:
	if quando == "parar" and _animador.misturando(): # de um pulo, por exemplo: três movimentos misturados davam um salto na mão
		return false
	var melhor := ""
	var falta := INF
	var agora := _animador.fase()
	for nome: String in tabela:
		if tabela[nome].quando != quando or tabela[nome].passo != passo or not _animador.aparencia.sabe(nome):
			continue
		var longe := absf(wrapf(fase(nome, _linha(nome).desde * _animador.aparencia.duracao(nome)) - agora, -0.5, 0.5))
		if longe < falta:
			melhor = nome
			falta = longe
	if melhor != "":
		_animador.tocar_desde(melhor, _linha(melhor).ritmo, _linha(melhor).desde)
	return melhor != ""


## Outra gravação tem outros tempos: ver "do_corpo", em dados/arranques.json.
func _linha(nome: String) -> Dictionary:
	return _animador.aparencia.no_corpo(tabela[nome])
