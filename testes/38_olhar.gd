extends "res://testes/base.gd"
## A cabeça vai antes do corpo: para quem fala, para onde a pessoa vai virar, e, parada, olha em volta. De costas, não torce.

var _a: Humano
var _b: Humano
var _frente := Vector3.ZERO
## A frente do corpo, medida no mesmo instante que a da cabeça.
var _corpo := Vector3.ZERO


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	_a = _criar(Vector3(-20, 0, 20))
	_b = _criar(Vector3(-25, 0, 20))
	teclado(false)
	await por(_a, Vector3(-20, 0, 20), Vector3(-20, 0, 25))
	await por(_b, Vector3(-18.5, 0, 20.3), Vector3(-20, 0, 20))
	_b.fala.dizer("Ei, aqui!")
	await esperar(1.0)
	var lado := await _rumo_da_cabeca()
	conferir("quem fala ao lado faz a cabeça virar, e o corpo não", lado.x > 0.6 and _a.global_basis.z.dot(Vector3.BACK) > 0.95, lado)
	_b.fala.calar()
	await por(_b, Vector3(-20, 0, 18.5), Vector3(-20, 0, 20))
	_b.fala.dizer("Atrás de você")
	await esperar(1.0)
	lado = await _rumo_da_cabeca()
	conferir("de costas, a cabeça não torce", lado.dot(Vector3.BACK) > 0.9, lado)
	_b.fala.calar()
	await por(_b, Vector3(-30, 0, 20))

	await esperar(0.5)
	_a.direcao = Vector3.LEFT
	var na_frente := 0
	for q in 12:
		await physics_frame
		var cabeca := await _rumo_da_cabeca()
		if cabeca.dot(Vector3.LEFT) > _corpo.dot(Vector3.LEFT) + 0.02:
			na_frente += 1
	conferir("na curva, a cabeça vira antes do corpo", na_frente >= 3, na_frente)
	_a.direcao = Vector3.ZERO

	await _sensor()
	await por(_b, Vector3(-18, 0, 21.5), Vector3(-20, 0, 20))
	await por(_a, Vector3(-20, 0, 20), Vector3(-20, 0, 25))
	var olhou := false
	for q in 40:
		await esperar(0.2)
		olhou = olhou or _a.atencao.ponto != null
	conferir("parada, olha em volta de vez em quando", olhou)

	# apagada no Modo Editor, a pessoa existe para o Ctrl + Z, mas saiu do mapa
	for de_que_jeito: String in ["prestando atenção", "fixando", "de olhadela"]:
		mundo.retirar(_b)
		_a.atencao._ate = 1.0 if de_que_jeito == "prestando atenção" else 0.0
		_a.atencao._em_quem = _b
		_a.atencao._achado = _b if de_que_jeito == "fixando" else null
		_a.atencao._procura = 1.0
		_a.atencao._descansando = 0.0 if de_que_jeito == "fixando" else 1.0
		_a.atencao._olhadela = _b if de_que_jeito == "de olhadela" else null
		_a.atencao._olhadela_falta = 1.0
		_a.atencao._proxima_olhadela = 1.0
		await esperar(0.3)
		conferir("%s: quem saiu do mapa não é mais olhado" % de_que_jeito, _a.atencao.ponto == null, _a.atencao.ponto)
		mundo.adicionar(_b)

	_a.morrer()
	await esperar(1.0)
	conferir("quem morre não olha nada", _a.atencao.ponto == null)
	_a.reviver()
	await _nos_golpes()


