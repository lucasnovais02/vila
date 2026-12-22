class_name Luta
extends Node
## Guarda, golpes e defesa. O que cada golpe faz está em dados/golpes.json. O que acontece com quem apanha é do Tombo.
## Serve ao jogador e aos NPCs. Por enquanto, nenhum NPC ataca por conta própria.

const GOLPES := "res://dados/golpes.json"
## O que começa a sequência.
const PRIMEIRO := "soco_curto"
const FORTE := "soco_forte"
## Quem golpeia se vira sozinho para a pessoa mais perto, até esta distância, em metros.
const MIRA := 1.6
## Em guarda, não tira os olhos de quem está até esta distância.
const ENCARA := 4.0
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
## Golpe pedido no meio de outro. Sai assim que o primeiro tiver chance de acertar, sem esperar o braço voltar.
var _seguinte := ""
## Segundos até acertar e até o golpe acabar.
var _acerta := 0.0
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


## Quem a pessoa encara: a mais perto que esteja de pé, ou null.
func encarando() -> Humano:
	return _na_frente(ENCARA, -1.0) if em_guarda else null


## Toques seguidos viram uma sequência: cada golpe diz, na tabela, qual vem depois.
func golpear_em_sequencia() -> void:
	var primeiro := _da_mao("primeiro") if humano.carregador.na_mao() != null else PRIMEIRO
	var seguindo := ocupada() or _continua > 0.0
	golpear(golpes[_ultimo].get("depois", primeiro) if seguindo else primeiro)


func golpear_forte() -> void:
	golpear(_da_mao("forte") if humano.carregador.na_mao() != null else FORTE)


## O golpe do que está na mão, ou vazio se ela não serve para lutar.
func _da_mao(qual: String) -> String:
	return humano.carregador.na_mao().dados().get("golpes", {}).get(qual, "")


func golpear(nome: String) -> void:
	if not em_guarda or defendendo or humano.tombo.preso() or humano.manobra.preso() or not humano.is_on_floor():
		return
	if ocupada():
		_seguinte = nome
		return
	var alvo := _na_frente(MIRA, -1.0)
	if alvo != null:
		humano.olhar_para(alvo.global_position)
		_acertar_a_distancia(alvo, golpes[nome].distancia)
	_golpe = golpes[nome]
	_ultimo = nome
	_falta = humano.animador.fazer(_golpe.get("movimento", nome), _golpe.ritmo)
	_acerta = _falta * _golpe.acerta_em
	set_physics_process(true)
	humano.carregador.acertar()


func defender(sim: bool) -> void:
	if sim == defendendo or sim and (not em_guarda or ocupada() or humano.tombo.preso()):
		return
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


## O golpe para no meio e a defesa cai. A guarda continua.
func interromper() -> void:
	defender(false)
	if ocupada():
		_acabar()


func _physics_process(delta: float) -> void:
	_falta -= delta
	if _acerta > 0.0:
		_acerta -= delta
		if _acerta <= 0.0:
			var alvo := _na_frente(_golpe.alcance, NA_FRENTE)
			if alvo != null:
				alvo.luta.apanhar(humano, _golpe)
	if _falta <= 0.0 or _seguinte != "" and _acerta <= 0.0:
		var seguinte := _seguinte
		_acabar()
		if seguinte != "":
			golpear(seguinte)


func _acabar() -> void:
	_acerta = 0.0
	_seguinte = ""
	_continua = TEMPO_DA_SEQUENCIA
	set_process(true)
	set_physics_process(false)
	humano.animador.terminar()
	humano.carregador.acertar()


## Um passo para a frente ou para trás: cada golpe tem a sua distância. É só o impulso, e a freada de sempre para no lugar certo.
func _acertar_a_distancia(alvo: Humano, distancia: float) -> void:
	var falta := _ate(alvo).length() - distancia
	humano.velocity += _ate(alvo).normalized() * signf(falta) * sqrt(2.0 * humano.aceleracao * absf(falta))


## A pessoa mais perto, entre as que estão de pé.
func _na_frente(alcance: float, quanto: float) -> Humano:
	var escolhido: Humano = null
	var menor := alcance
	for outro: Humano in get_tree().get_nodes_in_group(Humano.GRUPO):
		if outro == humano or outro.tombo.no_chao() or absf(outro.global_position.y - humano.global_position.y) > DIFERENCA_DE_ALTURA:
			continue
		var longe := _ate(outro).length()
		if longe < menor and _de_frente(outro, quanto):
			menor = longe
			escolhido = outro
	return escolhido


func _de_frente(outro: Humano, quanto: float) -> bool:
	return _ate(outro).normalized().dot(humano.global_basis.z) >= quanto


func _ate(outro: Humano) -> Vector3:
	return (outro.global_position - humano.global_position).slide(Vector3.UP)
