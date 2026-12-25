class_name MaoDaPega
extends RefCounted
## Enquanto a pessoa pega ou põe, diz em cada quadro onde fica a mão direita, ou a caixa que vai entre as duas, e gira na mão o que ela leva.
## É uma parte da Pega: a fase, o alvo e o corpo são dela, e aqui só se leem.

var humano: Humano

## Perguntada à pessoa, e não guardada: as duas peças se prenderiam uma à outra, e nenhuma sairia da memória.
var _pega: Pega:
	get: return humano.carregador.pega
var _ergueu := 0.0 # de 0 a 1, quanto a ponta do comprido já subiu
## Onde o movimento tinha a mão no toque. Infinito antes dele.
var _mao_no_toque := Vector3.INF
## A mão direita como estava por último, vista pela pessoa: é de lá que ela sai, aos poucos, depois que acaba.
var _por_ultimo := {}
## Em que passo da física ela começou a ir para o jeito de levar. Negativo antes disso.
var _guarda_desde := -1


func _init(de_quem: Humano) -> void:
	humano = de_quem


## Esquece a vez anterior.
func comecar() -> void:
	_ergueu = 0.0
	_guarda_desde = -1
	_mao_no_toque = Vector3.INF
	_por_ultimo = {}


# ---------- uma mão

## A mão com o objeto sai do lado do corpo e vai para onde vai pô-lo.
func levar_a_mao() -> void:
	var aparencia := humano.aparencia
	aparencia.por_o_braco("", Pega.tabela.ajeita) # a pose de levar puxaria a mão
	aparencia.usar_a_esquerda(null)
	aparencia.apoiar_maos(onde_a_mao)
	(_pega.item as ObjetoDeMao).girar_na_mao(na_mao().affine_inverse() * _pega.alvo, Pega.tabela.ajeita * 0.9)


## O braço vai para o jeito de levar sem esperar o corpo acabar de subir, e o objeto gira na mão.
func guardar() -> void:
	if _guarda_desde >= 0 or _pega.com_as_duas():
		return
	_guarda_desde = Engine.get_physics_frames()
	humano.carregador.acertar()
	(humano.carregador.item as ObjetoDeMao).girar_na_mao(humano.carregador.item.encaixe_nas_maos(humano.aparencia), Pega.tabela.ajeita)


## O comprido, tirado da mesa, levanta a ponta antes de recuar: senão a ponta varreria o tampo, ou a pessoa teria de andar o comprimento dele.
## O ângulo é contado do chão, e não da mão, que gira enquanto o corpo sobe.
func erguer_a_ponta(delta: float) -> void:
	if _guarda_desde >= 0 or _pega.com_as_duas():
		return
	_ergueu = minf(_ergueu + delta / Pega.tabela.ponta_ergue_em, 1.0)
	var mao := _pega.item as ObjetoDeMao
	var cabo := mao.transform * mao.cabo.position
	var ponta := (_pega.alvo * Formas.caixa(mao).get_center() - _pega.alvo * mao.cabo.position).normalized()
	var ergue := Quaternion(ponta, Vector3.UP) if ponta.y > -0.99 else Quaternion.IDENTITY
	var parte := minf(1.0, deg_to_rad(Pega.tabela.ponta_ergue) / maxf(ergue.get_angle(), 0.01)) * smoothstep(0.0, 1.0, _ergueu)
	var no_mundo := Basis(Quaternion.IDENTITY.slerp(ergue, parte)) * _pega.alvo.basis.orthonormalized()
	mao.transform.basis = mao.get_parent_node_3d().global_basis.orthonormalized().inverse() * no_mundo
	mao.transform.origin = cabo - mao.transform.basis * mao.cabo.position


## De 1, onde o movimento a leva, a 0, no jeito de levar.
func _falta_guardar() -> float:
	return 1.0 if _guarda_desde < 0 else 1.0 - smoothstep(0.0, Pega.tabela.guarda, (Engine.get_physics_frames() - _guarda_desde) / float(Engine.physics_ticks_per_second))


## A mão direita no cabo, no mundo: +X para fora da palma, +Y para o polegar, +Z para os dedos.
func na_mao() -> Transform3D:
	return Transform3D(Basis(_pega.contato.palma, _pega.contato.polegar, _pega.contato.dedos), _pega.contato.ponto)


