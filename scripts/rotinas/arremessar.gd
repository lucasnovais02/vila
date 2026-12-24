extends Rotina
## Joga o que tem nas mãos em um lugar com nome, em uma pessoa ou em um boneco de treino.
## Vai até onde a força alcança, mira, e só joga se a curva chega lá e não há ninguém no caminho. Os números estão em dados/arremesso.json, em "a_pedido".

## Em volta do alvo, os lugares de onde pode jogar.
const LADOS := 12
## Altura do raio que procura um lugar com a frente livre, em metros: passa por cima de cerca e de caixa.
const ALTURA_DO_BRACO := 1.3
const PERTO := 0.2
const FALHAS := 3

## Lugar, Humano ou Boneco.
var alvo: Node3D

var _jogou := false
## O que saiu das mãos.
var _item: Carregavel
## Decisões seguidas mirando.
var _miras := 0
## De onde já viu que não dá.
var _tentados: Array[Vector3] = []
var _falhas := 0
var _alvo_estava := Vector3.ZERO
var _motivo := Textos.de("falas.nao_jogo_daqui")


func decidir(cabeca: Cabeca) -> void:
	var quem := cabeca.humano
	if _jogou and is_instance_valid(_item) and quem.carregador.item == _item and not quem.arremesso.preso():
		_jogou = false # levou um golpe no meio, e o objeto não saiu
	if _jogou:
		if not quem.arremesso.preso() and not (is_instance_valid(_item) and _item.voando()):
			cabeca.concluir()
	elif quem.carregador.item == null:
		cabeca.desistir(Textos.de("falas.nada_na_mao"))
	elif not _alvo_sumiu(cabeca):
		if quem.arremesso.mirando():
			_mirar(quem)
		else:
			_procurar_lugar(cabeca)


func _alvo_sumiu(cabeca: Cabeca) -> bool:
	if is_instance_valid(alvo) and alvo is Humano:
		return _desiste_da_pessoa(cabeca, alvo)
	if is_instance_valid(alvo) and alvo.is_inside_tree():
		return false
	cabeca.desistir(Textos.de("falas.sem_onde_jogar"))
	return true


## Já está em um lugar bom, e começa a mirar, ou vai até um.
func _procurar_lugar(cabeca: Cabeca) -> void:
	var quem := cabeca.humano
	var de_onde: Variant = _de_onde(cabeca)
	if de_onde == null:
		return # espera um pouco: quem está no caminho pode sair
	_alvo_estava = alvo.global_position
	if de_onde != quem.global_position:
		cabeca.ir_ate(de_onde, PERTO)
	elif quem.ocupacao.chegou():
		quem.ocupacao.deixar() # só dá para jogar de pé
	else:
		quem.olhar_para(alvo.global_position)
		quem.arremesso.mirar()
		_miras = 0


func _mirar(quem: Humano) -> void:
	var ate := (alvo.global_position - quem.global_position).slide(Vector3.UP)
	quem.arremesso.apontar(ate, ate.length() - (0.0 if alvo.is_in_group(Luta.ALVOS) else _numeros(quem).rola))
	_miras += 1
	if _miras < _numeros(quem).miras or absf(quem.passo.curva_que_falta()) > 0.01:
		return
	var por_que := _por_que_nao(quem, quem.arremesso.trajetoria())
	if por_que == "":
		_item = quem.carregador.item
		_jogou = true
		quem.arremesso.jogar()
	else:
		_motivo = por_que
		_tentados.append(quem.global_position)
		quem.arremesso.desistir()


## Daqui mesmo, se der, ou o lugar mais perto em volta do alvo. Null se nenhum serve agora.
func _de_onde(cabeca: Cabeca) -> Variant:
	var numeros := _numeros(cabeca.humano)
	var aqui := cabeca.humano.global_position
	var centro := alvo.global_position
	var longe := minf(numeros.de_longe, cabeca.humano.arremesso.alcance(cabeca.humano.carregador.item))
	var perto := minf(numeros.de_perto, longe / 2.0)
	var ate := Pernas.distancia_entre(aqui, centro)
	var pontos: Array[Vector3] = []
	if ate >= perto and ate <= longe:
		pontos.append(aqui)
	var rumo := (aqui - centro).slide(Vector3.UP).normalized() if ate > 0.1 else -cabeca.humano.global_basis.z
	for i in LADOS: # do lado em que está para os outros, um de cada lado
		var volta := ceili(i / 2.0) * (1 if i % 2 == 1 else -1)
		pontos.append(centro + rumo.rotated(Vector3.UP, TAU * volta / LADOS) * lerpf(perto, longe, 0.7))
	var motivos: Array[String] = []
	for ponto in pontos:
		if _tentados.any(func(tentado: Vector3) -> bool: return Pernas.distancia_entre(tentado, ponto) < PERTO + Pernas.FOLGA_NO_FIM):
			continue
		var por_que := _o_que_tapa(cabeca.humano, ponto)
		if por_que == "" and ponto != aqui and not cabeca.pernas.tem_caminho(aqui, ponto):
			por_que = Textos.de("falas.longe_demais")
		if por_que == "":
			return ponto
		motivos.append(por_que)
	if not motivos.is_empty():
		_motivo = motivos[0]
	return null


