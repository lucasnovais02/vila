extends "res://testes/base.gd"
## O que torna leve o jogo com muita gente não pode mudar o que se vê nem o que as pessoas fazem.
## Quem está fora da tela para de se animar, e volta na pose certa. Quem está reto não calcula a inclinação.

const LONGE := Vector3(-20, 0, 20)
const PERTO := Vector3(-20, 0, 24)
## Do quanto um osso pode sair de um quadro para o outro, em metros, sem parecer um salto. Correndo, o pé anda 0,15.
const SALTO := 0.2

var _a: Humano
var _b: Humano


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs.merge(Tabela.ler("res://dados_do_jogo/npcs.json"), true)
	conferir("sem janela a pausa fica desligada, para os outros testes medirem a pose", not Pausa.ligada)
	await esperar_caminhos()
	teclado(false)
	esvaziar(LONGE, jogador)
	await por(jogador, Vector3(20, 0, -20))
	_a = _criar("npc41", LONGE)
	_b = _criar("npc39", LONGE + Vector3(3, 0, 0))
	await _cada_um_na_sua_vez()
	Pausa.ligada = true
	await _para_e_volta()
	await _a_camera_chega_de_repente()
	await _golpe()
	await _mao_dada()
	await _caixa()
	await _roupa()
	await _inclinacao()
	await _revezar()
	Pausa.ligada = false
	await quadros()
	conferir("desligada, todos voltam", not _a.pausa.parada() and not _b.pausa.parada())
	Pausa.ligada = true
	await _passo_leve()
	await _passo_leve_na_parede()
	await _passo_leve_no_degrau()
	await _passo_leve_na_multidao()
	Pausa.ligada = false


func _criar(tipo: String, onde: Vector3) -> Humano:
	var quem := mundo.criar(tipo, Transform3D(Basis.IDENTITY, onde)) as Humano
	mundo.adicionar(quem)
	quem.mudar_rotina("")
	return quem


func _olhar_para(onde: Vector3) -> void:
	camera.alvo = null
	camera._foco = onde
	await quadros(2)


func _pausar(quem: Humano) -> void:
	await _olhar_para(Vector3(20, 0, -20))
	await ate(quem.pausa.parada, 3.0)


func _pose(quem: Humano) -> Array[Vector3]:
	var esqueleto := quem.aparencia._esqueleto
	var pontos: Array[Vector3] = []
	for osso: String in ["Head", "Hand.L", "Hand.R", "Foot.L", "Foot.R"]:
		pontos.append(quem.aparencia.global_transform.affine_inverse() * esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(osso)).origin)
	return pontos


func _diferenca(a: Array[Vector3], b: Array[Vector3]) -> float:
	return range(a.size()).map(func(i: int) -> float: return a[i].distance_to(b[i])).max()


## Escolher o rumo de vez em quando não pode fazer ninguém se perder, nem deixar todos para o mesmo passo.
func _cada_um_na_sua_vez() -> void:
	var gente: Array[Humano] = []
	for i in 30:
		gente.append(_criar("npc%02d" % (39 + i % 3), LONGE + Vector3(i % 6 - 2.5, 0, 3 + i / 6) * 1.2))
	var por_passo := range(Cabeca.PASSOS_POR_RUMO).map(func(passo: int) -> int:
		return gente.filter(func(quem: Humano) -> bool: return quem.vez % Cabeca.PASSOS_POR_RUMO == passo).size())
	conferir("a turma se divide entre os passos", por_passo.min() >= 4, por_passo)
	var chegaram: Array[Humano] = []
	for quem in gente:
		quem.cabeca.terminou.connect(func(como: Cabeca.Resultado) -> void:
			if como == Cabeca.Resultado.FEZ:
				chegaram.append(quem))
		quem.cabeca.ir_ate(quem.global_position + Vector3(8, 0, 0), 1.0)
	await ate(func() -> bool: return chegaram.size() == gente.size(), 15.0)
	conferir("trinta andando juntas chegam todas", chegaram.size() == gente.size(), chegaram.size())
	for quem in gente:
		mundo.retirar(quem)
		quem.queue_free()


