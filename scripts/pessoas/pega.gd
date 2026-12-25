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
## Correndo, quanto da descida o corpo ainda desliza até o lugar. O resto é já parado, com a mão chegando.
const PARTE_DESLIZANDO := 0.8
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
## Quem escolhe o ponto pode deixar uma beirada para fora: esta parte tem de ficar apoiada.
const QUASE_TODO := 0.75
## Em que partes do caminho até lá se confere se a pessoa cabe.
const PARTES_DO_CAMINHO: Array[float] = [0.33, 0.66]
## Em que partes do comprimento e da largura do objeto se olha o que há debaixo.
const AO_LONGO: Array[float] = [0.02, 0.25, 0.5, 0.75, 0.98]
const NA_LARGURA: Array[float] = [0.1, 0.5, 0.9]

## VAI até lá, no ritmo em que vinha, e se vira. Para pôr em uma mesa, ERGUE o que leva enquanto dá o último passo. DESCE, já com a mão a caminho e o corpo ainda chegando, e no fim toca. SOBE. Se o que pegou bateria na mesa, RECUA um passo com ele.
## Uma fase começa antes de a outra parar, e ninguém espera ficar em pé: do meio da subida em diante, a pose vira a de levar, ou a de andar, aos poucos.
enum Fase { VAI, ERGUE, DESCE, SOBE, RECUA }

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
## Onde o corpo fica no toque, de que lado chega, e para onde recua depois.
var _lugar := Vector3.ZERO
var _rumo := Vector3.BACK
var _volta_a := Vector3.ZERO
## A que rapidez vai até lá, em m/s, e de onde o corpo saiu nesta fase.
var _rapidez := 0.0
var _de_onde := Vector3.ZERO
## Onde o objeto está, ou vai ficar, no mundo.
var _alvo: Transform3D
## Como a mão direita chega ao cabo, no mundo. Vazio se são as duas mãos.
var _contato := {}
## Onde o movimento tinha a mão no toque. Infinito antes dele.
var _mao_no_toque := Vector3.INF
## A mão direita como estava por último, vista pela pessoa: é de lá que ela sai, aos poucos, depois que acaba.
var _por_ultimo := {}
## Em que passo da física ela começou a ir para o jeito de levar. Negativo antes disso.
var _guarda_desde := -1


func _init(de_quem: Humano) -> void:
	humano = de_quem


func sabe() -> bool:
	return humano.aparencia.sabe("erguer_com_as_duas")


func ativa() -> bool:
	return _item != null


## Começou, e a mão ainda não tocou.
func a_caminho() -> bool:
	return ativa() and not _tocou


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
	return por_conforme(_planejar(item, Transform3D(Basis(Vector3.UP, item.global_rotation.y), ponto), [0.0]) if ponto != null else _achar_lugar(item))


## Com um plano de "plano_para" ou de "plano_de_agora". Devolve se ele servia.
func por_conforme(plano: Dictionary) -> bool:
	if plano.is_empty():
		return false
	_comecar(humano.carregador.item, plano, true)
	return true


## O que "por" faria sozinha, sem fazer. Vazio se não há onde.
func plano_de_agora() -> Dictionary:
	return _achar_lugar(humano.carregador.item)


## Para pôr o que está nas mãos com o meio dele neste ponto: "alvo" é onde ele fica. Sem o giro, em radianos, vale o melhor para a mão. Vazio se não cabe, se não fica apoiado, ou se a pessoa não chega lá.
func plano_para(ponto: Vector3, giro := NAN) -> Dictionary:
	if is_finite(giro):
		return _plano_virado(ponto, giro)
	var melhor := {}
	for volta in (1 if humano.carregador.esta_carregando() else VOLTAS_NO_LUGAR):
		var plano := _plano_virado(ponto, humano.rotation.y + TAU * volta / VOLTAS_NO_LUGAR)
		if not plano.is_empty() and (melhor.is_empty() or plano.contato.get("nota", 0.0) > melhor.contato.get("nota", 0.0)):
			melhor = plano
	return melhor


