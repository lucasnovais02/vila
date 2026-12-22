extends "res://testes/base.gd"
## Quem anda_de_lado (da npc28 em diante) anda de lado e de costas olhando para um ponto, sem o pé escorregar.
## Quem não tem a coluna continua virando para onde anda, como a npc26.

const LUGAR := Vector3(14, 0, 14)
## Onde ficam as outras enquanto não são usadas, fora do caminho de quem anda.
const FORA := Vector3(14, 0, 34)
## Sem nada em volta por mais de 10 m: quem anda de lado não esbarra em nada enquanto é medido.
const ABERTO := Vector3(22, 0, -26)
## m/s que o pé apoiado pode escorregar. Andando para a frente, hoje, fica abaixo de 0,1.
const ESCORREGA := 0.25
## Graus que o quadril pode girar para o lado do passo. Mais que isso parece andar para a frente com a cabeça virada.
const QUADRIL := 45.0
## m/s de um passo de verdade, do mais lento ao mais rápido. Fora disso, a medida do movimento está errada.
const RAPIDEZ_DO_PASSO := Vector2(0.1, 3.0)
const RITMO_MAXIMO := 1.3

var _nova: Humano
var _antiga: Humano
## Com ritmo_maximo, como a npc29.
var _no_ritmo: Humano


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	_nova = _criar(LUGAR, true)
	_antiga = _criar(FORA, false)
	_no_ritmo = _criar(FORA + Vector3(3, 0, 0), true, {"ritmo_maximo": RITMO_MAXIMO})
	conferir("o corpo padrão sabe andar de lado e de costas", _nova.aparencia.sabe("andar_tras") and _nova.aparencia.sabe("andar_esquerda") and _nova.aparencia.sabe("andar_direita"))
	conferir("e sabe a rapidez de cada um", _nova.aparencia.passos_por_rumo.has("andar_tras"), _nova.aparencia.passos_por_rumo)
	for passo: String in _nova.aparencia.passos_por_rumo:
		var rapidez: float = _nova.aparencia.passos_por_rumo[passo]
		conferir("%s: rapidez de gente" % passo, rapidez > RAPIDEZ_DO_PASSO.x and rapidez < RAPIDEZ_DO_PASSO.y, rapidez)
	await _rumos()
	await _no_ritmo_do_passo()
	await _diagonais()
	await _sem_a_coluna()
	await _pela_tecla()
	await _abrindo_caminho()


func _criar(onde: Vector3, de_lado: bool, mais := {}) -> Humano:
	var npc := "npc%d" % (70 + Pessoas.npcs.size())
	Pessoas.npcs[npc] = {"molde": "feminino", "pecas": {"cabeca": "mulher_p2", "corpo": "mulher_p2"}, "anda_de_lado": de_lado}.merged(mais)
	var quem := mundo.criar(npc, Transform3D(Basis.IDENTITY, onde)) as Humano
	mundo.adicionar(quem)
	return quem


## Olhando para +Z, a esquerda da pessoa é +X.
func _rumos() -> void:
	for caso: Array in [[Vector3.FORWARD, "andar_tras"], [Vector3.RIGHT, "andar_esquerda"], [Vector3.LEFT, "andar_direita"], [Vector3.BACK, "andar"]]:
		await por(_nova, ABERTO, ABERTO + Vector3.BACK)
		_nova.encarar(ABERTO + Vector3.BACK * 1000.0)
		_nova.direcao = caso[0]
		_nova.correndo = true
		await esperar(0.8)
		conferir("%s: continua olhando para a frente" % caso[1], absf(angle_difference(_nova.rotation.y, 0.0)) < 0.15, _nova.rotation.y)
		conferir("%s: é o movimento certo" % caso[1], animacao(_nova) == caso[1], animacao(_nova))
		conferir("%s: não corre" % caso[1], rapidez(_nova) <= _nova.velocidade_andando + 0.02, rapidez(_nova))
		var escorrega := await _escorregar(_nova)
		conferir("%s: o pé não escorrega" % caso[1], escorrega < ESCORREGA, escorrega)
		var quadril: float = await _giro_do_quadril(_nova)
		conferir("%s: o quadril fica quase de frente" % caso[1], quadril < QUADRIL, quadril)
		_nova.direcao = Vector3.ZERO
		_nova.correndo = false
		_nova.parar_de_encarar()
	await esperar(0.5)


## Com ritmo_maximo, as pernas nunca aceleram mais que ele, em guarda e de lado. A pessoa anda mais devagar.
func _no_ritmo_do_passo() -> void:
	var lugar := LUGAR + Vector3(-6, 0, 0)
	await por(_no_ritmo, lugar, lugar + Vector3.BACK)
	_no_ritmo.encarar(lugar + Vector3.BACK * 1000.0)
	for rumo: Vector3 in [Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT]:
		await _conferir_ritmo(rumo)
	_no_ritmo.parar_de_encarar()
	await por(_antiga, lugar + Vector3.BACK * 2.0, lugar) # o oponente, para ela ficar de frente para ele
	await por(_no_ritmo, lugar, lugar + Vector3.BACK)
	_no_ritmo.luta.alternar_guarda()
	for rumo: Vector3 in [Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT, Vector3.BACK]:
		await _conferir_ritmo(rumo)
	_no_ritmo.luta.sair_da_guarda()
	await por(_no_ritmo, FORA + Vector3(3, 0, 0))
	await por(_antiga, FORA)


