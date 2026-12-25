extends "res://testes/base.gd"
## O vigia: joga sozinho com cada pessoa, fazendo de tudo ao acaso perto de tudo o que há no mapa do dono, e mede a pose final em todos os quadros.
## O que passa do limite de testes/vigia.json vira um relato em _Docs/fotos/vigia/, igual ao da tecla 9, que o relato.gd refaz.
## Uso: node testes/rodar.mjs vigiar [npc34 npc39] [sementes=1,2,3] [minutos=3] [guardar]. Sem nomes, as três últimas pessoas do mapa; com "todas", todas.
## No fim, compara com testes/vigia_antes.json, que o "guardar" escreve. Só vale com as mesmas sementes e minutos.
## Não aprova nem reprova: mostra onde olhar. Decidir pela foto se é defeito ou se o limite está errado.

const TABELA := "res://testes/vigia.json"
const ANTES := "res://testes/vigia_antes.json"
## Segundos em cada lugar, e entre uma ação e outra.
const NO_LUGAR := Vector2(6, 12)
const ENTRE_ACOES := Vector2(0.15, 1.6)
## Altura da junta dos dedos do pé apoiado, em metros.
const PE_APOIADO := 0.05
## De cada tipo de achado, quantos a lista mostra.
const MOSTRAR := 8
## Piorou: tantas vezes mais quadros que antes, e pelo menos tantos a mais. Abaixo disto é o acaso.
const PIOROU := 1.5
const A_MAIS := 30

var _limites: Dictionary
var _ossos: Dictionary
var _t: Dictionary
var _pasta := ""
var _quem: Humano
var _esqueleto: Skeleton3D
## Osso → lugar no mundo, no quadro anterior. Vazio depois de mudar a pessoa de lugar.
var _antes := {}
var _corpo_antes := Transform3D.IDENTITY
## Osso → a rapidez dele no quadro anterior.
var _rapidez := {}
## O mesmo, no quadro que ainda não foi medido, e o número dele.
var _agora := {}
var _corpo_agora := Transform3D.IDENTITY
var _quadro := -1
## Para onde o quadril aponta, no quadro a medir.
var _frente := Vector3.BACK
## Chave → há quantos segundos passa do limite sem parar.
var _dura := {}
## Chave → {"pior", "vezes", "frase"}.
var _achados := {}
var _preso_ha := 0.0
var _dormindo := 0
## A última coisa que ela fez, e há quantos segundos.
var _fez := ""
var _fez_ha := 0.0
## Os últimos movimentos, com os segundos de cada um: quase todo salto é de uma troca.
var _acoes: Array[Array] = [["", 0.0]]


func testar() -> void:
	var pedido := OS.get_cmdline_user_args()
	_ler_limites(pedido[0].path_join("vigia"))
	var nomes: Array[String] = []
	var minutos := 2.0
	var sementes: Array[int] = [1]
	for p in pedido.slice(1):
		if p.begins_with("minutos="):
			minutos = float(p.get_slice("=", 1))
		elif p.begins_with("semente"):
			sementes.assign(Array(p.get_slice("=", 1).split(",")).map(func(s: String) -> int: return int(s)))
		elif p != "guardar":
			nomes.append(p)
	var gente := mundo.itens.filter(func(i: Node3D) -> bool: return i is Humano)
	if nomes.is_empty():
		for quem: Humano in gente.slice(-3):
			nomes.append(mundo.tipo_de(quem))
	teclado(false)
	for quem: Humano in gente:
		if (mundo.tipo_de(quem) in nomes or "todas" in nomes) and not quem.aparencia.find_children("*", "Skeleton3D", true, false).is_empty():
			for semente in sementes:
				seed(semente)
				await _vigiar(quem, minutos * 60.0)
	_mostrar()
	_comparar("%s de %.1f min" % [sementes, minutos], "guardar" in pedido)
	conferir("vigiou", true)


func _ler_limites(pasta: String) -> void:
	_pasta = pasta
	_t = Tabela.ler(TABELA)
	_limites = _t.limites
	_ossos = _t.ossos


func _comecar_a_medir(quem: Humano) -> void:
	_quem = quem
	mundo.definir_jogador(quem)
	_esqueleto = quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	_esqueleto.skeleton_updated.connect(_ao_atualizar)


