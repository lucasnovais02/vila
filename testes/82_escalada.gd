extends "res://testes/base.gd"
## Subir em muro e em escada, com o corpo que sabe a escalada: mãos e pés parados não escorregam, o corpo não flutua, e quem quer seguir sai andando.

const LUGAR := Vector3(-20, 0, 20)
const QUEM := "npc88"
const CORPOS: Array[String] = ["homem_p11", "homem_p12", "homem_p19", "mulher_p5", "mulher_p6"]
## Um corpo por pedaço no "rodar.mjs tudo".
const FATIAS := 4
const MUROS: Array[float] = [0.6, 1.0, 1.15, 1.2, 1.4, 1.65, 1.75, 2.1, 2.3]
const ESCADAS: Array[float] = [2.3, 2.6, 3.1, 4.0]
const PONTAS: Array[String] = ["Fingers.L", "Fingers.R", "Toe.L", "Toe.R"]
## Mais lenta que isto, por tantos quadros, a mão ou o pé está apoiado. Em metros por segundo.
const PARADA := 0.6
const QUADROS := 8
const ESCORREGA := 0.03
## Quantos segundos pode ficar sem nada apoiado.
const NO_AR := 0.35
## Um braço que balança chega a 10 m/s. A mão que pulava da vara ao degrau, em um quadro, ia a 28.
const MAO_RAPIDA := 15.0
## Quem tem "emenda_trocas" a leva direto da vara ao degrau, e o mais rápido passa a ser o balanço do braço, no alto.
const MAO_DIRETA := 10.5
## Corpos da npc61 em diante, também com a coluna.
const DIRETOS: Array[String] = ["homem_p23", "homem_p24", "homem_p25", "homem_p26", "homem_p27", "mulher_p6", "mulher_p7", "mulher_p8", "mulher_p9"]

## Em quantos quadros a mão pode estar mais que isto dentro do muro, em metros. Sem a coluna, eram até 21, com 9 cm.
const QUADROS_DENTRO := 1
const DENTRO := 0.02

var _quem: Humano
var _esqueleto: Skeleton3D
## Por quadro: onde estava cada ponta.
var _vistas: Array[Array] = []


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	for corpo: String in da_fatia(CORPOS):
		await _testar_corpo(corpo)
	for corpo: String in da_fatia(DIRETOS):
		_criar(corpo, true)
		for altura in MUROS:
			await _muro(altura)
			conferir("%s, muro de %.2f m: a mão sobe por fora da face" % [corpo, altura], _dentro(altura) <= QUADROS_DENTRO, _dentro(altura))
		for altura in ESCADAS:
			await _escada(altura)
		_tirar()


func _criar(corpo: String, emenda := false) -> void:
	Pessoas.npcs[QUEM] = {"molde": "homem", "pecas": {"corpo": corpo}, "no_embalo": true, "anda_de_lado": true, "emenda_trocas": emenda}
	_quem = mundo.criar(QUEM, Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0, -5))) as Humano
	mundo.adicionar(_quem)
	_quem.cabeca.definir_rotina("")
	_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	_esqueleto.skeleton_updated.connect(_ver)


func _tirar() -> void:
	mundo.retirar(_quem)
	_quem.free()


func _testar_corpo(corpo: String) -> void:
	_criar(corpo)
	for altura in MUROS:
		await _muro(altura)
	await _parar_no_alto()
	await _com_alguem_em_cima()
	await _interromper()
	for altura in ESCADAS:
		await _escada(altura)
	_tirar()


func _ver() -> void:
	if _quem.manobra.preso():
		_vistas.append(PONTAS.map(func(osso: String) -> Vector3: return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(osso)).origin))


func _bloco(altura: float, largura := 3.0) -> StaticBody3D:
	var bloco := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(largura, altura, 4.0)
	bloco.add_child(forma)
	mundo.add_child(bloco)
	bloco.global_position = LUGAR + Vector3(0, altura / 2.0, 2.0)
	return bloco


## Faz, segue em frente e mede.
func _fazer(qual: String, comando: Callable, rumo: Vector3) -> void:
	_vistas.clear()
	comando.call()
	conferir("%s: começa" % qual, _quem.manobra.preso())
	_quem.direcao = rumo
	await ate(func() -> bool: return not _quem.manobra.preso(), 9.0)
	conferir("%s: mãos e pés apoiados não escorregam" % qual, _escorregou() < ESCORREGA, _escorregou())
	conferir("%s: sempre há algo apoiado" % qual, _no_ar() < NO_AR, _no_ar())


func _muro(altura: float) -> void:
	var bloco := _bloco(altura)
	await por(_quem, LUGAR + Vector3(0, 0, -0.6), LUGAR + Vector3(0, 0, 9))
	var qual := "muro de %.2f m" % altura
	await _fazer(qual, _quem.pular, Vector3.BACK)
	conferir("%s: chega ao alto" % qual, absf(_quem.global_position.y - altura) < 0.08, _quem.global_position - LUGAR)
	await esperar(0.2)
	conferir("%s: sai andando" % qual, animacao(_quem) == "andar" and rapidez(_quem) > _quem.velocidade_andando * 0.8, [animacao(_quem), rapidez(_quem)])
	_quem.direcao = Vector3.ZERO
	bloco.free()


func _parar_no_alto() -> void:
	var bloco := _bloco(1.4)
	await por(_quem, LUGAR + Vector3(0, 0, -0.6), LUGAR + Vector3(0, 0, 9))
	_quem.pular()
	await ate(func() -> bool: return not _quem.manobra.preso(), 5.0)
	await esperar(0.6)
	conferir("sem a tecla, para no alto", animacao(_quem) == "parado" and rapidez(_quem) < 0.05 and absf(_quem.global_position.y - 1.4) < 0.05, [animacao(_quem), _quem.global_position - LUGAR])
	bloco.free()