func _plano_virado(ponto: Vector3, giro: float) -> Dictionary:
	var item := humano.carregador.item
	var alvo := _apoiado(item, onde_ficaria(ponto, giro), QUASE_TODO)
	if not alvo.origin.is_finite():
		return {}
	var plano := _planejar(item, alvo, [0.0])
	if plano.is_empty() or plano.contato.get("nota", 0.0) < NOTA_MINIMA:
		return {}
	if not plano.chega.is_finite():
		return plano if plano.longe <= MAIS_LONGE[-1] + tabela.folga else {}
	var ate: Vector3 = plano.chega - humano.global_position
	if ate.length() > tabela.anda_ate or PARTES_DO_CAMINHO.any(func(parte: float) -> bool: return not humano.cabe_em(humano.global_position + ate * parte)):
		return {}
	return plano


## O mesmo lugar, caiba ou não: é o que se mostra a quem escolhe.
func onde_ficaria(ponto: Vector3, giro: float) -> Transform3D:
	var virado := Basis(Vector3.UP, giro)
	var item := humano.carregador.item
	return Transform3D(virado, ponto - (virado * Formas.caixa(item).get_center()).slide(Vector3.UP) + Vector3.DOWN * item.base())


func _comecar(item: Carregavel, plano: Dictionary, pondo: bool) -> void:
	_item = item
	_pondo = pondo
	_movimento = plano.movimento
	_baixo = plano.instante
	_fundo = plano.fundo
	_alvo = plano.alvo
	_contato = plano.contato
	_rumo = plano.rumo
	_tempo = 0.0
	_tocou = false
	_guarda_desde = -1
	_mao_no_toque = Vector3.INF
	_por_ultimo = {}
	_no_movimento = false
	_no_alto = _alvo.origin.y - humano.global_position.y > tabela.mesa
	_lugar = plano.chega if plano.chega.is_finite() else humano.global_position
	_rapidez = maxf(0.0, humano.velocity.dot(humano.global_position.direction_to(_lugar)))
	_montar_as_fases()
	humano.manobra.acabou.connect(_acabar, CONNECT_ONE_SHOT)
	humano.manobra.pegar(_guiar)
	humano.animador.arranque.livre = false
	if _pondo and _com_as_duas():
		humano.aparencia.levar(_levar)


func _montar_as_fases() -> void:
	_fases = [Fase.VAI]
	if _pondo and _no_alto:
		_fases.append(Fase.ERGUE)
	_fases.append_array([Fase.DESCE, Fase.SOBE])
	if not _pondo and _no_alto:
		var comprido := 0.0 if _com_as_duas() else (_item as ObjetoDeMao).ate_a_ponta()
		if _com_as_duas() or comprido > tabela.curto:
			_volta_a = _atras(_rumo, comprido)
			_fases.append(Fase.RECUA)


func _com_as_duas() -> bool:
	return _contato.is_empty()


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
	var distancia := (pega - humano.global_position).slide(Vector3.UP).length()
	var direto := (pega - humano.global_position).slide(Vector3.UP).normalized()
	if direto == Vector3.ZERO:
		direto = humano.global_basis.z
	var melhor := -INF
	for desvio: float in [_ate_a_face(alvo, direto)] if duas else rumos:
		var rumo := direto.rotated(Vector3.UP, desvio)
		var longe: float = plano.pernas + _meia_fundura(item, alvo, rumo) if duas else plano.frente + clampf(distancia - plano.frente, 0.0, tabela.estica)
		var chega := _chegar(pega, rumo, longe)
		if desvio != 0.0 and not chega.is_finite():
			continue
		var contato := {} if duas else melhor_contato(item as ObjetoDeMao, alvo, chega if chega.is_finite() else humano.global_position, rumo)
		var nota: float = contato.get("nota", 0.0) - absf(desvio) * (PESO_DA_VOLTA_NO_CHAO if humano.dedos_no_chao else PESO_DA_VOLTA)
		if nota > melhor:
			melhor = nota
			plano.merge({"rumo": rumo, "chega": chega, "contato": contato, "alvo": alvo, "longe": distancia - longe}, true)
	if melhor == -INF: # não há lugar de frente para a face: de onde ela está
		plano.merge({"rumo": direto, "chega": Vector3.INF, "contato": {}, "alvo": alvo, "longe": INF}, true)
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


