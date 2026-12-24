extends "res://testes/base.gd"
## O raio-x de um movimento, antes de ele entrar no jogo: velocidade, onde mãos e pés apoiam, quanto o quadril sai do lugar e em que ponto do andar e do correr ele emenda. Como ler: _Docs/movimento_novo.md.
##   node testes/rodar.mjs movimento npc39 pular_cerca rolar     sem nomes, todos os de dados/manobras.json e dados/golpes.json

const AMOSTRAS := 60
## Mais devagar que isto, em m/s, a mão ou o pé está apoiado, se durar pelo menos este tempo, em segundos. Com o corpo andando rápido, vale esta parte da rapidez dele: o gravado também escorrega.
const APOIADO := 0.8
const PARTE_DO_CORPO := 0.35
const POR := 0.08
## A rapidez é medida entre tantas amostras antes e depois: o movimento gravado anda aos soquinhos.
const JANELA := 4
const PONTAS := ["Hand.L", "Hand.R", "Toe.L", "Toe.R"]
const EMENDA_COM := ["parado", "andar", "correr", "guarda"]
## Limites dos avisos: queda da velocidade no meio, em partes da média; metros que o quadril sai do lugar; metros entre a "encosta" da tabela e a mão apoiada; metros, somados, entre as pernas de dois movimentos que emendam bem.
const CAI := 0.3
const QUADRIL := 0.25
const ENCOSTA := 0.15
const EMENDA := 1.1
## De um golpe: o osso que pode encostar, da pele do alvo até o meio dele com a mão no caminho, e quanto o punho pode já ter voltado no acerto, em metros.
const BATEM := ["Fingers.L", "Fingers.R", "Toe.L", "Toe.R"]
const PELE_E_PUNHO := 0.15
const JA_VOLTOU := 0.1

var _quem: Humano
var _esqueleto: Skeleton3D


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"), true)
	Pessoas.npcs.merge(Tabela.ler("res://dados_do_jogo/npcs.json"), true)
	var pedido := OS.get_cmdline_user_args().slice(1)
	_quem = mundo.criar(pedido[0], Transform3D(Basis.IDENTITY, Vector3(-20, 0, 20))) as Humano
	mundo.adicionar(_quem)
	_quem.set_physics_process(false)
	_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	var nomes := Array(pedido.slice(1))
	if nomes.is_empty():
		for tabela: Dictionary in [Manobra.tabela, Luta.golpes]:
			for linha: String in tabela:
				if not tabela[linha].get("movimento", linha) in nomes:
					nomes.append(tabela[linha].get("movimento", linha))
	for nome: String in nomes:
		if conferir_que_sabe(nome):
			_ver(nome)


func conferir_que_sabe(nome: String) -> bool:
	conferir("%s existe" % nome, _quem.aparencia.sabe(nome))
	return _quem.aparencia.sabe(nome)


