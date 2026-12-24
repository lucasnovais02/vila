class_name Tombo
extends Node
## Quando a pessoa perde o equilíbrio: amortece uma queda, balança com um golpe, ou vai ao chão e levanta.
## Enquanto dura, ela não anda nem obedece. Quem morre cai e fica.

## Metros de queda. Menos que o primeiro, nem se nota.
const QUEDA_QUE_AMORTECE := 1.0
const QUEDA_QUE_DERRUBA := 3.0
## Para o modelo que não sabe o movimento: fica parado este tempo, em segundos.
const TEMPO_SEM_MOVIMENTO := 0.6

@export var humano: Humano

## O que ainda falta fazer, na ordem: "movimento" e "ritmo". "ate" é a parte dele que se usa, e INF fica no fim para sempre. "solta" é em quantos segundos dá para sair dele.
var _passos: Array[Dictionary] = []
var _falta := 0.0
## Segundos até dar para sair do movimento de agora.
var _solta := INF
var _no_chao := false
## De costas ou de bruços: a linha de "tombo", em dados/combate.json.
var _queda := {}
## Até que passo da física ninguém acerta quem acabou de ficar em pé.
var _folga_ate := 0


func _ready() -> void:
	set_physics_process(false)


func preso() -> bool:
	return is_physics_processing()


## Caída, ou se levantando. Não dá para ser derrubada de novo.
func no_chao() -> bool:
	return _no_chao


## Já dá para se defender ou esquivar, e quem está acabando de levantar também pode andar.
func pode_sair() -> bool:
	return preso() and _passos.is_empty() and _solta <= 0.0


func falta_para_sair() -> float:
	return _solta if _passos.is_empty() else INF


## Acabou de ficar em pé.
func com_folga() -> bool:
	return Engine.get_physics_frames() < _folga_ate


func cair_de(altura: float) -> void:
	if altura >= QUEDA_QUE_DERRUBA:
		derrubar()
	elif altura >= QUEDA_QUE_AMORTECE:
		_comecar([{"movimento": "aterrissar", "ritmo": 1.0}])


## "balanco" diz o "ritmo" e quando "solta". Sem ele, vale o de dados/combate.json.
func balancar(reacao := "levar_golpe", balanco: Dictionary = Luta.regras.balanco) -> void:
	_comecar([balanco.merged({"movimento": reacao}).merged(humano.aparencia.no_corpo(Luta.regras.reacoes), true)])


## Larga tudo, cai e depois levanta sozinha. Empurrada pelas costas, cai de bruços.
func derrubar(de_brucos := false) -> void:
	_escolher(de_brucos)
	_comecar([{"movimento": _queda.cair, "ritmo": _queda.ritmo, "ate": _queda.ate}, _ao_levantar()])
	humano.velocity -= humano.global_basis.z * _queda.get("empurra", 0.0) # na gravação que cai no lugar, é o corpo que vai para trás
	_no_chao = true


func morrer(de_brucos := false) -> void:
	_escolher(de_brucos)
	_comecar([{"movimento": _queda.cair, "ritmo": _queda.ritmo, "ate": INF}])
	_no_chao = true


func _escolher(de_brucos: bool) -> void:
	humano.parar_tudo()
	_queda = humano.aparencia.no_corpo(Luta.regras.tombo.de_brucos if de_brucos else Luta.regras.tombo.de_costas)


## Para quem estava caído de vez. Com o jogo parado, levanta na hora.
func levantar() -> void:
	if get_tree().paused:
		cancelar()
		humano.animador.ficar_ja("parado")
	else:
		_comecar([_ao_levantar()])
		_no_chao = true


func _ao_levantar() -> Dictionary:
	return {"movimento": _queda.levantar, "ritmo": _queda.ritmo_de_levantar, "solta": _queda.solta}


## O hitstop: o movimento de cair ou balançar espera, e o relógio também.
func parar(segundos: float) -> void:
	if preso():
		_falta += segundos


func cancelar() -> void:
	if preso():
		_passos.clear()
		_acabar()


func _comecar(passos: Array[Dictionary]) -> void:
	_no_chao = false
	humano.manobra.cancelar()
	humano.luta.interromper()
	humano.uso.interromper()
	humano.arremesso.interromper()
	humano.em_pe()
	_passos = passos
	set_physics_process(true)
	_proximo()


func _proximo() -> void:
	var passo: Dictionary = _passos.pop_front()
	var dura := humano.animador.fazer(passo.movimento, passo.ritmo)
	_falta = (dura if dura > 0.0 else TEMPO_SEM_MOVIMENTO) * passo.get("ate", 1.0)
	_solta = passo.get("solta", INF)
	humano.cabeca.esperar_um_pouco(_falta)


func _physics_process(delta: float) -> void:
	_falta -= delta
	_solta -= delta
	if pode_sair():
		if _no_chao and humano.direcao != Vector3.ZERO:
			_acabar()
			return
		humano.luta.atender()
	if _falta > 0.0:
		return
	if _passos.is_empty():
		_acabar()
	else:
		_proximo()


func _acabar() -> void:
	if _no_chao:
		_folga_ate = Engine.get_physics_frames() + roundi(Luta.regras.tombo.folga * Engine.physics_ticks_per_second)
	_no_chao = false

	set_physics_process(false)
	humano.animador.terminar()