## Com alguém no lugar, sobe ao lado. Em um bloco em que só cabe um, diz que não dá, e não pula à toa.
func _com_alguem_em_cima() -> void:
	Pessoas.npcs["npc87"] = {"molde": "homem"}
	var outro := mundo.criar("npc87", Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0, -5))) as Humano
	mundo.adicionar(outro)
	outro.cabeca.definir_rotina("")
	for largura: float in [2.0, 0.9]:
		for desvio: float in [0.0, 0.2, -0.3]:
			var qual := "bloco de %.1f m com alguém em cima, %.1f m ao lado" % [largura, desvio]
			var bloco := _bloco(0.85, largura)
			await por(outro, LUGAR + Vector3(0, 0.87, 0.4), LUGAR + Vector3(0, 0, -9))
			await por(_quem, LUGAR + Vector3(desvio, 0, -0.6), LUGAR + Vector3(desvio, 0, 9))
			_quem.pular()
			var subiu := _quem.manobra.preso()
			await ate(func() -> bool: return not _quem.manobra.preso(), 6.0)
			await esperar(0.4)
			var onde := _quem.global_position - LUGAR
			if largura > 1.0:
				conferir("%s: sobe ao lado" % qual, subiu and absf(onde.y - 0.85) < 0.05 and absf(onde.x) > 0.4 and absf(onde.x) < 1.0, onde)
			else:
				conferir("%s: não pula, e diz por quê" % qual, not subiu and absf(onde.y) < 0.05 and _quem.fala.ativa(), [onde, subiu])
			_quem.fala.calar()
			bloco.free()
	mundo.retirar(outro)
	outro.free()


func _interromper() -> void:
	var bloco := _bloco(2.1)
	await por(_quem, LUGAR + Vector3(0, 0, -0.6), LUGAR + Vector3(0, 0, 9))
	_quem.pular()
	await esperar(0.9)
	_quem.luta.em_guarda = true
	_quem.luta.defender(true)
	_quem.luta.golpear("chute")
	_quem.luta.esquivar()
	conferir("no meio da escalada, não defende nem golpeia, e ninguém a acerta", _quem.manobra.preso() and _quem.manobra.imune() and not _quem.luta.defendendo and not _quem.luta.golpeando())
	_quem.manobra.cancelar()
	_quem.luta.sair_da_guarda()
	conferir("interrompida no meio, larga", not _quem.manobra.preso())
	await esperar(1.5)
	conferir("e volta ao chão, parada", absf(_quem.global_position.y) < 0.05 and animacao(_quem) == "parado", [_quem.global_position - LUGAR, animacao(_quem)])
	bloco.free()


func _escada(altura: float) -> void:
	var bloco := _bloco(altura)
	var pe := Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0, -0.07))
	var qual := "escada de %.1f m" % altura
	await por(_quem, LUGAR + Vector3(0, 0, -0.8), LUGAR)
	await _fazer(qual, func() -> void: _quem.manobra.subir_escada(pe, altura, 0.28), Vector3.BACK)
	conferir("%s: chega ao alto e segue andando" % qual, absf(_quem.global_position.y - altura) < 0.08 and rapidez(_quem) > 1.0, [_quem.global_position - LUGAR, rapidez(_quem)])
	await por(_quem, LUGAR + Vector3(0, altura, 0.45), LUGAR + Vector3(0, altura, -9))
	await _fazer(qual + ", descendo", func() -> void: _quem.manobra.descer_escada(pe, altura, 0.28), Vector3.ZERO)
	conferir("%s: a mão não pula de um apoio ao outro" % qual, _mais_rapida() < (MAO_DIRETA if _quem.emenda_trocas else MAO_RAPIDA), _mais_rapida())
	await esperar(0.5)
	conferir("%s: desce até o chão" % qual, absf(_quem.global_position.y) < 0.05, _quem.global_position - LUGAR)
	bloco.free()


# ---------- medir

func _dentro(altura: float) -> int:
	var pior := 0
	for ponta in 2:
		pior = maxi(pior, _vistas.filter(func(vista: Array) -> bool: return minf(LUGAR.y + altura - vista[ponta].y, vista[ponta].z - LUGAR.z) > DENTRO).size())
	return pior

func _rapidez_da(ponta: int, quadro: int) -> float:
	return (_vistas[quadro][ponta] as Vector3).distance_to(_vistas[quadro - 1][ponta]) * Engine.physics_ticks_per_second


## O maior tanto que uma ponta andou, do começo ao fim de cada parada. As beiradas da parada são a chegada e a saída, e não contam.
func _escorregou() -> float:
	var pior := 0.0
	for ponta in PONTAS.size():
		var desde := 0
		for quadro in range(1, _vistas.size()):
			if _rapidez_da(ponta, quadro) > PARADA:
				desde = quadro
			elif quadro - desde >= QUADROS:
				pior = maxf(pior, (_vistas[quadro - 3][ponta] as Vector3).distance_to(_vistas[desde + 3][ponta]))
	return pior


func _no_ar() -> float:
	var agora := 0
	var pior := 0
	for quadro in range(1, _vistas.size()):
		var solta := range(PONTAS.size()).all(func(ponta: int) -> bool: return _rapidez_da(ponta, quadro) > 0.8)
		agora = agora + 1 if solta else 0
		pior = maxi(pior, agora)
	return float(pior) / Engine.physics_ticks_per_second


func _mais_rapida() -> float:
	var pior := 0.0
	for quadro in range(1, _vistas.size()):
		pior = maxf(pior, maxf(_rapidez_da(0, quadro), _rapidez_da(1, quadro)))
	return pior
