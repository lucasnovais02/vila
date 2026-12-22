@tool
class_name Lugar
extends Node3D
## Um lugar com nome no mapa, marcado por um tapete. É o "onde" das ordens: "leve para Y", "espere em Z".
## O nome e a cor ficam na linha dele em mundo.json.

const GRUPO := "lugares"
## Tudo o que cobre o chão entra aqui e tem "contem", para o capim não atravessar.
const SEM_CAPIM := "sem_capim"
const LADO := 2.2
## Que parte da largura do tapete o nome pode ocupar.
const PARTE_DO_NOME := 0.8
## Posições dentro do tapete, do centro para fora: cada caixa ou pessoa ocupa uma.
const VAO := 0.7
const VAGAS := [
	Vector3(0, 0, 0), Vector3(-1, 0, 0), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 0, 1),
	Vector3(-1, 0, -1), Vector3(1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, 1),
]
const CORES := ["#3f74d1", "#cf4b43", "#e0b040", "#4d9e58", "#8c5fc0", "#d9793a", "#3fa7a3", "#b8568c"]

## Como aparece nas ordens. Sem nome, recebe a próxima letra livre.
@export var nome := ""
@export var cor := ""
@export var malha: MeshInstance3D

## Vaga → quem vem ocupá-la. Evita que dois escolham a mesma.
var _reservas: Dictionary[int, Humano] = {}


func _enter_tree() -> void:
	add_to_group(GRUPO)
	add_to_group(SEM_CAPIM)


func _ready() -> void:
	if nome == "":
		_batizar()
	_escrever($Nome)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color(cor)
	material.roughness = 1.0
	malha.material_override = material


## Nome comprido encolhe para caber no tapete.
func _escrever(rotulo: Label3D) -> void:
	rotulo.text = nome
	var fonte := rotulo.font if rotulo.font != null else ThemeDB.fallback_font
	var largura := fonte.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, rotulo.font_size).x
	rotulo.pixel_size = minf(rotulo.pixel_size, LADO * PARTE_DO_NOME / largura)


## O que o Mundo grava na linha deste item, além da posição.
func dados_do_mapa() -> Dictionary:
	return {"nome": nome, "cor": cor}


func contem(ponto: Vector3) -> bool:
	var dentro := to_local(ponto)
	return absf(dentro.x) <= LADO / 2.0 and absf(dentro.z) <= LADO / 2.0


## Objetos deste tipo que estão soltos no tapete.
func soltos(tipo: String) -> Array[Carregavel]:
	var achados: Array[Carregavel] = []
	for no in get_tree().get_nodes_in_group(Carregavel.GRUPO):
		if no.tipo == tipo and no.dono == null and contem(no.global_position):
			achados.append(no)
	return achados


## Guarda uma vaga para a pessoa e devolve onde ela fica, ou null se não cabe mais nada.
func reservar_vaga(quem: Humano) -> Variant:
	liberar_vaga(quem)
	for i in VAGAS.size():
		var ponto := to_global(VAGAS[i] * VAO)
		if not _reservas.has(i) and not _ocupada(ponto, quem):
			_reservas[i] = quem
			return ponto
	return null


func liberar_vaga(quem: Humano) -> void:
	for i: int in _reservas.keys():
		if not is_instance_valid(_reservas[i]) or _reservas[i] == quem:
			_reservas.erase(i)


func _ocupada(ponto: Vector3, por_quem: Humano) -> bool:
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = SphereShape3D.new()
	consulta.shape.radius = 0.2
	consulta.transform.origin = ponto + Vector3.UP * 0.3
	consulta.exclude = [por_quem.get_rid()]
	return not get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty()


func _batizar() -> void:
	var usados := get_tree().get_nodes_in_group(GRUPO).map(func(lugar: Lugar) -> String: return lugar.nome)
	for i in 26:
		var letra := String.chr(65 + (i + 23) % 26) # X, Y, Z e depois A, B, C
		if not letra in usados:
			nome = letra
			cor = CORES[i % CORES.size()]
			return