## Chega por cima, já virada, e sobe reta, com o objeto como estava. Acabou, ela sai aos poucos de onde estava: quem tira o peso são as Maos.
func onde_a_mao(lado: String, mao: Vector3) -> Dictionary:
	if lado != Empunhadura.DIREITA:
		return {}
	if not _pega.em_curso():
		return _por_ultimo_no_mundo()
	var peso := 1.0
	if _pega.fase() == Pega.Fase.ERGUE or _pega.fase() == Pega.Fase.DESCE and not (_pega.pondo and _pega.no_alto):
		peso = smoothstep(0.0, Pega.tabela.mao_chega, _pega.andou())
	elif _pega.fase() == Pega.Fase.SOBE and _pega.pondo:
		peso = 1.0 - smoothstep(0.0, Pega.tabela.sobe_ate[1], _pega.andou())
	# entre a frente e o lado do corpo, contorna a coxa. Ao subir, já está aberta quando chega nela: o rabo de um cabo comprido passa rente à perna
	var por_fora := 0.0
	if _pega.pondo and (_pega.fase() == Pega.Fase.ERGUE or _pega.fase() == Pega.Fase.DESCE and not _pega.no_alto):
		por_fora = 1.0 - smoothstep(0.0, Pega.tabela.mao_chega, _pega.andou())
	elif not _pega.pondo and _pega.fase() == Pega.Fase.SOBE:
		por_fora = smoothstep(0.05, 0.6, _pega.andou())
	elif _pega.fase() == Pega.Fase.RECUA:
		por_fora = 1.0
	var desvio: Array = Pega.tabela.recolhe if _pega.no_alto and not _pega.pondo else Pega.tabela.por_fora
	var ponto: Vector3 = _pega.contato.ponto + _acima(mao) + humano.global_basis * Vector3(desvio[0], desvio[1], desvio[2]) * por_fora + humano.global_position - _pega.lugar
	if _pega.fase() == Pega.Fase.SOBE: # as pernas dobradas ocupam a frente
		var falta: float = minf(humano.to_local(_pega.contato.ponto).z, _na_tabela(_pega.instante)[3] + Pega.tabela.livra) - humano.to_local(ponto).z
		ponto += humano.global_basis.z * maxf(0.0, falta)
	var contato := _pega.contato.merged({"ponto": ponto, "peso": peso * _falta_guardar(), "curvando": true}, true)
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
	if _pega.no_alto:
		var perto := 0.0 # de 0, no alto, a 1, no toque
		if _pega.fase() == Pega.Fase.DESCE:
			perto = smoothstep(0.0 if _pega.pondo else 0.4, 1.0, _pega.andou())
		elif _pega.fase() == Pega.Fase.SOBE:
			perto = 1.0 - smoothstep(0.0, Pega.tabela.sobe_ate[1], _pega.andou())
		return Vector3.UP * Pega.tabela.livra * (1.0 - perto)
	if _pega.fase() == Pega.Fase.SOBE:
		if not _mao_no_toque.is_finite():
			_mao_no_toque = maos
		return maos - _mao_no_toque
	var falta := 1.0 - smoothstep(0.4, 1.0, _pega.andou()) if _pega.fase() == Pega.Fase.DESCE else 1.0
	return Vector3.UP * maxf(0.0, maos.y - humano.global_position.y - _na_tabela(_pega.baixo)[1]) * falta


# ---------- as duas mãos

## Leva a caixa entre o toque e o peito, com o meio das duas mãos no movimento, no mundo. As mãos vão atrás dela: ver Maos.
func levar(maos: Vector3) -> void:
	if not _pega.em_curso() or not is_instance_valid(_pega.item):
		return
	var no_peito := 0.0 # de 0, como no toque, a 1, como ela é levada
	match _pega.fase():
		Pega.Fase.VAI:
			no_peito = 1.0
		Pega.Fase.ERGUE:
			no_peito = 1.0 - smoothstep(0.0, 1.0, _pega.andou())
		Pega.Fase.DESCE:
			no_peito = 0.0 if _pega.no_alto else 1.0 - smoothstep(0.0, 0.95, _pega.andou())
		Pega.Fase.SOBE:
			no_peito = 0.0 if _pega.no_alto else smoothstep(0.1 * Pega.tabela.sobe_ate[1], Pega.tabela.sobe_ate[1], _pega.andou())
		Pega.Fase.RECUA:
			no_peito = smoothstep(0.3, 1.0, _pega.andou())
	_pega.item.global_transform = _entre_o_toque_e_o_peito(_acima(maos), no_peito)


func _entre_o_toque_e_o_peito(acima: Vector3, quanto: float) -> Transform3D:
	var aparencia := humano.aparencia
	var daqui := humano.global_transform.affine_inverse()
	var no_toque := daqui * _pega.alvo.translated(humano.global_position - _pega.lugar)
	var no_peito := daqui * (aparencia.ponto_carga.global_transform.orthonormalized() * _pega.item.encaixe_nas_maos(aparencia))
	var onde := (no_toque.origin + Vector3.UP * acima.y).lerp(no_peito.origin, quanto)
	var giro := no_toque.basis.get_rotation_quaternion().slerp(no_peito.basis.get_rotation_quaternion(), quanto)
	var assim := Transform3D(Basis(giro), onde)
	# as pernas dobradas ocupam a frente: ela passa por fora delas
	var pernas := minf(_na_tabela(_pega.instante)[3], (no_toque * Formas.caixa(_pega.item)).position.z)
	assim.origin.z += maxf(0.0, pernas - (assim * Formas.caixa(_pega.item)).position.z) * (1.0 - smoothstep(0.7, 1.0, quanto))
	return humano.global_transform * assim


## A linha de "pontos" neste instante do movimento.
func _na_tabela(instante: float) -> Array:
	var pontos: Array = Pega.tabela.movimentos[_pega.movimento].pontos
	for i in pontos.size() - 1:
		if instante <= pontos[i + 1][0]:
			var parte := clampf(inverse_lerp(pontos[i][0], pontos[i + 1][0], instante), 0.0, 1.0)
			return range(4).map(func(k: int) -> float: return lerpf(pontos[i][k], pontos[i + 1][k], parte))
	return pontos[-1]
