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

## Quem freia com todo o peso: quantos graus o tronco deita para trás, e quantos metros o quadril desce e fica para trás.
const DEITA := 20.0
const DESCE := 0.06
const RECUA := 0.05
## Com que pressa o peso vai para trás e volta.
const PESA := 16.0
const ALIVIA := 7.0
const PEDIDO_VALE := 0.04
## Com este peso, o pé já está no chão.
const PESO_DE_PISAR := 0.4

static var ligada := true

var _pessoa: Node3D
var _pes: Dictionary[String, Pe] = {}
## Há uma troca, ou um pé ainda seguro depois dela.
var _segurando := false
## Quanto falta da mistura, em segundos.
var _falta := 0.0
## O movimento novo anda: então ele mesmo levanta o pé.
var _anda := false
## Contra que rumo está o peso, no mundo, e quanto, de 0 a 1. E o que se pediu, e por quantos segundos ainda vale.
var _peso := Vector3.ZERO
var _peso_pedido := Vector3.ZERO
var _pedido_vale := 0.0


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
	_falta = maxf(_falta, segundos) if anda and _anda else segundos
	_anda = anda
	if _segurando or not ligada:
		return
	_segurando = true
	for lado: String in Braco.LADOS:
		if not _pes.has(lado):
			_pes[lado] = Pe.new()
			_pes[lado].chao = _altura_em_pe(lado)
		_pes[lado].estado = Estado.LIVRE
		_pes[lado].ponta = _ponta(lado) - andou
	active = true


## Freando para este rumo, no mundo, com a força de 0 a 1. Vale por um instante: quem freia chama a cada passo da física, e a tela pode mostrar vários quadros entre dois deles.
func pesar(contra: Vector3) -> void:
	if ligada:
		_peso_pedido = contra
		_pedido_vale = PEDIDO_VALE
		active = true


## A pessoa saiu do chão, ou começou um movimento do corpo todo.
func soltar() -> void:
	_falta = 0.0
	for pe: Pe in _pes.values():
		if pe.estado == Estado.PRESO:
			_dar_passo(pe)


func _process_modification_with_delta(delta: float) -> void:
	_pesar(delta)
	_falta -= delta
	var presos := false
	for lado: String in _pes.keys() if _segurando else []:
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
	_segurando = presos or _falta > 0.0
	active = _segurando or _peso != Vector3.ZERO


## O quadril desce e fica para trás, o tronco deita, e os pés continuam onde o movimento os pôs. Se os dois estão no ar, como no meio da passada, o corpo todo desce até um pisar.
func _pesar(delta: float) -> void:
	_pedido_vale -= delta
	if _pedido_vale <= 0.0:
		_peso_pedido = Vector3.ZERO
	_peso = _peso.lerp(_peso_pedido, 1.0 - exp(-(PESA if _peso_pedido != Vector3.ZERO else ALIVIA) * delta))
	if _peso_pedido == Vector3.ZERO and _peso.length() < 0.01:
		_peso = Vector3.ZERO
	if _peso == Vector3.ZERO:
		return
	var esqueleto := get_skeleton()
	var no_ar := INF
	for lado: String in Braco.LADOS:
		no_ar = minf(no_ar, _ponta(lado).y - _pessoa.global_position.y - _altura_em_pe(lado))
	var desce := Vector3.DOWN * maxf(no_ar, 0.0) * minf(_peso.length() / PESO_DE_PISAR, 1.0)
	var antes := {}
	for lado: String in Braco.LADOS:
		antes[lado] = _onde(esqueleto, "Foot" + lado)
		antes[lado].origin += esqueleto.global_basis.inverse() * desce
	var do_mundo := esqueleto.global_transform.affine_inverse()
	var quadril := esqueleto.find_bone("Hips")
	var pose := esqueleto.get_bone_global_pose(quadril)
	pose.origin += do_mundo.basis * (-_peso * RECUA + Vector3.DOWN * DESCE * _peso.length() + desce)
	esqueleto.set_bone_global_pose(quadril, pose)
	var tronco := esqueleto.find_bone("Spine")
	var eixo := (do_mundo.basis * _peso.cross(Vector3.UP)).normalized()
	Braco.por_giro(esqueleto, tronco, Quaternion(eixo, deg_to_rad(DEITA) * _peso.length()) * esqueleto.get_bone_global_pose(tronco).basis.get_rotation_quaternion())
	for lado: String in antes:
		_por_o_pe(lado, antes[lado])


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


func _altura_em_pe(lado: String) -> float:
	var esqueleto := get_skeleton()
	return esqueleto.get_bone_global_rest(esqueleto.find_bone("Toe" + lado)).origin.y * esqueleto.global_basis.get_scale().y


func _ponta(lado: String) -> Vector3:
	var esqueleto := get_skeleton()
	return esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("Toe" + lado)).origin


func _levar(lado: String, quanto: Vector3) -> void:
	var esqueleto := get_skeleton()
	var antes := _onde(esqueleto, "Foot" + lado)
	antes.origin += esqueleto.global_basis.inverse() * quanto
	_por_o_pe(lado, antes)


static func _onde(esqueleto: Skeleton3D, osso: String) -> Transform3D:
	return esqueleto.get_bone_global_pose(esqueleto.find_bone(osso))


## O tornozelo vai para este lugar, com este giro, no espaço do esqueleto, e a perna se dobra para isso.
func _por_o_pe(lado: String, lugar: Transform3D) -> void:
	var esqueleto := get_skeleton()
	var pe := esqueleto.find_bone("Foot" + lado)
	Braco.alcancar(esqueleto, esqueleto.find_bone("Thigh" + lado), esqueleto.find_bone("Shin" + lado), pe, lugar.origin, Braco.para_o_joelho(esqueleto, lado))
	Braco.por_giro(esqueleto, pe, lugar.basis.get_rotation_quaternion())
	Braco.meio_dobrar(esqueleto, lado, Braco.MEIAS_DA_PERNA)
