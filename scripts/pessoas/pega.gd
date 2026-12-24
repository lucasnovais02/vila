class_name Pega
extends RefCounted
## Pegar e pôr com as mãos, em qualquer altura: o corpo desce até o objeto, toca, e sobe. Pôr é o mesmo, com o objeto na descida.
## Nenhum objeto é conhecido aqui. A altura dele escolhe o movimento e até onde o corpo desce. Só para o corpo que sabe "erguer_com_as_duas": do homem_p18 em diante.
## Os números estão em dados/pegar.json. Cada linha de "pontos" é um instante do movimento, de 0 a 1: [instante, altura da mão, quanto a mão está à frente, até onde as pernas ocupam a frente], em metros.
## Quem conta os passos é a Manobra. Até o toque, o objeto pegado não sai do lugar, e o posto não sai da mão.

const TABELA := "res://dados/pegar.json"
## De quantas direções a mão pode chegar a um cabo, e de quantas a pessoa pode chegar a um objeto no chão.
const VOLTAS := 24
const RUMOS: Array[float] = [0.0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5]
## Ao recuar: o passo inteiro ou, sem espaço, parte dele.
const PARTES_DO_PASSO: Array[float] = [1.0, 0.66, 0.33]
## Quanto pesa, ao escolher como a mão chega: os dedos seguirem o braço, a palma olhar para baixo, ela olhar para o meio do objeto, o polegar ficar do lado certo do cabo e a pessoa não dar a volta.
const PESO_DOS_DEDOS := 1.0
const PESO_DA_PALMA := 0.6
const PESO_DO_MEIO := 0.5
const PESO_DO_POLEGAR := 1.0
const PESO_DA_VOLTA := 0.3
## Por metro que a ponta dos dedos esticados passaria do chão ou da mesa, para quem "dedos_no_chao", e quanto ela fica à frente do meio da palma.
const PESO_DO_CHAO := 40.0
## Com a mão deitada, os dedos quase não seguem o braço, e dar a volta parecia valer a pena: ela pisava no objeto.
const PESO_DA_VOLTA_NO_CHAO := 1.5
const ATE_AS_PONTAS := 0.1
## Por metro além do alcance, que está na tabela.
const PESO_DO_LONGE := 6.0
## De onde o braço sai, para essa conta, em metros acima dos pés: com o tronco curvado para o chão, e em pé.
const OMBRO := Vector2(0.95, 1.4)
const MEIO_OMBRO := 0.15
## Ao procurar onde pôr: até onde mais longe, a que altura começa a olhar para baixo, quanto o chão pode variar debaixo do objeto, e a folga para ele caber. Em metros.
const MAIS_LONGE: Array[float] = [0.0, 0.1, 0.2, 0.3]
const VOLTAS_NO_LUGAR := 12
## Pior que isto, a mão não chega lá direito.
const NOTA_MINIMA := -0.5
const DE_LADO: Array[float] = [0.0, 0.3, -0.3, 0.6, -0.6]
const PROCURA: Array[float] = [0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6]
const OLHA_DE := 1.75
const PLANO := 0.07
const FOLGA := 0.03
## Em que partes do comprimento e da largura do objeto se olha o que há debaixo.
const AO_LONGO: Array[float] = [0.02, 0.25, 0.5, 0.75, 0.98]
const NA_LARGURA: Array[float] = [0.1, 0.5, 0.9]

## VIRA para o objeto. Para pôr, ERGUE o que tem na mão e, se é em uma mesa, AVANCA até ela. DESCE, e no fim toca. SOBE. Da mesa, RECUA um passo, para nada passar por ela, e GUARDA, que é ficar com ele do jeito de levar.
enum Fase { VIRA, ERGUE, AVANCA, DESCE, SOBE, RECUA, GUARDA }

static var tabela: Dictionary = Tabela.ler(TABELA)

var humano: Humano

