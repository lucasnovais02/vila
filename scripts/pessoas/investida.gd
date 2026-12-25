class_name Investida
extends SkeletonModifier3D
## O golpe com o corpo todo. O quadril, que o movimento joga para a frente, fica em cima do corpo que colide, e quem anda esse caminho é a Luta. E o punho, ou o pé, chega ao alvo.
## Sem isto, só o desenho ia à frente, e atravessava quem estivesse lá.

## O punho sai do movimento no máximo isto, em metros. Mais longe que isso, o golpe passa perto.
const ALCANCA := 0.32
## Do osso dos dedos até a face do punho, e do osso da ponta do pé até a face dele, em metros. Um corpo pode ter outra: "face", no "punho" de dados/encaixes.json.
const MEIO_PUNHO := 0.05
## Quanto a altura do golpe muda para chegar à parte preferida, em metros.
const PUXA := 0.15
## O mais baixo que um golpe pega, abaixo do peito.
const ATE_A_BARRIGA := 0.25
## Com o braço todo esticado e ainda longe, o quadril vai junto, no máximo isto, em metros.
const QUADRIL_VAI := 0.08
## Segundos para ir ao alvo antes do acerto, e para largar depois.
const ANTES := 0.16
const DEPOIS := 0.2
## Segundos para o quadril voltar a ser só o do movimento, no fim.
const TEMPO_PARA_SOLTAR := 0.3
## Quantas vezes o braço corrige o que endireitar o pulso tirou do lugar.
const VEZES_DO_PULSO := 4
## Raiz, dobra e ponta do membro que golpeia, pelo osso que encosta.
const MEMBROS := {"Fingers": ["UpperArm", "Forearm", "Hand"], "Toe": ["Thigh", "Shin", "Foot"]}

var _pessoa: Aparencia
## Onde o quadril fica na guarda, no chão, visto pela pessoa.
var _parado := Vector3.ZERO
var _golpeando := false
## Quanto o quadril saiu do lugar do movimento no último quadro, no mundo. A Pisada precisa saber: ela lê o movimento antes disso.
var deslocou := Vector3.ZERO
## Onde o corpo que colide estava no último quadro, no mundo. Serve também à Pisada.
var corpo := Vector3.ZERO
var _solta_em := 0.0
## O osso que encosta, como "Fingers.L". Vazio, o golpe não procura o alvo.
var _com := ""
## Como este corpo fecha a mão. Vazio no chute.
var _punho := {}
## Quem apanha: o peito e a cabeça, com a grossura de cada um, qual o golpe prefere, e de que lado ele vem. Ver Aparencia.mira.
var _peito := Vector4.ZERO
var _cabeca := Vector4.ZERO
var _prefere := ""
var _rumo := Vector3.ZERO
## Onde o punho encosta, no mundo. Depois do acerto não muda mais.
var encosta := Vector3.INF
## Quantos segundos faltam para o acerto.
var _falta := 0.0
## Quanto o membro saiu do movimento no último quadro, no mundo.
var _saiu := Vector3.ZERO
## O golpe de antes, que foi emendado ou acabou com o punho ainda fora do movimento: o osso, quanto ele saía, visto pela pessoa, e os segundos para voltar. Sem isto, a mão saltava.
var _larga := ""
var _larga_de := Vector3.ZERO
var _larga_em := 0.0


func _init(de_quem: Aparencia = null) -> void:
	_pessoa = de_quem
	name = "Investida"
	active = false


func comecar(parado: Vector3, com: String) -> void:
	_largar_o_membro()
	_parado = parado
	_com = com
	_golpeando = true
	_punho = Pegadas.da_mao("punho", _pessoa.corpo) if com.begins_with("Fingers") else {}
	_rumo = Vector3.ZERO
	_falta = INF
	encosta = Vector3.INF
	active = true


## A cada passo da física, até o acerto.
func mirar(peito: Vector4, cabeca: Vector4, prefere: String, rumo: Vector3) -> void:
	_peito = peito
	_cabeca = cabeca
	_prefere = prefere
	_rumo = rumo


## Quantos segundos faltam para o acerto. Depois dele, é negativo.
func contar(falta: float) -> void:
	_falta = falta


func acabar() -> void:
	if _golpeando:
		_largar_o_membro()
		_golpeando = false
		_solta_em = TEMPO_PARA_SOLTAR


func _largar_o_membro() -> void:
	if _saiu == Vector3.ZERO:
		return
	_larga = _com
	_larga_de = _pessoa.global_basis.inverse() * _saiu
	_larga_em = ANTES
	_saiu = Vector3.ZERO


