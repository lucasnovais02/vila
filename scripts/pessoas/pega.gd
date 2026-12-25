class_name Pega
extends RefCounted
## Pegar e pôr com as mãos, em qualquer altura: o corpo desce até o objeto, toca, e sobe. Pôr é o mesmo, com o objeto na descida.
## Nenhum objeto é conhecido aqui. A altura dele escolhe o movimento e até onde o corpo desce. Só para o corpo que sabe "erguer_com_as_duas": do homem_p18 em diante.
## Os números estão em dados/pegar.json. Cada linha de "pontos" é um instante do movimento, de 0 a 1: [instante, altura da mão, quanto a mão está à frente, até onde as pernas ocupam a frente], em metros.
## Quem conta os passos é a Manobra. Até o toque, o objeto pegado não sai do lugar, e o posto não sai da mão.

const TABELA := "res://dados/pegar.json"
## Correndo, quanto da descida o corpo ainda desliza até o lugar. O resto é já parado, com a mão chegando.
const PARTE_DESLIZANDO := 0.8
## Ao recuar: o passo inteiro ou, sem espaço, parte dele.
const PARTES_DO_PASSO: Array[float] = [1.0, 0.66, 0.33]

## VAI até lá, no ritmo em que vinha, e se vira. Para pôr em uma mesa, ERGUE o que leva enquanto dá o último passo. DESCE, já com a mão a caminho e o corpo ainda chegando, e no fim toca. SOBE. Se o que pegou bateria na mesa, RECUA um passo com ele.
## Uma fase começa antes de a outra parar, e ninguém espera ficar em pé: do meio da subida em diante, a pose vira a de levar, ou a de andar, aos poucos.
enum Fase { VAI, ERGUE, DESCE, SOBE, RECUA }

static var tabela: Dictionary = Tabela.ler(TABELA)

var humano: Humano

## O objeto que está pegando ou pondo. Sem nada a fazer, null.
var item: Carregavel
var pondo := false
var movimento := ""
## Até que instante do movimento o corpo desce.
var baixo := 0.0
## De 0, só esticar a mão, a 1, agachar até o fim: quanto demora.
var _fundo := 0.0
var _tempo := 0.0
## Em que instante do movimento ela está.
var instante := 0.0
var _fases: Array[Fase] = []
var _tocou := false
## O corpo todo está no movimento, e não andando nem parado.
var _no_movimento := false
## O objeto está, ou vai, em cima de alguma coisa, e não no chão.
var no_alto := false
## Onde o corpo fica no toque, de que lado chega, e para onde recua depois.
var lugar := Vector3.ZERO
var _rumo := Vector3.BACK
var _volta_a := Vector3.ZERO
## A que rapidez vai até lá, em m/s, e de onde o corpo saiu nesta fase.
var _rapidez := 0.0
var _de_onde := Vector3.ZERO
## Onde o objeto está, ou vai ficar, no mundo.
var alvo: Transform3D
## Como a mão direita chega ao cabo, no mundo. Vazio se são as duas mãos.
var contato := {}

## Escolhe como pegar e onde pôr.
var planos: PlanoDaPega
## Diz onde a mão e o objeto ficam em cada quadro.
var _mao: MaoDaPega


func _init(de_quem: Humano) -> void:
	humano = de_quem
	planos = PlanoDaPega.new(humano)
	_mao = MaoDaPega.new(humano)


func sabe() -> bool:
	return humano.aparencia.sabe("erguer_com_as_duas")


func ativa() -> bool:
	return item != null


## Começou, e a mão ainda não tocou.
func a_caminho() -> bool:
	return ativa() and not _tocou


# ---------- começar

## Devolve se começou. Falso se está alto demais.
func pegar(novo: Carregavel) -> bool:
	var plano := planos.para_pegar(novo)
	if plano.is_empty():
		return false
	_comecar(novo, plano, false)
	novo.ser_reservado(humano)
	humano.carregador.reservar(novo)
	return true