var _item: Carregavel
var _pondo := false
var _movimento := ""
## Até que instante do movimento o corpo desce.
var _baixo := 0.0
## De 0, só esticar a mão, a 1, agachar até o fim: quanto demora.
var _fundo := 0.0
var _tempo := 0.0
## Em que instante do movimento ela está.
var _instante := 0.0
var _fases: Array[Fase] = []
var _tocou := false
## O corpo todo está no movimento, e não andando nem parado.
var _no_movimento := false
## O objeto está, ou vai, em cima de alguma coisa, e não no chão.
var _no_alto := false
## Onde o corpo fica no toque, e para onde recua depois.
var _lugar := Vector3.ZERO
var _volta_a := Vector3.ZERO
## Onde o objeto está, ou vai ficar, no mundo.
var _alvo: Transform3D
## Como a mão direita chega ao cabo, no mundo. Vazio se são as duas mãos.
var _contato := {}
## Onde o movimento tinha a mão no toque. Infinito antes dele.
var _mao_no_toque := Vector3.INF
## Quanto ela já subiu desde o toque.
var _subiu := Vector3.ZERO
var _se_ajeita: Tween


func _init(de_quem: Humano) -> void:
	humano = de_quem


func sabe() -> bool:
	return humano.aparencia.sabe("erguer_com_as_duas")


func ativa() -> bool:
	return _item != null


# ---------- começar

## Devolve se começou. Falso se está alto demais.
func pegar(item: Carregavel) -> bool:
	var plano := _planejar(item, item.global_transform, RUMOS)
	if plano.is_empty():
		return false
	_comecar(item, plano, false)
	item.ser_reservado(humano)
	humano.carregador.reservar(item)
	return true


## Põe o que está nas mãos neste ponto, ou, sem ele, no que houver à frente. Devolve se há onde.
func por(ponto: Variant = null) -> bool:
	var item := humano.carregador.item
	var plano := _planejar(item, Transform3D(Basis(Vector3.UP, item.global_rotation.y), ponto), [0.0]) if ponto != null else _achar_lugar(item)
	if plano.is_empty():
		return false
	_comecar(item, plano, true)
	return true


func _comecar(item: Carregavel, plano: Dictionary, pondo: bool) -> void:
	_item = item
	_pondo = pondo
	_movimento = plano.movimento
	_baixo = plano.instante
	_fundo = plano.fundo
	_alvo = plano.alvo
	_contato = plano.contato
	_tempo = 0.0
	_tocou = false
	_mao_no_toque = Vector3.INF
	_no_movimento = false
	_no_alto = _alvo.origin.y - humano.global_position.y > tabela.mesa
	_lugar = plano.chega if plano.chega.is_finite() else humano.global_position
	_volta_a = _atras(plano.rumo, 0.0 if _contato.is_empty() else (item as ObjetoDeMao).ate_a_ponta())
	_montar_as_fases()
	humano.manobra.acabou.connect(_acabar, CONNECT_ONE_SHOT)
	humano.manobra.pegar(Vector3.INF if Fase.AVANCA in _fases else plano.chega, tabela.rapidez, _guiar)
	humano.passo.fixar_giro(atan2(plano.rumo.x, plano.rumo.z))


func _montar_as_fases() -> void:
	var uma := not _contato.is_empty()
	_fases = [Fase.VIRA]
	if _pondo:
		if uma or _no_alto:
			_fases.append(Fase.ERGUE)
		if _no_alto:
			_fases.append(Fase.AVANCA)
	_fases.append_array([Fase.DESCE, Fase.SOBE])
	if not _pondo:
		if _no_alto:
			_fases.append(Fase.RECUA)
		if uma or _no_alto:
			_fases.append(Fase.GUARDA)


## Um passo para trás, mais longo se o objeto é comprido, ou o que o espaço deixar.
func _atras(rumo: Vector3, comprido: float) -> Vector3:
	for parte: float in PARTES_DO_PASSO:
		var ali := _lugar - rumo * maxf(tabela.recua, comprido + tabela.alem_da_ponta) * parte
		if humano.cabe_em(ali):
			return ali
	return _lugar


# ---------- escolher