func _vigiar(quem: Humano, segundos: float) -> void:
	_comecar_a_medir(quem)
	var falta := 0.0
	while segundos > 0.0:
		if falta <= 0.0:
			_mudar_de_lugar()
			falta = randf_range(NO_LUGAR.x, NO_LUGAR.y)
		_agir()
		var espera := randf_range(ENTRE_ACOES.x, ENTRE_ACOES.y)
		await esperar(espera)
		segundos -= espera
		falta -= espera
	_esqueleto.skeleton_updated.disconnect(_ao_atualizar)
	quem.direcao = Vector3.ZERO


# ---------- jogar

## Para perto de alguma coisa do mapa, virada para ela. Uma vez em quatro, há alguém em guarda na frente.
func _mudar_de_lugar() -> void:
	_quem.parar_tudo()
	_quem.reviver()
	_quem.luta.sair_da_guarda()
	_quem.parar_de_encarar()
	_quem.em_pe()
	for vez in 30:
		var perto: Node3D = mundo.itens.pick_random()
		var giro := randf() * TAU
		var lugar := perto.global_position + Vector3(sin(giro), 0, cos(giro)) * randf_range(0.8, 2.2)
		lugar.y = 0.02
		if perto == _quem or not _quem.cabe_em(lugar):
			continue
		_quem.aparecer_em(lugar)
		_quem.virar_ja(perto.global_position)
		break
	if randf() < 0.25:
		var outro: Humano = mundo.itens.filter(func(i: Node3D) -> bool: return i is Humano and i != _quem and i.aparencia.sabe("guarda")).pick_random()
		var la := _quem.global_position + _quem.global_basis.z * 0.8
		if outro.cabe_em(la):
			outro.reviver()
			outro.aparecer_em(la)
			outro.virar_ja(_quem.global_position)
			outro.luta.alternar_guarda()
			_quem.luta.alternar_guarda()
	_agora.clear()
	_antes.clear()
	_rapidez.clear()
	_dura.clear()
	_dormindo = 3


## Uma coisa que o teclado também faz, ao acaso.
func _agir() -> void:
	_fez_ha = 0.0
	if _quem.luta.em_guarda:
		var golpe := randi() % 8
		_fez = ["golpe", "golpe", "soco forte", "chute", "defender", "esquivar", "andar", "sair da guarda"][golpe]
		match golpe:
			0, 1:
				_quem.luta.golpear_em_sequencia()
			2:
				_quem.luta.golpear("soco_forte")
			3:
				_quem.luta.golpear("chute")
			4:
				_quem.luta.defender(not _quem.luta.defendendo)
			5:
				if _quem.pode_interagir():
					_quem.manobra.esquivar()
			6:
				_andar()
			7:
				_quem.luta.alternar_guarda()
		return
	var acao := randi() % 14
	_fez = ["andar", "andar", "andar", "andar", "parar", "pular", "pular", "agachar", "pegar", "usar", "usar", "gesto", "guarda", "encarar"][acao]
	match acao:
		0, 1, 2, 3:
			_andar()
		4:
			_quem.direcao = Vector3.ZERO
		5, 6:
			_quem.pular()
		7:
			_quem.agachar_ou_rolar()
		8:
			_quem.pegar_ou_soltar()
		9, 10:
			_quem.usar()
		11:
			_quem.gesticular(ControleJogador.GESTOS.keys().pick_random())
		12:
			_quem.luta.alternar_guarda()
		13:
			if _quem.encarando():
				_quem.parar_de_encarar()
			else:
				_quem.encarar(_quem.global_position + _quem.global_basis.z * ControleJogador.LONGE)


## Quase sempre para a frente, para dar de cara com as coisas.
func _andar() -> void:
	_quem.direcao = _quem.global_basis.z.rotated(Vector3.UP, 0.0 if randf() < 0.5 else randf_range(-PI, PI))
	_quem.correndo = randf() < 0.5


# ---------- medir