func _conferir_ritmo(rumo: Vector3) -> void:
	_no_ritmo.direcao = rumo
	await esperar(0.6)
	var ritmo := _no_ritmo.aparencia.animacoes.speed_scale
	conferir("%s: as pernas não aceleram demais" % animacao(_no_ritmo), ritmo > 0.5 and ritmo < RITMO_MAXIMO + 0.05 and rapidez(_no_ritmo) > 0.1, [ritmo, rapidez(_no_ritmo)])
	_no_ritmo.direcao = Vector3.ZERO
	await esperar(0.4)


## Com duas teclas, o rumo fica entre dois passos: o pé também não pode escorregar. Relato do dono.
func _diagonais() -> void:
	for rumo: Vector3 in [Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, -1)]:
		await por(_nova, ABERTO, ABERTO + Vector3.BACK)
		_nova.encarar(ABERTO + Vector3.BACK * 1000.0)
		_nova.direcao = rumo.normalized()
		await esperar(0.8)
		var escorrega := await _escorregar(_nova)
		conferir("na diagonal %s: o pé não escorrega" % rumo, escorrega < ESCORREGA, [escorrega, animacao(_nova)])
		conferir("e continua olhando para a frente", absf(angle_difference(_nova.rotation.y, 0.0)) < 0.15, _nova.rotation.y)
		_nova.direcao = Vector3.ZERO
		_nova.parar_de_encarar()
	await esperar(0.5)


func _sem_a_coluna() -> void:
	await por(_antiga, LUGAR + Vector3(6, 0, 0), LUGAR + Vector3(6, 0, 1))
	_antiga.encarar(LUGAR + Vector3(6, 0, 1000))
	_antiga.direcao = Vector3.FORWARD
	await esperar(0.8)
	conferir("sem a coluna, vira para onde anda", absf(angle_difference(_antiga.rotation.y, PI)) < 0.15 and animacao(_antiga) == "andar", [_antiga.rotation.y, animacao(_antiga)])
	_antiga.direcao = Vector3.ZERO
	_antiga.parar_de_encarar()


func _pela_tecla() -> void:
	mundo.definir_jogador(_nova)
	await segurar(KEY_S)
	var rumo_do_s := camera.direcao_das_teclas()
	await soltar(KEY_S)
	await por(_nova, LUGAR, LUGAR - rumo_do_s) # de costas para onde o S leva
	var antes := _nova.rotation.y
	await segurar(KEY_ALT)
	await segurar(KEY_S)
	await esperar(0.8)
	conferir("segurando Alt, anda de costas sem virar", absf(angle_difference(_nova.rotation.y, antes)) < 0.15 and animacao(_nova) == "andar_tras", [_nova.rotation.y, animacao(_nova)])
	await soltar(KEY_ALT)
	await esperar(0.8)
	conferir("soltando, vira para onde anda", animacao(_nova) == "andar" and not _nova.encarando(), animacao(_nova))
	await soltar(KEY_S)
	await esperar(0.5)


func _abrindo_caminho() -> void:
	var outra := _antiga
	mundo.definir_jogador(outra)
	teclado(false) # quem anda é o teste
	_nova.cabeca.obedecer(Rotina.criar("esperar"))
	await por(_nova, Vector3(24, 0, 14), Vector3(24, 0, 13))
	await por(outra, Vector3(24, 0, 11.5), Vector3(24, 0, 14))
	outra.direcao = Vector3.BACK
	var de_lado := false
	for i in 60 * 3:
		await physics_frame
		de_lado = de_lado or animacao(_nova) in ["andar_esquerda", "andar_direita", "andar_tras"]
	outra.direcao = Vector3.ZERO
	conferir("sai da frente de lado ou de costas, olhando para quem passa", de_lado, animacao(_nova))
	await ate(func() -> bool: return not _nova.encarando(), 4.0)
	conferir("ao chegar, para de olhar", not _nova.encarando(), _nova.global_position)


## O maior giro do quadril, em graus, em relação à frente da pessoa, durante um segundo.
func _giro_do_quadril(quem: Humano) -> float:
	var esqueleto := quem.aparencia.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var osso := esqueleto.find_bone("Hips")
	var maior := 0.0
	for q in 12:
		await esperar(1.0 / 12.0)
		var frente := quem.global_basis.inverse() * (esqueleto.global_basis * esqueleto.get_bone_global_pose(osso).basis.z)
		maior = maxf(maior, rad_to_deg(absf(atan2(frente.x, frente.z))))
	return maior


## m/s que anda o pé mais parado entre os que tocam o chão, na média de dois segundos.
func _escorregar(quem: Humano) -> float:
	var esqueleto := quem.aparencia.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var pes: Array[int] = [esqueleto.find_bone("Toe.L"), esqueleto.find_bone("Toe.R")]
	var antes: Array[Vector3] = []
	for pe in pes:
		antes.append(esqueleto.global_transform * esqueleto.get_bone_global_pose(pe).origin)
	var soma := 0.0
	var vezes := 0
	for q in 120:
		await physics_frame
		var menor := INF
		for i in pes.size():
			var agora := esqueleto.global_transform * esqueleto.get_bone_global_pose(pes[i]).origin
			if agora.y - quem.global_position.y < 0.05:
				menor = minf(menor, Vector2(agora.x - antes[i].x, agora.z - antes[i].z).length() * Engine.physics_ticks_per_second)
			antes[i] = agora
		if menor < INF:
			soma += menor
			vezes += 1
	return soma / maxi(vezes, 1)