## O movimento, o lugar de onde pegar e como a mão chega, para o objeto que está ou vai ficar em "alvo". Os rumos são desvios, em radianos, da direção em que ele está.
func _planejar(item: Carregavel, alvo: Transform3D, rumos: Array[float]) -> Dictionary:
	var duas := item.ocupa_os_bracos(humano.aparencia)
	var caixa := alvo * Formas.caixa(item)
	var pega := caixa.get_center() if duas else (alvo * (item as ObjetoDeMao).cabo.transform).origin
	if duas:
		pega.y = caixa.position.y + caixa.size.y * Maos.ALTURA_DA_PEGADA
	var altura := pega.y - humano.global_position.y
	if altura > tabela.mais_alto:
		return {}
	var plano := _para_a_altura(altura, 2 if duas else 1)
	var direto := (pega - humano.global_position).slide(Vector3.UP).normalized()
	if direto == Vector3.ZERO:
		direto = humano.global_basis.z
	var melhor := -INF
	for desvio: float in [_ate_a_face(alvo, direto)] if duas else rumos:
		var rumo := direto.rotated(Vector3.UP, desvio)
		var longe: float = plano.pernas + _meia_fundura(item, alvo, rumo) if duas else plano.frente
		var chega := _chegar(pega, rumo, longe)
		if desvio != 0.0 and not chega.is_finite():
			continue
		var contato := {} if duas else melhor_contato(item as ObjetoDeMao, alvo, chega if chega.is_finite() else humano.global_position, rumo)
		var nota: float = contato.get("nota", 0.0) - absf(desvio) * (PESO_DA_VOLTA_NO_CHAO if humano.dedos_no_chao else PESO_DA_VOLTA)
		if nota > melhor:
			melhor = nota
			plano.merge({"rumo": rumo, "chega": chega, "contato": contato, "alvo": alvo}, true)
	if melhor == -INF: # não há lugar de frente para a face: de onde ela está
		plano.merge({"rumo": direto, "chega": Vector3.INF, "contato": {}, "alvo": alvo}, true)
	return plano


## O movimento que põe a mão mais perto desta altura, e em que instante dele.
static func _para_a_altura(altura: float, maos: int) -> Dictionary:
	var melhor := {}
	var menor := INF
	for nome: String in tabela.movimentos:
		var linha: Dictionary = tabela.movimentos[nome]
		if not float(maos) in linha.maos:
			continue
		var pontos: Array = linha.pontos
		for i in pontos.size() - 1:
			var parte := clampf(inverse_lerp(pontos[i][1], pontos[i + 1][1], altura), 0.0, 1.0)
			var falta := absf(lerpf(pontos[i][1], pontos[i + 1][1], parte) - altura)
			if falta < menor - 0.001:
				menor = falta
				melhor = {"movimento": nome, "instante": lerpf(pontos[i][0], pontos[i + 1][0], parte), "frente": lerpf(pontos[i][2], pontos[i + 1][2], parte), "pernas": lerpf(pontos[i][3], pontos[i + 1][3], parte)}
				melhor.fundo = absf(melhor.instante - linha.em_pe)
	return melhor


## A caixa se pega de frente para uma face, e não pela quina.
static func _ate_a_face(alvo: Transform3D, direto: Vector3) -> float:
	var visto := alvo.basis.inverse() * direto
	var angulo := atan2(visto.x, visto.z)
	return snappedf(angulo, PI / 2.0) - angulo


static func _meia_fundura(item: Carregavel, alvo: Transform3D, rumo: Vector3) -> float:
	return (Transform3D(Basis(Vector3.UP, -atan2(rumo.x, rumo.z)) * alvo.basis, Vector3.ZERO) * Formas.caixa(item)).size.z / 2.0


## O lugar mais perto do objeto em que ela cabe, ou infinito se já está bem onde está, ou se não há.
func _chegar(pega: Vector3, rumo: Vector3, longe: float) -> Vector3:
	var daqui := humano.global_position
	for mais: float in MAIS_LONGE:
		var ali := Vector3(pega.x, daqui.y, pega.z) - rumo * (longe + mais)
		if ali.distance_to(daqui) < tabela.folga:
			return Vector3.INF
		if humano.cabe_em(ali):
			return ali
	return Vector3.INF


