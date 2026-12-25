class_name ObjetoDeMao
extends Carregavel
## O que se leva em uma mão só, sem atrapalhar o resto: graveto, caneca, enxada, espada. A pessoa anda, corre e pula com ele, e o usa.
## Objeto novo é uma cena e uma linha em dados/objetos_de_mao.json, com o nome do "tipo" e a classe dele. Não precisa de código. Ver Pegadas.

const GRUPO_DE_MAO := "objetos_de_mao"

## O que se leva pela alça pende: gira em volta dela até ficar em pé, com este atraso, que é o balanço. Maior é mais firme.
const RAPIDEZ_DE_PENDER := 14.0
## Com a alça quase em pé, não há para que lado pender. Parte da gravidade que sobra.
const ALCA_EM_PE := 0.2

## Onde a mão segura, no meio do cabo: +Y aponta para a ponta, e +Z, para o lado que bate ou corta.
@export var cabo: Node3D
## Onde a outra mão segura, só nas ferramentas de duas mãos.
@export var segundo_cabo: Node3D
## Só no que é afiado: a ponta ou o fio, com +Z para onde ele entra e +Y para o lado que fica em cima. Ver "crava", em dados/classes_de_item.json.
@export var corte: Node3D

## Como aparece nas listas de pedidos.
var nome: String:
	get:
		return tipo.capitalize()


## Quanto girou em volta da alça.
var _pendeu := 0.0


func _enter_tree() -> void:
	super()
	add_to_group(GRUPO_DE_MAO)


func _ficar_de(por_quem: CharacterBody3D) -> bool:
	_pendeu = 0.0
	return super(por_quem)


## Se fica em pé pendurado na mão, girando em volta da alça.
func pende() -> bool:
	return dados().get("pende", false)


func _process(delta: float) -> void:
	var quem := dono as Humano
	if quem == null or _reservado or not pende() or _movimento != null and _movimento.is_running() or quem.carregador.na_mao() != self:
		return
	var na_mao := encaixe_nas_maos(quem.aparencia)
	var para_baixo := ((get_parent() as Node3D).global_basis * na_mao.basis * cabo.basis).orthonormalized().inverse() * Vector3.DOWN
	if Vector2(para_baixo.x, para_baixo.z).length() > ALCA_EM_PE:
		_pendeu = lerp_angle(_pendeu, atan2(para_baixo.x, para_baixo.z), 1.0 - exp(-RAPIDEZ_DE_PENDER * delta))
	_girar_na_alca(na_mao)


func ir_para_as_maos(ponto: Node3D, encaixe: Transform3D) -> void:
	super(ponto, encaixe)
	if pende(): # já está em pé, como vai ficar
		var na_mao := encaixe_nas_maos((dono as Humano).aparencia)
		var girou := ((na_mao * cabo.transform).basis.orthonormalized().inverse() * (transform * cabo.transform).basis.orthonormalized()).get_rotation_quaternion()
		_pendeu = 2.0 * atan2(girou.y, girou.w)
		_girar_na_alca(na_mao)


func _girar_na_alca(na_mao: Transform3D) -> void:
	transform = na_mao * cabo.transform * Transform3D(Basis(Vector3.UP, _pendeu), Vector3.ZERO) * cabo.transform.affine_inverse()


## Gira na mão até ficar assim, visto por ela, sem o cabo sair da palma. O que pende fica em pé sozinho.
func girar_na_mao(para: Transform3D, segundos: float) -> void:
	if pende():
		return
	if _movimento != null:
		_movimento.kill()
	var meio_do_cabo := cabo.position
	var de := transform.orthonormalized()
	_movimento = create_tween()
	_movimento.tween_method(func(quanto: float) -> void:
		var giro := Basis(de.basis.get_rotation_quaternion().slerp(para.basis.get_rotation_quaternion(), quanto))
		transform = Transform3D(giro, (de * meio_do_cabo).lerp(para * meio_do_cabo, quanto) - giro * meio_do_cabo), 0.0, 1.0, segundos)


## De onde a mão segura até a ponta mais longe, em metros.
func ate_a_ponta() -> float:
	var caixa := Formas.caixa(self)
	return range(8).map(func(i: int) -> float: return cabo.position.distance_to(caixa.get_endpoint(i))).max()


## A linha dele, já com o que vem da classe e da pegada.
func dados() -> Dictionary:
	return Pegadas.objetos[tipo]


## Como este corpo o segura: os graus de cada junta, e "palma" e "meio", a distância da junta do pulso até a beirada do cabo, para fora da palma e na direção dos dedos.
func pegada(de_quem: Aparencia) -> Dictionary:
	return Pegadas.da_mao(tipo, de_quem.corpo).merged({"palma": Braco.ATE_A_PALMA, "meio": Braco.ATE_O_MEIO})


## Do ponto da mão até o meio do cabo, em metros: x para fora da palma, z na direção dos dedos.
func ate_o_cabo(de_quem: Aparencia) -> Vector3:
	var como := pegada(de_quem)
	return Vector3(como.meia_grossura + como.palma - Braco.ATE_A_PALMA, 0, como.meio - Braco.ATE_O_MEIO)


## Quem não tem dedos que fechem, como os bonecos em voxel, leva nos braços, como uma caixa.
func ocupa_os_bracos(de_quem: Aparencia) -> bool:
	return not de_quem.tem_dedos()


func onde_fica(de_quem: Aparencia) -> Node3D:
	return super(de_quem) if ocupa_os_bracos(de_quem) else de_quem.ponto_da_mao()


## O ponto da mão fica na palma. O cabo fica um pouco deitado, como se segura de verdade.
func encaixe_nas_maos(de_quem: Aparencia) -> Transform3D:
	if ocupa_os_bracos(de_quem):
		return super(de_quem)
	var inclinado := Basis(Vector3.RIGHT, deg_to_rad(dados().inclina))
	return Transform3D(inclinado, ate_o_cabo(de_quem)) * cabo.transform.affine_inverse()
