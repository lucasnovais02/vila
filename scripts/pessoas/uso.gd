class_name Uso
extends Node
## Usa o que está na mão: balança o graveto, bebe da caneca, capina com a enxada. O que cada objeto faz está em dados/objetos_de_mao.json.
## Há dois jeitos. "movimento" é do corpo todo. "poses" são do braço, e a pessoa continua andando, a não ser que seja "parada".

@export var humano: Humano

var _falta := 0.0
var _parada := false
var _do_corpo_todo := false
## O que falta fazer com o braço: [pose, segundos até chegar, segundos parado].
var _poses: Array = []


func _ready() -> void:
	set_physics_process(false)


func ativo() -> bool:
	return is_physics_processing()


## Quem usa parada não anda nem começa outra coisa.
func preso() -> bool:
	return ativo() and _parada


## O movimento leva os braços junto.
func do_corpo_todo() -> bool:
	return ativo() and _do_corpo_todo


## Devolve se começou.
func usar() -> bool:
	var objeto := humano.carregador.na_mao()
	if objeto == null or not objeto.dados().has("usar") or ativo():
		return false
	var como: Dictionary = objeto.dados().usar
	_do_corpo_todo = como.has("movimento")
	_parada = _do_corpo_todo or como.get("parada", false)
	if _parada:
		if not humano.pode_interagir() or not humano.em_pe():
			return false
		humano.luta.sair_da_guarda()
		humano.carregador.soltar_mao()
	elif humano.luta.em_guarda or humano.tombo.preso() or humano.manobra.preso():
		return false
	if _do_corpo_todo:
		if not humano.aparencia.sabe(como.movimento):
			humano.fala.dizer(Textos.de("falas.nao_sei_usar"))
			return false
		_falta = humano.animador.fazer(como.movimento, como.ritmo)
	else:
		_poses.clear()
		for vez in como.get("vezes", 1):
			_poses.append_array(como.poses)
		_proxima_pose()
	set_physics_process(true)
	humano.carregador.acertar()
	return true


## Para no meio, sem mexer no movimento: quem interrompe já começou outro.
func interromper() -> void:
	if ativo():
		_poses.clear()
		set_physics_process(false)
		humano.carregador.acertar()


func _proxima_pose() -> void:
	var passo: Array = _poses.pop_front()
	humano.aparencia.por_o_braco(passo[0], passo[1])
	_falta = passo[1] + passo[2]


func _physics_process(delta: float) -> void:
	_falta -= delta
	if _falta > 0.0:
		return
	if not _poses.is_empty():
		_proxima_pose()
		return
	interromper()
	if _do_corpo_todo:
		humano.animador.terminar()