## Como a mão direita segura este cabo, para quem está ali: {"ponto", "palma", "dedos", "polegar", "nota"}. O cabo é redondo: a mão pode girar em volta dele.
func melhor_contato(item: ObjetoDeMao, alvo: Transform3D, de_onde: Vector3, rumo: Vector3) -> Dictionary:
	var cabo := alvo * item.cabo.transform
	var eixo := cabo.basis.y.normalized()
	var ate_o_cabo := item.ate_o_cabo(humano.aparencia)
	var braco := cabo.origin - (de_onde + rumo.cross(Vector3.UP) * MEIO_OMBRO)
	var longe := maxf(0.0, braco.slide(Vector3.UP).length() - tabela.alcance)
	var ombro := clampf(cabo.origin.y - de_onde.y, OMBRO.x, OMBRO.y)
	var para_baixo := 1.0 - inverse_lerp(OMBRO.x, OMBRO.y, ombro) # o que está no alto não se pega por cima
	braco = (braco + Vector3.DOWN * ombro).normalized()
	var chao := _debaixo(cabo.origin, item) if humano.dedos_no_chao else -INF
	var ao_meio := (alvo * Formas.caixa(item).get_center() - cabo.origin).slide(eixo).limit_length(0.1) * 10.0
	var melhor := {"nota": -INF}
	for lado: float in [1.0, -1.0]:
		for volta in VOLTAS:
			var palma := cabo.basis.x.normalized().rotated(eixo, TAU * volta / VOLTAS)
			var polegar := eixo * lado
			var dedos := palma.cross(polegar)
			var nota := dedos.dot(braco) * PESO_DOS_DEDOS + palma.dot(Vector3.DOWN) * PESO_DA_PALMA * para_baixo + palma.dot(ao_meio) * PESO_DO_MEIO - (PESO_DO_POLEGAR if lado < 0.0 else 0.0) - longe * PESO_DO_LONGE
			var ponto := cabo.origin - palma * ate_o_cabo.x - dedos * ate_o_cabo.z
			nota -= maxf(0.0, chao - (ponto + dedos * ATE_AS_PONTAS).y) * PESO_DO_CHAO
			if nota > melhor.nota:
				melhor = {"ponto": ponto, "palma": palma, "dedos": dedos, "polegar": polegar, "nota": nota, "chao": chao}
	return melhor


## A altura do que segura o objeto debaixo deste ponto, no mundo, ou -INF.
func _debaixo(ponto: Vector3, item: Carregavel) -> float:
	var consulta := PhysicsRayQueryParameters3D.create(ponto + Vector3.UP * FOLGA, ponto + Vector3.DOWN * tabela.mesa, humano.collision_mask, [humano.get_rid(), item.get_rid()])
	return humano.get_world_3d().direct_space_state.intersect_ray(consulta).get("position", Vector3.DOWN * INF).y


# ---------- onde pôr

## O chão, a mesa ou a prateleira à frente, onde o objeto cabe e fica apoiado por inteiro. O mais alto vale primeiro: quem para na frente de uma mesa quer pôr nela. Vazio se não há.
func _achar_lugar(item: Carregavel) -> Dictionary:
	var rumo := humano.global_basis.z
	var duas := item.ocupa_os_bracos(humano.aparencia)
	var perto: float = tabela.movimentos.erguer_com_as_duas.pontos[0][2]
	if duas:
		perto += _meia_fundura(item, Transform3D(Basis(Vector3.UP, humano.rotation.y)), rumo)
	var pontos: Array[Vector3] = []
	for mais: float in PROCURA:
		for lado: float in DE_LADO:
			var ponto := humano.global_position + rumo * (perto + mais) + humano.global_basis.x * lado
			ponto.y = _apoio(ponto)
			if is_finite(ponto.y) and _caminho_livre(ponto, item):
				pontos.append(ponto)
	pontos.sort_custom(func(a: Vector3, b: Vector3) -> bool:
		if absf(a.y - b.y) > PLANO:
			return a.y > b.y
		return humano.global_position.distance_squared_to(a) < humano.global_position.distance_squared_to(b))
	for ponto in pontos:
		var melhor := {}
		for volta in (1 if duas else VOLTAS_NO_LUGAR):
			var giro := Basis(Vector3.UP, humano.rotation.y + TAU * volta / VOLTAS_NO_LUGAR)
			var centro := giro * (Formas.caixa(item).get_center() if duas else (item as ObjetoDeMao).cabo.position)
			var alvo := _apoiado(item, Transform3D(giro, ponto - Vector3(centro.x, 0.0, centro.z)))
			if not alvo.origin.is_finite():
				continue
			var plano := _planejar(item, alvo, [0.0])
			if not plano.is_empty():
				plano.nota = plano.contato.get("nota", 0.0) - _nas_pernas(item, plano) * PESO_DO_LONGE
				if melhor.is_empty() or plano.nota > melhor.nota:
					melhor = plano
		if not melhor.is_empty() and melhor.nota > NOTA_MINIMA:
			return melhor
	return {}