func _ver(nome: String) -> void:
	var dura := _quem.aparencia.duracao(nome)
	var passo := dura / AMOSTRAS
	var pontos: Dictionary[String, PackedVector3Array] = {"Hips": PackedVector3Array()}
	for osso: String in PONTAS:
		pontos[osso] = PackedVector3Array()
	for i in AMOSTRAS + 1:
		_por(nome, float(i) / AMOSTRAS)
		var leva := _quem.aparencia.caminho(nome, float(i) / AMOSTRAS) if _quem.aparencia.levam.has(nome) else Vector2.ZERO
		for osso in pontos:
			pontos[osso].append(_ponto(osso) + Vector3(0, leva.y, leva.x))
	print("MEDIDA == %s: %.2f s" % [nome, dura])
	_ver_avanco(nome, dura)
	var maos: Array[float] = [] # onde a mão fica apoiada por mais tempo
	var mais_tempo := 0.0
	for osso: String in PONTAS:
		for apoio: Array in _apoios(pontos[osso], passo, maxf(APOIADO, PARTE_DO_CORPO * _rapidez_media(nome, dura))):
			print("MEDIDA    %-6s parado de %.2f a %.2f, em z %.2f y %.2f, e escorrega %.2f m" % ([osso] + apoio))
			if osso.begins_with("Hand") and apoio[3] > 0.5 and apoio[1] - apoio[0] > mais_tempo:
				mais_tempo = apoio[1] - apoio[0]
				maos = [apoio[2]]
	var quadril := 0.0
	if not _quem.aparencia.levam.has(nome):
		for p in pontos.Hips:
			quadril = maxf(quadril, Vector2(p.x - pontos.Hips[0].x, p.z - pontos.Hips[0].z).length())
		if quadril > QUADRIL:
			print("MEDIDA    AVISO: o quadril sai %.2f m do lugar, e o corpo que colide não vai junto: entra em parede e em gente" % quadril)
	for linha: String in Manobra.tabela:
		var dela := _quem.aparencia.no_corpo(Manobra.tabela[linha])
		if dela.get("movimento", linha) == nome and dela.has("encosta") and not maos.is_empty() and absf(dela.encosta - maos[0]) > ENCOSTA:
			print("MEDIDA    AVISO: em manobras.json, %s tem encosta %.2f, e a mão apoia em %.2f" % [linha, dela.encosta, maos[0]])
	_ver_alcance(nome)
	if _quem.arremesso.tabela().movimentos.has(nome):
		_ver_soltura(nome)
	for ponta: float in [0.0, 1.0]:
		_ver_emendas(nome, ponta)


func _ver_avanco(nome: String, dura: float) -> void:
	if not _quem.aparencia.levam.has(nome):
		return
	var rapidez: Array[float] = []
	for i in 8:
		rapidez.append((_quem.aparencia.caminho(nome, (i + 1) / 8.0).x - _quem.aparencia.caminho(nome, i / 8.0).x) / (dura / 8.0))
	var media: float = _quem.aparencia.caminho(nome, 1.0).x / dura
	print("MEDIDA    anda %.2f m, a %.1f m/s; em oito partes: %s" % [_quem.aparencia.caminho(nome, 1.0).x, media, " ".join(rapidez.map(func(r: float) -> String: return "%.1f" % r))])
	if media > 1.0 and rapidez.min() < media * (1.0 - CAI):
		print("MEDIDA    AVISO: a velocidade cai para %.1f m/s no meio de %.1f. Vindo de uma corrida, parece uma freada" % [rapidez.min(), media])


## De cada golpe da tabela que usa este movimento: qual mão ou pé vai mais longe, quando, e onde está no acerto. É daqui que saem "com", "acerta_em" e "distancia".
func _ver_alcance(nome: String) -> void:
	for linha: String in Luta.golpes:
		var golpe := _quem.aparencia.no_corpo(Luta.golpes[linha])
		if golpe.get("movimento", linha) != nome:
			continue
		var longe := {"osso": "", "z": -INF, "em": 0.0}
		for i in AMOSTRAS + 1:
			_por(nome, float(i) / AMOSTRAS)
			for osso: String in ([golpe.com] if golpe.has("com") else BATEM):
				if _ponto(osso).z > longe.z:
					longe = {"osso": osso, "z": _ponto(osso).z, "em": float(i) / AMOSTRAS}
		_por(nome, golpe.acerta_em)
		var no_acerto := _ponto(longe.osso)
		print("MEDIDA    golpe %s: %s chega a %.2f m, em %.2f; no acerto, em %.2f, está a %.2f m, e a %.2f de altura. Distância certa: %.2f; na tabela, %.2f" % [linha, longe.osso, longe.z, longe.em, golpe.acerta_em, no_acerto.z, no_acerto.y, no_acerto.z + PELE_E_PUNHO, golpe.distancia - golpe.get("mais_perto", 0.0)])
		if golpe.has("com") and longe.em < golpe.acerta_em and longe.z - no_acerto.z > JA_VOLTOU:
			print("MEDIDA    AVISO: no acerto, o golpe já voltou %.2f m" % (longe.z - no_acerto.z))