## O esqueleto pode mudar mais de uma vez no mesmo quadro, e só a última pose vai para a tela. Ela é medida quando o quadro seguinte começa.
func _ao_atualizar() -> void:
	if Engine.get_process_frames() != _quadro and not _agora.is_empty():
		_medir(_agora, _corpo_agora)
	_quadro = Engine.get_process_frames()
	_corpo_agora = _quem.global_transform
	_frente = frente_do_quadril(_esqueleto)
	_agora = {}
	for nome in ["Hips", "Neck", "Head", "Hand.L", "Hand.R", "Fingers.L", "Fingers.R", "Forearm.L", "Forearm.R", "Thigh.L", "Thigh.R", "Shin.L", "Shin.R", "Foot.L", "Foot.R", "Toe.L", "Toe.R"]:
		_agora[nome] = _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(nome)).origin


func _medir(agora: Dictionary, corpo: Transform3D) -> void:
	var delta := 1.0 / Engine.physics_ticks_per_second
	_fez_ha += delta
	if _acoes[-1][0] != _quem.animador.acao:
		_acoes.append([_quem.animador.acao, 0.0])
		_acoes = _acoes.slice(-3)
	_acoes[-1][1] += delta
	var livre := not _quem.manobra.preso()
	var preso := _quem.manobra.preso() or _quem.luta.ocupada() or (_quem.tombo.preso() and not _quem.vida.morta())
	_preso_ha = _preso_ha + delta if preso else 0.0
	_ver("travada", "", _preso_ha, delta)
	if _dormindo > 0: # acabou de mudar de lugar
		_dormindo -= 1
	elif not _antes.is_empty():
		_ver("corpo_pula", "", corpo.origin.distance_to(_corpo_antes.origin) / delta, delta)
		for osso: String in _ossos.salto:
			var andou: Vector3 = corpo.affine_inverse() * (agora[osso] as Vector3) - _corpo_antes.affine_inverse() * (_antes[osso] as Vector3)
			# visto pelo corpo e pelo mundo: em quem gira depressa, o pé firme no chão só salta para o corpo. E o soco é rápido por vários quadros seguidos: salto é o que vem de repente
			var rapidez := minf(andou.length(), (agora[osso] as Vector3).distance_to(_antes[osso])) / delta
			_ver("salto", osso, rapidez if rapidez > _t.de_repente * _rapidez.get(osso, 0.0) else 0.0, delta)
			_rapidez[osso] = rapidez
		_ver("pe_escorrega", "", _escorrega(agora, delta) if livre and _quem.is_on_floor() and not _quem.ocupacao.ativa() else 0.0, delta)
	_antes = agora
	_corpo_antes = corpo
	var no_chao := livre and (_quem.is_on_floor() or _quem.tombo.preso()) and not _quem.ocupacao.ativa()
	for osso: String in _ossos.no_chao:
		_ver("no_chao", osso, corpo.origin.y - agora[osso].y if no_chao else 0.0, delta)
	for osso: String in _ossos.no_tronco:
		var perto := Geometry3D.get_closest_point_to_segment(agora[osso], agora.Hips, agora.Neck)
		_ver("no_tronco", osso, _t.raio_do_tronco - perto.distance_to(agora[osso]), delta)
	for osso: String in _ossos.em_objeto:
		var objeto := _dentro(agora[osso])
		_ver("em_objeto", osso, 1.0 if objeto != "" else 0.0, delta, objeto)
	for lado: String in Braco.LADOS:
		_ver("joelho", "Shin" + lado, joelho_ao_contrario(agora["Thigh" + lado], agora["Shin" + lado], agora["Foot" + lado], _frente), delta)
	var junto := 0.0
	for outro: Humano in get_nodes_in_group(Humano.GRUPO):
		if outro != _quem and not outro.vida.morta() and absf(outro.global_position.y - corpo.origin.y) < 1.0:
			var longe := outro.global_position - corpo.origin
			junto = maxf(junto, _t.entre_pessoas - Vector2(longe.x, longe.z).length())
	_ver("em_pessoa", "", junto, delta)


## Dos pés apoiados, o que menos anda: um deles tem de estar parado.
func _escorrega(agora: Dictionary, delta: float) -> float:
	var menor := INF
	for osso: String in ["Toe.L", "Toe.R"]:
		if agora[osso].y - _quem.global_position.y < PE_APOIADO:
			var andou: Vector3 = agora[osso] - _antes[osso]
			menor = minf(menor, Vector2(andou.x, andou.z).length() / delta)
	return 0.0 if menor == INF else menor