func _para_e_volta() -> void:
	await _olhar_para(LONGE)
	await esperar(1.5)
	conferir("à vista, ninguém para", not _a.pausa.parada() and not _b.pausa.parada())
	await _pausar(_a)
	conferir("fora da tela, a animação para", _a.pausa.parada())
	_a.direcao = Vector3.BACK
	var de := _a.global_position
	await esperar(0.5)
	var antes := _pose(_a)
	await esperar(0.5)
	conferir("mas a pessoa anda igual", _a.global_position.distance_to(de) > 1.1, _a.global_position.distance_to(de))
	conferir("e sem mexer as pernas", _diferenca(antes, _pose(_a)) < 0.001 and _a.pausa.parada())
	_a.direcao = Vector3.ZERO
	await esperar(0.5)


## Sem aviso: no primeiro quadro em que aparece, quem corre já corre e quem parou já está em pé.
func _a_camera_chega_de_repente() -> void:
	for caso: Array in [["parado", Vector3.ZERO, false], ["andar", Vector3.BACK, false], ["correr", Vector3.FORWARD, true]]:
		await _pausar(_a)
		_a.direcao = caso[1]
		_a.correndo = caso[2]
		await esperar(1.0)
		conferir("%s: continua parada fora da tela" % caso[0], _a.pausa.parada())
		camera._foco = _a.global_position
		await process_frame
		await process_frame
		conferir("%s: volta assim que a câmera chega" % caso[0], not _a.pausa.parada() and animacao(_a) == caso[0], animacao(_a))
		var certa := _na_animacao(_a, caso[0])
		conferir("%s: já na pose do movimento, sem resto do que fazia antes" % caso[0], certa < 0.02, certa)
		var maior := 0.0
		var ultima := _pose(_a)
		for i in 30:
			await process_frame
			maior = maxf(maior, _diferenca(ultima, _pose(_a)))
			ultima = _pose(_a)
		conferir("%s: e segue sem salto" % caso[0], maior < SALTO, maior)
		_a.direcao = Vector3.ZERO
		_a.correndo = false
		await esperar(1.0)


## Quanto o giro das coxas e dos braços está longe do gravado neste instante do movimento, em radianos.
func _na_animacao(quem: Humano, acao: String) -> float:
	var tocador := quem.aparencia.animacoes
	var gravado := tocador.get_animation(quem.aparencia.animacao(acao))
	var esqueleto := quem.aparencia._esqueleto
	var pior := 0.0
	for trilha in gravado.get_track_count():
		var osso := String(gravado.track_get_path(trilha).get_concatenated_subnames())
		if gravado.track_get_type(trilha) == Animation.TYPE_ROTATION_3D and osso in ["Thigh.L", "Thigh.R", "Shin.L", "Shin.R"]:
			var agora := esqueleto.get_bone_pose_rotation(esqueleto.find_bone(osso))
			pior = maxf(pior, agora.angle_to(gravado.rotation_track_interpolate(trilha, tocador.current_animation_position)))
	return pior


func _golpe() -> void:
	await _lutar(LONGE) # o primeiro golpe da vida de alguém encosta 9 cm ao lado dos outros, com ou sem a pausa
	var fora: Array = await _lutar(Vector3(20, 0, -20))
	var dentro: Array = await _lutar(LONGE)
	conferir("fora da tela, o golpe acerta", fora[0] > 0, fora)
	conferir("com o mesmo dano e no mesmo ponto do corpo que à vista", fora[0] == dentro[0] and (fora[1] as Vector3).distance_to(dentro[1]) < 0.03, [fora, dentro])