## De um arremesso: quando a mão está mais atrás, quando vai mais rápido para a frente, e onde ela está ali. É daqui que saem "mira_em", "solta_em" e "sai_de".
func _ver_soltura(nome: String) -> void:
	var atras := {"z": INF, "em": 0.0}
	var rapida := {"rapidez": 0.0, "em": 0.0}
	var antes := Vector3.INF
	for i in AMOSTRAS + 1:
		_por(nome, float(i) / AMOSTRAS)
		var mao := _ponto("Hand.R")
		var rapidez := (mao.z - antes.z) * AMOSTRAS / _quem.aparencia.duracao(nome) if antes != Vector3.INF else 0.0
		if mao.z < atras.z:
			atras = {"z": mao.z, "em": float(i) / AMOSTRAS}
		if rapidez > rapida.rapidez:
			rapida = {"rapidez": rapidez, "em": float(i) / AMOSTRAS}
		antes = mao
	var dele: Dictionary = _quem.arremesso.tabela().movimentos[nome]
	_por(nome, dele.solta_em)
	print("MEDIDA    arremesso: a mão está mais atrás em %.2f, e mais rápida, a %.1f m/s, em %.2f. Na tabela, mira em %.2f e solta em %.2f, com a mão em %.2v" % [atras.em, rapida.rapidez, rapida.em, dele.mira_em, dele.solta_em, _ponto("Hand.R")])


func _rapidez_media(nome: String, dura: float) -> float:
	return absf(_quem.aparencia.caminho(nome, 1.0).x) / dura if _quem.aparencia.levam.has(nome) else 0.0


## Cada trecho em que o ponto quase não anda: [de, até, z, y, quanto andou].
func _apoios(pontos: PackedVector3Array, passo: float, limite: float) -> Array[Array]:
	var achados: Array[Array] = []
	var de := -1
	for i in range(1, pontos.size() + 1):
		var antes := maxi(0, i - JANELA)
		var depois := mini(pontos.size() - 1, i + JANELA)
		var parado := i < pontos.size() and pontos[depois].distance_to(pontos[antes]) / ((depois - antes) * passo) < limite
		if parado and de < 0:
			de = i - 1
		elif not parado and de >= 0:
			if (i - 1 - de) * passo >= POR:
				var meio := pontos[(de + i - 1) / 2]
				achados.append([float(de) / AMOSTRAS, float(i - 1) / AMOSTRAS, meio.z, meio.y, pontos[de].distance_to(pontos[i - 1])])
			de = -1
	return achados


## O começo e o fim, contra cada ponto dos movimentos que vêm antes e depois.
func _ver_emendas(nome: String, instante: float) -> void:
	var pernas := _pernas(nome, instante)
	var linha: Array[String] = []
	for outro: String in EMENDA_COM:
		if not _quem.aparencia.sabe(outro):
			continue
		var melhor := [INF, 0.0]
		for i in 25:
			var longe := 0.0
			var dele := _pernas(outro, i / 25.0)
			for k in pernas.size():
				longe += pernas[k].distance_to(dele[k])
			if longe < melhor[0]:
				melhor = [longe, i / 25.0]
		linha.append("%s em %.2f (%.1f%s)" % [outro, melhor[1], melhor[0], "" if melhor[0] < EMENDA else ", longe"])
	print("MEDIDA    %s emenda com: %s" % ["o começo" if instante == 0.0 else "o fim", ", ".join(linha)])


func _pernas(nome: String, instante: float) -> Array[Vector3]:
	_por(nome, instante)
	var pontos: Array[Vector3] = []
	for osso: String in ["Shin.L", "Shin.R", "Foot.L", "Foot.R"]:
		pontos.append(_ponto(osso) - _ponto("Hips"))
	return pontos


func _por(nome: String, instante: float) -> void:
	var animacoes := _quem.aparencia.animacoes
	animacoes.play(_quem.aparencia.animacao(nome), 0.0)
	animacoes.seek(instante * animacoes.current_animation_length * 0.999, true)


## Visto pela pessoa, com +Z para a frente.
func _ponto(osso: String) -> Vector3:
	return _quem.global_transform.affine_inverse() * _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(osso)).origin
