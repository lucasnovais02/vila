class_name Luta
extends Node
## Guarda, golpes e defesa. O que cada golpe faz está em dados/golpes.json. O que acontece com quem apanha é do Tombo.
## Serve ao jogador e aos NPCs. Por enquanto, nenhum NPC ataca por conta própria.

const GOLPES := "res://dados/golpes.json"
## Tudo o que pode apanhar: as pessoas e os bonecos de treino. Cada um responde "aceita_golpe" e "apanhar".
const ALVOS := "alvos"
## O que começa a sequência.
const PRIMEIRO := "soco_curto"
const FORTE := "soco_forte"
## Quem golpeia se vira sozinho para a pessoa mais perto, até esta distância, em metros.
const MIRA := 1.6
## Em guarda, não tira os olhos de quem está até esta distância.
const ENCARA := 4.0
## Pedido no meio de um golpe, espera por ele no máximo este tempo, em segundos. O pedido mais novo apaga o anterior.
const VALIDADE_DO_PEDIDO := 0.45
## Segundos depois do acerto até a pessoa poder largar o golpe para andar, defender ou esquivar. Golpe pesado tem o seu, em "solta" na tabela.
const SOLTA := 0.08
const ESQUIVA := "esquivar"
## Segundos depois de um golpe em que o próximo toque continua a sequência.
const TEMPO_DA_SEQUENCIA := 0.5
## Hitstop: os dois param um instante quando o golpe acerta, e quem apanha treme. Sem ele, o golpe parece passar pelo ar.
## Em segundos. Cada golpe pode ter o seu, em "parada" na tabela. A defesa para menos.
const PARADA := 0.08
const PARADA_NA_DEFESA := 0.05
const ALTURA_DO_IMPACTO := 1.25
## Quanto o alvo pode estar fora da frente. 1 é bem na frente, e 0 é ao lado.
const NA_FRENTE := 0.4
## Um golpe não acerta quem está em outro andar.
const DIFERENCA_DE_ALTURA := 1.0

static var golpes: Dictionary = Tabela.ler(GOLPES)

@export var humano: Humano

var em_guarda := false
var defendendo := false

var _golpe: Dictionary = {}
## Golpe, ou esquiva, pedido no meio de um golpe, e há quanto tempo. Sai assim que o primeiro tiver chance de acertar, sem esperar o braço voltar.
var _seguinte := ""
var _pedido_ha := 0.0
## Segundos desde o começo do golpe, e desde que ele teve chance de acertar.
var _ha := 0.0
var _voltando_ha := 0.0
## Segundos até acertar e até o golpe acabar.
var _acerta := 0.0
var _acertou := false
## Só em quem tem "golpe_no_alvo": em quem mira, e quanto do caminho do golpe já andou.
var _alvo: Node3D
var _investindo := false
var _andou := Vector3.ZERO
var _falta := 0.0
## O último golpe, e quanto falta para a sequência dele não valer mais.
var _ultimo := ""
var _continua := 0.0


func _ready() -> void:
	set_physics_process(false)
	set_process(false)


## Só ligado enquanto a sequência pode continuar.
func _process(delta: float) -> void:
	_continua -= delta
	set_process(_continua > 0.0)


## No meio de um golpe ou com a defesa erguida, a pessoa não anda.
func ocupada() -> bool:
	return golpeando() or defendendo


func golpeando() -> bool:
	return is_physics_processing()


func alternar_guarda() -> void:
	if em_guarda:
		sair_da_guarda()
	elif humano.pode_interagir() and not humano.carregador.esta_carregando():
		if not humano.aparencia.sabe("guarda"):
			humano.fala.dizer("Não sei lutar.")
			return
		if humano.carregador.na_mao() != null and _da_mao("primeiro") == "":
			humano.fala.dizer("Não dá para lutar com isto na mão.")
			return
		humano.carregador.soltar_mao()
		humano.em_pe()
		em_guarda = true
		humano.animador.mudar_postura("guarda")
		humano.carregador.acertar()


func sair_da_guarda() -> void:
	if em_guarda:
		interromper()
		em_guarda = false
		humano.animador.mudar_postura("")
		humano.carregador.acertar()


## Quem a pessoa encara: o alvo mais perto que esteja de pé, ou null.
func encarando() -> Node3D:
	return _na_frente(ENCARA, -1.0) if em_guarda else null