## Este lugar, na altura do que há de mais alto debaixo do objeto. Infinito se ele não cabe, ou se menos que esta parte dele, ou o meio, fica apoiada.
func _apoiado(item: Carregavel, alvo: Transform3D, parte := 1.0) -> Transform3D:
	var caixa := Formas.caixa(item)
	var deitado := caixa.size.x > caixa.size.z
	var alto := -INF
	var apoios: Array[float] = []
	for a in AO_LONGO:
		for l in NA_LARGURA:
			var chao := _apoio(alvo * (caixa.position + caixa.size * (Vector3(a, 0.0, l) if deitado else Vector3(l, 0.0, a))))
			apoios.append(chao)
			if is_finite(chao):
				alto = maxf(alto, chao)
	var no_ar := func(chao: float) -> bool: return not is_finite(chao) or alto - chao > PLANO
	if no_ar.call(apoios[apoios.size() / 2]) or apoios.filter(no_ar).size() > apoios.size() * (1.0 - parte):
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
	if humano.carregador.item != _item and not (_pondo and _tocou):
		return true # largado no caminho: já não é dela
	_tempo += delta
	_olhar_para_ele()
	var em_pe: float = tabela.movimentos[_movimento].em_pe
	match _fase():
		Fase.VAI:
			if _ir_ate_la(delta):
				return _proxima()
		Fase.ERGUE:
			_deslizar(_lugar, _macio(_andou()), delta)
			if _andou() >= 1.0:
				return _proxima()
		Fase.DESCE:
			humano.global_position = _chegando()
			_ir_para(lerpf(em_pe, _baixo, _macio(_andou())), delta)
			if _tempo >= _dura():
				_tocar()
				return _proxima()
		Fase.SOBE:
			_ir_para(lerpf(_baixo, em_pe, _macio(_andou())), delta)
			var anda := humano.direcao != Vector3.ZERO
			if not _pondo and _fases.size() == 1 and _andou() >= tabela.guarda_de:
				_guardar()
			if _andou() >= tabela.sobe_ate[0 if anda else 1]:
				return anda or _proxima()
		Fase.RECUA:
			_deslizar(_volta_a, smoothstep(0.0, 1.0, _andou()), delta)
			if _andou() >= tabela.guarda_ao_recuar:
				_guardar()
			if _andou() >= 1.0 or humano.direcao != Vector3.ZERO:
				return _proxima()
	return false


func _fase() -> Fase:
	return _fases[0]


## A cabeça vai antes da mão. Do meio da descida em diante, quem a abaixa é o movimento.
func _olhar_para_ele() -> void:
	if _fase() in [Fase.VAI, Fase.ERGUE] or _fase() == Fase.DESCE and _andou() < tabela.olha_ate:
		humano.aparencia.olhar_para(_alvo.origin, true)


## Segundos da fase de agora. O pesado demora mais.
func _dura() -> float:
	if _fase() == Fase.ERGUE:
		return maxf(tabela.ajeita, _de_onde.distance_to(_lugar) / tabela.rapidez * 1.5)
	if _fase() == Fase.RECUA:
		return _de_onde.distance_to(_volta_a) / tabela.rapidez * 1.5
	return _segundos("sobe" if _fase() == Fase.SOBE else "desce")


func _segundos(qual: String) -> float:
	var linha: Array = tabela.movimentos[_movimento][qual]
	return lerpf(linha[0], linha[1], _fundo) * (1.0 + _item.mass * tabela.por_quilo)


