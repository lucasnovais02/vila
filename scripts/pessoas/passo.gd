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
## Sem nada na frente por esta distância, em metros, só procura degrau de novo depois de andar a metade dela, ou de mudar de rumo.
const LIVRE := 0.3
const MESMO_RUMO := 0.99
## Até quanto, em m/s, ela conta como na velocidade que quer: ver andar_leve.
const QUASE_CONSTANTE := 0.05
## E quanto o rumo pode mudar sem pedir o passo inteiro, que logo vem: uns 5 graus.
const QUASE_O_RUMO := 0.09
## Virando parada mais rápido que isto, em radianos por segundo, a pessoa muda os pés de lugar, e por este tempo a cada vez, em segundos.
const VIRADA := 1.0
const TEMPO_DA_VIRADA := 0.1
## Com que pressa o corpo que se vê alcança o que já subiu.
const PRESSA_NO_DEGRAU := 14.0
## Até quanto o corpo que se vê vira para acompanhar a parede em que raspa, em radianos.
const VIRA_NA_PAREDE := PI / 2.5
## Só para quem firma_o_pe. Correndo, falta virar mais que isto, em radianos: em vez de fazer a curva, planta o pé e freia antes de sair.
const MEIA_VOLTA := deg_to_rad(100.0)
## Daí para baixo, é só uma curva aberta: nem perde velocidade, nem precisa segurar o pé.
const CURVA_ABERTA := deg_to_rad(12.0)
## Quanto da velocidade a curva mais fechada tira, de 0 a 1, e com que pressa, em m/s².
const PERDE_NA_CURVA := 0.4
const FREIO_DA_CURVA := 14.0
## A freada da meia-volta, em m/s²: de 3,4 m/s a quase nada em 0,17 s.
const FREIO_DA_VOLTA := 18.0
## Mais devagar que isto, em m/s, a freada acabou.
const QUASE_PARADO := 0.4
## O peso para trás de quem freia para parar e de quem planta o pé, de 0 a 1.
const PESO_AO_PARAR := 1.0
const PESO_NA_VOLTA := 0.7
## Por quanto tempo o pé fica seguro depois do último passo da curva, em segundos.
const SEGURA_O_PE := 0.1
## Mais reto que isto, em radianos, o corpo está reto.
const QUASE_RETO := 0.001

@export var humano: Humano

var pulo: Pulo

var _angulo_alvo := 0.0
var _virada: Virada
var _pulou := false
var _curva := 0.0
## O ponto mais alto desde que saiu do chão.
var _topo := 0.0
## O que o corpo que se vê ainda não subiu do degrau, em metros.
var _falta_subir := 0.0
## O corpo que se vê está inclinado ou virado. Sem isto, não há conta a fazer.
var _torto := false
## No meio da freada de uma meia-volta.
var _plantando := false
## Corria e soltou a tecla: freia até parar.
var _parando := false
## De onde olhou para a frente e não viu nada, e para que lado.
var _livre_de := Vector3.INF
var _livre_para := Vector3.ZERO
## Os passos leves que ainda pode dar, e em que velocidade e rumo.
var _leves := 0
var _leve_velocidade := Vector3.ZERO
var _leve_rumo := Vector3.ZERO


func _ready() -> void:
	_virada = Virada.new(humano)
	pulo = Pulo.new(humano)


func _process(delta: float) -> void:
	var alvo := _curva * deg_to_rad(humano.inclinacao_na_curva)
	var desvio := _desvio_do_passo()
	_torto = _torto or alvo != 0.0 or desvio != 0.0
	if _torto:
		var giro := humano.aparencia.rotation
		giro.z = lerpf(giro.z, alvo, 1.0 - exp(-8.0 * delta))
		giro.y = lerp_angle(giro.y, desvio, 1.0 - exp(-10.0 * delta))
		if alvo == 0.0 and desvio == 0.0 and absf(giro.z) + absf(giro.y) < QUASE_RETO:
			giro = Vector3.ZERO
			_torto = false
		humano.aparencia.rotation = giro
	if _falta_subir > 0.0:
		_falta_subir = _falta_subir * exp(-PRESSA_NO_DEGRAU * delta) if _falta_subir > 0.001 else 0.0
		humano.aparencia.position.y = -_falta_subir