## O que há entre um ponto e o alvo, na altura do braço.
func _o_que_tapa(quem: Humano, ponto: Vector3) -> String:
	var sobe := Vector3.UP * ALTURA_DO_BRACO
	var raio := PhysicsRayQueryParameters3D.create(ponto + sobe, alvo.global_position + sobe, 1, [quem.get_rid()])
	var tapa: Object = quem.get_world_3d().direct_space_state.intersect_ray(raio).get("collider")
	return "" if tapa == null or tapa == alvo else _no_caminho(tapa)


## Por que não jogar por esta curva, ou vazio.
func _por_que_nao(quem: Humano, conta: Dictionary) -> String:
	var numeros := _numeros(quem)
	for outro: Node3D in quem.get_tree().get_nodes_in_group(Luta.ALVOS):
		if outro != quem and outro != alvo and outro.call("aceita_golpe") and _perto_da_curva(outro.global_position, conta.pontos, numeros.folga):
			return _no_caminho(outro)
	var chega: bool = conta.alvo == alvo if alvo.is_in_group(Luta.ALVOS) else Pernas.distancia_entre(conta.fim, alvo.global_position) <= numeros.erro
	return "" if chega else _no_caminho(conta.alvo)


## Se a curva passa a menos desta distância de quem está neste ponto, sem ser por cima da cabeça.
func _perto_da_curva(onde: Vector3, pontos: PackedVector3Array, folga: float) -> bool:
	for ponto in pontos:
		if ponto.y - onde.y < Luta.ALTURA_DO_IMPACTO * 2.0 and Pernas.distancia_entre(ponto, onde) < folga:
			return true
	return false


func _no_caminho(de_quem: Object) -> String:
	return Textos.de("falas.alguem_no_caminho") if de_quem is Humano else Textos.de("falas.algo_no_caminho")


func _numeros(quem: Humano) -> Dictionary:
	return quem.arremesso.tabela().a_pedido


## O alvo andou ou sumiu: "decidir" vê de novo.
func durante(cabeca: Cabeca, _delta: float) -> void:
	if not is_instance_valid(alvo) or not alvo.is_inside_tree() or Pernas.distancia_entre(alvo.global_position, _alvo_estava) > _numeros(cabeca.humano).alvo_andou:
		cabeca.parar()


func ao_terminar(cabeca: Cabeca, resultado: Cabeca.Resultado) -> void:
	if resultado != Cabeca.Resultado.SEM_CAMINHO:
		return
	_falhas += 1
	if _falhas >= FALHAS:
		sem_saida(cabeca, "indo")


func ao_sair(cabeca: Cabeca) -> void:
	if cabeca.humano.arremesso.mirando():
		cabeca.humano.arremesso.desistir()


## Depois de jogado, só falta cair, e o voo tem fim.
func o_que_falta(cabeca: Cabeca) -> Array:
	if _jogou:
		return []
	if cabeca.esta_indo() and is_instance_valid(alvo) and alvo.is_inside_tree():
		return ["indo", alvo, cabeca.falta_ate(alvo.global_position)] # do alvo, e não do lugar de onde jogar, que muda a cada tentativa
	return ["mirando", alvo, 0.0]


## De outro lado, ou do mesmo de antes, se quem atrapalhava já saiu.
func tentar_de_outro_jeito(cabeca: Cabeca) -> void:
	_tentados.clear()
	if cabeca.esta_indo():
		super(cabeca)


func sem_saida(cabeca: Cabeca, etapa: String) -> void:
	cabeca.desistir(Textos.de("falas.nao_chego") if etapa == "indo" else _motivo)


func pausa(_humano: Humano) -> float:
	return 0.1


func impedimento(quem: Humano) -> String:
	return Textos.de("falas.nada_na_mao") if quem.carregador.item == null and not _jogou else ""


func pedido() -> String:
	return Textos.de("ordens.jogue", [_onde()])


func resposta() -> String:
	return Textos.de("falas.vou_jogar", [_onde()])


func _onde() -> String:
	return Textos.de("ordens.jogue_em", [alvo.nome]) if "nome" in alvo else Textos.de("ordens.jogue_no_boneco")


func guardar(mundo: Mundo) -> Dictionary:
	return {"alvo": mundo.id_de(alvo), "jogou": _jogou and (not is_instance_valid(_item) or _item.dono == null)}


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	alvo = mundo.item_de(int(estado.alvo))
	_jogou = estado.jogou
	return alvo != null
