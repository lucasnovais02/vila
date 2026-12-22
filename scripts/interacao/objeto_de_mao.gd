class_name ObjetoDeMao
extends Carregavel
## O que se leva em uma mão só, sem atrapalhar o resto: graveto, caneca, enxada, espada. A pessoa anda, corre e pula com ele, e o usa.
## Objeto novo é uma cena e uma linha em dados/objetos_de_mao.json, com o nome do "tipo". Não precisa de código.

const GRUPO_DE_MAO := "objetos_de_mao"
static var tabela: Dictionary = Tabela.ler("res://dados/objetos_de_mao.json")

## Onde a mão segura, no meio do cabo: +Y aponta para a ponta, e +Z, para o lado que bate ou corta.
@export var cabo: Node3D
## Onde a outra mão segura, só nas ferramentas de duas mãos.
@export var segundo_cabo: Node3D

## Como aparece nas listas de pedidos.
var nome: String:
	get:
		return tipo.capitalize()


func _enter_tree() -> void:
	super()
	add_to_group(GRUPO_DE_MAO)


## A linha dele na tabela.
func dados() -> Dictionary:
	return tabela[tipo]


## Metade da grossura do cabo, em metros.
func meia_grossura() -> float:
	return Dedos.pegadas[dados().pegada].meia_grossura


## Quem não tem dedos que fechem, como os bonecos em voxel, leva nos braços, como uma caixa.
func ocupa_os_bracos(de_quem: Aparencia) -> bool:
	return not de_quem.tem_dedos()


func onde_fica(de_quem: Aparencia) -> Node3D:
	return super(de_quem) if ocupa_os_bracos(de_quem) else de_quem.ponto_da_mao()


## O ponto da mão fica na palma. O meio do cabo fica meia grossura à frente dela, um pouco deitado, como se segura de verdade.
func encaixe_nas_maos(de_quem: Aparencia) -> Transform3D:
	if ocupa_os_bracos(de_quem):
		return super(de_quem)
	var inclinado := Basis(Vector3.RIGHT, deg_to_rad(Dedos.pegadas[dados().pegada].inclina))
	return Transform3D(inclinado, Vector3.RIGHT * meia_grossura()) * cabo.transform.affine_inverse()