func _process_modification_with_delta(delta: float) -> void:
	var esqueleto := get_skeleton()
	if not _golpeando:
		_solta_em -= delta
		if _solta_em <= 0.0:
			active = false
			return
	deslocou = Vector3.ZERO
	corpo = _pessoa.global_position
	_por_o_quadril(esqueleto, 1.0 if _golpeando else _solta_em / TEMPO_PARA_SOLTAR)
	if _larga_em > 0.0:
		_larga_em -= delta
		_mover_o_membro(esqueleto, _larga, _pessoa.global_basis * _larga_de * smoothstep(0.0, ANTES, _larga_em))
	_saiu = Vector3.ZERO
	var peso := smoothstep(0.0, 1.0, 1.0 - _falta / ANTES) if _falta > 0.0 else 1.0 - smoothstep(0.0, 1.0, -_falta / DEPOIS)
	if _golpeando and _rumo != Vector3.ZERO and peso > 0.0:
		_levar_ao_alvo(esqueleto, peso)


func _por_o_quadril(esqueleto: Skeleton3D, quanto: float) -> void:
	var onde := esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("Hips")).origin
	_mover_o_quadril(esqueleto, (_pessoa.global_transform * _parado - onde).slide(Vector3.UP) * quanto)


func _mover_o_quadril(esqueleto: Skeleton3D, quanto: Vector3) -> void:
	deslocou += quanto
	var quadril := esqueleto.find_bone("Hips")
	var pai := esqueleto.get_bone_parent(quadril)
	var do_pai := esqueleto.global_basis * (esqueleto.get_bone_global_pose(pai).basis if pai >= 0 else Basis.IDENTITY)
	esqueleto.set_bone_pose_position(quadril, esqueleto.get_bone_pose_position(quadril) + do_pai.inverse() * quanto)


## O punho vai à altura em que o golpe já vem, e só puxa um pouco para a parte preferida: assim o braço não entorta, e serve a quem é alto ou baixo.
func _na_pele(altura: float) -> Vector3:
	var y := clampf(move_toward(altura, _cabeca.y if _prefere == "cabeca" else _peito.y, PUXA), _peito.y - ATE_A_BARRIGA, _cabeca.y)
	var onde := _peito.lerp(_cabeca, clampf(inverse_lerp(_peito.y, _cabeca.y, y), 0.0, 1.0))
	return Vector3(onde.x, y, onde.z) - _rumo * (onde.w + _punho.get("face", MEIO_PUNHO))


func _levar_ao_alvo(esqueleto: Skeleton3D, peso: float) -> void:
	var lado := _com.right(2)
	var membro: Array = MEMBROS[_com.trim_suffix(lado)]
	var punho := esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(_com)).origin
	if _falta > 0.0 or encosta == Vector3.INF:
		encosta = _na_pele(punho.y)
	var anda := (encosta - punho).limit_length(ALCANCA) * peso
	var ponta := esqueleto.find_bone(membro[2] + lado)
	var raiz := esqueleto.find_bone(membro[0] + lado)
	var dobra := esqueleto.find_bone(membro[1] + lado)
	var junta := esqueleto.global_transform * esqueleto.get_bone_global_pose(raiz).origin
	var pulso := esqueleto.global_transform * esqueleto.get_bone_global_pose(ponta).origin
	var cotovelo := esqueleto.global_transform * esqueleto.get_bone_global_pose(dobra).origin
	var longe := (pulso + anda).distance_to(junta) - (junta.distance_to(cotovelo) + cotovelo.distance_to(pulso)) * 0.99
	if longe > 0.0:
		var vai := _rumo * minf(longe * 1.1, QUADRIL_VAI)
		_mover_o_quadril(esqueleto, vai)
		anda -= vai
	_saiu = anda
	_mover_o_membro(esqueleto, _com, anda)
	if _punho.has("pulso"): # endireitar o pulso tira o punho do lugar, e o braço o leva de volta
		var quer := esqueleto.get_bone_global_pose(esqueleto.find_bone(_com)).origin
		for vez in VEZES_DO_PULSO:
			Braco.endireitar_o_pulso(esqueleto, lado, _punho.pulso)
			var saiu := quer - esqueleto.get_bone_global_pose(esqueleto.find_bone(_com)).origin
			Braco.alcancar(esqueleto, raiz, dobra, ponta, esqueleto.get_bone_global_pose(ponta).origin + saiu)
		Braco.endireitar_o_pulso(esqueleto, lado, _punho.pulso)
	Braco.meio_dobrar(esqueleto, lado, Braco.MEIAS_DOBRAS if membro[0] == "UpperArm" else Braco.MEIAS_DA_PERNA)


## Leva a ponta do membro, no mundo, sem virar a mão ou o pé.
func _mover_o_membro(esqueleto: Skeleton3D, com: String, anda: Vector3) -> void:
	var lado := com.right(2)
	var ossos: Array = MEMBROS[com.trim_suffix(lado)].map(func(osso: String) -> int: return esqueleto.find_bone(osso + lado))
	var antes := esqueleto.get_bone_global_pose(ossos[2])
	Braco.alcancar(esqueleto, ossos[0], ossos[1], ossos[2], antes.origin + esqueleto.global_basis.inverse() * anda)
	Braco.por_giro(esqueleto, ossos[2], antes.basis.get_rotation_quaternion())
