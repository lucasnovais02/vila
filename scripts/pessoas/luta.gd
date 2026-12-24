class_name Luta
extends Node
## Guarda, golpes e defesa. O que cada golpe faz está em dados/golpes.json. O que acontece com quem apanha é do Tombo.
## Serve ao jogador e aos NPCs. Por enquanto, nenhum NPC ataca por conta própria.

const GOLPES := "res://dados/golpes.json"
## As regras e os tempos que não são de um golpe só.
const REGRAS := "res://dados/combate.json"
## Tudo o que pode apanhar: as pessoas e os bonecos de treino. Cada um responde "aceita_golpe" e "apanhar".
const ALVOS := "alvos"
## O que começa a sequência.
const PRIMEIRO := "soco_curto"
const FORTE := "soco_forte"
## Quem golpeia se vira sozinho para a pessoa mais perto, até esta distância, em metros.
const MIRA := 1.6
## Em guarda, não tira os olhos de quem está até esta distância.
const ENCARA := 4.0
## Segundos depois do acerto até a pessoa poder largar o golpe para andar, defender ou esquivar. Golpe pesado tem o seu, em "solta" na tabela.
const SOLTA := 0.08
const ESQUIVA := "esquivar"
## A defesa com o corpo todo, e o que ela faz quando segura um golpe e quando se abre. Quem não as sabe só ergue os antebraços.
const DEFESA := "defender"
const DEFESA_ATINGIDA := "defesa_atingida"
const DEFESA_ABERTA := "defesa_aberta"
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
static var regras: Dictionary = Tabela.ler(REGRAS)

@export var humano: Humano

var em_guarda := false
var defendendo := false

## Quem a pessoa encara. Pode já ter saído do mapa: usar "encarando".
var _encarado: Node3D
var _golpe: Dictionary = {}
## Golpe comum, ou esquiva, pedido quando já ia dar para sair do movimento de agora. Pedido cedo demais não conta: não há fila.
var _seguinte := ""
## Segundos desde o começo do golpe, e desde que ele teve chance de acertar.
var _ha := 0.0
var _voltando_ha := 0.0
## Segundos até acertar e até o golpe acabar.
var _acerta := 0.0
var _acertou := false
## Chegou a pegar em alguém, mesmo que a defesa tenha segurado.
var _pegou := false
## Só em quem tem "golpe_no_alvo": em quem mira, e quanto do caminho do golpe já andou.
var _alvo: Node3D
var _investindo := false
var _andou := Vector3.ZERO
var _falta := 0.0
## O último golpe, e quanto falta para a sequência dele não valer mais.
var _ultimo := ""
var _continua := 0.0
## O próximo golpe sai de dentro deste, sem voltar à guarda.
var _emenda := false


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
			humano.fala.dizer(Textos.de("falas.nao_sei_lutar"))
			return
		if humano.carregador.na_mao() != null and _da_mao("primeiro") == "":
			humano.fala.dizer(Textos.de("falas.nao_lutar_com_isto"))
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
		_encarado = null
		humano.animador.mudar_postura("")
		humano.carregador.acertar()


## Em guarda com os movimentos de quem tem arma: ver "trocas", em dados/pegadas.json.
func armada() -> bool:
	return em_guarda and humano.aparencia.trocada("guarda") != "guarda"


## Quem a pessoa encara: continua no mesmo enquanto ele estiver por perto, mesmo caído, se vai levantar. Sem ele, o mais perto, ou null.
func encarando() -> Node3D:
	if em_guarda and not _ao_alcance(_encarado, ENCARA) and not _caiu_por_perto(_encarado):
		_encarado = _na_frente(ENCARA, -1.0)
	return _encarado


## Em quem vai um golpe dado agora: em quem está para onde a pessoa quer ir, em quem ela já encara, ou em quem dá para alcançar.
func alvo() -> Node3D:
	if not em_guarda:
		return null
	var apontado := _para_onde_aponta()
	if apontado != null:
		return apontado
	var encarado := encarando()
	var perto: Node3D = null if _ao_alcance(encarado, MIRA) else _na_frente(MIRA, -1.0)
	if perto == null and _caiu_por_perto(encarado): # não se bate em quem está no chão
		return _na_frente(ENCARA, -1.0)
	return perto if perto != null else encarado