## Relato de 24/12/2026: no chute que derruba, a cabeça ia a 115 graus do peito e a 80 do pescoço, e a pele da emenda quebrava.
func _nos_golpes() -> void:
	Pessoas.npcs["npc99"] = {"molde": "homem_padrao"}
	var quem := mundo.criar("npc99", Transform3D(Basis.IDENTITY, Vector3(-20, 0, 26))) as Humano
	mundo.adicionar(quem)
	quem.cabeca.definir_rotina("")
	await por(quem, Vector3(-20, 0, 26), Vector3(-20, 0, 30))
	await por(_b, Vector3(-20, 0, 27), Vector3(-20, 0, 26))
	quem.luta.alternar_guarda()
	await esperar(0.5)
	var esqueleto := quem.aparencia.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var maior := {"Chest": 0.0, "Neck": 0.0}
	var medir := func() -> void:
		for osso: String in maior:
			var frente := _virou(esqueleto, osso).inverse() * _virou(esqueleto, "Head").z
			maior[osso] = maxf(maior[osso], absf(rad_to_deg(atan2(frente.x, frente.z))))
	esqueleto.skeleton_updated.connect(medir)
	for golpe: String in ["soco_curto", "chute"]:
		_b.vida.atual = 1 if golpe == "chute" else _b.vida.atual
		quem.luta.golpear(golpe)
		await esperar(2.0)
	esqueleto.skeleton_updated.disconnect(medir)
	conferir("golpeando, a cabeça não passa do limite do peito", maior.Chest < Olhar.tabela.do_peito.graus_para_o_lado + 1.0, maior.Chest)
	conferir("nem do limite do pescoço", maior.Neck < Olhar.tabela.graus_no_pescoco + 1.0, maior.Neck)


func _virou(esqueleto: Skeleton3D, nome: String) -> Basis:
	var osso := esqueleto.find_bone(nome)
	return (esqueleto.get_bone_global_pose(osso).basis * esqueleto.get_bone_global_rest(osso).basis.inverse()).orthonormalized()


## Ideia do dono: quem está bem perto e ao alcance do pescoço prende o olhar. De vez em quando, a pessoa descansa.
func _sensor() -> void:
	var olhos: Vector3 = _b.global_position + Vector3.UP * Olhar.tabela.altura_dos_olhos
	await por(_a, Vector3(-20, 0, 20), Vector3(-20, 0, 25))
	await por(_b, Vector3(-21.2, 0, 21.8), Vector3(-20, 0, 20))
	await esperar(0.5)
	olhos = _b.global_position + Vector3.UP * Olhar.tabela.altura_dos_olhos
	conferir("quem está perto e ao alcance do pescoço prende o olhar", _a.atencao.ponto is Vector3 and (_a.atencao.ponto as Vector3).distance_to(olhos) < 0.05, _a.atencao.ponto)
	var descansou := false
	for q in 40:
		await esperar(0.2)
		descansou = descansou or _a.atencao.ponto == null or (_a.atencao.ponto as Vector3).distance_to(olhos) > 0.05
	conferir("e de vez em quando descansa o olhar", descansou)
	await por(_b, Vector3(-17.6, 0, 19.2), Vector3(-20, 0, 20))
	_a.atencao._fixado = null
	_a.atencao._descansando = 0.0
	_a.atencao._procura = 0.0
	await esperar(0.3)
	var fixou := _a.atencao._fixado != null
	conferir("fora do alcance do pescoço, o sensor não fixa", not fixou)


func _criar(onde: Vector3) -> Humano:
	var npc := "npc%d" % (60 + Pessoas.npcs.size())
	Pessoas.npcs[npc] = {"molde": "feminino", "pecas": {"cabeca": "mulher_p2", "corpo": "mulher_p2"}}
	var quem := mundo.criar(npc, Transform3D(Basis.IDENTITY, onde)) as Humano
	mundo.adicionar(quem)
	quem.cabeca.definir_rotina("")
	return quem


## Para onde o rosto aponta de verdade, depois do Olhar, no chão.
func _rumo_da_cabeca() -> Vector3:
	var esqueleto := _a.aparencia.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var osso := esqueleto.find_bone("Head")
	var olhar := esqueleto.find_children("*", "Olhar", false, false)[0] as Olhar
	olhar.modification_processed.connect(func() -> void:
		var giro := esqueleto.get_bone_global_pose(osso).basis * esqueleto.get_bone_global_rest(osso).basis.inverse()
		_corpo = _a.aparencia.global_basis.z.slide(Vector3.UP).normalized()
		_frente = (esqueleto.global_basis * giro * esqueleto.global_basis.inverse() * _a.aparencia.global_basis.z).slide(Vector3.UP).normalized(), CONNECT_ONE_SHOT)
	await quadros(2)
	return _frente
