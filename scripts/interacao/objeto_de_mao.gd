class_name ObjetoDeMao
extends Carregavel
## O que se leva em uma mão só, sem atrapalhar o resto: graveto, caneca, enxada, espada. A pessoa anda, corre e pula com ele, e o usa.
## Objeto novo é uma cena e uma linha em dados/objetos_de_mao.json, com o nome do "tipo". Não precisa de código.

const GRUPO_DE_MAO := "objetos_de_mao"
static var tabela: Dictionary = Tabela.ler("res://dados/objetos_de_mao.json")
## Para cada corpo e cada objeto, o que muda na pegada para a mão encostar no cabo sem entrar nele. Quem grava é "rodar.mjs encaixar".
static var encaixes: Dictionary = Tabela.ler("res://dados/encaixes.json")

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


## Como este corpo o segura: os graus de cada junta, e "palma" e "meio", a distância da junta do pulso até a beirada do cabo, para fora da palma e na direção dos dedos.
func pegada(de_quem: Aparencia) -> Dictionary:
	var dele: Dictionary = encaixes.get(de_quem.corpo, {}).get(tipo, {})
	return dele.merged(Dedos.pegadas[dados().pegada]).merged({"palma": Braco.ATE_A_PALMA, "meio": Braco.ATE_O_MEIO})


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
	var inclinado := Basis(Vector3.RIGHT, deg_to_rad(Dedos.pegadas[dados().pegada].inclina))
	return Transform3D(inclinado, ate_o_cabo(de_quem)) * cabo.transform.affine_inverse()
