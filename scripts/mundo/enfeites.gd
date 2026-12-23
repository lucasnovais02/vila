@tool
extends Node3D
## Monta capim, flores e pedrinhas a partir do arquivo de enfeites de cada quadrado, feito por gerar_modelos.mjs.
## Cada bloco do mapa vira um grupo só, e a Godot desenha apenas os que aparecem na tela.

const BYTES_POR_ENFEITE := 5
## Metros. Nada que cobre o chão é mais largo que isto.
const MAIOR_TAPETE := 8.0

var _malha := BoxMesh.new()
## Onde o bloco começa → o que foi montado, e com que tapetes em cima.
var _montados: Dictionary[Vector3, MultiMeshInstance3D] = {}
var _tapetes: Dictionary[Vector3, Array] = {}


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 1.0
	_malha.material = material
	_malha.size = Vector3.ONE * Medidas.CUBO_DO_CENARIO
	montar()


## Os lugares marcados no mapa ficam sem capim, então vale chamar quando o mapa muda: só o bloco em que mudou um tapete é refeito.
func montar() -> void:
	for casa in Quadrados.casas():
		if ResourceLoader.exists(Quadrados.enfeites(casa)):
			_montar_quadrado((load(Quadrados.enfeites(casa)) as JSON).data, Quadrados.centro(casa))


func _montar_quadrado(mapa: Dictionary, centro: Vector3) -> void:
	var cubo: float = mapa.cubo
	var cores: Array[Color] = []
	for cor: String in mapa.cores:
		cores.append(Color(cor))
	for bloco: Dictionary in mapa.blocos:
		var origem := centro + Vector3(bloco.x, 0.0, bloco.z) * cubo
		var perto := _tapetes_perto(origem, cubo)
		var onde_estao := perto.map(func(lugar: Node3D) -> Transform3D: return lugar.global_transform)
		if _tapetes.get(origem) == onde_estao:
			continue
		if _montados.has(origem):
			_montados[origem].free()
		_montados[origem] = _criar_bloco(_tirar_dos_lugares(Marshalls.base64_to_raw(bloco.dados), perto, origem, cubo), origem, cubo, cores)
		_tapetes[origem] = onde_estao


func _criar_bloco(bytes: PackedByteArray, origem: Vector3, cubo: float, cores: Array[Color]) -> MultiMeshInstance3D:
	var total := bytes.size() / BYTES_POR_ENFEITE
	# Formato da Godot: 12 números de posição e tamanho, depois 4 de cor.
	var valores := PackedFloat32Array()
	valores.resize(total * 16)
	for i in total:
		var b := i * BYTES_POR_ENFEITE
		var v := i * 16
		var altura := float(bytes[b + 3])
		var cor := cores[bytes[b + 4]]
		valores[v] = 1.0
		valores[v + 3] = (bytes[b] + 0.5) * cubo
		valores[v + 5] = altura
		valores[v + 7] = (bytes[b + 1] - 1 + altura * 0.5) * cubo
		valores[v + 10] = 1.0
		valores[v + 11] = (bytes[b + 2] + 0.5) * cubo
		valores[v + 12] = cor.r
		valores[v + 13] = cor.g
		valores[v + 14] = cor.b
		valores[v + 15] = 1.0

	var grupo := MultiMesh.new()
	grupo.transform_format = MultiMesh.TRANSFORM_3D
	grupo.use_colors = true
	grupo.mesh = _malha
	grupo.instance_count = total
	grupo.buffer = valores

	var no := MultiMeshInstance3D.new()
	no.multimesh = grupo
	no.position = origem
	add_child(no)
	return no


func _tapetes_perto(origem: Vector3, cubo: float) -> Array[Node]:
	return get_tree().get_nodes_in_group(Lugar.SEM_CAPIM).filter(func(lugar: Node3D) -> bool:
		return AABB(origem, Vector3(256, 0, 256) * cubo).grow(MAIOR_TAPETE).has_point(lugar.global_position))


func _tirar_dos_lugares(bytes: PackedByteArray, perto: Array[Node], origem: Vector3, cubo: float) -> PackedByteArray:
	if perto.is_empty():
		return bytes
	var ficam := PackedByteArray()
	for b in range(0, bytes.size(), BYTES_POR_ENFEITE):
		var ponto := origem + Vector3(bytes[b] + 0.5, 0.0, bytes[b + 2] + 0.5) * cubo
		if not perto.any(func(lugar: Node3D) -> bool: return lugar.contem(ponto)):
			ficam.append_array(bytes.slice(b, b + BYTES_POR_ENFEITE))
	return ficam
