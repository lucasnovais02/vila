@tool
extends Node3D
## Monta cada quadrado do mapa: o chão, o piso de segurança e as paredes onde não há vizinho. O capim é com o Enfeites.

## Metros da beira do mapa até a parede.
const RECUO_DA_PAREDE := 0.19
const PAREDE := Vector2(1.0, 40.0) # espessura e altura
const PISO := Vector2(2.0, -0.06) # espessura e onde fica o alto dele

@export var chao: Node3D
@export var limites: StaticBody3D
## Nome da malha do chão → o material dela.
@export var materiais: Dictionary[String, Material]


func _enter_tree() -> void:
	Quadrados.carregar()


func _ready() -> void:
	for casa in Quadrados.casas():
		_por_chao(casa)
		_barrar(Quadrados.centro(casa) + Vector3.UP * (PISO.y - PISO.x / 2.0), Vector3(Quadrados.lado, PISO.x, Quadrados.lado))
		for rumo in Quadrados.VIZINHOS:
			if not Quadrados.existe(casa + rumo):
				_por_parede(casa, Vector3(rumo.x, 0, rumo.y))


func _por_chao(casa: Vector2i) -> void:
	var novo := (load(Quadrados.chao(casa)) as PackedScene).instantiate() as Node3D
	novo.name = Quadrados.nome(casa)
	novo.position = Quadrados.centro(casa)
	for malha: MeshInstance3D in novo.find_children("*", "MeshInstance3D", true, false):
		malha.set_surface_override_material(0, materiais.get(String(malha.name)))
	chao.add_child(novo)


func _por_parede(casa: Vector2i, rumo: Vector3) -> void:
	var onde := Quadrados.centro(casa) + rumo * (Quadrados.lado / 2.0 - RECUO_DA_PAREDE + PAREDE.x / 2.0)
	_barrar(onde, rumo.abs() * PAREDE.x + Vector3.UP * PAREDE.y + (Vector3(1, 0, 1) - rumo.abs()) * Quadrados.lado)


func _barrar(onde: Vector3, tamanho: Vector3) -> void:
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = tamanho
	forma.shape = caixa
	forma.position = onde
	limites.add_child(forma)