## Quanto da fase de agora já foi, de 0 a 1.
func _andou() -> float:
	return minf(_tempo / maxf(_dura(), 0.001), 1.0)


## O corpo sai e chega aos poucos. Ao subir, sai com mais impulso.
func _macio(parte: float) -> float:
	return smoothstep(0.0, 1.0, 1.0 - pow(1.0 - parte, tabela.impulso[1 if _fase() == Fase.SOBE else 0]))


# ---------- levar o corpo

## Anda até perto o bastante para já ir se abaixando. Quem vinha correndo só perde o embalo no fim. Devolve se chegou, e já quase virada.
func _ir_ate_la(delta: float) -> bool:
	var falta := (_lugar - humano.global_position).slide(Vector3.UP)
	var longe := falta.length()
	var ao_lado: float = tabela.antes_da_mesa if _fases[1] == Fase.ERGUE else maxf(tabela.desliza, _rapidez * _segundos("desce") * PARTE_DESLIZANDO / 2.0)
	var olha := falta if longe > tabela.anda_de_frente else _rumo
	humano.passo.fixar_giro(atan2(olha.x, olha.z))
	if longe <= ao_lado:
		if absf(angle_difference(humano.rotation.y, atan2(_rumo.x, _rumo.z))) < tabela.vira_antes:
			return true
		_rapidez = 0.0
	else:
		var a_passo: float = tabela.rapidez if not humano.carregador.esta_carregando() or not _pondo else tabela.rapidez_com_carga
		var ate := sqrt(a_passo * a_passo + 2.0 * tabela.freio * (longe - ao_lado)) if _rapidez > a_passo else a_passo
		_rapidez = minf(ate, maxf(_rapidez, move_toward(_rapidez, a_passo, humano.aceleracao * delta)))
		humano.global_position += falta.limit_length(_rapidez * delta)
	humano.animador.encarando = false
	humano.animador.mover(_rapidez, _pondo and _com_as_duas())
	return false


## Do embalo que trazia até parar no lugar, sem tranco.
func _chegando() -> Vector3:
	var falta := _de_onde.distance_to(_lugar)
	var dura := _dura() * PARTE_DESLIZANDO
	if _rapidez > 0.0:
		dura = minf(dura, 3.0 * falta / _rapidez) # com mais tempo que isto, passaria do lugar e voltaria
	var s := minf(_tempo / maxf(dura, 0.001), 1.0)
	var foi := (3.0 - 2.0 * s) * s * s * falta + _rapidez * dura * s * (1.0 - s) * (1.0 - s)
	return _de_onde.move_toward(_lugar, foi)


## Um passo, para a frente ou para trás, sem deixar de olhar para o objeto.
func _deslizar(ate: Vector3, parte: float, delta: float) -> void:
	var antes := humano.global_position
	humano.global_position = _de_onde.lerp(ate, parte)
	humano.animador.encarando = true
	humano.animador.mover(antes.distance_to(humano.global_position) / delta, _com_as_duas(), humano.global_basis.inverse() * (ate - _de_onde))


# ---------- de uma fase à outra

## Devolve se não há mais nenhuma.
func _proxima() -> bool:
	_fases.pop_front()
	if _fases.is_empty():
		return true
	_tempo = 0.0
	_de_onde = humano.global_position
	humano.passo.fixar_giro(atan2(_rumo.x, _rumo.z))
	match _fase():
		Fase.ERGUE:
			if not _com_as_duas():
				_levar_a_mao()
		Fase.DESCE:
			_por_no_movimento()
			if _com_as_duas():
				if not _pondo:
					humano.aparencia.segurar(_item, Maos.Jeito.LADOS, _dura() * 0.9, true)
				return false
			if humano.dedos_no_chao:
				humano.aparencia.parar_os_dedos(Empunhadura.DIREITA, _contato.chao)
			if not _pondo:
				humano.aparencia.apoiar_maos(_onde_a_mao)
				humano.aparencia.fechar_a_mao(Empunhadura.DIREITA, Pegadas.encaixes.get(humano.aparencia.corpo, {}).get("aberta", {}))
			elif not _no_alto:
				_levar_a_mao()
		Fase.RECUA:
			_largar_o_movimento()
			humano.animador.terminar()
	return false