## Põe o que está nas mãos neste ponto, ou, sem ele, no que houver à frente. Devolve se há onde.
func por(ponto: Variant = null) -> bool:
	return por_conforme(planos.para_por_em(ponto) if ponto != null else planos.plano_de_agora())


## Com um plano que os "planos" deram. Devolve se ele servia.
func por_conforme(plano: Dictionary) -> bool:
	if plano.is_empty():
		return false
	_comecar(humano.carregador.item, plano, true)
	return true


func _comecar(novo: Carregavel, plano: Dictionary, vai_por: bool) -> void:
	item = novo
	pondo = vai_por
	movimento = plano.movimento
	baixo = plano.instante
	_fundo = plano.fundo
	alvo = plano.alvo
	contato = plano.contato
	_rumo = plano.rumo
	_tempo = 0.0
	_tocou = false
	_mao.comecar()
	_no_movimento = false
	no_alto = alvo.origin.y - humano.global_position.y > tabela.mesa
	lugar = plano.chega if plano.chega.is_finite() else humano.global_position
	_rapidez = maxf(0.0, humano.velocity.dot(humano.global_position.direction_to(lugar)))
	_montar_as_fases()
	humano.manobra.acabou.connect(_acabar, CONNECT_ONE_SHOT)
	humano.manobra.pegar(_guiar)
	humano.animador.arranque.livre = false
	if pondo and com_as_duas():
		humano.aparencia.levar(_mao.levar)


func _montar_as_fases() -> void:
	_fases = [Fase.VAI]
	if pondo and no_alto:
		_fases.append(Fase.ERGUE)
	_fases.append_array([Fase.DESCE, Fase.SOBE])
	if not pondo and no_alto:
		var comprido := 0.0 if com_as_duas() else (item as ObjetoDeMao).ate_a_ponta()
		if com_as_duas() or comprido > tabela.curto:
			_volta_a = _atras(_rumo, clampf(comprido + tabela.alem_da_ponta, tabela.recua[0], tabela.recua[1]))
			_fases.append(Fase.RECUA)


func com_as_duas() -> bool:
	return contato.is_empty()


## Um passo para trás, ou o que o espaço deixar.
func _atras(rumo: Vector3, passo: float) -> Vector3:
	for parte: float in PARTES_DO_PASSO:
		var ali: Vector3 = lugar - rumo * passo * parte
		if humano.cabe_em(ali):
			return ali
	return lugar


# ---------- fazer

## Chamada pela Manobra a cada passo da física. Devolve se acabou.
func _guiar(delta: float) -> bool:
	if not is_instance_valid(item):
		item = null
		return true
	if humano.carregador.item != item and not (pondo and _tocou):
		return true # largado no caminho: já não é dela
	_tempo += delta
	_olhar_para_ele()
	var em_pe: float = tabela.movimentos[movimento].em_pe
	match fase():
		Fase.VAI:
			if _ir_ate_la(delta):
				return _proxima()
		Fase.ERGUE:
			_deslizar(lugar, _macio(andou()), delta)
			if andou() >= 1.0:
				return _proxima()
		Fase.DESCE:
			humano.global_position = _chegando()
			_ir_para(lerpf(em_pe, baixo, _macio(andou())), delta)
			if _tempo >= _dura():
				_tocar()
				return _proxima()
		Fase.SOBE:
			_ir_para(lerpf(baixo, em_pe, _macio(andou())), delta)
			var anda := humano.direcao != Vector3.ZERO
			if _fases.has(Fase.RECUA):
				_mao.erguer_a_ponta(delta)
			if not pondo and _fases.size() == 1 and andou() >= tabela.guarda_de:
				_mao.guardar()
			if andou() >= tabela.sobe_ate[0 if anda else 1]:
				return anda or _proxima()
		Fase.RECUA:
			_deslizar(_volta_a, smoothstep(0.0, 1.0, andou()), delta)
			_mao.erguer_a_ponta(delta)
			if andou() >= tabela.guarda_ao_recuar:
				_mao.guardar()
			if andou() >= 1.0 or humano.direcao != Vector3.ZERO:
				return _proxima()
	return false


