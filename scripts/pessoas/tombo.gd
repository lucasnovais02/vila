class_name Tombo
extends Node
## Quando a pessoa perde o equilíbrio: amortece uma queda, balança com um golpe, ou vai ao chão e levanta.
## Enquanto dura, ela não anda nem obedece. Quem morre cai e fica.

## Metros de queda. Menos que o primeiro, nem se nota.
const QUEDA_QUE_AMORTECE := 1.0
const QUEDA_QUE_DERRUBA := 3.0
const TEMPO_NO_CHAO := 1.0
const RITMO_DE_LEVANTAR := 1.5
## De costas ou de bruços: o movimento de cair e o de levantar dali.
const QUEDAS := {false: ["morrer", "levantar"], true: ["cair_de_frente", "levantar_de_brucos"]}
## Para o modelo que não sabe o movimento: fica parado este tempo, em segundos.
const TEMPO_SEM_MOVIMENTO := 0.6

@export var humano: Humano

## O que ainda falta fazer, na ordem: [movimento, ritmo, segundos parado no fim].
var _passos: Array[Array] = []
var _falta := 0.0
var _no_chao := false
var _de_brucos := false


func _ready() -> void:
	set_physics_process(false)


func preso() -> bool:
	return is_physics_processing()


## Caída, ou se levantando. Não dá para ser derrubada de novo.
func no_chao() -> bool:
	return _no_chao


func cair_de(altura: float) -> void:
	if altura >= QUEDA_QUE_DERRUBA:
		derrubar()
	elif altura >= QUEDA_QUE_AMORTECE:
		_comecar([["aterrissar", 1.0, 0.0]])


func balancar(reacao := "levar_golpe") -> void:
	_comecar([[reacao, 1.3, 0.0]])


## Larga tudo, cai e depois levanta sozinha. Empurrada pelas costas, cai de bruços.
func derrubar(de_brucos := false) -> void:
	humano.parar_tudo()
	_de_brucos = de_brucos
	_comecar([[QUEDAS[de_brucos][0], 1.2, TEMPO_NO_CHAO], [QUEDAS[de_brucos][1], RITMO_DE_LEVANTAR, 0.0]])
	_no_chao = true


func morrer(de_brucos := false) -> void:
	humano.parar_tudo()
	_de_brucos = de_brucos
	_comecar([[QUEDAS[de_brucos][0], 1.2, INF]])
	_no_chao = true


## Para quem estava caído de vez. Com o jogo parado, levanta na hora.
func levantar() -> void:
	if get_tree().paused:
		cancelar()
		humano.animador.ficar_ja("parado")
	else:
		_comecar([[QUEDAS[_de_brucos][1], RITMO_DE_LEVANTAR, 0.0]])
		_no_chao = true


## O hitstop: o movimento de cair ou balançar espera, e o relógio também.
func parar(segundos: float) -> void:
	if preso():
		_falta += segundos


func cancelar() -> void:
	if preso():
		_passos.clear()
		_acabar()


func _comecar(passos: Array[Array]) -> void:
	_no_chao = false
	humano.manobra.cancelar()
	humano.luta.interromper()
	humano.uso.interromper()
	humano.em_pe()
	_passos = passos
	set_physics_process(true)
	_proximo()


func _proximo() -> void:
	var passo: Array = _passos.pop_front()
	var dura := humano.animador.fazer(passo[0], passo[1])
	_falta = (dura if dura > 0.0 else TEMPO_SEM_MOVIMENTO) + passo[2]
	humano.cabeca.esperar_um_pouco(_falta)


func _physics_process(delta: float) -> void:
	_falta -= delta
	if _falta > 0.0:
		return
	if _passos.is_empty():
		_acabar()
	else:
		_proximo()


func _acabar() -> void:
	_no_chao = false
	set_physics_process(false)
	humano.animador.terminar()