## A mão com o objeto sai do lado do corpo e vai para onde vai pô-lo.
func _levar_a_mao() -> void:
	var aparencia := humano.aparencia
	aparencia.por_o_braco("", tabela.ajeita) # a pose de levar puxaria a mão
	aparencia.usar_a_esquerda(null)
	aparencia.apoiar_maos(_onde_a_mao)
	(_item as ObjetoDeMao).girar_na_mao(_na_mao().affine_inverse() * _alvo, tabela.ajeita * 0.9)


## O braço vai para o jeito de levar sem esperar o corpo acabar de subir, e o objeto gira na mão.
func _guardar() -> void:
	if _guarda_desde >= 0 or _com_as_duas():
		return
	_guarda_desde = Engine.get_physics_frames()
	humano.carregador.acertar()
	(humano.carregador.item as ObjetoDeMao).girar_na_mao(humano.carregador.item.encaixe_nas_maos(humano.aparencia), tabela.ajeita)


## De 1, onde o movimento a leva, a 0, no jeito de levar.
func _falta_guardar() -> float:
	return 1.0 if _guarda_desde < 0 else 1.0 - smoothstep(0.0, tabela.guarda, (Engine.get_physics_frames() - _guarda_desde) / float(Engine.physics_ticks_per_second))


func _por_no_movimento() -> void:
	_no_movimento = true
	var linha: Dictionary = tabela.movimentos[_movimento]
	humano.animador.encarando = false
	humano.aparencia.emendar(_dura() * tabela.emenda_ao_descer)
	humano.animador.fazer(_movimento)
	_instante = linha.em_pe
	humano.aparencia.por_no_ponto(_movimento, _instante, _baixo < _instante)
	humano.aparencia.animacoes.speed_scale = 0.0


## A pose de agora, ainda meio abaixada, vira aos poucos a de quem anda ou fica em pé.
func _largar_o_movimento() -> void:
	if _no_movimento:
		_no_movimento = false
		humano.aparencia.emendar(tabela.emenda_ao_sair)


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


## Chega por cima, já virada, e sobe reta, com o objeto como estava. Acabou, ela sai aos poucos de onde estava: quem tira o peso são as Maos.
func _onde_a_mao(lado: String, mao: Vector3) -> Dictionary:
	if lado != Empunhadura.DIREITA:
		return {}
	if _fases.is_empty():
		return _por_ultimo_no_mundo()
	var peso := 1.0
	if _fase() == Fase.ERGUE or _fase() == Fase.DESCE and not (_pondo and _no_alto):
		peso = smoothstep(0.0, tabela.mao_chega, _andou())
	elif _fase() == Fase.SOBE and _pondo:
		peso = 1.0 - smoothstep(0.0, tabela.sobe_ate[1], _andou())
	# entre a frente e o lado do corpo, contorna a coxa. Ao subir, já está aberta quando chega nela: o rabo de um cabo comprido passa rente à perna
	var por_fora := 0.0
	if _pondo and (_fase() == Fase.ERGUE or _fase() == Fase.DESCE and not _no_alto):
		por_fora = 1.0 - smoothstep(0.0, tabela.mao_chega, _andou())
	elif not _pondo and _fase() == Fase.SOBE:
		por_fora = smoothstep(0.05, 0.6, _andou())
	elif _fase() == Fase.RECUA:
		por_fora = 1.0
	var ponto: Vector3 = _contato.ponto + _acima(mao) + humano.global_basis * Vector3(tabela.por_fora[0], tabela.por_fora[1], tabela.por_fora[2]) * por_fora + humano.global_position - _lugar
	if _fase() == Fase.SOBE: # as pernas dobradas ocupam a frente
		var falta: float = minf(humano.to_local(_contato.ponto).z, _na_tabela(_instante)[3] + tabela.livra) - humano.to_local(ponto).z
		ponto += humano.global_basis.z * maxf(0.0, falta)
	var contato := _contato.merged({"ponto": ponto, "peso": peso * _falta_guardar(), "curvando": true}, true)
	_por_ultimo = contato.duplicate()
	_por_ultimo.ponto = humano.to_local(ponto)
	for rumo: String in ["palma", "dedos", "polegar"]:
		_por_ultimo[rumo] = humano.global_basis.inverse() * (contato[rumo] as Vector3)
	return contato