## O tipo do objeto em que o ponto está, ou vazio.
func _dentro(ponto: Vector3) -> String:
	var consulta := PhysicsPointQueryParameters3D.new()
	consulta.position = ponto
	consulta.collision_mask = 1
	consulta.exclude = [_quem.get_rid()]
	for achado in _quem.get_world_3d().direct_space_state.intersect_point(consulta):
		if achado.collider is StaticBody3D and mundo.is_ancestor_of(achado.collider):
			return mundo.tipo_de(mundo.item_que_contem(achado.collider))
	return ""


func _ver(tipo: String, osso: String, valor: float, delta: float, com := "") -> void:
	var limite: Dictionary = _limites[tipo]
	var chave := "%s_%s%s" % [tipo, mundo.tipo_de(_quem), "_" + osso.get_slice(".", 0) if osso != "" else ""]
	var lado := chave + osso
	if valor <= limite.passa_de:
		_dura.erase(lado)
		return
	_dura[lado] = _dura.get(lado, 0.0) + delta
	if _dura[lado] < limite.por:
		return
	chave += "_" + (com if com != "" else _quem.animador.acao)
	var achado: Dictionary = _achados.get_or_add(chave, {"tipo": tipo, "pior": 0.0, "vezes": 0})
	achado.vezes += 1
	if valor > achado.pior * 1.2:
		achado.pior = valor
		achado.frase = "%s %s%s: %.2f %s, %.2f s depois de %s. %s" % [osso, limite.diz, " (%s)" % com if com != "" else "", valor, limite.unidade, _fez_ha, _fez, " > ".join(_acoes.map(func(a: Array) -> String: return "%s %.2f" % a))]
		_guardar(chave, achado.frase)


## O mesmo formato da tecla 9.
func _guardar(chave: String, frase: String) -> void:
	var dados := (cena.get_node("Gravador") as Gravador).relato()
	dados.merge({"frase": frase, "hora": relogio.texto(), "camera": Gravador.numeros(camera.global_transform)})
	DirAccess.make_dir_recursive_absolute(_pasta.path_join(chave))
	var arquivo := FileAccess.open(_pasta.path_join(chave).path_join("relato.json"), FileAccess.WRITE)
	arquivo.store_string(JSON.stringify(dados))


func _mostrar() -> void:
	print("MEDIDA %d achados. Refazer um: node testes/rodar.mjs relato ../fotos/%s/NOME" % [_achados.size(), _pasta.get_file()])
	for tipo: String in _limites:
		var chaves := _achados.keys().filter(func(c: String) -> bool: return _achados[c].tipo == tipo)
		chaves.sort_custom(func(a: String, b: String) -> bool: return _achados[a].vezes > _achados[b].vezes)
		print("MEDIDA --- %s: %d" % [_limites[tipo].diz, chaves.size()])
		for chave: String in chaves.slice(0, MOSTRAR):
			print("MEDIDA %5d quadros  %-48s %s" % [_achados[chave].vezes, chave, _achados[chave].frase])


## Soma os quadros de cada tipo e pessoa: um achado muda de nome com o acaso, e a soma, bem menos.
func _comparar(jeito: String, guardar: bool) -> void:
	var somas := {}
	for chave: String in _achados:
		var nome := chave.substr(0, chave.find("npc")) + RegEx.create_from_string("npc\\d+").search(chave).get_string()
		somas[nome] = somas.get(nome, 0) + _achados[chave].vezes
	if guardar:
		print("VIGIA ", JSON.stringify({"jeito": jeito, "somas": somas}))
		return
	if not FileAccess.file_exists(ANTES):
		return
	var antes := Tabela.ler(ANTES)
	if antes.jeito != jeito:
		print("MEDIDA --- sem comparação: o guardado foi com %s, e este, com %s" % [antes.jeito, jeito])
		return
	print("MEDIDA --- o que piorou desde o guardado:")
	for nome: String in somas:
		var era: float = antes.somas.get(nome, 0.0)
		if somas[nome] > era * PIOROU and somas[nome] > era + A_MAIS:
			print("MEDIDA     %-28s de %d para %d quadros" % [nome, era, somas[nome]])
