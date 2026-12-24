class_name Pulo
extends RefCounted
## O pulo comum, no lugar, andando ou correndo. Escolhe o movimento pelo passo e pelo pé que está no chão, e perdoa quem aperta um instante cedo ou tarde.
## É uma parte do Passo, que diz quando a pessoa está no chão. Quem não sabe os movimentos de quem anda usa sempre o "pular".

## "tolerancia": segundos. "movimentos": de que "passo" cada um sai, a "fase" dele em que o pé larga o chão, em que parte do movimento a pessoa "pousa", e "sai", a fase de cada passo em que ela continua, de 0 a 1.
static var tabela: Dictionary = Tabela.ler("res://dados/pulos.json")

var _humano: Humano
## Passos da física: o último em que ela esteve no chão, e até quando vale o pedido feito no ar.
var _no_chao_em := -1000
var _pedido_ate := -1000
## Se saiu do chão pulando, e não caindo de uma beirada.
var _pulando := false


func _init(humano: Humano) -> void:
	_humano = humano


## Pula, ou guarda o pedido para daqui a pouco, se já está quase no chão. Quem chama já viu que ela pode.
func pular() -> void:
	if not _humano.is_on_floor() and (_pulando or _agora() - _no_chao_em > _passos(tabela.tolerancia.depois_da_beirada)):
		_pedido_ate = _agora() + _passos(tabela.tolerancia.antes_de_pousar)
		return
	_pedido_ate = -1000
	_pulando = true
	var gravidade := _humano.get_gravity().length()
	_humano.velocity.y = sqrt(2.0 * _humano.altura_do_pulo * gravidade)
	_humano.passo.saltou()
	_humano.animador.pular(2.0 * _humano.velocity.y / gravidade, _movimento())
	_humano.carregador.acertar()


## Chamada a cada passo da física.
func acompanhar() -> void:
	if _humano.is_on_floor() and _humano.velocity.y <= 0.0:
		_no_chao_em = _agora()
		_pulando = false


## Tocou o chão. Devolve se já pulou de novo, porque o pedido veio antes.
func pousou() -> bool:
	if _agora() > _pedido_ate:
		return false
	pular()
	return true


## O do passo que ela dá, com o pé que está mais perto de largar o chão.
func _movimento() -> String:
	var animador := _humano.animador
	var passo := animador.passo_de_agora()
	var melhor := "pular"
	var falta := INF
	for nome: String in tabela.movimentos:
		var linha: Dictionary = tabela.movimentos[nome]
		var longe := absf(wrapf(linha.fase - animador.fase(), -0.5, 0.5))
		if linha.passo == passo and longe < falta and _humano.aparencia.sabe(nome):
			melhor = nome
			falta = longe
	return melhor


static func _passos(segundos: float) -> int:
	return roundi(segundos * Engine.physics_ticks_per_second)


static func _agora() -> int:
	return Engine.get_physics_frames()
