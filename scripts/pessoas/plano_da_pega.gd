class_name PlanoDaPega
extends RefCounted
## Escolhe como pegar e onde pôr, sem mexer em nada: o movimento pela altura do objeto, de onde chegar, como a mão envolve o cabo, e o lugar em que ele cabe e fica apoiado.
## É uma parte da Pega, que faz o que está no plano. Um plano vazio quer dizer que não dá. Os números estão em dados/pegar.json, junto com os dela.
## O plano tem: "movimento", "instante" até onde o corpo desce, "fundo" (de 0, só esticar a mão, a 1), "alvo" (onde o objeto está ou vai ficar), "chega" (onde ela para, ou infinito se já está bem ali), "rumo", "longe" (os metros que faltariam dali) e "contato", como a mão direita chega, ou vazio se são as duas.

## De quantas direções a mão pode chegar a um cabo, e de quantas a pessoa pode chegar a um objeto no chão.
const VOLTAS := 24
const RUMOS: Array[float] = [0.0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5]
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

var humano: Humano


func _init(de_quem: Humano) -> void:
	humano = de_quem


# ---------- os planos que se pedem

## Para pegar o objeto onde ele está.
func para_pegar(item: Carregavel) -> Dictionary:
	return _planejar(item, item.global_transform, RUMOS)


## Para pôr o que está nas mãos neste ponto, virado como está, sem conferir se cabe.
func para_por_em(ponto: Vector3) -> Dictionary:
	var item := humano.carregador.item
	return _planejar(item, Transform3D(Basis(Vector3.UP, item.global_rotation.y), ponto), [0.0])


## Para pôr o que está nas mãos no que houver à frente. Vazio se não há onde.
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
		return plano if plano.longe <= MAIS_LONGE[-1] + Pega.tabela.folga else {}
	var ate: Vector3 = plano.chega - humano.global_position
	if ate.length() > Pega.tabela.anda_ate or PARTES_DO_CAMINHO.any(func(parte: float) -> bool: return not humano.cabe_em(humano.global_position + ate * parte)):
		return {}
	return plano


## O mesmo lugar, caiba ou não: é o que se mostra a quem escolhe.
func onde_ficaria(ponto: Vector3, giro: float) -> Transform3D:
	var virado := Basis(Vector3.UP, giro)
	var item := humano.carregador.item
	return Transform3D(virado, ponto - (virado * Formas.caixa(item).get_center()).slide(Vector3.UP) + Vector3.DOWN * item.base())


# ---------- escolher

## O movimento, o lugar de onde pegar e como a mão chega, para o objeto que está ou vai ficar em "alvo". Os rumos são desvios, em radianos, da direção em que ele está.
func _planejar(item: Carregavel, alvo: Transform3D, rumos: Array[float]) -> Dictionary:
	var duas := item.ocupa_os_bracos(humano.aparencia)
	var caixa := alvo * Formas.caixa(item)
	var pega := caixa.get_center() if duas else (alvo * (item as ObjetoDeMao).cabo.transform).origin
	if duas:
		pega.y = caixa.position.y + caixa.size.y * Maos.ALTURA_DA_PEGADA
	var altura := pega.y - humano.global_position.y
	if altura > Pega.tabela.mais_alto:
		return {}
	var plano := _para_a_altura(altura, 2 if duas else 1)
	var distancia := (pega - humano.global_position).slide(Vector3.UP).length()
	var direto := (pega - humano.global_position).slide(Vector3.UP).normalized()
	if direto == Vector3.ZERO:
		direto = humano.global_basis.z
	var melhor := -INF
	for desvio: float in [_ate_a_face(alvo, direto)] if duas else rumos:
		var rumo := direto.rotated(Vector3.UP, desvio)
		var longe: float = plano.pernas + _meia_fundura(item, alvo, rumo) if duas else plano.frente + clampf(distancia - plano.frente, 0.0, Pega.tabela.estica)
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
## Com uma mão só, desce "abaixa" metros a mais, pelos joelhos: o nosso braço é mais curto que o de quem gravou, e o tronco se dobrava todo até a mão chegar.
static func _para_a_altura(altura: float, maos: int, so := "") -> Dictionary:
	var melhor := {}
	var menor := INF
	for nome: String in Pega.tabela.movimentos:
		var linha: Dictionary = Pega.tabela.movimentos[nome]
		if not float(maos) in linha.maos or so not in ["", nome]:
			continue
		var pontos: Array = linha.pontos
		for i in pontos.size() - 1:
			var parte := clampf(inverse_lerp(pontos[i][1], pontos[i + 1][1], altura), 0.0, 1.0)
			var falta := absf(lerpf(pontos[i][1], pontos[i + 1][1], parte) - altura)
			if falta < menor - 0.001:
				menor = falta
				melhor = {"movimento": nome, "instante": lerpf(pontos[i][0], pontos[i + 1][0], parte), "frente": lerpf(pontos[i][2], pontos[i + 1][2], parte), "pernas": lerpf(pontos[i][3], pontos[i + 1][3], parte)}
				melhor.fundo = absf(melhor.instante - linha.em_pe)
	var abaixa: float = Pega.tabela.movimentos[melhor.movimento].get("abaixa", 0.0) if maos == 1 and so == "" else 0.0
	if is_zero_approx(abaixa):
		return melhor
	var mais_baixo := _para_a_altura(altura - abaixa, maos, melhor.movimento)
	mais_baixo.fundo = melhor.fundo # o tempo é o da altura do objeto, e não o do joelho
	return mais_baixo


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
		if ali.distance_to(daqui) < Pega.tabela.folga:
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
	var longe := maxf(0.0, braco.slide(Vector3.UP).length() - Pega.tabela.alcance)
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
	var consulta := PhysicsRayQueryParameters3D.create(ponto + Vector3.UP * FOLGA, ponto + Vector3.DOWN * Pega.tabela.mesa, humano.collision_mask, [humano.get_rid(), item.get_rid()])
	return humano.get_world_3d().direct_space_state.intersect_ray(consulta).get("position", Vector3.DOWN * INF).y


# ---------- onde pôr

## O chão, a mesa ou a prateleira à frente, onde o objeto cabe e fica apoiado por inteiro. O mais alto vale primeiro: quem para na frente de uma mesa quer pôr nela. Vazio se não há.
func _achar_lugar(item: Carregavel) -> Dictionary:
	var rumo := humano.global_basis.z
	var duas := item.ocupa_os_bracos(humano.aparencia)
	var perto: float = Pega.tabela.movimentos.erguer_com_as_duas.pontos[0][2]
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
	if (plano.alvo as Transform3D).origin.y - humano.global_position.y > Pega.tabela.mesa: # de pé, não dobra as pernas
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