## Na diagonal, olhando para um ponto, o passo tocado é o mais perto do rumo (frente, lado ou costas).
## O corpo gira o que falta, até 45°, para as pernas irem para onde a pessoa vai. A cabeça continua no Olhar.
## Com os braços cheios, não gira: levaria junto o que ela segura.
## O mesmo para quem raspa em uma parede: quer ir para um lado e desliza para outro.
func _desvio_do_passo() -> float:
	var plana := Vector3(humano.velocity.x, 0.0, humano.velocity.z)
	if plana.length() < 0.15:
		return 0.0
	var para := humano.global_basis.inverse() * plana
	if _raspando():
		return clampf(atan2(para.x, para.z), -VIRA_NA_PAREDE, VIRA_NA_PAREDE)
	if humano.carregador.esta_carregando() or not humano.encarando() or Movimentos.rumo(humano.animador.acao) == INF:
		return 0.0
	return angle_difference(Movimentos.rumo(humano.animador.acao), atan2(para.x, para.z))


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
	elif humano.encarando() and (humano.arremesso.mira_andando() or not humano.corpo_ocupado()):
		virar_para(humano.ponto_encarado - humano.global_position)
	else:
		virar_para(humano.rumo())
	if _virada.seguir(humano.rumo() == Vector3.ZERO and (_solto() or _parada_com_carga()) and Vector2(humano.velocity.x, humano.velocity.z).length() < AnimadorHumano.PARADA):
		_curva = 0.0
		return
	if humano.rumo() != Vector3.ZERO and absf(curva_que_falta()) > CURVA_ABERTA and arranque_livre() and humano.animador.arranque.sabe("andar"):
		humano.aparencia.firmar_os_pes(SEGURA_O_PE, true) # quem tem o andar completo vira andando com o pé firme. Antes de girar, para o pé não ir junto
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
	if humano.arremesso.mira_andando():
		return _no_ritmo_do_passo(humano.arremesso.tabela().andando.velocidade)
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
	return minf(velocidade, humano.aparencia.passo_medido(passo) * humano.ritmo_maximo)


func acelerar(delta: float) -> void:
	var plana := Vector3(humano.velocity.x, 0.0, humano.velocity.z)
	if humano.animador.arranque.ativo() and arranque_livre():
		var ate := humano.animador.arranque.rapidez()
		var para := plana.normalized()
		if humano.rumo() != Vector3.ZERO:
			para = humano.rumo()
			ate = minf(maxf(ate, plana.dot(para)), velocidade_maxima()) # o que já ganhou não perde
		plana = plana.move_toward(para * ate, humano.aceleracao * delta)
	elif _firma_o_pe(plana.length()):
		plana = _com_o_pe_firme(plana, delta)
	else:
		_plantando = _plantando and plana.length() <= QUASE_PARADO # até sair do lugar, ainda é a meia-volta
		_parando = false
		plana = plana.move_toward(humano.rumo() * velocidade_maxima(), (humano.aceleracao if humano.is_on_floor() else humano.aceleracao_no_ar) * delta)
	humano.velocity.x = plana.x
	humano.velocity.z = plana.z
	if not humano.is_on_floor():
		humano.velocity += humano.get_gravity() * delta


## No chão, com o corpo livre e sem olhar para um ponto. De mão dada, não: são duas pessoas na mesma curva.
func _solto() -> bool:
	return humano.is_on_floor() and not humano.corpo_ocupado() and not humano.encarando() and not humano.luta.em_guarda \
			and not humano.agachado and not humano.carregador.esta_carregando() and humano.carregador.de_mao_dada() == null


## Com uma caixa nos braços, também vira dando os passos. Só para quem sabe pegar com o corpo: ver Pega.
func _parada_com_carga() -> bool:
	return humano.carregador.esta_carregando() and humano.carregador.pega.sabe() \
			and humano.is_on_floor() and not humano.corpo_ocupado() and not humano.encarando()


## Se a pessoa pode começar a andar ou correr, e parar, pelo movimento gravado.
func arranque_livre() -> bool:
	return _solto() and not _parando and not _plantando and (not humano.correndo or humano.animador.arranque.sabe("correr"))


## Se vale agora o jeito de correr de quem firma_o_pe: solta, e no embalo de uma corrida.
func _firma_o_pe(rapidez: float) -> bool:
	if humano.rumo() == Vector3.ZERO and humano.animador.arranque.sabe("correr"):
		return false # para pelo movimento gravado
	return humano.firma_o_pe and _solto() \
			and (rapidez > humano.velocidade_andando * 1.1 or (_plantando or _parando) and rapidez > QUASE_PARADO)