func _por_ultimo_no_mundo() -> Dictionary:
	if _por_ultimo.is_empty():
		return {}
	var contato := _por_ultimo.duplicate()
	contato.ponto = humano.to_global(contato.ponto)
	contato.peso = minf(contato.peso, _falta_guardar())
	for rumo: String in ["palma", "dedos", "polegar"]:
		contato[rumo] = humano.global_basis * (contato[rumo] as Vector3)
	return contato


## Quanto a mão está acima de onde vai tocar, ou tocou. Na mesa, só o bastante para livrá-la. No chão, sobe com o movimento, que são estas "maos", no mundo.
func _acima(maos: Vector3) -> Vector3:
	if _no_alto:
		var perto := 0.0 # de 0, no alto, a 1, no toque
		if _fase() == Fase.DESCE:
			perto = smoothstep(0.0 if _pondo else 0.4, 1.0, _andou())
		elif _fase() == Fase.SOBE:
			perto = 1.0 - smoothstep(0.0, tabela.sobe_ate[1], _andou())
		return Vector3.UP * tabela.livra * (1.0 - perto)
	if _fase() == Fase.SOBE:
		if not _mao_no_toque.is_finite():
			_mao_no_toque = maos
		return maos - _mao_no_toque
	var falta := 1.0 - smoothstep(0.4, 1.0, _andou()) if _fase() == Fase.DESCE else 1.0
	return Vector3.UP * maxf(0.0, maos.y - humano.global_position.y - _na_tabela(_baixo)[1]) * falta


# ---------- as duas mãos

## Leva a caixa entre o toque e o peito, com o meio das duas mãos no movimento, no mundo. As mãos vão atrás dela: ver Maos.
func _levar(maos: Vector3) -> void:
	if _fases.is_empty() or not is_instance_valid(_item):
		return
	var no_peito := 0.0 # de 0, como no toque, a 1, como ela é levada
	match _fase():
		Fase.VAI:
			no_peito = 1.0
		Fase.ERGUE:
			no_peito = 1.0 - smoothstep(0.0, 1.0, _andou())
		Fase.DESCE:
			no_peito = 0.0 if _no_alto else 1.0 - smoothstep(0.0, 0.95, _andou())
		Fase.SOBE:
			no_peito = 0.0 if _no_alto else smoothstep(0.1 * tabela.sobe_ate[1], tabela.sobe_ate[1], _andou())
		Fase.RECUA:
			no_peito = smoothstep(0.3, 1.0, _andou())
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
	_largar_o_movimento()
	humano.animador.encarando = false
	var aparencia := humano.aparencia
	aparencia.levar(Callable())
	aparencia.apoiar_maos(Callable())
	aparencia.parar_os_dedos(Empunhadura.DIREITA, -INF)
	if not is_instance_valid(item) or humano.carregador.item != item:
		return
	if not _pondo and not _tocou:
		humano.carregador.entregar()
		item.deixar_onde_esta()
		return
	if _com_as_duas():
		item.mudar_de_ponto(aparencia.ponto_carga, item.encaixe_nas_maos(aparencia))
		return
	_guardar()
