class_name Desenhos
extends MeshInstance3D
## Desenhos de conferência, ligados com a tecla 6: mostram na tela o que o código decidiu. Ideia do Overgrowth, sugerida pelo dono.
## Amarelo: para onde cada pessoa olha. Vermelho: o alcance do golpe e o alvo. Verde: o caminho de um pulo ou de uma subida,
## antes e durante. Azul: onde as mãos encostam. Branco: o caminho que um NPC vai fazer.

const AMARELO := Color(1.0, 0.85, 0.2)
const VERMELHO := Color(1.0, 0.25, 0.2)
const VERDE := Color(0.3, 1.0, 0.4)
const AZUL := Color(0.3, 0.6, 1.0)
const BRANCO := Color(1.0, 1.0, 1.0, 0.8)
## Lado das cruzes que marcam pontos, e quantos lados tem o círculo do alcance.
const CRUZ := 0.06
const LADOS_DO_CIRCULO := 24
## Só quem está perto da câmera, em metros, para a tela não virar um rabisco.
const PERTO := 25.0

var _linhas := ImmediateMesh.new()


func _ready() -> void:
	mesh = _linhas
	top_level = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.no_depth_test = true
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material_override = material


func _process(_delta: float) -> void:
	_linhas.clear_surfaces()
	var camera := get_viewport().get_camera_3d()
	_linhas.surface_begin(Mesh.PRIMITIVE_LINES)
	var algum := false
	for quem: Humano in get_tree().get_nodes_in_group(Humano.GRUPO):
		if camera == null or quem.global_position.distance_to(camera.global_position) < PERTO + camera.global_position.y:
			algum = _desenhar(quem) or algum
	if not algum: # uma superfície não pode ficar vazia
		_linha(Vector3.ZERO, Vector3.ZERO, BRANCO)
	_linhas.surface_end()


## Devolve se desenhou algo.
func _desenhar(quem: Humano) -> bool:
	var antes := _linhas.get_surface_count()
	var olhos: Vector3 = quem.global_position + Vector3.UP * Olhar.tabela.altura_dos_olhos
	if quem.atencao.ponto != null:
		_linha(olhos, quem.atencao.ponto, AMARELO)
		_cruz(quem.atencao.ponto, AMARELO)
	if quem.luta.em_guarda:
		var golpe: Dictionary = Luta.golpes[quem.luta._ultimo if quem.luta._ultimo != "" else Luta.PRIMEIRO]
		_circulo(quem.global_position + Vector3.UP * 0.05, golpe.alcance, VERMELHO)
		var alvo := quem.luta.encarando()
		if alvo != null:
			_cruz(alvo.global_position + Vector3.UP * 1.2, VERMELHO)
	var caminho := quem.manobra.prever()
	for q in range(1, caminho.size()):
		_linha(caminho[q - 1] + Vector3.UP * 0.9, caminho[q] + Vector3.UP * 0.9, VERDE)
	for ponto: Vector3 in quem.aparencia.onde_as_maos_encostam():
		_cruz(ponto, AZUL)
	var rota := quem.cabeca.pernas.caminho.get_current_navigation_path() if quem.cabeca.pernas.esta_andando() else PackedVector3Array()
	for q in range(1, rota.size()):
		_linha(rota[q - 1] + Vector3.UP * 0.05, rota[q] + Vector3.UP * 0.05, BRANCO)
	return true


func _linha(de: Vector3, ate: Vector3, cor: Color) -> void:
	_linhas.surface_set_color(cor)
	_linhas.surface_add_vertex(de)
	_linhas.surface_set_color(cor)
	_linhas.surface_add_vertex(ate)


func _cruz(onde: Vector3, cor: Color) -> void:
	for eixo: Vector3 in [Vector3.RIGHT, Vector3.UP, Vector3.BACK]:
		_linha(onde - eixo * CRUZ, onde + eixo * CRUZ, cor)


func _circulo(meio: Vector3, raio: float, cor: Color) -> void:
	for q in LADOS_DO_CIRCULO:
		var a := TAU * q / LADOS_DO_CIRCULO
		var b := TAU * (q + 1) / LADOS_DO_CIRCULO
		_linha(meio + Vector3(cos(a), 0, sin(a)) * raio, meio + Vector3(cos(b), 0, sin(b)) * raio, cor)