## Devolve o dano e onde o punho encostou, visto por quem apanha.
func _lutar(vendo: Vector3) -> Array:
	_a.reviver()
	_b.reviver()
	await _olhar_para(vendo)
	await por(_a, LONGE, LONGE + Vector3(1, 0, 0))
	await por(_b, LONGE + Vector3(1.0, 0, 0), LONGE)
	await esperar(2.0)
	var parada := _b.pausa.parada()
	if vendo != LONGE:
		conferir("quem vai apanhar estava com a animação parada", parada)
	var vida := _b.vida.atual
	_a.luta.alternar_guarda()
	await esperar(0.4)
	_a.luta.golpear("soco_curto")
	await ate(func() -> bool: return _b.vida.atual < vida, 2.0)
	var encostou := _b.global_transform.affine_inverse() * _a.aparencia.investida().encosta if _a.aparencia.investida() != null else Vector3.INF
	var dano := vida - _b.vida.atual
	_a.luta.sair_da_guarda()
	await esperar(2.0)
	return [dano, encostou]


func _mao_dada() -> void:
	await por(_a, LONGE)
	await por(_b, LONGE + Vector3(0.6, 0, 0))
	await _pausar(_b)
	_a.carregador.dar_a_mao(_b, 1.0, "puxar", "puxada")
	await esperar(1.0)
	conferir("de mão dada, os dois continuam animados fora da tela", not _a.pausa.parada() and not _b.pausa.parada())
	_a.carregador.soltar_mao()
	await ate(_b.pausa.parada, 4.0)
	conferir("e param depois de soltar", _b.pausa.parada())


func _caixa() -> void:
	var caixa := mundo.criar("caixa", Transform3D(Basis.IDENTITY, LONGE + Vector3(0, 0.05, 0.6))) as Carregavel
	mundo.adicionar(caixa)
	await por(_a, LONGE, caixa.global_position)
	await _pausar(_a)
	conferir("pega a caixa com a animação parada", _a.pausa.parada() and _a.carregador.pegar(caixa))
	await esperar(2.0)
	conferir("e com ela nos braços a animação roda", not _a.pausa.parada() and animacao(_a) == "carregar_parado", animacao(_a))
	_a.carregador.soltar()
	await esperar(1.0)
	conferir("e a solta no chão", caixa.dono == null and caixa.global_position.y < 0.3, caixa.global_position)


func _roupa() -> void:
	await por(_a, LONGE)
	await _pausar(_a)
	_a.vestir(Pessoas.aparencia_de("npc39"))
	await quadros()
	conferir("trocar de roupa fora da tela não deixa a pessoa de braços abertos", _na_animacao(_a, "parado") < 0.02)
	await ate(_a.pausa.parada, 3.0)
	conferir("e a roupa nova também para", _a.pausa.parada())



## Com a tela cheia, quem só anda é animado um quadro sim, outro não. O tempo do movimento é o mesmo, e quem faz mais que isso volta na hora.
func _revezar() -> void:
	var livre := LONGE + Vector3(6, 0, 0)
	var quem := _criar("npc39", livre) # as outras ainda reagem aos golpes de antes
	await _olhar_para(livre)
	await esperar(1.5)
	conferir("com pouca gente, ninguém se reveza", not quem.pausa.reveza())
	Pausa._quantas_a_vista += Pausa.MUITAS
	quem.direcao = Vector3.BACK
	await ate(quem.pausa.reveza, 3.0)
	conferir("com muita gente à vista, a animação se reveza", quem.pausa.reveza() and not quem.pausa.parada())
	await esperar(1.2)
	var mudou := 0
	var andou := 0.0
	await process_frame # a conta começa em um quadro inteiro
	var de: float = quem.aparencia.animacoes.current_animation_position
	for i in 20:
		await process_frame
		var agora: float = quem.aparencia.animacoes.current_animation_position
		mudou += int(not is_equal_approx(agora, de))
		andou += fposmod(agora - de, quem.aparencia.animacoes.current_animation_length)
		de = agora
	conferir("um quadro sim, outro não", mudou == 10, mudou)
	var ritmo: float = quem.aparencia.animacoes.get_playing_speed()
	conferir("e o passo dura o mesmo", absf(andou - ritmo * 20.0 / 60.0) < 0.04, [andou, ritmo / 3.0])
	quem.direcao = Vector3.ZERO
	quem.gesticular("acenar")
	conferir("quem faz um gesto volta na hora", not quem.pausa.reveza())
	await ate(quem.pausa.reveza, 8.0)
	Pausa._quantas_a_vista -= Pausa.MUITAS
	await ate(func() -> bool: return not quem.pausa.reveza(), 2.0)
	conferir("a tela esvazia, e ela volta ao normal", not quem.pausa.reveza() and not quem.pausa.parada())
	mundo.retirar(quem)
	quem.queue_free()


