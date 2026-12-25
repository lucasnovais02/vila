class_name Olhar
extends SkeletonModifier3D
## Vira a cabeça para um ponto, por cima do movimento que o corpo faz. O peito acompanha um pouco, e o pescoço, mais.
## Não decide para onde olhar: quem decide é a Atencao. Os números estão em dados/olhar.json.

const TABELA := "res://dados/olhar.json"

static var tabela: Dictionary = Tabela.ler(TABELA)

## Para onde olhar, no mundo, ou null para olhar para a frente. Olhando para a frente, a peça se desliga e não gasta nada.
var alvo: Variant = null:
	set(novo):
		alvo = novo
		if novo != null:
			active = true
## O giro de agora, em radianos: para o lado, em x, e para cima, em y. Chega no desejado como uma mola: acelera, freia e passa um pouco.
var giro := Vector2.ZERO
## O que o giro ainda não cobre: a cabeça está a caminho, ou o pescoço não chega lá. É dos olhos.
var falta := Vector2.ZERO
## Na luta, a cabeça é rápida. No resto, calma, como a de quem não tem pressa. Ideia do Overgrowth.
var rapida := false
## Falando, a cabeça balança de leve.
var falando := false

## O corpo está caído, levantando ou torto: conta a partir do peito e de para onde o rosto já aponta, e não da pessoa em pé.
var de_onde_esta := false
## De 0, a pessoa em pé, a 1, o peito: a troca é aos poucos.
var _do_peito := 0.0

## Quanto o alvo passa do limite do pescoço.
var _alem := Vector2.ZERO

## Para onde o movimento já vira o rosto, visto do peito.
var _ja := Vector2.ZERO

var _velocidade := Vector2.ZERO
var _relogio := 0.0

## Cujo +Z é a frente da pessoa, e +X a esquerda.
var _pessoa: Node3D
var _ossos: Dictionary[int, float] = {}
var _cabeca := -1
var _pescoco := -1
var _peito := -1


static func serve(esqueleto: Skeleton3D) -> bool:
	return (tabela.ossos as Dictionary).keys().all(func(osso: String) -> bool: return esqueleto.find_bone(osso) >= 0)


func _init(de_quem: Node3D = null) -> void:
	_pessoa = de_quem
	name = "Olhar"
	active = false


func _ready() -> void:
	var esqueleto := get_skeleton()
	for osso: String in tabela.ossos:
		_ossos[esqueleto.find_bone(osso)] = tabela.ossos[osso]
	_cabeca = esqueleto.find_bone("Head")
	_pescoco = esqueleto.find_bone("Neck")
	_peito = esqueleto.find_bone("Chest")


func _process_modification_with_delta(delta: float) -> void:
	var esqueleto := get_skeleton()
	_relogio += delta
	_do_peito = move_toward(_do_peito, 1.0 if de_onde_esta else 0.0, delta / tabela.do_peito.segundos)
	var em_pe := esqueleto.global_basis.orthonormalized().inverse() * _pessoa.global_basis.orthonormalized()
	var da_pessoa := em_pe if _do_peito == 0.0 else em_pe.slerp(_virou(esqueleto, _peito) * em_pe, _do_peito)
	var desejado := _desejado(esqueleto, em_pe, da_pessoa)
	if falando: # quatro ondas somadas, como no Overgrowth
		desejado += Vector2(sin(_relogio * 4.0) + sin(_relogio * 10.0), sin(_relogio * 5.0) + sin(_relogio * 12.0)) * tabela.balanco_falando
	var mola: Array = tabela.mola_rapida if rapida else tabela.mola_calma
	_velocidade += ((desejado - giro) * mola[0] - _velocidade * mola[1]) * delta
	giro += _velocidade * delta
	falta = desejado - giro + _alem
	if giro.length() < 0.002 and _velocidade.length() < 0.01:
		active = _poupar_o_pescoco(esqueleto) or alvo != null or falando
		return
	var cima := da_pessoa * Vector3.UP
	var lado := Quaternion(cima, giro.x + _ja.x) * (da_pessoa * Vector3.LEFT) # girando nele, +y olha para cima: a esquerda é +X
	for osso in _ossos:
		var peso := _ossos[osso]
		var giro_do_osso := Quaternion(lado, giro.y * peso) * Quaternion(cima, giro.x * peso)
		_por(esqueleto, osso, Basis(giro_do_osso) * esqueleto.get_bone_global_pose(osso).basis)
	_poupar_o_pescoco(esqueleto)