## Falso assim que a última fase acaba.
func em_curso() -> bool:
	return not _fases.is_empty()


func fase() -> Fase:
	return _fases[0]


## A cabeça vai antes da mão. Do meio da descida em diante, quem a abaixa é o movimento.
func _olhar_para_ele() -> void:
	if fase() in [Fase.VAI, Fase.ERGUE] or fase() == Fase.DESCE and andou() < tabela.olha_ate:
		humano.aparencia.olhar_para(alvo.origin, true)


## Segundos da fase de agora. O pesado demora mais.
func _dura() -> float:
	if fase() == Fase.ERGUE:
		return maxf(tabela.ajeita, _de_onde.distance_to(lugar) / tabela.rapidez * 1.5)
	if fase() == Fase.RECUA:
		return _de_onde.distance_to(_volta_a) / tabela.rapidez * 1.5
	return _segundos("sobe" if fase() == Fase.SOBE else "desce")


func _segundos(qual: String) -> float:
	var linha: Array = tabela.movimentos[movimento][qual]
	return lerpf(linha[0], linha[1], _fundo) * (1.0 + item.mass * tabela.por_quilo)


## Quanto da fase de agora já foi, de 0 a 1.
func andou() -> float:
	return minf(_tempo / maxf(_dura(), 0.001), 1.0)


## O corpo sai e chega aos poucos. Ao subir, sai com mais impulso.
func _macio(parte: float) -> float:
	return smoothstep(0.0, 1.0, 1.0 - pow(1.0 - parte, tabela.impulso[1 if fase() == Fase.SOBE else 0]))


# ---------- levar o corpo

## Anda até perto o bastante para já ir se abaixando. Quem vinha correndo só perde o embalo no fim. Devolve se chegou, e já quase virada.
func _ir_ate_la(delta: float) -> bool:
	var falta := (lugar - humano.global_position).slide(Vector3.UP)
	var longe := falta.length()
	var ao_lado: float = tabela.antes_da_mesa if _fases[1] == Fase.ERGUE else maxf(tabela.desliza, _rapidez * _segundos("desce") * PARTE_DESLIZANDO / 2.0)
	var olha := falta if longe > tabela.anda_de_frente else _rumo
	humano.passo.fixar_giro(atan2(olha.x, olha.z))
	if longe <= ao_lado:
		if absf(angle_difference(humano.rotation.y, atan2(_rumo.x, _rumo.z))) < tabela.vira_antes:
			return true
		_rapidez = 0.0
	else:
		var a_passo: float = tabela.rapidez if not humano.carregador.esta_carregando() or not pondo else tabela.rapidez_com_carga
		var ate := sqrt(a_passo * a_passo + 2.0 * tabela.freio * (longe - ao_lado)) if _rapidez > a_passo else a_passo
		_rapidez = minf(ate, maxf(_rapidez, move_toward(_rapidez, a_passo, humano.aceleracao * delta)))
		humano.global_position += falta.limit_length(_rapidez * delta)
	humano.animador.encarando = false
	humano.animador.mover(_rapidez, pondo and com_as_duas())
	return false


## Do embalo que trazia até parar no lugar, sem tranco.
func _chegando() -> Vector3:
	var falta := _de_onde.distance_to(lugar)
	var dura := _dura() * PARTE_DESLIZANDO
	if _rapidez > 0.0:
		dura = minf(dura, 3.0 * falta / _rapidez) # com mais tempo que isto, passaria do lugar e voltaria
	var s := minf(_tempo / maxf(dura, 0.001), 1.0)
	var foi := (3.0 - 2.0 * s) * s * s * falta + _rapidez * dura * s * (1.0 - s) * (1.0 - s)
	return _de_onde.move_toward(lugar, foi)


## Um passo, para a frente ou para trás, sem deixar de olhar para o objeto.
func _deslizar(ate: Vector3, parte: float, delta: float) -> void:
	var antes := humano.global_position
	humano.global_position = _de_onde.lerp(ate, parte)
	humano.animador.encarando = true
	humano.animador.mover(antes.distance_to(humano.global_position) / delta, com_as_duas(), humano.global_basis.inverse() * (ate - _de_onde))


