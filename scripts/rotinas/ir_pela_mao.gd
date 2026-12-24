extends Rotina
## Vai pela mão de quem a leva, no ritmo de quem leva.
## Solta sozinha se ficar longe demais, por exemplo presa atrás de uma pedra.
## Quem começa é a Mao, e quem solta pode ser qualquer um dos dois.

## Os jeitos de levar alguém: onde a pessoa vai, em metros, e a pose do braço de cada um. E como vai quem corre.
static var JEITOS: Dictionary = Tabela.ler(Aperto.TABELA)
const SOLTA_DE := 1.5
## Quão rápido corrige a distância até o seu lugar, por segundo.
const FIRMEZA := 4.0
## Até quanto acima da própria velocidade pode ir para alcançar.
const PRESSA := 1.4

var lider: Humano
var jeito := "puxar"
## 1 à esquerda de quem leva, -1 à direita.
var lado := 1.0
## De 0, andando, a 1, correndo: a passagem é aos poucos.
var _corre := 0.0


func decidir(cabeca: Cabeca) -> void:
	var eu := cabeca.humano
	if is_instance_valid(lider) and eu.carregador.de_mao_dada() != lider:
		cabeca.liberar() # alguém soltou a mão de propósito
		return
	if not is_instance_valid(lider) or not lider.is_inside_tree() or eu.global_position.distance_to(lider.global_position) > SOLTA_DE:
		cabeca.desistir(Textos.de("falas.nao_acompanho"))
		return
	var medidas: Dictionary = JEITOS[jeito]
	var vaga := lider.global_position + lider.global_basis * Vector3(lado * medidas.ao_lado, 0.0, -medidas.atras)
	var querida := lider.get_real_velocity() + (vaga - eu.global_position) * FIRMEZA
	var plana := lider.get_real_velocity().slide(Vector3.UP).length()
	var quer := clampf(inverse_lerp(lider.velocidade_andando, lider.velocidade_correndo, plana), 0.0, 1.0) if lider.correndo else 0.0
	_corre = move_toward(_corre, quer, eu.get_physics_process_delta_time() / JEITOS.correndo.segundos)
	if _corre > 0.0:
		querida = querida.lerp(_atras_correndo(eu), _corre)
	querida.y = 0.0
	eu.correndo = lider.correndo
	eu.direcao = (querida / eu.passo.velocidade_maxima()).limit_length(PRESSA)
	if eu.direcao.length() < 0.05: # chegou: olha para onde quem leva olha
		eu.direcao = Vector3.ZERO
		eu.passo.fixar_giro(lider.rotation.y)


## Correndo, vai como na ponta de uma corda: os ombros das mãos dadas ficam sempre à mesma distância, e a pessoa gira em volta de quem leva até ficar atrás.
## Na meia-volta, passa pelo lado da mão, e não pelo outro.
func _atras_correndo(eu: Humano) -> Vector3:
	var t: Dictionary = JEITOS.correndo
	var de := (eu.global_position - lider.global_position).slide(Vector3.UP)
	var visto := lider.global_basis.inverse() * de
	var outro_lado := deg_to_rad(t.graus_do_outro_lado)
	var esta := fposmod(atan2(visto.x * lado, visto.z) + outro_lado, TAU) - outro_lado
	var falta := (deg_to_rad(t.graus) - esta) * lado
	var ombro_dele := lider.aparencia.ombro(".L" if lado > 0.0 else ".R")
	var ombro_dela := eu.aparencia.ombro(".R" if lado > 0.0 else ".L")
	var corda := (Aperto.alcance(lider) + Aperto.alcance(eu)) * (t.esticado as float)
	var no_chao := sqrt(maxf(0.0, corda * corda - pow(ombro_dela.y - ombro_dele.y, 2.0)))
	var estica := maxf(no_chao - (ombro_dela - ombro_dele).slide(Vector3.UP).length(), (t.perto as float) - de.length())
	var gira: float = t.gira_ate * clampf(1.0 + estica / t.folga, 0.0, 1.0) # longe demais, primeiro chega perto
	return lider.get_real_velocity() + de.normalized() * estica * t.firmeza + (Vector3.UP.cross(de) * falta * FIRMEZA).limit_length(gira)


## Quem leva é que sabe até quando. Presa em algo, ela fica longe e solta.
func o_que_falta(_cabeca: Cabeca) -> Array:
	return []


func ao_sair(cabeca: Cabeca) -> void:
	cabeca.humano.direcao = Vector3.ZERO
	cabeca.humano.correndo = false
	cabeca.humano.carregador.soltar_mao()


func pausa(_humano: Humano) -> float:
	return 0.0


## Não continua depois de fechar o jogo: as mãos voltam soltas.
func restaurar(_estado: Dictionary, _mundo: Mundo) -> bool:
	return false