## Quem corre em curva deita, e quem para volta a ficar reto de vez.
func _inclinacao() -> void:
	await por(_a, LONGE)
	_a.correndo = true
	var deitou := 0.0
	for i in 90:
		_a.direcao = Vector3.BACK.rotated(Vector3.UP, i * 0.05)
		await physics_frame
		deitou = maxf(deitou, absf(_a.aparencia.rotation.z))
	conferir("na curva, o corpo deita", deitou > 0.03, deitou)
	_a.direcao = Vector3.ZERO
	_a.correndo = false
	await esperar(2.0)
	conferir("parada, fica reta e não calcula mais", _a.aparencia.rotation == Vector3.ZERO and not _a.passo._torto, _a.aparencia.rotation)


## Na multidão ou fora da tela, quem anda reto dá passos leves: ver Passo.andar_leve. Ninguém pode notar.
func _passo_leve() -> void:
	var livre := Vector3(0, 0, 45)
	esvaziar(livre, jogador)
	var quem := _criar("npc60", livre)
	for correndo: bool in [false, true]:
		var andou := {}
		var leves := 0
		var maior := 0.0
		for com: bool in [false, true]:
			await por(quem, livre, livre + Vector3.RIGHT)
			await _pausar(quem)
			Pausa.passo_leve = com
			quem.correndo = correndo
			quem.direcao = Vector3.RIGHT
			await esperar(1.0)
			var de := quem.global_position
			var ultimo := de
			var tinha := quem.passo._leves
			for i in 120:
				await physics_frame
				leves += int(quem.passo._leves < tinha)
				tinha = quem.passo._leves
				maior = maxf(maior, quem.global_position.distance_to(ultimo))
				ultimo = quem.global_position
			andou[com] = quem.global_position - de
			quem.direcao = Vector3.ZERO
			await esperar(1.0)
		conferir("passo leve, correndo %s: a maior parte dos passos é leve" % correndo, leves > 60, leves)
		conferir("passo leve, correndo %s: anda a mesma distância" % correndo, (andou[true] as Vector3).distance_to(andou[false]) < 0.03, andou)
		conferir("passo leve, correndo %s: sem tranco" % correndo, maior < (quem.velocidade_correndo if correndo else quem.velocidade_andando) / 60.0 * 1.1, maior)
	quem.correndo = false
	mundo.retirar(quem)
	quem.queue_free()


func _passo_leve_na_parede() -> void:
	var livre := Vector3(0, 0, 45)
	var muro := mundo.criar("pista_muro_alto", Transform3D(Basis.IDENTITY, livre + Vector3(0, 0, 3)))
	mundo.adicionar(muro)
	var quem := _criar("npc60", livre)
	var pararam := {}
	for com: bool in [false, true]:
		await por(quem, livre, livre + Vector3.BACK)
		await _pausar(quem)
		Pausa.passo_leve = com
		quem.correndo = true
		quem.direcao = Vector3.BACK
		var longe := 0.0
		for i in 150:
			await physics_frame
			longe = maxf(longe, quem.global_position.z)
		pararam[com] = longe
		quem.direcao = Vector3.ZERO
		quem.correndo = false
		await esperar(0.5)
	conferir("passo leve: para na parede no mesmo lugar", absf(pararam[true] - pararam[false]) < 0.02, pararam)
	for item: Node3D in [quem, muro]:
		mundo.retirar(item)
		item.queue_free()