func _raio(de: Vector3, ate: Vector3) -> Dictionary:
	var consulta := PhysicsRayQueryParameters3D.create(de, ate, humano.collision_mask, [humano.get_rid(), humano.carregador.item.get_rid()])
	return humano.get_world_3d().direct_space_state.intersect_ray(consulta)


## A altura do que está debaixo deste ponto, ou infinito.
func _apoio(ponto: Vector3) -> float:
	var achado := _raio(Vector3(ponto.x, humano.global_position.y + OLHA_DE, ponto.z), Vector3(ponto.x, humano.global_position.y - 0.4, ponto.z))
	return achado.position.y if not achado.is_empty() and achado.normal.y > 0.95 else INF


func _caminho_livre(ponto: Vector3, item: Carregavel) -> bool:
	var alto := maxf(ponto.y, humano.global_position.y) + Formas.caixa(item).size.y * 0.5 + 0.1
	return _raio(Vector3(humano.global_position.x, alto, humano.global_position.z), Vector3(ponto.x, alto, ponto.z)).is_empty()


## Quantos metros do objeto, posto ali, ficam onde as pernas dobradas vão estar.
func _nas_pernas(item: Carregavel, plano: Dictionary) -> float:
	if (plano.alvo as Transform3D).origin.y - humano.global_position.y > tabela.mesa: # de pé, não dobra as pernas
		return 0.0
	var ali: Vector3 = plano.chega if plano.chega.is_finite() else humano.global_position
	var visto := Transform3D(Basis(Vector3.UP, atan2(plano.rumo.x, plano.rumo.z)), ali).affine_inverse() * (plano.alvo as Transform3D)
	return maxf(0.0, plano.pernas - (visto * Formas.caixa(item)).position.z)


## Este lugar, na altura do que há de mais alto debaixo do objeto. Infinito se ele não fica apoiado por inteiro ou não cabe.
func _apoiado(item: Carregavel, alvo: Transform3D) -> Transform3D:
	var caixa := Formas.caixa(item)
	var deitado := caixa.size.x > caixa.size.z
	var alto := -INF
	var baixo := INF
	for a in AO_LONGO:
		for l in NA_LARGURA:
			var chao := _apoio(alvo * (caixa.position + caixa.size * (Vector3(a, 0.0, l) if deitado else Vector3(l, 0.0, a))))
			alto = maxf(alto, chao)
			baixo = minf(baixo, chao)
			if alto - baixo > PLANO or not is_finite(chao):
				return Transform3D(alvo.basis, Vector3.INF)
	alvo.origin.y = alto - item.base() # apoiado pelo que ele tem de mais baixo, como a lâmina da enxada
	if item.cabe_em(alvo.translated(Vector3.UP * FOLGA), [humano.get_rid()]):
		return alvo
	return Transform3D(alvo.basis, Vector3.INF)


# ---------- fazer

## Chamada pela Manobra a cada passo da física. Devolve se acabou.
func _guiar(delta: float) -> bool:
	if not is_instance_valid(_item):
		_item = null
		return true
	_tempo += delta
	var linha: Dictionary = tabela.movimentos[_movimento]
	match _fase():
		Fase.VIRA:
			humano.animador.mover(0.0, _pondo and _contato.is_empty())
			if absf(humano.passo.curva_que_falta()) < tabela.vira_antes:
				return _proxima()
		Fase.ERGUE, Fase.GUARDA:
			if not _no_movimento:
				humano.animador.mover(0.0, _contato.is_empty())
			if _andou() >= 1.0:
				return _proxima()
		Fase.AVANCA, Fase.RECUA:
			var para := _lugar if _fase() == Fase.AVANCA else _volta_a
			humano.global_position = humano.global_position.move_toward(para, tabela.rapidez * delta)
			humano.animador.encarando = _fase() == Fase.RECUA
			humano.animador.mover(tabela.rapidez, _contato.is_empty(), Vector3.BACK if _fase() == Fase.AVANCA else Vector3.FORWARD)
			if humano.global_position.is_equal_approx(para):
				return _proxima()
		Fase.DESCE:
			_ir_para(lerpf(linha.em_pe, _baixo, smoothstep(0.0, 1.0, _andou())), delta)
			if _tempo >= _dura() + tabela.espera_no_toque:
				_tocar()
				return _proxima()
		Fase.SOBE:
			_ir_para(lerpf(_baixo, linha.em_pe, smoothstep(0.0, 1.0, _andou())), delta)
			if _andou() >= 1.0 or _andou() >= tabela.sai_andando and _fases.size() == 1 and humano.direcao != Vector3.ZERO:
				return _proxima()
	return false


