class_name Aperto
extends RefCounted
## Duas mãos dadas. Diz onde elas se encontram: no meio dos dois ombros, pendendo o que o braço mais curto deixa, com uma palma contra a outra.
## Os dois braços vão ao mesmo ponto, e por isso as mãos se encontram com pessoas de qualquer altura, andando ou paradas. Quem leva os braços são as Maos de cada um.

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
	return {"ponto": ponto, "palma": palma, "dedos": (ponto - quem.aparencia.ombro(de_que_lado)).slide(palma).normalized(), "longe": quem.aparencia.grossura_da_mao(),
			"cotovelo": quem.global_basis * Vector3(Braco.LADOS[de_que_lado] * 0.3, -0.5, -1.0), "so_o_braco": true,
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


## A esquerda da pessoa é +X.
func lado_de(quem: Humano) -> String:
	return ".L" if (lado > 0.0) == (quem == quem_leva) else ".R"
