class_name Caminhos
extends Node3D
## Por onde dá para andar. É calculado ao abrir o jogo, um quadrado do mapa por vez. Quando algo muda, só o quadrado em que mudou é refeito.
## Só entra o que é fixo. Caixas e pessoas se mexem o tempo todo, e cada um desvia delas na hora.
## São dois mapas: o normal, para uma pessoa, e o largo, para um grupo carregando algo grande.

const GRUPO := "caminhos"
## O corpo tem 0,22, e a folga evita raspar nos cantos.
const RAIO_DE_UMA_PESSOA := 0.3
const RAIO_DE_UM_GRUPO := 1.3
const FOLGA_DO_GRUPO := 1.0
## Quanto cada quadrado olha para dentro dos vizinhos, além do raio. Sem isto, os caminhos parariam antes da emenda.
const BORDA := 0.3
## Metros para cima e para baixo do chão que entram na conta.
const ALTURA := 50.0
## Metros. Põe a altura zero longe da divisa entre duas células: em cima dela, o chão liso viraria milhares de degraus na conta.
const DESCIDA := 0.04
const CELULA := 0.1
const ALTURA_DA_CELULA := 0.05
const GRUPO_DA_LEITURA := "lendo_o_que_e_fixo"

## Onde procurar o que é fixo: os chãos e os itens do mapa. Cada filho é uma peça.
@export var origens: Array[Node3D]

## Os caminhos largos ficam em um mapa à parte, para ninguém sozinho ser obrigado a usá-los.
var _mapa_largo: RID
var _partes: Dictionary[Vector2i, Parte] = {}
## O número do nó → o que ele tem de fixo, guardado para não ler de novo o que não mudou.
var _pecas: Dictionary[int, Peca] = {}


## Os caminhos de um quadrado.
class Parte:
	var normal: RID
	var larga: RID
	## Vazio quando está tudo pronto.
	var em_calculo: NavigationMesh


class Peca:
	var lugar: Transform3D
	## Vazio em quem não tem nada fixo, como uma pessoa.
	var formas: NavigationMeshSourceGeometryData3D
	var area: AABB


func _enter_tree() -> void:
	add_to_group(GRUPO)


func _ready() -> void:
	_mapa_largo = NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(_mapa_largo, CELULA)
	NavigationServer3D.map_set_cell_height(_mapa_largo, ALTURA_DA_CELULA)
	NavigationServer3D.map_set_active(_mapa_largo, true)
	for casa in Quadrados.casas():
		_partes[casa] = Parte.new()
		_partes[casa].normal = _nova_regiao(get_world_3d().navigation_map)
		_partes[casa].larga = _nova_regiao(_mapa_largo)
	refazer()


func _exit_tree() -> void:
	for parte: Parte in _partes.values():
		NavigationServer3D.free_rid(parte.normal)
		NavigationServer3D.free_rid(parte.larga)
	NavigationServer3D.free_rid(_mapa_largo)


## Acha o que mudou desde a última vez e refaz os quadrados em volta. Calcula em segundo plano, sem travar o jogo. Até terminar, vale o que havia.
func refazer() -> void:
	var mudou := _reler()
	for casa in _partes:
		var alcance := _area(casa).grow(RAIO_DE_UM_GRUPO + BORDA)
		if mudou.any(func(area: AABB) -> bool: return area.intersects(alcance)):
			_calcular(casa, alcance)


## Verdadeiro até o mapa largo ficar pronto, que é o último.
func calculando() -> bool:
	return _partes.values().any(func(parte: Parte) -> bool: return parte.em_calculo != null)


## O mapa largo fica pronto depois do outro, uns instantes depois de abrir o jogo. Antes disso, não dá para dizer que não há caminho.
func sabe_do_grupo() -> bool:
	return _partes.values().all(func(parte: Parte) -> bool: return NavigationServer3D.region_get_iteration_id(parte.larga) > 0) \
			and NavigationServer3D.map_get_closest_point_owner(_mapa_largo, Vector3.ZERO).is_valid()


## Os pontos por onde um grupo largo passa até o lugar. Vazio se não há como chegar.
func rota_larga(de: Vector3, ate: Vector3) -> PackedVector3Array:
	var rota := NavigationServer3D.map_get_path(_mapa_largo, de, ate, true)
	if rota.is_empty() or _longe(rota[-1], ate) or _longe(rota[0], de):
		return PackedVector3Array()
	return rota


## O mapa largo não chega à beira das paredes, e a carga pode estar encostada em uma.
func _longe(ponto: Vector3, lugar: Vector3) -> bool:
	return (ponto - lugar).slide(Vector3.UP).length() > FOLGA_DO_GRUPO