## Toques seguidos viram uma sequência: cada golpe diz, na tabela, qual vem depois.
func golpear_em_sequencia() -> void:
	var primeiro := _da_mao("primeiro") if humano.carregador.na_mao() != null else PRIMEIRO
	var seguindo := ocupada() or _continua > 0.0
	golpear(golpes[_ultimo].get("depois", primeiro) if seguindo else primeiro)


## Quem segura o botão já começou o soco comum ao apertar. "segurado_ha" diz há quanto tempo: se foi este toque que o começou, o forte toma o lugar dele.
func golpear_forte(segurado_ha := 0.0) -> void:
	if golpeando() and _acerta > 0.0 and _ha <= segurado_ha:
		_acabar()
		humano.frear()
	golpear(_da_mao("forte") if humano.carregador.na_mao() != null else FORTE)


## O golpe do que está na mão, ou vazio se ela não serve para lutar.
func _da_mao(qual: String) -> String:
	return humano.carregador.na_mao().dados().get("golpes", {}).get(qual, "")


func golpear(nome: String) -> void:
	if not em_guarda or humano.tombo.preso() or humano.manobra.preso() or not humano.is_on_floor():
		return
	if golpeando():
		_pedir(nome)
		return
	defender(false)
	var alvo := _na_frente(MIRA, -1.0)
	if alvo != null:
		humano.olhar_para(alvo.global_position)
		_acertar_a_distancia(alvo, golpes[nome].distancia - (golpes[nome].get("mais_perto", 0.0) if humano.golpe_no_alvo else 0.0))
	_golpe = golpes[nome]
	_ultimo = nome
	_falta = humano.animador.fazer(_golpe.get("movimento", nome), _golpe.ritmo)
	_acerta = _falta * _golpe.acerta_em
	_ha = 0.0
	_voltando_ha = 0.0
	_alvo = alvo
	_acertou = false
	_andou = Vector3.ZERO
	_investindo = humano.golpe_no_alvo and humano.aparencia.investir(_golpe.get("com", ""))
	set_physics_process(true)
	humano.carregador.acertar()


## Uma esquiva curta. No meio de um golpe, sai logo depois do acerto.
func esquivar() -> void:
	if golpeando() and not _pode_largar():
		_pedir(ESQUIVA)
		return
	interromper()
	if humano.pode_interagir():
		humano.manobra.esquivar()


func _pedir(nome: String) -> void:
	_seguinte = nome
	_pedido_ha = 0.0


## Já teve chance de acertar, e o braço só está voltando.
func _pode_largar() -> bool:
	return _acerta <= 0.0 and _voltando_ha >= _golpe.get("solta", SOLTA)


## Quem quer se defender no meio de um golpe chama de novo a cada instante: ergue os braços assim que der.
func defender(sim: bool) -> void:
	if sim == defendendo or sim and (not em_guarda or humano.tombo.preso() or humano.manobra.preso()):
		return
	if sim and golpeando():
		_seguinte = "" # defender é o pedido mais novo
		if not _pode_largar():
			return
		_acabar()
	defendendo = sim
	# os antebraços na frente do rosto. O corpo continua na guarda
	if sim:
		humano.aparencia.posar_maos("bloquear")
	else:
		humano.aparencia.largar_pose()


## Chamada por quem acertou. A defesa só serve contra quem está na frente.
func apanhar(de: Humano, golpe: Dictionary) -> void:
	if humano.tombo.no_chao() or humano.manobra.preso(): # quem esquiva, rola ou escala não é acertado
		return
	var para_longe := -_ate(de).normalized()
	var segurou := defendendo and _de_frente(de, NA_FRENTE)
	Impacto.mostrar(humano.get_parent(), humano.global_position - para_longe * 0.2 + Vector3.UP * ALTURA_DO_IMPACTO, para_longe,
			Impacto.DEFENDEU if segurou else Impacto.FERIU)
	if not segurou:
		_ferir(golpe, para_longe, not _de_frente(de, 0.0))
	var parada: float = PARADA_NA_DEFESA if segurou else golpe.get("parada", PARADA)
	de.luta.parar(parada)
	humano.tombo.parar(parada)
	de.animador.travar(parada)
	humano.animador.travar(parada, true)
	humano.velocity += para_longe * golpe.empurra