## Quem corre vai para onde o corpo olha: a velocidade vira junto com ele, e o pé não anda de lado. Na meia-volta, freia de frente enquanto vira.
## Tecla nova muda isto no mesmo passo: nada aqui espera acabar.
func _com_o_pe_firme(plana: Vector3, delta: float) -> Vector3:
	var quer := humano.rumo()
	_parando = quer == Vector3.ZERO
	if _parando:
		_plantando = false
		humano.aparencia.pesar(plana.normalized() * PESO_AO_PARAR)
		humano.aparencia.firmar_os_pes(SEGURA_O_PE, true)
		return plana.move_toward(Vector3.ZERO, humano.aceleracao * delta)
	var falta := plana.signed_angle_to(quer, Vector3.UP)
	_plantando = absf(falta) > MEIA_VOLTA
	if absf(falta) > CURVA_ABERTA:
		humano.aparencia.firmar_os_pes(SEGURA_O_PE, true)
	if _plantando:
		humano.aparencia.pesar(plana.normalized() * PESO_NA_VOLTA)
		return plana.move_toward(Vector3.ZERO, FREIO_DA_VOLTA * delta)
	var ate := velocidade_maxima() * quer.length() * (1.0 - PERDE_NA_CURVA * absf(falta) / MEIA_VOLTA)
	var rapidez := move_toward(plana.length(), ate, (humano.aceleracao if ate > plana.length() else FREIO_DA_CURVA) * delta)
	return plana.normalized().rotated(Vector3.UP, falta * (1.0 - exp(-humano.rapidez_do_giro * delta))) * rapidez


## Um degrau baixo na frente: o corpo passa por cima da beirada neste passo. Devolve se passou, e então já andou.
## Só vale para o que não sai do lugar: ninguém sobe em caixa ou em gente.
func subir_degrau(delta: float) -> bool:
	var anda := Vector3(humano.velocity.x, 0.0, humano.velocity.z) * delta
	if not humano.is_on_floor() or humano.rumo() == Vector3.ZERO or anda.is_zero_approx():
		return false
	var bate := KinematicCollision3D.new()
	var aqui := humano.global_transform
	if _nada_na_frente(aqui, anda.normalized()):
		return false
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


## Com muita gente, ou fora da tela, quem anda reto, sem nada perto, não refaz as contas a cada passo da física: segue na mesma velocidade. Devolve se seguiu.
## Mudou o rumo, ou algo a empurrou ou ocupou: o passo inteiro volta na hora.
func andar_leve(delta: float) -> bool:
	if _leves == 0:
		return false
	_leves -= 1
	if humano.pausa.passos_leves() == 0 or humano.velocity != _leve_velocidade or humano.rumo().distance_to(_leve_rumo) > QUASE_O_RUMO:
		_leves = 0
		return false
	virar_aos_poucos(delta)
	humano.global_position += Vector3(humano.velocity.x, 0.0, humano.velocity.z) * delta
	return true


## Depois de um passo inteiro: quantos dos próximos podem ser leves. "real" é a velocidade em que ela andou de verdade.
func contar_leves(real: Vector3) -> void:
	var quantos := humano.pausa.passos_leves()
	if quantos == 0 or not humano.is_on_floor() or humano.is_on_wall():
		return
	var rumo := humano.rumo()
	if rumo == Vector3.ZERO or humano.animador.arranque.ativo() or absf(curva_que_falta()) > CURVA_ABERTA:
		return
	var plana := Vector3(humano.velocity.x, 0.0, humano.velocity.z)
	if plana.distance_to(rumo * velocidade_maxima()) > QUASE_CONSTANTE or plana.distance_to(Vector3(real.x, 0.0, real.z)) > QUASE_CONSTANTE:
		return
	if not _ja_viu_livre(humano.global_transform, plana.normalized()):
		return
	_leve_velocidade = humano.velocity
	_leve_rumo = rumo
	quantos = mini(quantos, int((LIVRE - _livre_de.distance_to(humano.global_position)) / (plana.length() * get_physics_process_delta_time()))) # não passa do que já olhou
	_leves = quantos - (Engine.get_physics_frames() + humano.vez) % (quantos + 1) # cada pessoa cai em um passo: sem isto, todas fariam as contas juntas


## Olha longe de uma vez, para não perguntar à física a cada passo.
func _nada_na_frente(aqui: Transform3D, rumo: Vector3) -> bool:
	if _ja_viu_livre(aqui, rumo):
		return true
	if humano.test_move(aqui, rumo * LIVRE):
		return false
	_livre_de = aqui.origin
	_livre_para = rumo
	return true


func _ja_viu_livre(aqui: Transform3D, rumo: Vector3) -> bool:
	return not humano.is_on_wall() and _livre_para.dot(rumo) > MESMO_RUMO and _livre_de.distance_squared_to(aqui.origin) < LIVRE * LIVRE / 4.0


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
	pulo.acompanhar()
	if not humano.is_on_floor():
		_topo = maxf(_topo, humano.global_position.y)
		if humano.velocity.y < -RAPIDEZ_DE_QUEDA and not humano.tombo.preso():
			humano.animador.cair()
			_pulou = true
		return
	if _pulou and humano.velocity.y <= 0.0:
		_pulou = false
		humano.tombo.cair_de(_topo - humano.global_position.y)
		if not humano.tombo.preso() and not pulo.pousou(): # senão ela já cai ou amortece, e o pouso por baixo dava um salto na mão
			humano.animador.pousar(Vector2(humano.velocity.x, humano.velocity.z).length())
			humano.carregador.acertar()
	_topo = humano.global_position.y
