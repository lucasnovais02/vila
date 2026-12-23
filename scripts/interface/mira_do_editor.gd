class_name MiraDoEditor
## Para onde o mouse aponta no Modo Editor: o objeto sob ele, o ponto no chão, e o lugar encaixado nos cubos.

var _mundo: Mundo
var _camera: CameraIsometrica
## Onde estão os chãos, para os objetos acompanharem a altura da grama e da trilha.
var _chao: Node3D


func _init(mundo: Mundo, camera: CameraIsometrica, chao: Node3D) -> void:
	_mundo = mundo
	_camera = camera
	_chao = chao


## Objeto exatamente sob o mouse, testando os triângulos que aparecem na tela.
func item_sob(mouse: Vector2) -> Node3D:
	var origem := _camera.project_ray_origin(mouse)
	var direcao := _camera.project_ray_normal(mouse)
	var escolhido: Node3D = null
	var menor := INF
	for item in _mundo.itens:
		if item.get_parent() != _mundo: # está com alguém, como um chapéu na cabeça: vale a pessoa
			continue
		for malha in Formas.malhas(item):
			var toque := Formas.toque(malha, origem, direcao)
			if not toque.is_empty() and origem.distance_to(toque.position) < menor:
				menor = origem.distance_to(toque.position)
				escolhido = item
	return escolhido


func ponto_no_plano(mouse: Vector2) -> Vector3:
	var ponto: Variant = Plane(Vector3.UP, 0.0).intersects_ray(
			_camera.project_ray_origin(mouse), _camera.project_ray_normal(mouse))
	return ponto if ponto != null else Vector3.ZERO


## Alinha aos cubos do cenário, mantém dentro do mapa e apoia no chão.
func encaixar(lugar: Vector3) -> Vector3:
	return no_chao(Quadrados.prender(lugar).snappedf(Medidas.CUBO_DO_CENARIO))


## Leva todos pela mesma distância, sem mudar a arrumação entre eles. Na beira do mapa, o grupo inteiro para.
func levar_juntos(lugares: Array[Vector3], distancia: Vector3) -> Array[Vector3]:
	for lugar in lugares:
		distancia = Quadrados.prender(lugar + distancia) - lugar
	# em mapa que faz curva, o que serve para um pode tirar outro do mapa: aí ninguém sai do lugar
	if not lugares.all(func(lugar: Vector3) -> bool: return cabe_no_mapa(lugar + distancia)):
		distancia = Vector3.ZERO
	var levados: Array[Vector3] = []
	levados.assign(lugares.map(func(lugar: Vector3) -> Vector3: return no_chao(lugar + distancia)))
	return levados


func no_chao(lugar: Vector3) -> Vector3:
	return Vector3(lugar.x, _altura_do_chao(lugar.x, lugar.z), lugar.z)


func cabe_no_mapa(lugar: Vector3) -> bool:
	return Quadrados.dentro(lugar)


func _altura_do_chao(x: float, z: float) -> float:
	# Um pouco para dentro do cubo, para não cair bem na linha entre dois.
	var alto := Vector3(x + 0.01, 5.0, z + 0.01)
	for piso in Formas.malhas(_chao):
		var toque := Formas.toque(piso, alto, Vector3.DOWN)
		if not toque.is_empty():
			return toque.position.y
	return 0.0