func _fase() -> Fase:
	return _fases[0]


## Segundos da fase de agora.
func _dura() -> float:
	if _fase() in [Fase.ERGUE, Fase.GUARDA]:
		return tabela.ajeita
	var linha: Array = tabela.movimentos[_movimento]["sobe" if _fase() == Fase.SOBE else "desce"]
	return lerpf(linha[0], linha[1], _fundo)


## Quanto da fase de agora já foi, de 0 a 1.
func _andou() -> float:
	return minf(_tempo / _dura(), 1.0)


## Devolve se não há mais nenhuma.
func _proxima() -> bool:
	_fases.pop_front()
	_tempo = 0.0
	var aparencia := humano.aparencia
	if humano.dedos_no_chao and not _contato.is_empty():
		var perto := not _fases.is_empty() and _fase() in [Fase.DESCE, Fase.SOBE]
		aparencia.parar_os_dedos(Empunhadura.DIREITA, _contato.chao if perto else -INF)
	if _fases.is_empty():
		return true
	if _fase() == Fase.DESCE and not _no_movimento or _fase() == Fase.ERGUE and not _no_alto:
		_por_no_movimento()
	elif _fase() in [Fase.RECUA, Fase.GUARDA] and _no_movimento:
		_no_movimento = false
		humano.animador.terminar()
	if _contato.is_empty():
		if _pondo:
			if not _tocou:
				aparencia.levar(_levar)
		elif _fase() == Fase.DESCE:
			aparencia.segurar(_item, Maos.Jeito.LADOS, _dura() * 0.9, true)
	elif _fase() == Fase.ERGUE:
		aparencia.por_o_braco("", tabela.ajeita) # a pose de levar puxaria a mão
		aparencia.usar_a_esquerda(null)
		aparencia.apoiar_maos(_onde_a_mao)
		_ajeitar(_na_mao().affine_inverse() * _alvo)
	elif _fase() == Fase.DESCE and not _pondo:
		aparencia.apoiar_maos(_onde_a_mao)
		aparencia.fechar_a_mao(Empunhadura.DIREITA, Pegadas.encaixes.get(aparencia.corpo, {}).get("aberta", {}))
	elif _fase() == Fase.GUARDA:
		humano.carregador.acertar()
		_ajeitar(_item.encaixe_nas_maos(aparencia))
	return false


func _por_no_movimento() -> void:
	_no_movimento = true
	var linha: Dictionary = tabela.movimentos[_movimento]
	humano.aparencia.emendar(linha.desce[0] * 0.6)
	humano.animador.fazer(_movimento)
	_instante = linha.em_pe
	humano.aparencia.por_no_ponto(_movimento, _instante, _baixo < _instante)
	humano.aparencia.animacoes.speed_scale = 0.0


## O movimento anda até este instante, para a frente ou para trás, até o próximo passo da física.
func _ir_para(instante: float, delta: float) -> void:
	humano.aparencia.animacoes.speed_scale = absf(instante - _instante) * humano.aparencia.duracao(_movimento) / delta
	_instante = instante


func _tocar() -> void:
	_tocou = true
	var aparencia := humano.aparencia
	aparencia.por_no_ponto(_movimento, _baixo, tabela.movimentos[_movimento].em_pe < _baixo)
	if _pondo:
		humano.carregador.entregar()
		_item.ser_posto(_alvo)
		aparencia.levar(Callable())
	elif _contato.is_empty():
		_item.ir_para_as_maos(aparencia.ponto_carga, aparencia.ponto_carga.global_transform.affine_inverse() * _alvo)
		aparencia.levar(_levar)
	else:
		_item.ir_para_as_maos(aparencia.ponto_da_mao(), _na_mao().affine_inverse() * _alvo)
		aparencia.fechar_a_mao(Empunhadura.DIREITA, (_item as ObjetoDeMao).pegada(aparencia))


