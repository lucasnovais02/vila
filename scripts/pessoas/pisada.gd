class_name Pisada
extends SkeletonModifier3D
## O pé apoiado não arrasta quando um movimento vira outro. Na mistura, as pernas atravessam de uma pose à outra, e o pé ia junto, pelo chão.
## Enquanto a mistura dura, o pé que está no chão fica preso onde pisou, e a perna se dobra para isso. Ele se solta quando o movimento novo o levanta, ou com um passinho no ar.
## Só mexe para os lados: a altura e o giro do pé continuam os do movimento. Fora das trocas, não gasta nada.

enum Estado { LIVRE, PRESO, SOLTANDO }

## O pé está no chão até esta altura acima de onde a ponta dele fica com a pessoa em pé, em metros.
const APOIADO := 0.035
## Mais longe que isto de onde o movimento o quer, o pé preso se solta.
const LONGE := 0.32
## Parada, ou virando no lugar, um passinho já com esta distância, um pé de cada vez.
const LONGE_PARADA := 0.12
## Mais perto que isto, nem precisa de passinho.
const PERTO := 0.015
## O passinho: quanto dura e que altura alcança. Um passo curto sobe menos.
const TEMPO := 0.2
const ALTO := 0.07
const PASSO_CHEIO := 0.2
## Daí para cima, a pessoa mudou de lugar de uma vez, e o pé vai com ela.
const SALTO := 1.0

static var ligada := true

var _pessoa: Node3D
var _pes: Dictionary[String, Pe] = {}
## Quanto falta da mistura, em segundos.
var _falta := 0.0
## O movimento novo anda: então ele mesmo levanta o pé.
var _anda := false


class Pe:
	var estado := Estado.LIVRE
	## Onde a ponta do pé apareceu no último quadro, no mundo.
	var ponta := Vector3.ZERO
	## De onde o movimento quer o pé até onde ele fica, na horizontal.
	var fora := Vector3.ZERO
	## Do passinho: de quanto partiu, e há quanto tempo.
	var partiu := Vector3.ZERO
	var tempo := 0.0
	## A altura da ponta com a pessoa em pé.
	var chao := 0.0


static func serve(esqueleto: Skeleton3D) -> bool:
	return ["Thigh.L", "Shin.L", "Foot.L", "Toe.L"].all(func(osso: String) -> bool: return esqueleto.find_bone(osso) >= 0)


func _init(de_quem: Node3D = null) -> void:
	_pessoa = de_quem
	name = "Pisada"
	active = false


## Começa uma troca de movimento. "andou" é o que o corpo já andou desde que o último quadro apareceu.
func trocar(segundos: float, anda: bool, andou: Vector3) -> void:
	_falta = segundos
	_anda = anda
	if active or not ligada:
		return
	var esqueleto := get_skeleton()
	for lado: String in Braco.LADOS:
		if not _pes.has(lado):
			_pes[lado] = Pe.new()
			_pes[lado].chao = esqueleto.get_bone_global_rest(esqueleto.find_bone("Toe" + lado)).origin.y * esqueleto.global_basis.get_scale().y
		_pes[lado].estado = Estado.LIVRE
		_pes[lado].ponta = _ponta(lado) - andou
	active = true


## A pessoa saiu do chão, ou começou um movimento do corpo todo.
func soltar() -> void:
	_falta = 0.0
	for pe: Pe in _pes.values():
		if pe.estado == Estado.PRESO:
			_dar_passo(pe)


func _process_modification_with_delta(delta: float) -> void:
	_falta -= delta
	var presos := false
	for lado: String in _pes:
		var pe := _pes[lado]
		var quer := _ponta(lado)
		_decidir(pe, quer, quer.y - _pessoa.global_position.y < pe.chao + APOIADO)
		var sobe := 0.0
		if pe.estado == Estado.SOLTANDO:
			pe.tempo += delta
			var parte := minf(pe.tempo / TEMPO, 1.0)
			pe.fora = pe.partiu * (1.0 - smoothstep(0.0, 1.0, parte))
			sobe = sin(PI * parte) * ALTO * minf(pe.partiu.length() / PASSO_CHEIO, 1.0)
			if parte >= 1.0:
				pe.estado = Estado.LIVRE
		if pe.estado != Estado.LIVRE:
			_levar(lado, pe.fora + Vector3.UP * sobe)
			presos = true
		pe.ponta = quer + pe.fora
	active = presos or _falta > 0.0


func _decidir(pe: Pe, quer: Vector3, no_chao: bool) -> void:
	if pe.estado == Estado.LIVRE:
		pe.fora = Vector3.ZERO
		if no_chao and _falta > 0.0:
			pe.estado = Estado.PRESO
	if pe.estado != Estado.PRESO:
		return
	pe.fora = (pe.ponta - quer) * Vector3(1, 0, 1)
	var longe := pe.fora.length()
	if longe > SALTO:
		pe.estado = Estado.LIVRE
		pe.fora = Vector3.ZERO
	elif not no_chao or longe > LONGE or (_falta <= 0.0 and longe < PERTO) or (not _anda and (_falta <= 0.0 or longe > LONGE_PARADA) and _outro_firme(pe)):
		_dar_passo(pe)


## Parada, um pé de cada vez.
func _outro_firme(deste: Pe) -> bool:
	return _pes.values().all(func(pe: Pe) -> bool: return pe == deste or pe.estado != Estado.SOLTANDO)


func _dar_passo(pe: Pe) -> void:
	pe.estado = Estado.SOLTANDO
	pe.partiu = pe.fora
	pe.tempo = 0.0


func _ponta(lado: String) -> Vector3:
	var esqueleto := get_skeleton()
	return esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("Toe" + lado)).origin


func _levar(lado: String, quanto: Vector3) -> void:
	var esqueleto := get_skeleton()
	var pe := esqueleto.find_bone("Foot" + lado)
	var antes := esqueleto.get_bone_global_pose(pe)
	Braco.alcancar(esqueleto, esqueleto.find_bone("Thigh" + lado), esqueleto.find_bone("Shin" + lado), pe, antes.origin + esqueleto.global_basis.inverse() * quanto, Braco.para_o_joelho(esqueleto, lado))
	Braco.por_giro(esqueleto, pe, antes.basis.get_rotation_quaternion())
	Braco.meio_dobrar(esqueleto, lado, Braco.MEIAS_DA_PERNA)