## Toques seguidos viram uma sequência: cada golpe diz, na tabela, qual vem depois.
func golpear_em_sequencia() -> void:
	var primeiro := _da_mao("primeiro") if humano.carregador.na_mao() != null else PRIMEIRO
	var seguindo := golpeando() or _continua > 0.0
	golpear(humano.aparencia.no_corpo(golpes[_ultimo]).get("depois", primeiro) if seguindo else primeiro)


## Quem segura o botão já começou o soco comum ao apertar. "segurado_ha" diz há quanto tempo: se foi este toque que o começou, o forte toma o lugar dele.
func golpear_forte(segurado_ha := 0.0) -> void:
	var forte := _da_mao("forte") if humano.carregador.na_mao() != null else FORTE
	if golpeando() and _acerta > 0.0 and _ha <= segurado_ha and _ultimo != forte:
		_acabar()
		humano.frear()
	golpear(forte)


## O golpe do que está na mão, ou vazio se ela não serve para lutar.
func _da_mao(qual: String) -> String:
	return humano.carregador.na_mao().dados().get("golpes", {}).get(qual, "")


## Um golpe por clique. No meio de outro, só o comum emenda no comum, e só se pedido na hora certa. O forte espera o corpo ficar livre, com um clique novo.
func golpear(nome: String) -> void:
	if not em_guarda or humano.tombo.preso() or not humano.is_on_floor():
		return
	if golpeando() or humano.manobra.preso() and not humano.manobra.pode_sair():
		if not golpes[nome].get("forte", false) and not (golpeando() and _forte()):
			_pedir(nome, _falta_para_emendar() if golpeando() else humano.manobra.falta_para_sair())
		return
	humano.manobra.cancelar()
	defender(false)
	_alvo = alvo()
	var emendando: bool = _emenda and _golpe.get("depois", "") == nome
	_emenda = false
	_golpe = humano.aparencia.no_corpo(golpes[nome])
	if _alvo != null:
		_encarado = _alvo
		humano.olhar_para(_alvo.global_position)
		if _ao_alcance(_alvo, MIRA):
			_acertar_a_distancia(_alvo, _golpe.distancia - (_golpe.get("mais_perto", 0.0) if humano.golpe_no_alvo else 0.0))
	_ultimo = nome
	# emendado no de antes, começa onde a arma já está: o golpe de antes a deixou lá
	var desde: float = _golpe.get("emenda_em", 0.0) if emendando else 0.0
	var dura := humano.animador.fazer(_golpe.get("movimento", nome), _golpe.ritmo, false, desde)
	_falta = dura * (1.0 - desde)
	_acerta = dura * (_golpe.acerta_em - desde)
	_ha = 0.0
	_voltando_ha = 0.0
	_acertou = false
	_pegou = false
	_andou = Vector3.ZERO
	_investindo = humano.golpe_no_alvo and humano.aparencia.investir(_golpe.get("com", ""))
	set_physics_process(true)
	humano.carregador.acertar()


## Uma esquiva curta, para onde a pessoa quer ir. No meio de um golpe ou de um tombo, sai assim que der.
func esquivar() -> void:
	if not _pode_se_defender():
		_pedir(ESQUIVA, humano.tombo.falta_para_sair() if humano.tombo.preso() else _falta_para_emendar() + _golpe.get("solta", SOLTA))
		return
	humano.tombo.cancelar()
	interromper()
	if humano.pode_interagir():
		humano.manobra.esquivar(humano.direcao if regras.esquiva_para_os_lados else Vector3.ZERO)


## O Tombo e a Manobra chamam enquanto a pessoa já pode sair deles.
func atender() -> void:
	var pedido := _seguinte
	_seguinte = ""
	if pedido == ESQUIVA:
		esquivar()
	elif pedido != "":
		golpear(pedido)


## "falta" é em quantos segundos dá para atender. Só guarda o que foi pedido na janela do fim.
func _pedir(nome: String, falta: float) -> void:
	if falta <= (_golpe.get("janela", regras.janela) if golpeando() else regras.janela):
		_seguinte = nome


## Segundos até o próximo golpe da sequência poder sair. Antes do acerto, conta com o hitstop.
func _falta_para_emendar() -> float:
	return _acerta + _golpe.get("parada", PARADA) if _acerta > 0.0 else _custo_do_erro() - _voltando_ha


