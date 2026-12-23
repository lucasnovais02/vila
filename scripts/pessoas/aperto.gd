class_name Aperto
extends RefCounted
## Duas mãos dadas. Diz onde elas se encontram: no meio dos dois ombros, pendendo o que o braço mais curto deixa, com uma palma contra a outra.
## Os dois braços vão ao mesmo ponto, e por isso as mãos se encontram com pessoas de qualquer altura, andando ou paradas. Quem leva os braços são as Maos de cada um.

## Onde cada um vai é da rotina ir_pela_mao.gd. A linha "bracos" é daqui.
const TABELA := "res://dados/mao_dada.json"
static var tabela: Dictionary = Tabela.ler(TABELA)
## O braço não chega a esticar todo.
const SOLTURA := 0.97
const TEMPO_PARA_DAR := 0.25

var quem_leva: Humano
var quem_vai: Humano
## 1 se quem vai está à esquerda de quem leva, -1 à direita.
var lado := 1.0
## Onde as palmas se encontram, e para onde a de quem leva aponta, no mundo.
var ponto := Vector3.ZERO
var _palma := Vector3.ZERO
## De 0, as mãos pendem, a 1, os braços esticados entre quem corre na frente e quem vai atrás. Só correndo, e com os ombros longe.
var _esticados := 0.0
var _quadro := -1
var _comecou := Engine.get_physics_frames()


func _init(leva: Humano, vai: Humano, de_que_lado: float) -> void:
	quem_leva = leva
	quem_vai = vai
	lado = de_que_lado
	ligar(leva)
	ligar(vai)


## Também serve para quem trocou de aparência no meio.
func ligar(quem: Humano) -> void:
	quem.aparencia.apoiar_maos(contato.bind(quem))


## O contato que as Maos pedem a cada quadro: ver Maos.apoiar.
func contato(de_que_lado: String, _mao: Vector3, quem: Humano) -> Dictionary:
	if de_que_lado != lado_de(quem) or not is_instance_valid(quem_leva) or not is_instance_valid(quem_vai):
		return {}
	_encontrar()
	if _palma == Vector3.ZERO:
		return {}
	var palma := _palma if quem == quem_leva else -_palma
	var rumo := (ponto - quem.aparencia.ombro(de_que_lado)).normalized()
	var pendendo: Vector3 = quem.global_basis * Vector3(Braco.LADOS[de_que_lado] * 0.3, -0.5, -1.0)
	# o cotovelo de um braço solto aponta para trás. Levando o braço, ele vai junto, sem torcer
	var sem_torcer := Quaternion(Vector3.DOWN, rumo) * -quem.global_basis.z
	return {"ponto": ponto, "palma": palma, "dedos": rumo.slide(palma).normalized(), "longe": quem.aparencia.grossura_da_mao(),
			"cotovelo": pendendo.lerp(sem_torcer, _esticados),
			"so_o_braco": _esticados <= 0.0, # correndo os ombros balançam, e o corpo vai um pouco atrás da mão
			"peso": smoothstep(0.0, TEMPO_PARA_DAR, float(Engine.get_physics_frames() - _comecou) / Engine.physics_ticks_per_second)}


## Uma vez por quadro, para valer o mesmo ponto para os dois: cada corpo se mexe em um momento do quadro.
func _encontrar() -> void:
	if _quadro == Engine.get_process_frames():
		return
	_quadro = Engine.get_process_frames()
	var dele := quem_leva.aparencia.ombro(lado_de(quem_leva))
	var dela := quem_vai.aparencia.ombro(lado_de(quem_vai))
	var entre := (dela - dele) * Vector3(1, 0, 1)
	var braco := minf(quem_leva.aparencia.alcance_do_braco(), quem_vai.aparencia.alcance_do_braco()) * SOLTURA
	var pende := sqrt(maxf(0.0, braco * braco - entre.length_squared() / 4.0)) - absf(dela.y - dele.y) / 2.0
	ponto = (dele + dela) / 2.0 + Vector3.DOWN * maxf(0.0, pende)
	# a palma de quem leva vira para trás, ou para o próprio corpo se a outra pessoa vem atrás
	_palma = Vector3.UP.cross(entre.normalized()) * lado
	var longe := dele.distance_to(dela)
	var os_dois := alcance(quem_leva) + alcance(quem_vai)
	var corre := quem_leva.correndo and quem_leva.get_real_velocity().slide(Vector3.UP).length() > quem_leva.velocidade_andando * 1.1
	var quer := smoothstep(tabela.bracos.comeca, tabela.bracos.acaba, longe / os_dois) if corre else 0.0
	_esticados = move_toward(_esticados, quer, quem_leva.get_process_delta_time() / tabela.bracos.segundos)
	_nao_virar_a_palma()
	if _esticados > 0.0:
		ponto = ponto.lerp(_ponto_esticado(dele, dela, longe), _esticados)


## Os dois braços com a mesma dobra, cada um do seu tamanho, e as mãos um pouco abaixo da linha entre os ombros.
func _ponto_esticado(dele: Vector3, dela: Vector3, longe: float) -> Vector3:
	var a: float = alcance(quem_leva) * tabela.bracos.dobra
	var b: float = alcance(quem_vai) * tabela.bracos.dobra
	var rumo := (dela - dele) / longe
	var ate := clampf((a * a - b * b + longe * longe) / (2.0 * longe), 0.0, longe) if longe < a + b else longe * a / (a + b)
	return dele + rumo * ate + Vector3.DOWN.slide(rumo).normalized() * sqrt(maxf(0.0, a * a - ate * ate) if longe < a + b else 0.0)


## Na meia-volta quem vai fica um instante na frente, e a palma daria a volta no pulso. Ela para no meio do caminho.
func _nao_virar_a_palma() -> void:
	var para_o_corpo := -quem_leva.global_basis.x * lado
	const FOLGA := deg_to_rad(70.0)
	var virou := fposmod(-lado * para_o_corpo.signed_angle_to(_palma, Vector3.UP) + FOLGA, TAU) - FOLGA
	var ate := deg_to_rad(lerpf(tabela.bracos.palma_ate[0], tabela.bracos.palma_ate[1], _esticados))
	if virou > ate:
		_palma = para_o_corpo.rotated(Vector3.UP, -lado * ate)


## Do ombro ao meio da mão, com o braço esticado.
static func alcance(quem: Humano) -> float:
	return quem.aparencia.alcance_do_braco() + Braco.ATE_O_MEIO


## A esquerda da pessoa é +X.
func lado_de(quem: Humano) -> String:
	return ".L" if (lado > 0.0) == (quem == quem_leva) else ".R"