## O giro do movimento e o do olhar se somam, e a mola atrasa quando o corpo roda depressa, como no chute: a cabeça passava de 110 graus do peito.
## Aqui ela para no limite, e o que passa de "graus_no_pescoco" entre a cabeça e o pescoço vai para o pescoço: a pele da emenda só tem 5 cm para torcer, e quebrava.
## Devolve se precisou mexer: a peça só se desliga quando não precisa mais.
func _poupar_o_pescoco(esqueleto: Skeleton3D) -> bool:
	var peito := _virou(esqueleto, _peito)
	var passa := _alem_de(peito, _virou(esqueleto, _cabeca), tabela.do_peito.graus_para_o_lado)
	falta.x += passa
	var cabeca := Basis(peito.y, -passa) * esqueleto.get_bone_global_pose(_cabeca).basis
	_por(esqueleto, _cabeca, cabeca)
	var pescoco := _virou(esqueleto, _pescoco)
	var sobra := _alem_de(pescoco, _virou(esqueleto, _cabeca), tabela.graus_no_pescoco)
	if sobra != 0.0:
		_por(esqueleto, _pescoco, Basis(pescoco.y, sobra) * esqueleto.get_bone_global_pose(_pescoco).basis)
		_por(esqueleto, _cabeca, cabeca)
	return passa != 0.0 or sobra != 0.0


## Quantos radianos um osso está virado para o lado, visto de outro, além destes graus.
static func _alem_de(de: Basis, osso: Basis, graus: float) -> float:
	var frente := de.inverse() * osso.z
	var lado := atan2(frente.x, frente.z)
	return lado - clampf(lado, -deg_to_rad(graus), deg_to_rad(graus))


## Põe o osso neste giro, no espaço do esqueleto.
static func _por(esqueleto: Skeleton3D, osso: int, giro_dele: Basis) -> void:
	var do_pai := esqueleto.get_bone_global_pose(esqueleto.get_bone_parent(osso)).basis.get_rotation_quaternion()
	esqueleto.set_bone_pose_rotation(osso, do_pai.inverse() * giro_dele.get_rotation_quaternion())


## Quanto virar para ver o alvo. De costas, não vira: ninguém torce o pescoço para trás.
func _desejado(esqueleto: Skeleton3D, em_pe: Basis, da_pessoa: Basis) -> Vector2:
	_ja = Vector2.ZERO
	_alem = Vector2.ZERO
	if _do_peito > 0.0:
		var rosto := da_pessoa.inverse() * (_virou(esqueleto, _cabeca) * em_pe * Vector3.BACK)
		_ja = Vector2(atan2(rosto.x, rosto.z), atan2(rosto.y, Vector2(rosto.x, rosto.z).length())) * _do_peito
	if alvo == null:
		return Vector2.ZERO
	var olhos := esqueleto.global_transform * esqueleto.get_bone_global_pose(_cabeca).origin
	var rumo: Vector3 = da_pessoa.inverse() * (esqueleto.global_basis.orthonormalized().inverse() * (alvo - olhos))
	var lado := atan2(rumo.x, rumo.z)
	if absf(lado) > deg_to_rad(tabela.graus_de_costas):
		return Vector2.ZERO
	var alto := atan2(rumo.y, Vector2(rumo.x, rumo.z).length())
	var alcanca := _limitar(lado, alto, tabela).lerp(_limitar(lado, alto, tabela.do_peito), _do_peito)
	_alem = Vector2(lado, alto) - alcanca
	return alcanca - _ja


static func _limitar(lado: float, alto: float, graus: Dictionary) -> Vector2:
	var limite := deg_to_rad(graus.graus_para_o_lado)
	return Vector2(clampf(lado, -limite, limite), clampf(alto, -deg_to_rad(graus.graus_para_baixo), deg_to_rad(graus.graus_para_cima)))


## Quanto o movimento girou este osso desde o repouso, no espaço do esqueleto.
static func _virou(esqueleto: Skeleton3D, osso: int) -> Basis:
	return (esqueleto.get_bone_global_pose(osso).basis * esqueleto.get_bone_global_rest(osso).basis.inverse()).orthonormalized()
