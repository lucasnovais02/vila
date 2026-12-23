class_name Pausa
extends Node
## Para a animação e os ajustes do esqueleto de quem ninguém vê. O corpo continua andando e trabalhando igual.
## Só quem dá passos, espera ou está sentado para. Quem faz algo que depende da pose fica fora disso: ver Humano.pose_importa.
## Volta antes de aparecer, ou na hora em que alguém pergunta pela pose, como quem mira um golpe nela. Ao voltar, o tempo que passou é dado de uma vez.

## Metros além da beira da tela. Perto dela a pessoa continua animada, porque a sombra dela pode aparecer.
const MARGEM := 10.0
## Segundos sem parar de novo depois que alguém precisou da pose.
const ESPERA := 1.0
## Depois da Aparencia, do AnimadorHumano e da câmera, para quem volta já aparecer na pose certa.
const ORDEM := 10

## Sem janela não há tela. Os testes medem a pose de quem a câmera não vê, e quem quer testar a pausa a liga.
static var ligada := DisplayServer.get_name() != "headless"
## As beiras da tela neste quadro. São as mesmas para todos.
static var _beiras: Array[Plane] = []
static var _quadro := -1

@export var humano: Humano

var _aparencia: Aparencia
## Quando parou, e até quando não para, em passos da física.
var _desde := 0
var _acordada_ate := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # com o jogo parado, a câmera ainda gira
	process_priority = ORDEM
	set_process(false)


func parada() -> bool:
	return is_processing()


## Chamada pelo Humano de vez em quando.
func conferir() -> void:
	if ligada and not parada() and Engine.get_physics_frames() >= _acordada_ate and not humano.pose_importa() and not _a_vista():
		_aparencia = humano.aparencia
		_desde = Engine.get_physics_frames()
		_aparencia.animar_sozinha(false)
		set_process(true)


## Alguém vai usar a pose: ela fica certa agora, e continua por um tempo.
func voltar() -> void:
	_acordada_ate = Engine.get_physics_frames() + int(ESPERA * Engine.physics_ticks_per_second)
	if parada():
		set_process(false)
		_aparencia.animar_sozinha(true, float(Engine.get_physics_frames() - _desde) / Engine.physics_ticks_per_second)


## Só roda enquanto está parada.
func _process(_delta: float) -> void:
	if not ligada or humano.pose_importa() or _a_vista():
		voltar()


func _a_vista() -> bool:
	if _quadro != Engine.get_process_frames():
		_quadro = Engine.get_process_frames()
		var camera := humano.get_viewport().get_camera_3d()
		_beiras = camera.get_frustum() if camera != null else [] as Array[Plane]
	var onde := humano.global_position
	for beira in _beiras:
		if beira.distance_to(onde) > MARGEM:
			return false
	return true