## Quem cai, cai para longe de quem bateu: de costas, ou de bruços se foi pelas costas.
func _ferir(golpe: Dictionary, para_longe: Vector3, pelas_costas: bool) -> void:
	humano.vida.atual -= golpe.dano
	var cai: bool = golpe.get("derruba", false) or humano.vida.morta()
	if cai:
		humano.olhar_para(humano.global_position + para_longe * (1.0 if pelas_costas else -1.0))
	if humano.vida.morta():
		humano.morrer(pelas_costas)
	elif cai:
		humano.tombo.derrubar(pelas_costas)
	else:
		humano.tombo.balancar(golpe.reacao)


## Os relógios esperam o hitstop, para o golpe não acabar antes do movimento.
func parar(segundos: float) -> void:
	_falta += segundos
	_voltando_ha -= segundos


## O golpe para no meio e a defesa cai. A guarda continua.
func interromper() -> void:
	defender(false)
	if ocupada():
		_acabar()


func _physics_process(delta: float) -> void:
	_falta -= delta
	_ha += delta
	_pedido_ha += delta
	if _pedido_ha > VALIDADE_DO_PEDIDO:
		_seguinte = ""
	if _acerta <= 0.0:
		_voltando_ha += delta
	else:
		_acerta -= delta
	if _investindo:
		_investir()
	if _acerta <= 0.0 and not _acertou:
		_acertou = true
		var alvo := _na_frente(_golpe.alcance, NA_FRENTE)
		if alvo != null:
			alvo.call("apanhar", humano, _golpe)
	if _seguinte == ESQUIVA:
		if _pode_largar():
			esquivar()
	elif _falta <= 0.0 or _seguinte != "" and _acerta <= 0.0 or humano.direcao != Vector3.ZERO and _pode_largar():
		var seguinte := _seguinte
		_acabar()
		if seguinte != "":
			golpear(seguinte)


func _acabar() -> void:
	humano.aparencia.acabar_a_investida()
	_investindo = false
	_acerta = 0.0
	_seguinte = ""
	_continua = TEMPO_DA_SEQUENCIA
	set_process(true)
	set_physics_process(false)
	humano.animador.terminar()
	humano.carregador.acertar()


## O corpo anda o que o quadril anda no movimento, e para em quem estiver na frente. O punho vai à pele do alvo, no lugar que a tabela diz.
func _investir() -> void:
	var instante := humano.animador.instante()
	var ate := humano.aparencia.avanco_do_golpe(_ultimo if not _golpe.has("movimento") else _golpe.movimento, instante) * minf(instante / (AnimadorHumano.MISTURA_DO_CORPO_TODO * _golpe.ritmo), 1.0)
	humano.move_and_collide(ate - _andou)
	_andou = ate
	var investida := humano.aparencia.investida()
	investida.contar(_acerta if _acerta > 0.0 else -_voltando_ha)
	# longe demais, ou sem alvo, o golpe é só o movimento
	if _acerta > 0.0 and is_instance_valid(_alvo) and _golpe.has("mira") and _ate(_alvo).length() < _golpe.alcance:
		investida.mirar(_alvo.call("mira", "peito"), _alvo.call("mira", "cabeca"), _golpe.mira, _ate(_alvo).normalized())


## Um passo para a frente ou para trás: cada golpe tem a sua distância. É só o impulso, e a freada de sempre para no lugar certo.
func _acertar_a_distancia(alvo: Node3D, distancia: float) -> void:
	var falta := _ate(alvo).length() - distancia
	humano.velocity += _ate(alvo).normalized() * signf(falta) * sqrt(2.0 * humano.aceleracao * absf(falta))


## O alvo mais perto, entre os que estão de pé.
func _na_frente(alcance: float, quanto: float) -> Node3D:
	var escolhido: Node3D = null
	var menor := alcance
	for outro: Node3D in get_tree().get_nodes_in_group(ALVOS):
		if outro == humano or not outro.call("aceita_golpe") or absf(outro.global_position.y - humano.global_position.y) > DIFERENCA_DE_ALTURA:
			continue
		var longe := _ate(outro).length()
		if longe < menor and _de_frente(outro, quanto):
			menor = longe
			escolhido = outro
	return escolhido


func _de_frente(outro: Node3D, quanto: float) -> bool:
	return _ate(outro).normalized().dot(humano.global_basis.z) >= quanto


func _ate(outro: Node3D) -> Vector3:
	return (outro.global_position - humano.global_position).slide(Vector3.UP)