func _forte() -> bool:
	return _golpe.get("forte", false)


## Já teve chance de acertar, e o braço só está voltando.
func _pode_largar() -> bool:
	return _acerta <= 0.0 and _voltando_ha >= _golpe.get("solta", SOLTA) + _custo_do_erro()


## Antes do acerto, dá para desistir do golpe comum. O forte não tem volta.
func _pode_cortar() -> bool:
	return regras.defesa_corta_o_soco and _acerta > 0.0 and not _forte()


## Quem não acerta ninguém demora mais a se livrar do golpe, e a emendar o próximo.
func _custo_do_erro() -> float:
	return 0.0 if _pegou else regras.erro


## No meio de um golpe ou de um tombo, nem sempre dá.
func _pode_se_defender() -> bool:
	if humano.tombo.preso():
		return humano.tombo.pode_sair()
	return not golpeando() or _pode_largar() or _pode_cortar()


## Quem quer se defender no meio de um golpe chama de novo a cada instante, com "insistindo": ergue os braços assim que der, sem cortar o golpe.
func defender(sim: bool, insistindo := false) -> void:
	if sim == defendendo or sim and (not em_guarda or humano.manobra.preso() and not humano.manobra.pode_sair()):
		return
	if sim:
		if not insistindo:
			_seguinte = "" # defender é o pedido mais novo
		if not _pode_se_defender() or insistindo and golpeando() and not _pode_largar():
			return
		humano.tombo.cancelar()
		humano.manobra.cancelar()
		if golpeando():
			_acabar()
	defendendo = sim
	if humano.aparencia.sabe(DEFESA):
		humano.animador.mudar_postura(DEFESA if sim else "guarda")
		if armada():
			humano.carregador.acertar()
	# os antebraços na frente do rosto. O corpo continua na guarda
	elif sim:
		humano.aparencia.posar_maos("bloquear")
	else:
		humano.aparencia.largar_pose()


## Chamada por quem acertou. A defesa só serve contra quem está na frente.
func apanhar(de: Humano, golpe: Dictionary) -> void:
	if humano.tombo.no_chao() or _intocavel():
		return
	var para_longe := -_ate(de).normalized()
	var parada := _receber(golpe, para_longe, humano.global_position - para_longe * 0.2 + Vector3.UP * ALTURA_DO_IMPACTO)
	if humano.tombo.no_chao():
		humano.atencao.lembrar(de)
		de.atencao.lembrar(humano)
	de.luta.parar(parada)
	de.animador.travar(parada)


## O mesmo, para o que chega voando: a direção é a do objeto, e quem jogou, longe dali, não para. Devolve se a defesa segurou.
func ser_atingido(para_longe: Vector3, golpe: Dictionary, onde: Vector3) -> bool:
	if _intocavel():
		return false
	var segurou := _segura(para_longe)
	_receber(golpe, para_longe, onde)
	return segurou


## Quem começa a esquivar, rola ou escala, e quem acabou de levantar.
func _intocavel() -> bool:
	return humano.manobra.imune() or humano.tombo.com_folga()


func _segura(para_longe: Vector3) -> bool:
	return defendendo and -para_longe.dot(humano.global_basis.z) >= NA_FRENTE


## Devolve quantos segundos os dois param. O golpe forte não fere quem se defende, mas abre a guarda.
func _receber(golpe: Dictionary, para_longe: Vector3, onde: Vector3) -> float:
	var segurou := _segura(para_longe)
	var abriu: bool = segurou and golpe.get("forte", false) and regras.forte_abre_a_guarda
	Impacto.mostrar(humano.get_parent(), onde, para_longe, Impacto.DEFENDEU if segurou else Impacto.FERIU)
	if abriu:
		humano.tombo.balancar(DEFESA_ABERTA if humano.aparencia.sabe(DEFESA_ABERTA) else "levar_golpe", regras.guarda_aberta)
	elif segurou and humano.aparencia.sabe(DEFESA_ATINGIDA):
		humano.animador.comecar_passagem(DEFESA_ATINGIDA)
	elif not segurou:
		_ferir(golpe, para_longe, para_longe.dot(humano.global_basis.z) > 0.0)
	var parada: float = PARADA_NA_DEFESA if segurou and not abriu else golpe.get("parada", PARADA)
	humano.tombo.parar(parada)
	humano.animador.travar(parada, true)
	humano.velocity += para_longe * golpe.empurra
	return parada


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
		humano.tombo.balancar(golpe.reacao, golpe.get("balanco", regras.balanco))


