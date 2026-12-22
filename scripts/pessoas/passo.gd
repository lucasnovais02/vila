class_name Passo
extends Node
## Como o corpo anda, vira e cai: a velocidade, o giro, a inclinação na curva e a altura da queda. Quem decide para onde é o Humano.

## Descendo mais rápido que isto, em m/s, está caindo. O pulo comum não chega lá.
const RAPIDEZ_DE_QUEDA := 4.2
## O degrau mais alto que se sobe andando, em metros, com uma folga para a medida. Daí para cima é preciso pular.
const DEGRAU := 0.21
## Até onde olha para saber se em cima há chão plano, e o quanto plano: 1 é deitado.
const ADIANTE := 0.3
const PLANO := 0.95
## Virando parada mais rápido que isto, em radianos por segundo, a pessoa muda os pés de lugar, e por este tempo a cada vez, em segundos.
const VIRADA := 1.0
const TEMPO_DA_VIRADA := 0.1
## Com que pressa o corpo que se vê alcança o que já subiu.
const PRESSA_NO_DEGRAU := 14.0
## Até quanto o corpo que se vê vira para acompanhar a parede em que raspa, em radianos.
const VIRA_NA_PAREDE := PI / 2.5

@export var humano: Humano

var _angulo_alvo := 0.0
var _pulou := false
var _curva := 0.0
## O ponto mais alto desde que saiu do chão.
var _topo := 0.0
## O que o corpo que se vê ainda não subiu do degrau, em metros.
var _falta_subir := 0.0


func _process(delta: float) -> void:
	var alvo := _curva * deg_to_rad(humano.inclinacao_na_curva)
	humano.aparencia.rotation.z = lerpf(humano.aparencia.rotation.z, alvo, 1.0 - exp(-8.0 * delta))
	humano.aparencia.rotation.y = lerp_angle(humano.aparencia.rotation.y, _desvio_do_passo(), 1.0 - exp(-10.0 * delta))
	if _falta_subir > 0.0:
		_falta_subir = _falta_subir * exp(-PRESSA_NO_DEGRAU * delta) if _falta_subir > 0.001 else 0.0
		humano.aparencia.position.y = -_falta_subir


## Na diagonal, olhando para um ponto, o passo tocado é o mais perto do rumo (frente, lado ou costas).
## O corpo gira o que falta, até 45°, para as pernas irem para onde a pessoa vai. A cabeça continua no Olhar.
## O mesmo para quem raspa em uma parede: quer ir para um lado e desliza para outro.
func _desvio_do_passo() -> float:
	var plana := Vector3(humano.velocity.x, 0.0, humano.velocity.z)
	if plana.length() < 0.15:
		return 0.0
	var para := humano.global_basis.inverse() * plana
	if _raspando():
		return clampf(atan2(para.x, para.z), -VIRA_NA_PAREDE, VIRA_NA_PAREDE)
	if not humano.encarando() or not AnimadorHumano.RUMO_DO_PASSO.has(humano.animador.acao):
		return 0.0
	return angle_difference(AnimadorHumano.RUMO_DO_PASSO[humano.animador.acao], atan2(para.x, para.z))


## Anda para a frente encostada em algo que a desvia. Com as mãos ocupadas, o corpo não vira: levaria junto o que ela segura.
func _raspando() -> bool:
	return humano.is_on_wall() and humano.animador.acao in ["andar", "correr"] and humano.rumo() != Vector3.ZERO \
			and not humano.encarando() and not humano.carregador.esta_carregando()


# ---------- virar

## Quanto falta virar até a direção pedida, em radianos.
func curva_que_falta() -> float:
	return angle_difference(humano.rotation.y, _angulo_alvo)


func virar_ja(para: Vector3) -> void:
	virar_para(para - humano.global_position)
	humano.rotation.y = _angulo_alvo


func virar_aos_poucos(delta: float) -> void:
	humano.rotation.y = lerp_angle(humano.rotation.y, _angulo_alvo, 1.0 - exp(-humano.rapidez_do_giro * delta))


## Fica virada para este ângulo, até que algo a faça virar de novo.
func fixar_giro(angulo: float) -> void:
	_angulo_alvo = angulo


func virar_para(para_onde: Vector3) -> void:
	# A frente dos modelos é +Z.
	if Vector2(para_onde.x, para_onde.z).length() > 0.01:
		_angulo_alvo = atan2(para_onde.x, para_onde.z)


func girar(delta: float) -> void:
	var quem := humano.luta.encarando() if not humano.corpo_ocupado() else null
	if quem != null:
		virar_para(quem.global_position - humano.global_position)
	elif humano.encarando() and not humano.corpo_ocupado():
		virar_para(humano.ponto_encarado - humano.global_position)
	else:
		virar_para(humano.rumo())
	var antes := humano.rotation.y
	virar_aos_poucos(delta)
	# Só deita na curva quando está rápido.
	var rapidez := Vector2(humano.velocity.x, humano.velocity.z).length()
	var virou := angle_difference(antes, humano.rotation.y)
	if rapidez < 0.15 and absf(virou) > VIRADA * delta and not humano.corpo_ocupado():
		humano.aparencia.firmar_os_pes(TEMPO_DA_VIRADA, false)
	var embalo := clampf((rapidez - humano.velocidade_andando) / humano.velocidade_andando, 0.0, 1.0)
	_curva = -clampf(virou / delta / 4.0, -1.0, 1.0) * embalo


