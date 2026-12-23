extends "res://testes/base.gd"
## Ao trocar de um movimento de pé para outro, e ao virar parada, o pé apoiado não arrasta. Achado pelo vigia. Compara com e sem a Pisada.

## Pedaços que rodam ao mesmo tempo no "rodar.mjs tudo".
const FATIAS := 2
const LUGAR := Vector3(-20, 0, 20)
const CORPOS := {"npc88": ["homem", {}], "npc89": ["feminino", {"cabeca": "careca_mulher", "corpo": "mulher_p5"}]}
## Nome, e como estava e como fica: [rumo, correndo, encarando, em guarda, virando].
const TROCAS := {
	"só andar": [[Vector3.BACK, false, false, false], [Vector3.BACK, false, false, false]],
	"só correr": [[Vector3.BACK, true, false, false], [Vector3.BACK, true, false, false]],
	"só guarda frente": [[Vector3.BACK, false, true, true], [Vector3.BACK, false, true, true]],
	"só guarda lado": [[Vector3.RIGHT, false, true, true], [Vector3.RIGHT, false, true, true]],
	"virar parada": [[Vector3.ZERO, false, false, false], [Vector3.ZERO, false, false, false, true]],
	"parar": [[Vector3.BACK, false, false, false], [Vector3.ZERO, false, false, false]],
	"parar correndo": [[Vector3.BACK, true, false, false], [Vector3.ZERO, false, false, false]],
	"andar e correr": [[Vector3.BACK, false, false, false], [Vector3.BACK, true, false, false]],
	"correr e andar": [[Vector3.BACK, true, false, false], [Vector3.BACK, false, false, false]],
	"de frente e de costas": [[Vector3.BACK, false, true, false], [Vector3.FORWARD, false, true, false]],
	"andar e entrar em guarda": [[Vector3.BACK, false, false, false], [Vector3.BACK, false, true, true]],
	"correr e entrar em guarda": [[Vector3.BACK, true, false, false], [Vector3.BACK, false, true, true]],
	"correr e guarda de lado": [[Vector3.BACK, true, false, false], [Vector3.RIGHT, false, true, true]],
	"correr e guarda de costas": [[Vector3.BACK, true, false, false], [Vector3.FORWARD, false, true, true]],
	"guarda, frente e lado": [[Vector3.BACK, false, true, true], [Vector3.RIGHT, false, true, true]],
	"guarda, lado e outro": [[Vector3.RIGHT, false, true, true], [Vector3.LEFT, false, true, true]],
	"guarda, frente e trás": [[Vector3.BACK, false, true, true], [Vector3.FORWARD, false, true, true]],
}
## Instantes da troca, em segundos: cada um pega o passo em um ponto.
const QUANDO := [0.8, 0.95, 1.1, 1.25]
const DEPOIS := 0.4
## Mais alto que isto acima do repouso, em metros, o pé já pode estar no ar: quem corre passa com ele rente ao chão.
const RENTE := 0.005
const JOELHO := 0.02
## O que se aceita que o pé apoiado deslize em 0,4 s, em metros. A corrida feminina, sem troca nenhuma, já chega a 0,16: é do movimento. Sem a Pisada, as trocas iam até 1,1.
const ACEITA := 0.2
## Um clipe longo pode mudar de rapidez no caminho, como o da esteira, que acelerava: o pé só patinava depois de 5 s. Daí, medir também a partir destas partes dele.
const PARTES_DO_CLIPE := [0.1, 0.5, 0.75]
const PATINA := 0.5
## Em guarda, a pessoa fica de frente para o rival.
const RIVAL := Vector3(0, 0, 3)