# ---------- de uma fase à outra

## Devolve se não há mais nenhuma.
func _proxima() -> bool:
	_fases.pop_front()
	if _fases.is_empty():
		return true
	_tempo = 0.0
	_de_onde = humano.global_position
	humano.passo.fixar_giro(atan2(_rumo.x, _rumo.z))
	match fase():
		Fase.ERGUE:
			if not com_as_duas():
				_mao.levar_a_mao()
		Fase.DESCE:
			_por_no_movimento()
			if com_as_duas():
				if not pondo:
					humano.aparencia.segurar(item, Maos.Jeito.LADOS, _dura() * 0.9, true)
				return false
			if humano.dedos_no_chao:
				humano.aparencia.parar_os_dedos(Empunhadura.DIREITA, contato.chao)
			if not pondo:
				humano.aparencia.apoiar_maos(_mao.onde_a_mao)
				humano.aparencia.fechar_a_mao(Empunhadura.DIREITA, Pegadas.encaixes.get(humano.aparencia.corpo, {}).get("aberta", {}))
			elif not no_alto:
				_mao.levar_a_mao()
		Fase.RECUA:
			_largar_o_movimento()
			humano.animador.terminar()
	return false


func _por_no_movimento() -> void:
	_no_movimento = true
	var linha: Dictionary = tabela.movimentos[movimento]
	humano.animador.encarando = false
	humano.aparencia.emendar(_dura() * tabela.emenda_ao_descer)
	humano.animador.fazer(movimento)
	instante = linha.em_pe
	humano.aparencia.por_no_ponto(movimento, instante, baixo < instante)
	humano.aparencia.animacoes.speed_scale = 0.0


## A pose de agora, ainda meio abaixada, vira aos poucos a de quem anda ou fica em pé.
func _largar_o_movimento() -> void:
	if _no_movimento:
		_no_movimento = false
		humano.aparencia.emendar(tabela.emenda_ao_sair)


## O movimento anda até este instante, para a frente ou para trás, até o próximo passo da física.
func _ir_para(ate: float, delta: float) -> void:
	humano.aparencia.animacoes.speed_scale = absf(ate - instante) * humano.aparencia.duracao(movimento) / delta
	instante = ate


func _tocar() -> void:
	_tocou = true
	var aparencia := humano.aparencia
	aparencia.por_no_ponto(movimento, baixo, tabela.movimentos[movimento].em_pe < baixo)
	if pondo:
		humano.carregador.entregar()
		item.ser_posto(alvo)
		aparencia.levar(Callable())
	elif contato.is_empty():
		item.ir_para_as_maos(aparencia.ponto_carga, aparencia.ponto_carga.global_transform.affine_inverse() * alvo)
		aparencia.levar(_mao.levar)
	else:
		item.ir_para_as_maos(aparencia.ponto_da_mao(), _mao.na_mao().affine_inverse() * alvo)
		aparencia.fechar_a_mao(Empunhadura.DIREITA, (item as ObjetoDeMao).pegada(aparencia))


# ---------- acabar

## Também quando algo a interrompe: o que ainda não foi tocado continua no lugar, e o que está nas mãos fica nelas.
func _acabar() -> void:
	var era := item
	item = null
	_fases.clear()
	_largar_o_movimento()
	humano.animador.encarando = false
	var aparencia := humano.aparencia
	aparencia.levar(Callable())
	aparencia.apoiar_maos(Callable())
	aparencia.parar_os_dedos(Empunhadura.DIREITA, -INF)
	if not is_instance_valid(era) or humano.carregador.item != era:
		return
	if not pondo and not _tocou:
		humano.carregador.entregar()
		era.deixar_onde_esta()
		return
	if com_as_duas():
		era.mudar_de_ponto(aparencia.ponto_carga, era.encaixe_nas_maos(aparencia))
		return
	_mao.guardar()