## O golpe pegou em alguém. Os relógios esperam o hitstop, para o golpe não acabar antes do movimento, nem o próximo sair no meio dele.
func parar(segundos: float) -> void:
	_pegou = true
	_falta += segundos
	_voltando_ha -= segundos


## O golpe para no meio e a defesa cai. A guarda continua.
func interromper() -> void:
	_seguinte = ""
	defender(false)
	if ocupada():
		_acabar()


func _physics_process(delta: float) -> void:
	_falta -= delta
	_ha += delta
	if _acerta <= 0.0:
		_voltando_ha += delta
	else:
		_acerta -= delta
	if _investindo:
		_investir()
	if _acerta <= 0.0 and not _acertou:
		_acertou = true
		var quem := _alvo if _ao_alcance(_alvo, _golpe.alcance) and _de_frente(_alvo, NA_FRENTE) else _na_frente(_golpe.alcance, NA_FRENTE)
		if quem != null:
			quem.call("apanhar", humano, _golpe)
	if _seguinte == ESQUIVA:
		if _pode_largar():
			esquivar()
	elif _falta <= 0.0 or _seguinte != "" and _acerta <= 0.0 and _voltando_ha >= _custo_do_erro() or humano.direcao != Vector3.ZERO and _pode_largar():
		var seguinte := _seguinte
		_acabar()
		if seguinte != "":
			_emenda = true
			golpear(seguinte)


func _acabar() -> void:
	humano.aparencia.acabar_a_investida()
	_investindo = false
	_acerta = 0.0
	_seguinte = ""
	_continua = TEMPO_DA_SEQUENCIA if _acertou else 0.0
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
func _acertar_a_distancia(quem: Node3D, distancia: float) -> void:
	var falta := _ate(quem).length() - distancia
	humano.velocity += _ate(quem).normalized() * signf(falta) * sqrt(2.0 * humano.aceleracao * absf(falta))


## De quem está no rumo pedido, o melhor: o ângulo pesa mais que a distância. Sem rumo, ou sem ninguém ali, null.
func _para_onde_aponta() -> Node3D:
	var escolhido: Node3D = null
	var menor := INF
	for outro: Node3D in get_tree().get_nodes_in_group(ALVOS) if humano.direcao != Vector3.ZERO else []:
		if not _ao_alcance(outro, MIRA):
			continue
		var angulo := rad_to_deg(humano.direcao.angle_to(_ate(outro)))
		var nota: float = (angulo + regras.mira.folga) * _ate(outro).length()
		if angulo < regras.mira.cone and nota < menor:
			menor = nota
			escolhido = outro
	return escolhido


## O alvo mais perto, entre os que estão de pé.
func _na_frente(alcance: float, quanto: float) -> Node3D:
	var escolhido: Node3D = null
	var menor := alcance
	for outro: Node3D in get_tree().get_nodes_in_group(ALVOS):
		if _ao_alcance(outro, menor) and _de_frente(outro, quanto):
			menor = _ate(outro).length()
			escolhido = outro
	return escolhido


## Está de pé, no mesmo andar e a menos que isto. Aceita quem já saiu do mapa.
func _ao_alcance(quem: Variant, metros: float) -> bool:
	return is_instance_valid(quem) and quem != humano and quem.is_inside_tree() and quem.call("aceita_golpe") \
			and absf(quem.global_position.y - humano.global_position.y) <= DIFERENCA_DE_ALTURA and _ate(quem).length() < metros



## Está no chão, mas vivo, e daqui a pouco levanta.
func _caiu_por_perto(quem: Variant) -> bool:
	return is_instance_valid(quem) and quem is Humano and quem.is_inside_tree() and quem.tombo.no_chao() and not quem.vida.morta() and _ate(quem).length() < ENCARA


func _de_frente(outro: Node3D, quanto: float) -> bool:
	return _ate(outro).normalized().dot(humano.global_basis.z) >= quanto


func _ate(outro: Node3D) -> Vector3:
	return (outro.global_position - humano.global_position).slide(Vector3.UP)