func _passo_leve_no_degrau() -> void:
	var livre := Vector3(0, 0, 45)
	var degraus := mundo.criar("teste_degraus", Transform3D(Basis.IDENTITY, livre + Vector3(0, 0, 3)))
	mundo.adicionar(degraus)
	var quem := _criar("npc60", livre)
	var alturas := {}
	for com: bool in [false, true]:
		await por(quem, livre, livre + Vector3.BACK)
		await _pausar(quem)
		Pausa.passo_leve = com
		quem.direcao = Vector3.BACK
		var alto := 0.0
		for i in 300:
			await physics_frame
			alto = maxf(alto, quem.global_position.y)
		alturas[com] = [alto, quem.global_position]
		quem.direcao = Vector3.ZERO
		await esperar(0.5)
	conferir("passo leve: sobe e desce o degrau igual", absf(alturas[true][0] - alturas[false][0]) < 0.03 and (alturas[true][1] as Vector3).distance_to(alturas[false][1]) < 0.15, alturas)
	for item: Node3D in [quem, degraus]:
		mundo.retirar(item)
		item.queue_free()


## Quarenta passeando apertadas: ninguém entra no que não sai do lugar, nem em outra pessoa.
func _passo_leve_na_multidao() -> void:
	Pausa.passo_leve = true
	esvaziar(LONGE, jogador)
	await _olhar_para(Vector3(20, 0, -20))
	var gente: Array[Humano] = []
	for i in 40:
		gente.append(_criar("npc60", LONGE + Vector3(i % 7 - 3, 0, i / 7 - 3) * 1.2))
	for quem in gente:
		quem.mudar_rotina("passear")
	await esperar(3.0)
	var leves := 0
	var dentro := {false: 0.0, true: 0.0}
	for i in 300:
		await physics_frame
		for quem in gente:
			leves += int(quem.passo._leves > 0)
			if i % 5 == 0:
				for bate: Array in _fundo_em_algo(quem):
					dentro[bate[0]] = maxf(dentro[bate[0]], bate[1])
	print("MEDIDA multidão: %d%% dos passos perto de um leve; dentro de pessoa %.3f m, de objeto %.3f m" % [leves / 120, dentro[true], dentro[false]])
	conferir("passo leve na multidão: ninguém entra em objeto", dentro[false] < 0.02, dentro)
	conferir("passo leve na multidão: nem em outra pessoa", dentro[true] < 0.1, dentro)
	for quem in gente:
		mundo.retirar(quem)
		quem.queue_free()


## No que o corpo dela está enfiado, sem contar o chão: [é pessoa, quantos metros].
func _fundo_em_algo(quem: Humano) -> Array:
	var forma := quem.get_node("Corpo") as CollisionShape3D
	var pede := PhysicsShapeQueryParameters3D.new()
	pede.shape = forma.shape
	pede.transform = forma.global_transform.translated(Vector3.UP * 0.05)
	pede.collision_mask = 1
	pede.exclude = [quem.get_rid()]
	var achados := []
	var pontos := quem.get_world_3d().direct_space_state.collide_shape(pede, 8)
	var outros := quem.get_world_3d().direct_space_state.intersect_shape(pede, 4)
	var so_gente := outros.all(func(o: Dictionary) -> bool: return o.collider is Humano)
	for i in range(0, pontos.size(), 2):
		achados.append([so_gente, pontos[i].distance_to(pontos[i + 1])])
	return achados