# ---------- uma mão

## A mão direita no cabo, no mundo: +X para fora da palma, +Y para o polegar, +Z para os dedos.
func _na_mao() -> Transform3D:
	return Transform3D(Basis(_contato.palma, _contato.polegar, _contato.dedos), _contato.ponto)


## Chega por cima, já virada, e sobe reta, com o objeto como estava. Só depois ela vira para o jeito de levar.
func _onde_a_mao(lado: String, mao: Vector3) -> Dictionary:
	if lado != Empunhadura.DIREITA or _fases.is_empty():
		return {}
	var peso := 1.0
	if _pondo:
		peso = smoothstep(0.0, 1.0, _andou()) if _fase() == Fase.ERGUE else 1.0 - smoothstep(0.0, 0.5, _andou()) if _fase() == Fase.SOBE else 1.0
	else:
		peso = smoothstep(0.2, 0.9, _andou()) if _fase() == Fase.DESCE else 1.0 - smoothstep(0.0, 1.0, _andou()) if _fase() == Fase.GUARDA else 1.0
	# entre a frente e o lado do corpo, contorna a coxa. Ao subir, já está aberta quando chega nela: o rabo de um cabo comprido passa rente à perna
	var por_fora := humano.global_basis * Vector3(tabela.por_fora[0], tabela.por_fora[1], tabela.por_fora[2])
	match _fase():
		Fase.ERGUE:
			por_fora *= 1.0 - smoothstep(0.0, 1.0, _andou())
		Fase.SOBE:
			por_fora *= 0.0 if _pondo else smoothstep(0.05, 0.6, _andou())
		Fase.AVANCA, Fase.DESCE:
			por_fora = Vector3.ZERO
	var ponto: Vector3 = _contato.ponto + _acima(mao) + por_fora + humano.global_position - _lugar
	if _fase() == Fase.SOBE: # as pernas dobradas ocupam a frente
		var falta: float = minf(humano.to_local(_contato.ponto).z, _na_tabela(_instante)[3] + tabela.livra) - humano.to_local(ponto).z
		ponto += humano.global_basis.z * maxf(0.0, falta)
	return _contato.merged({"ponto": ponto, "peso": peso, "curvando": true}, true)


## Quanto a mão está acima de onde vai tocar, ou tocou. Na mesa, só o bastante para livrá-la. No chão, sobe com o movimento, que são estas "maos", no mundo.
func _acima(maos: Vector3) -> Vector3:
	var perto := smoothstep(0.5, 1.0, _andou()) if _fase() == Fase.DESCE else 0.0 # de 0, no alto, a 1, no toque
	if _no_alto:
		if _fase() == Fase.SOBE:
			perto = 0.0 if not _pondo and _andou() >= 0.5 else 1.0 - smoothstep(0.0, 0.5, _andou())
		return Vector3.UP * tabela.livra * (1.0 - perto)
	if _fase() == Fase.SOBE:
		if not _mao_no_toque.is_finite():
			_mao_no_toque = maos
		_subiu = maos - _mao_no_toque
		return _subiu
	if _fase() == Fase.GUARDA: # o movimento já é outro
		return _subiu
	return Vector3.UP * maxf(0.0, maos.y - humano.global_position.y - _na_tabela(_baixo)[1]) * (1.0 - perto)


## O objeto gira na mão até ficar assim, visto por ela, sem o cabo sair da palma.
func _ajeitar(para: Transform3D) -> void:
	var item := _item as ObjetoDeMao
	if item.pende(): # ele mesmo fica em pé na mão
		return
	var cabo := item.cabo.position
	var de := item.transform.orthonormalized()
	_se_ajeita = item.create_tween()
	_se_ajeita.tween_method(func(quanto: float) -> void:
		var giro := Basis(de.basis.get_rotation_quaternion().slerp(para.basis.get_rotation_quaternion(), quanto))
		item.transform = Transform3D(giro, (de * cabo).lerp(para * cabo, quanto) - giro * cabo), 0.0, 1.0, tabela.ajeita * 0.9)


