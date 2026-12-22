class_name Caminhos
extends NavigationRegion3D
## Mapa de por onde dá para andar. É calculado ao abrir o jogo e refeito quando o mapa muda.
## Só entra o que é fixo. Caixas e pessoas se mexem o tempo todo, e cada um desvia delas na hora.
## São dois: o normal, para uma pessoa, e o largo, para um grupo carregando algo grande.

const GRUPO := "caminhos"
## O corpo tem 0,22, e a folga evita raspar nos cantos.
const RAIO_DE_UMA_PESSOA := 0.3
const RAIO_DE_UM_GRUPO := 1.3
const FOLGA_DO_GRUPO := 1.0

## Onde procurar o que é fixo: o chão e os itens do mapa.
@export var origens: Array[Node3D]

var _em_calculo: NavigationMesh
## Os caminhos largos ficam em um mapa à parte, para ninguém sozinho ser obrigado a usá-los.
var _mapa_largo: RID
var _regiao_larga: RID


func _enter_tree() -> void:
	add_to_group(GRUPO)


func _ready() -> void:
	_mapa_largo = NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(_mapa_largo, 0.1)
	NavigationServer3D.map_set_cell_height(_mapa_largo, 0.05)
	NavigationServer3D.map_set_active(_mapa_largo, true)
	_regiao_larga = NavigationServer3D.region_create()
	NavigationServer3D.region_set_map(_regiao_larga, _mapa_largo)
	refazer()


func _exit_tree() -> void:
	NavigationServer3D.free_rid(_regiao_larga)
	NavigationServer3D.free_rid(_mapa_largo)


## Calcula em segundo plano, sem travar o jogo. Até terminar, vale o mapa anterior.
func refazer() -> void:
	_em_calculo = _malha_vazia(RAIO_DE_UMA_PESSOA)
	var formas := NavigationMeshSourceGeometryData3D.new()
	for origem in origens:
		var parte := NavigationMeshSourceGeometryData3D.new()
		NavigationServer3D.parse_source_geometry_data(_em_calculo, parte, origem)
		formas.merge(parte)
	NavigationServer3D.bake_from_source_geometry_data_async(_em_calculo, formas, _mostrar.bind(_em_calculo, formas))


## O mapa largo fica pronto depois do outro, uns instantes depois de abrir o jogo. Antes disso, não dá para dizer que não há caminho.
func sabe_do_grupo() -> bool:
	return NavigationServer3D.map_get_closest_point_owner(_mapa_largo, Vector3.ZERO).is_valid()


## Os pontos por onde um grupo largo passa até o lugar. Vazio se não há como chegar.
func rota_larga(de: Vector3, ate: Vector3) -> PackedVector3Array:
	var rota := NavigationServer3D.map_get_path(_mapa_largo, de, ate, true)
	if rota.is_empty() or _longe(rota[-1], ate) or _longe(rota[0], de):
		return PackedVector3Array()
	return rota


## O mapa largo não chega à beira das paredes, e a carga pode estar encostada em uma.
func _longe(ponto: Vector3, lugar: Vector3) -> bool:
	return (ponto - lugar).slide(Vector3.UP).length() > FOLGA_DO_GRUPO


func _mostrar(malha: NavigationMesh, formas: NavigationMeshSourceGeometryData3D) -> void:
	if malha != _em_calculo: # já há um cálculo mais novo a caminho
		return
	navigation_mesh = malha
	var larga := _malha_vazia(RAIO_DE_UM_GRUPO)
	# não pode ser uma função sem nome: se o jogo fechar no meio do cálculo, a Godot chamaria uma peça que já não existe
	NavigationServer3D.bake_from_source_geometry_data_async(larga, formas, _mostrar_larga.bind(malha, larga))


func _mostrar_larga(malha: NavigationMesh, larga: NavigationMesh) -> void:
	if malha == _em_calculo:
		NavigationServer3D.region_set_navigation_mesh(_regiao_larga, larga)


func _malha_vazia(raio: float) -> NavigationMesh:
	var malha := NavigationMesh.new()
	malha.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	malha.cell_size = 0.1
	malha.cell_height = 0.05
	malha.agent_radius = raio
	malha.agent_height = 1.8
	malha.agent_max_climb = 0.2 # o que se sobe andando: ver Passo.DEGRAU
	return malha