var _quem: Humano
var _esqueleto: Skeleton3D
var _pes := {}
var _deslizou := 0.0
var _olhando := false
## O quanto um joelho já dobrou para trás, em metros.
var _ao_contrario := 0.0


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc90"] = {"molde": "homem"}
	var rival := mundo.criar("npc90", Transform3D(Basis.IDENTITY, LUGAR + RIVAL)) as Humano
	mundo.adicionar(rival)
	rival.cabeca.definir_rotina("")
	for nome: String in da_fatia(CORPOS.keys()):
		Pessoas.npcs[nome] = {"molde": CORPOS[nome][0], "pecas": CORPOS[nome][1], "anda_de_lado": true, "ritmo_maximo": 1.3}
		_quem = mundo.criar(nome, Transform3D(Basis.IDENTITY, LUGAR)) as Humano
		mundo.adicionar(_quem)
		_quem.cabeca.definir_rotina("")
		_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
		_esqueleto.skeleton_updated.connect(_olhar)
		await _correr_o_clipe_todo(nome)
		var total := [0.0, 0.0]
		for troca: String in TROCAS:
			var deu := []
			for com in 2:
				Pisada.ligada = com == 1
				_deslizou = 0.0
				_ao_contrario = 0.0
				for quando: float in QUANDO:
					await _trocar(TROCAS[troca], quando)
				deu.append(_deslizou / QUANDO.size())
				total[com] += deu[com]
			print("MEDIDA %s %-26s desliza %.1f cm; antes, %.1f" % [nome, troca, deu[1] * 100.0, deu[0] * 100.0])
			conferir("%s, %s: o pé apoiado não arrasta" % [nome, troca], deu[1] < ACEITA, deu)
			conferir("%s, %s: o joelho não dobra para trás" % [nome, troca], _ao_contrario < JOELHO, _ao_contrario)
		conferir("%s: arrasta muito menos que sem a Pisada" % nome, total[1] < total[0] * 0.3, total)
		Pisada.ligada = true
		mundo.retirar(_quem)
		_quem.free()


func _trocar(troca: Array, quando: float) -> void:
	_quem.luta.sair_da_guarda()
	_quem.parar_de_encarar()
	_quem.direcao = Vector3.ZERO
	await por(_quem, LUGAR, LUGAR + Vector3(0, 0, 9))
	_por_assim(troca[0])
	await esperar(quando)
	_pes.clear()
	_olhando = true
	_por_assim(troca[1])
	await esperar(DEPOIS)
	_olhando = false


func _por_assim(jeito: Array) -> void:
	if jeito[2]:
		_quem.encarar(LUGAR + Vector3(0, 0, 50))
	if jeito[3] != _quem.luta.em_guarda:
		_quem.luta.alternar_guarda()
	if jeito.size() > 4:
		_quem.passo.virar_para(Vector3(1, 0, -1))
	_quem.direcao = jeito[0]
	_quem.correndo = jeito[1]


## Dos pés apoiados, o que menos anda.
func _olhar() -> void:
	if not _olhando:
		return
	for lado: String in Braco.LADOS:
		_ao_contrario = maxf(_ao_contrario, joelho_ao_contrario(_osso("Thigh" + lado), _osso("Shin" + lado), _osso("Foot" + lado), frente_do_quadril(_esqueleto)))
	var menor := INF
	for osso: String in ["Toe.L", "Toe.R"]:
		var onde := _osso(osso)
		if _pes.has(osso) and onde.y - _quem.global_position.y < _esqueleto.get_bone_global_rest(_esqueleto.find_bone(osso)).origin.y * _esqueleto.global_basis.get_scale().y + RENTE:
			menor = minf(menor, Vector2(onde.x - _pes[osso].x, onde.z - _pes[osso].z).length())
		_pes[osso] = onde
	if menor != INF:
		_deslizou += menor


func _osso(nome: String) -> Vector3:
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(nome)).origin


func _correr_o_clipe_todo(nome: String) -> void:
	for parte: float in PARTES_DO_CLIPE:
		await por(_quem, LUGAR + Vector3(0, 0, -8), LUGAR)
		_quem.direcao = Vector3.BACK
		_quem.correndo = true
		await esperar(0.6)
		_quem.aparencia.animacoes.seek(parte * _quem.aparencia.animacoes.current_animation_length)
		await esperar(0.1)
		var patina := await escorregar(_quem)
		conferir("%s, correndo, a partir de %.0f%% do movimento: o pé não patina" % [nome, parte * 100], patina < PATINA, patina)
	_quem.direcao = Vector3.ZERO
	_quem.correndo = false
	await esperar(0.4)