func _nova_regiao(mapa: RID) -> RID:
	var regiao := NavigationServer3D.region_create()
	NavigationServer3D.region_set_map(regiao, mapa)
	return regiao


# ---------- o que mudou

## Confere todas as peças, e lê só as novas e as que saíram do lugar. Devolve as áreas em que algo mudou.
func _reler() -> Array[AABB]:
	var mudou: Array[AABB] = []
	var agora: Dictionary[int, Peca] = {}
	for origem in origens:
		for no: Node3D in origem.get_children():
			var id := no.get_instance_id()
			var antes: Peca = _pecas.get(id)
			if antes != null and (antes.formas == null or antes.lugar == no.global_transform):
				agora[id] = antes
				continue
			agora[id] = _ler(no)
			if agora[id].formas != null:
				mudou.append(agora[id].area)
	for id in _pecas:
		if _pecas[id] != agora.get(id) and _pecas[id].formas != null:
			mudou.append(_pecas[id].area)
	_pecas = agora
	return mudou


## Pelo grupo, e não pelo nó: lendo pelo nó, a Godot daria as formas contadas do meio dele.
func _ler(no: Node3D) -> Peca:
	var peca := Peca.new()
	peca.lugar = no.global_transform
	var formas := NavigationMeshSourceGeometryData3D.new()
	no.add_to_group(GRUPO_DA_LEITURA)
	NavigationServer3D.parse_source_geometry_data(_malha_vazia(RAIO_DE_UMA_PESSOA), formas, self)
	no.remove_from_group(GRUPO_DA_LEITURA)
	if formas.has_data():
		peca.formas = formas
		peca.area = formas.get_bounds()
	return peca


# ---------- o cálculo

## As beiras caem na grade da conta, que começa no zero do mapa: assim os vizinhos terminam e começam na mesma linha.
func _area(casa: Vector2i) -> AABB:
	var meio := Vector3.ONE * Quadrados.lado / 2.0
	var de := (Quadrados.centro(casa) - meio).snappedf(CELULA)
	var ate := (Quadrados.centro(casa) + meio).snappedf(CELULA)
	return AABB(Vector3(de.x, -ALTURA - DESCIDA, de.z), Vector3(ate.x - de.x, ALTURA * 2.0, ate.z - de.z))


func _calcular(casa: Vector2i, alcance: AABB) -> void:
	var formas := NavigationMeshSourceGeometryData3D.new()
	for peca: Peca in _pecas.values():
		if peca.formas != null and peca.area.intersects(alcance):
			formas.merge(peca.formas)
	var parte := _partes[casa]
	parte.em_calculo = _malha_vazia(RAIO_DE_UMA_PESSOA, _area(casa))
	NavigationServer3D.bake_from_source_geometry_data_async(parte.em_calculo, formas, _mostrar.bind(casa, parte.em_calculo, formas))


# estas duas não podem ser funções sem nome: se o jogo fechar no meio do cálculo, a Godot chamaria uma peça que já não existe
func _mostrar(casa: Vector2i, malha: NavigationMesh, formas: NavigationMeshSourceGeometryData3D) -> void:
	if malha != _partes[casa].em_calculo: # já há um cálculo mais novo a caminho
		return
	NavigationServer3D.region_set_navigation_mesh(_partes[casa].normal, malha)
	var larga := _malha_vazia(RAIO_DE_UM_GRUPO, _area(casa))
	NavigationServer3D.bake_from_source_geometry_data_async(larga, formas, _mostrar_larga.bind(casa, malha, larga))


func _mostrar_larga(casa: Vector2i, malha: NavigationMesh, larga: NavigationMesh) -> void:
	if malha == _partes[casa].em_calculo:
		NavigationServer3D.region_set_navigation_mesh(_partes[casa].larga, larga)
		_partes[casa].em_calculo = null


func _malha_vazia(raio: float, area := AABB()) -> NavigationMesh:
	var malha := NavigationMesh.new()
	malha.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	malha.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
	malha.geometry_source_group_name = GRUPO_DA_LEITURA
	malha.cell_size = CELULA
	malha.cell_height = ALTURA_DA_CELULA
	malha.agent_radius = raio
	malha.agent_height = 1.8
	malha.agent_max_climb = 0.2 # o que se sobe andando: ver Passo.DEGRAU
	if area.has_volume():
		malha.border_size = raio + BORDA
		malha.filter_baking_aabb = area.grow(malha.border_size)
	return malha