## Deixa de estar deitado na curva.
func endireitar() -> void:
	_curva = 0.0


# ---------- andar

## Mais rápido que consegue ir agora.
func velocidade_maxima() -> float:
	if humano.carregador.esta_carregando():
		return humano.velocidade_carregando # carregando não dá para correr
	if humano.agachado:
		return humano.velocidade_agachado
	if humano.luta.em_guarda:
		return _no_ritmo_do_passo(humano.velocidade_em_guarda)
	if humano.encarando():
		return _no_ritmo_do_passo(humano.velocidade_andando) # de lado e de costas não dá para correr
	return humano.velocidade_correndo if humano.correndo else humano.velocidade_andando


## A velocidade, limitada pelo passo que a pessoa vai dar nesse rumo e pelo ritmo_maximo.
func _no_ritmo_do_passo(velocidade: float) -> float:
	if humano.ritmo_maximo <= 0.0 or humano.rumo() == Vector3.ZERO:
		return velocidade
	var para := humano.global_basis.inverse() * humano.rumo()
	var passo := humano.animador.passo_em_guarda(para) if humano.luta.em_guarda else humano.animador.passo_por_rumo(para)
	return minf(velocidade, humano.aparencia.passos_por_rumo.get(passo, humano.aparencia.passo_andando) * humano.ritmo_maximo)


func acelerar(delta: float) -> void:
	var plana := Vector3(humano.velocity.x, 0.0, humano.velocity.z)
	plana = plana.move_toward(humano.rumo() * velocidade_maxima(), (humano.aceleracao if humano.is_on_floor() else humano.aceleracao_no_ar) * delta)
	humano.velocity.x = plana.x
	humano.velocity.z = plana.z
	if not humano.is_on_floor():
		humano.velocity += humano.get_gravity() * delta


## Um degrau baixo na frente: o corpo passa por cima da beirada neste passo. Devolve se passou, e então já andou.
## Só vale para o que não sai do lugar: ninguém sobe em caixa ou em gente.
func subir_degrau(delta: float) -> bool:
	var anda := Vector3(humano.velocity.x, 0.0, humano.velocity.z) * delta
	if not humano.is_on_floor() or humano.rumo() == Vector3.ZERO or anda.is_zero_approx():
		return false
	var bate := KinematicCollision3D.new()
	var aqui := humano.global_transform
	if not humano.test_move(aqui, anda, bate) or not bate.get_collider() is StaticBody3D or bate.get_normal().y > cos(humano.floor_max_angle):
		return false
	var em_cima := aqui.translated(Vector3.UP * DEGRAU)
	if not _plano_adiante(anda.normalized()) or humano.test_move(aqui, Vector3.UP * DEGRAU) or humano.test_move(em_cima, anda):
		return false
	em_cima = em_cima.translated(anda)
	var desce := KinematicCollision3D.new()
	if not humano.test_move(em_cima, Vector3.DOWN * DEGRAU, desce):
		return false
	var lugar := em_cima.origin + desce.get_travel()
	_falta_subir += maxf(0.0, lugar.y - aqui.origin.y)
	humano.global_position = lugar
	return true


func _plano_adiante(rumo: Vector3) -> bool:
	var alto := humano.global_position + rumo * ADIANTE + Vector3.UP * DEGRAU
	var raio := PhysicsRayQueryParameters3D.create(alto, alto + Vector3.DOWN * DEGRAU, humano.collision_mask, [humano.get_rid()])
	var chao := humano.get_world_3d().direct_space_state.intersect_ray(raio)
	return not chao.is_empty() and chao.collider is StaticBody3D and (chao.normal as Vector3).y > PLANO


## Quem esbarra em uma pessoa parada pede licença, e ela sai da frente.
func pedir_passagem() -> void:
	for i in humano.get_slide_collision_count():
		var outra := humano.get_slide_collision(i).get_collider() as Humano
		if outra != null and humano.direcao != Vector3.ZERO:
			outra.cabeca.dar_passagem(humano.direcao)


# ---------- pular e cair

func saltou() -> void:
	_pulou = true


## A queda passa a contar daqui.
func esquecer_queda() -> void:
	_falta_subir = 0.0
	humano.aparencia.position.y = 0.0
	_topo = humano.global_position.y


## Conta de que altura a pessoa caiu. O pulo comum só pousa.
func acompanhar_queda() -> void:
	if not humano.is_on_floor():
		_topo = maxf(_topo, humano.global_position.y)
		if humano.velocity.y < -RAPIDEZ_DE_QUEDA and not humano.tombo.preso():
			humano.animador.cair()
			_pulou = true
		return
	if _pulou and humano.velocity.y <= 0.0:
		_pulou = false
		humano.animador.pousar()
		humano.tombo.cair_de(_topo - humano.global_position.y)
	_topo = humano.global_position.y
