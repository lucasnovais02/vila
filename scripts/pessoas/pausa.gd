class_name Pausa
extends Node
## Para a animação e os ajustes do esqueleto de quem ninguém vê. O corpo continua andando e trabalhando igual.
## Só quem dá passos, espera ou está sentado para. Quem faz algo que depende da pose fica fora disso: ver Humano.pose_importa.
## Com muita gente na tela, quem só dá passos ou espera é animado um quadro sim, outro não.
## Volta antes de aparecer, ou na hora em que alguém pergunta pela pose, como quem mira um golpe nela. Ao voltar, o tempo que passou é dado de uma vez.

## Metros além da beira da tela. Perto dela a pessoa continua animada, porque a sombra dela pode aparecer.
const MARGEM := 10.0
## Segundos sem parar de novo depois que alguém precisou da pose.
const ESPERA := 1.0
## Pessoas à vista a partir das quais a animação delas se reveza, e abaixo das quais volta ao normal.
const MUITAS := 60
const POUCAS := 50
## De cada quantos passos da física, menos um, quem anda reto pode dar leves: ver Passo.andar_leve.
const LEVES_NA_MULTIDAO := 3
const LEVES_FORA_DA_TELA := 5
## Depois da Aparencia, do AnimadorHumano e da câmera, para quem volta já aparecer na pose certa.
const ORDEM := 10

## Sem janela não há tela. Os testes medem a pose de quem a câmera não vê, e quem quer testar a pausa a liga.
static var ligada := DisplayServer.get_name() != "headless"
## As beiras da tela neste quadro. São as mesmas para todos.
static var _beiras: Array[Plane] = []
static var _quadro := -1
static var _quantas_a_vista := 0
## Desligado, só nos testes que comparam: ver passos_leves.
static var passo_leve := true

@export var humano: Humano

var _aparencia: Aparencia
## Quando parou, e até quando não para, em passos da física.
var _desde := 0
var _acordada_ate := 0
var _esta_a_vista := false
var _reveza := false
## Segundos que a animação ainda não andou, quando se reveza.
var _falta_andar := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # com o jogo parado, a câmera ainda gira
	process_priority = ORDEM
	set_process(false)


func _exit_tree() -> void:
	_contar(false)


func parada() -> bool:
	return is_processing() and not _reveza


func reveza() -> bool:
	return _reveza


## Quantos passos leves seguidos ela pode dar: ver Passo.andar_leve. Ninguém os vê fora da tela, e na multidão bastam menos.
func passos_leves() -> int:
	return 0 if not passo_leve or not is_processing() else LEVES_NA_MULTIDAO if _reveza else LEVES_FORA_DA_TELA


## Chamada pelo Humano de vez em quando.
func conferir() -> void:
	if not ligada or parada():
		return
	var a_vista := _a_vista()
	_contar(a_vista)
	if _reveza and (not a_vista or _quantas_a_vista < POUCAS):
		_voltar_ao_normal()
	if _reveza or Engine.get_physics_frames() < _acordada_ate or a_vista and _quantas_a_vista < MUITAS or humano.pose_importa():
		return
	_aparencia = humano.aparencia
	_reveza = a_vista
	_falta_andar = 0.0
	_desde = Engine.get_physics_frames()
	_aparencia.animar_sozinha(false)
	set_process(true)


## Alguém vai usar a pose: ela fica certa agora, e continua por um tempo.
func voltar() -> void:
	_acordada_ate = Engine.get_physics_frames() + int(ESPERA * Engine.physics_ticks_per_second)
	if is_processing():
		_voltar_ao_normal()


func _voltar_ao_normal() -> void:
	set_process(false)
	var passaram := _falta_andar if _reveza else float(Engine.get_physics_frames() - _desde) / Engine.physics_ticks_per_second
	_reveza = false
	_aparencia.animar_sozinha(true, passaram)


## Só roda enquanto está parada ou se reveza.
func _process(delta: float) -> void:
	if _reveza:
		_revezar(delta)
	elif not ligada or humano.pose_importa() or _a_vista():
		voltar()



func _revezar(delta: float) -> void:
	if not ligada or humano.pose_importa():
		voltar()
	elif not get_tree().paused:
		_falta_andar += delta
		if (Engine.get_process_frames() + humano.vez) % 2 == 0:
			_aparencia.avancar(_falta_andar)
			_falta_andar = 0.0


func _contar(a_vista: bool) -> void:
	if a_vista != _esta_a_vista:
		_esta_a_vista = a_vista
		_quantas_a_vista += 1 if a_vista else -1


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