# ---------- as duas mãos

## Leva a caixa entre o toque e o peito, com o meio das duas mãos no movimento, no mundo. As mãos vão atrás dela: ver Maos.
func _levar(maos: Vector3) -> void:
	if _fases.is_empty() or not is_instance_valid(_item):
		return
	var no_peito := 0.0 # de 0, como no toque, a 1, como ela é levada
	match _fase():
		Fase.VIRA:
			no_peito = 1.0
		Fase.ERGUE:
			no_peito = 1.0 - smoothstep(0.0, 1.0, _andou())
		Fase.GUARDA:
			no_peito = smoothstep(0.0, 1.0, _andou())
		Fase.DESCE:
			no_peito = 0.0 if _no_alto else 1.0 - smoothstep(0.0, 0.95, _andou())
		Fase.SOBE:
			no_peito = 0.0 if _no_alto else smoothstep(0.1, 1.0, _andou())
	_item.global_transform = _entre_o_toque_e_o_peito(_acima(maos), no_peito)


func _entre_o_toque_e_o_peito(acima: Vector3, quanto: float) -> Transform3D:
	var aparencia := humano.aparencia
	var daqui := humano.global_transform.affine_inverse()
	var no_toque := daqui * _alvo.translated(humano.global_position - _lugar)
	var no_peito := daqui * (aparencia.ponto_carga.global_transform.orthonormalized() * _item.encaixe_nas_maos(aparencia))
	var onde := (no_toque.origin + Vector3.UP * acima.y).lerp(no_peito.origin, quanto)
	var giro := no_toque.basis.get_rotation_quaternion().slerp(no_peito.basis.get_rotation_quaternion(), quanto)
	var assim := Transform3D(Basis(giro), onde)
	# as pernas dobradas ocupam a frente: ela passa por fora delas
	var pernas := minf(_na_tabela(_instante)[3], (no_toque * Formas.caixa(_item)).position.z)
	assim.origin.z += maxf(0.0, pernas - (assim * Formas.caixa(_item)).position.z) * (1.0 - smoothstep(0.7, 1.0, quanto))
	return humano.global_transform * assim


## A linha de "pontos" neste instante do movimento.
func _na_tabela(instante: float) -> Array:
	var pontos: Array = tabela.movimentos[_movimento].pontos
	for i in pontos.size() - 1:
		if instante <= pontos[i + 1][0]:
			var parte := clampf(inverse_lerp(pontos[i][0], pontos[i + 1][0], instante), 0.0, 1.0)
			return range(4).map(func(k: int) -> float: return lerpf(pontos[i][k], pontos[i + 1][k], parte))
	return pontos[-1]


# ---------- acabar

## Também quando algo a interrompe: o que ainda não foi tocado continua no lugar, e o que está nas mãos fica nelas.
func _acabar() -> void:
	var item := _item
	_item = null
	_fases.clear()
	humano.animador.encarando = false
	var aparencia := humano.aparencia
	aparencia.levar(Callable())
	aparencia.apoiar_maos(Callable())
	aparencia.parar_os_dedos(Empunhadura.DIREITA, -INF)
	if _se_ajeita != null and _se_ajeita.is_valid() and not (_tocou and not _pondo):
		_se_ajeita.kill()
	if not is_instance_valid(item):
		return
	if _pondo:
		if not _tocou and humano.carregador.item == item:
			item.mudar_de_ponto(item.onde_fica(aparencia), item.encaixe_nas_maos(aparencia))
			humano.carregador.acertar()
	elif not _tocou:
		if humano.carregador.item == item:
			humano.carregador.entregar()
		item.deixar_onde_esta()
	elif humano.carregador.item == item:
		if _contato.is_empty():
			item.mudar_de_ponto(aparencia.ponto_carga, item.encaixe_nas_maos(aparencia))
		else: # interrompida antes de se ajeitar
			humano.carregador.acertar()
			if _se_ajeita == null or not _se_ajeita.is_valid():
				item.mudar_de_ponto(aparencia.ponto_da_mao(), item.encaixe_nas_maos(aparencia))
