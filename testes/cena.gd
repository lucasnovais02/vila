extends "res://testes/vigiar.gd"
## Joga uma cena pelos comandos do teclado, sem escrever teste: mede como o vigia, e as fotos saem pelo relato.gd, com as colisões.
##   node testes/rodar.mjs cena ARQUIVO.json [npc41]     a cena do arquivo. Com uma pessoa no fim, é ela no lugar de quem o arquivo diz
##   node testes/rodar.mjs cena relato=NOME [npc41]      os comandos de um relato da tecla 9, a partir de como tudo estava no começo dele
## O arquivo, em metros a partir do PALCO, com +x a leste e +z ao sul. Só "quem" e "passos" são obrigatórios:
##   {"quem": "npc41", "onde": [0, 0], "olha": [0, 5], "na_mao": "espada", "outros": [["muro_alto", 0, 2], ["npc40", 1, 0]],
##    "passos": [[0, "correr", 1.5], [0, "andar_baixo", 1.5], [0.8, "pular"]], "dura": 2}
## Cada passo é [quando, comando, por quanto tempo], em segundos. Os comandos são os do project.godot. Até 6 segundos.
## No relato, o que foi escolhido na roda com o mouse não se repete, e quem estava no meio de um salto ou golpe recomeça em pé.

const PALCO := Vector3(-20, 0, 20)
## Um toque, em segundos.
const TOQUE := 0.08
const FOTOS_POR_SEGUNDO := 30.0
## Tempo para todos assentarem no lugar.
const ASSENTAR := 0.6

var _apertados := []


func testar() -> void:
	var pedido := OS.get_cmdline_user_args()
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"), true)
	Pessoas.npcs.merge(Tabela.ler("res://dados_do_jogo/npcs.json"), true)
	var do_relato := pedido[1].begins_with("relato=")
	var nome := pedido[1].trim_prefix("relato=").get_file().get_basename()
	_ler_limites(pedido[0].path_join("cenas"))
	var troca := pedido[2] if pedido.size() > 2 else ""
	var linha: Array # [tempo, comandos apertados, giro da câmera]
	var dura: float
	var chegou: Variant = null
	if do_relato:
		var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pedido[0].path_join("../relatos").path_join(pedido[1].trim_prefix("relato=")).path_join("relato.json")))
		conferir("o relato tem comandos", dados.has("comandos"))
		if not dados.has("comandos"):
			return
		var momento: Dictionary = dados.momentos[0]
		linha = dados.comandos.map(func(c: Array) -> Array: return [c[0] - momento.tempo, c[1], c[2]])
		dura = dados.momentos[-1].tempo - momento.tempo
		await _por_o_relato(dados, momento, troca)
		chegou = Gravador.lugar(dados.momentos[-1].pessoas[str(int(dados.centro))].onde).origin
	else:
		var c := Tabela.ler(pedido[1])
		linha = _dos_passos(c.passos)
		dura = c.get("dura", linha[-1][0] + 0.5)
		await _por_a_cena(c, troca)
	await _jogar(linha, dura)
	if chegou != null:
		print("MEDIDA terminou a %.2f m de onde ela estava no relato" % _quem.global_position.distance_to(chegou))
	_mostrar()
	_guardar(nome, nome)
	conferir("jogou a cena", true)


func _por_a_cena(c: Dictionary, troca: String) -> void:
	var onde: Array = c.get("onde", [0, 0])
	var olha: Array = c.get("olha", [onde[0], onde[1] + 5])
	var quem := mundo.criar(troca if troca != "" else c.quem, Transform3D(Basis.IDENTITY, PALCO + Vector3(onde[0], 0, onde[1]))) as Humano
	mundo.adicionar(quem)
	_comecar_a_medir(quem)
	esvaziar(PALCO, quem)
	for outro: Array in c.get("outros", []):
		var item := mundo.criar(outro[0], Transform3D(Basis.IDENTITY, PALCO + Vector3(outro[1], 0, outro[2])))
		conferir("existe no jogo: " + outro[0], item != null)
		if item == null:
			continue
		mundo.adicionar(item)
		if item is Humano:
			item.cabeca.definir_rotina("")
	quem.virar_ja(PALCO + Vector3(olha[0], 0, olha[1]))
	if c.has("na_mao"):
		_dar(quem, c.na_mao)
	await esperar(ASSENTAR)


func _por_o_relato(dados: Dictionary, momento: Dictionary, troca: String) -> void:
	var centro := str(int(dados.centro))
	if troca != "":
		dados.tipos[centro] = troca
	var postos := repor(dados, momento)
	for id: String in momento.pessoas:
		var p: Dictionary = momento.pessoas[id]
		var quem: Humano = postos[id]
		quem.cabeca.definir_rotina("")
		var la := Gravador.lugar(p.onde)
		quem.aparecer_em(la.origin)
		quem.virar_ja(la.origin + la.basis.z)
		if p.guarda != quem.luta.em_guarda:
			quem.luta.alternar_guarda()
		if p.nas_maos != "" and p.nas_maos != Carregador.MAO:
			_dar(quem, p.nas_maos)
	_comecar_a_medir(postos[centro])
	await esperar(ASSENTAR)


## O que já está perto, ou um novo.
func _dar(quem: Humano, tipo: String) -> void:
	for item in mundo.itens:
		if mundo.tipo_de(item) == tipo and item is Carregavel and item.dono == null and item.global_position.distance_to(quem.global_position) < 2.0:
			quem.carregador.pegar(item, true)
			return
	var novo := mundo.criar(tipo, quem.global_transform) as Carregavel
	mundo.adicionar(novo)
	quem.carregador.pegar(novo, true)


## De [quando, comando, por quanto tempo] para o formato do Gravador: o que está apertado a cada mudança.
func _dos_passos(passos: Array) -> Array:
	var instantes := {0.0: true}
	for p: Array in passos:
		conferir("o comando existe: " + p[1], InputMap.has_action(p[1]))
		instantes[float(p[0])] = true
		instantes[p[0] + (p[2] if p.size() > 2 else TOQUE)] = true
	var ordem := instantes.keys()
	ordem.sort()
	return ordem.map(func(quando: float) -> Array:
		return [quando, passos.filter(func(p: Array) -> bool: return quando >= p[0] and quando < p[0] + (p[2] if p.size() > 2 else TOQUE)).map(func(p: Array) -> String: return p[1]), 0.0])


func _jogar(linha: Array, dura: float) -> void:
	var gravador := cena.get_node("Gravador") as Gravador
	gravador.por_segundo = FOTOS_POR_SEGUNDO
	gravador.momentos.clear()
	var proximo := 0
	for i in ceili(dura * Engine.physics_ticks_per_second):
		while proximo < linha.size() and linha[proximo][0] <= float(i) / Engine.physics_ticks_per_second + 0.001:
			_apertar(linha[proximo])
			proximo += 1
		await physics_frame
	_apertar([0.0, [], 0.0])
	await quadros()


func _apertar(mudanca: Array) -> void:
	camera.global_basis = Basis(Vector3.UP, deg_to_rad(mudanca[2] - rad_to_deg(camera.global_rotation.y))) * camera.global_basis
	for comando: String in _apertados + mudanca[1]:
		if comando in _apertados and comando in mudanca[1]:
			continue
		var evento := InputEventAction.new()
		evento.action = comando
		evento.pressed = comando in mudanca[1]
		Input.parse_input_event(evento)
		_fez = comando
		_fez_ha = 0.0
	_apertados = mudanca[1]
