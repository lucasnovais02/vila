class_name Cabeca
extends Node
## Decide o que a pessoa faz quando o teclado não manda nela. Recebe uma ordem por vez, como ir a um lugar
## ou usar um objeto, e avisa em "terminou" se deu certo. Quem inventa as ordens é a rotina, em scripts/rotinas.
## Como se chega a um lugar é assunto das Pernas.

signal terminou(resultado: Resultado)

enum Resultado { FEZ, SEM_CAMINHO, RECUSADO, INTERROMPIDO }
enum Fazendo { NADA, INDO, CHEGANDO, DANDO_A_VOLTA }

const TEMPO_PARA_VIRAR := 0.3
const TEMPO_DE_ATENCAO := 4.0
## Sem espaço para sair de um posto, espera alguém sair da frente antes de tentar de novo.
const TEMPO_ENTRE_SAIDAS := 1.5
const TENTATIVAS_DE_SAIR := 4
## De quanto em quanto tempo confere se está avançando.
const TEMPO_ENTRE_CONFERENCIAS := 0.5
## Escolhe o rumo uma vez a cada tantos passos da física, cada pessoa em um passo diferente. O desvio de quem está perto não espera: a Godot o refaz a cada passo.
const PASSOS_POR_RUMO := 3
## Metros, para trás no rumo de quem pede passagem: o ponto para onde olha quem sai da frente.
const DISTANCIA_DE_QUEM_PASSA := 3.0
const ESPERAR := preload("res://scripts/rotinas/esperar.gd")
const IR_PARA := preload("res://scripts/rotinas/ir_para.gd")
const SEGUIR := preload("res://scripts/rotinas/seguir.gd")

@export var humano: Humano
@export var pernas: Pernas

## Desligada enquanto o teclado controla a pessoa, para o corpo não ter dois donos.
var ligada := true:
	set(valor):
		ligada = valor
		parar()

var _fazendo := Fazendo.NADA
var _alvo: Interagivel
var _rotina: Rotina
## A ordem de vários passos que está cumprindo, ou null. O passo de agora é a _rotina.
var _lista: Rotina
## Contagens regressivas, em segundos.
var _espera := 0.0
var _atencao := 0.0
var _saidas_sem_espaco := 0
## A última ordem de ir: o objeto, ou o lugar, e onde fica.
var _indo_a: Variant = null
var _destino := Vector3.ZERO
var _paciencia := Paciencia.new()
## Começa diferente em cada pessoa, para não conferirem todas no mesmo passo.
var _sem_conferir := fmod(get_instance_id() * 0.0137, TEMPO_ENTRE_CONFERENCIAS)
## Está saindo da frente de alguém olhando para ele, de lado ou de costas.
var _abrindo_caminho := false
## Os segundos desde que escolheu o rumo.
var _sem_rumo := 0.0


func _ready() -> void:
	set_physics_process(false)


# ---------- ordens

func ir_ate(lugar: Vector3, perto := 0.3) -> void:
	_comecar(lugar, perto, null)


## Vai até o objeto e o usa, ou pega, conforme o que ele for.
func usar(alvo: Interagivel) -> void:
	if not alvo.reservar(humano):
		_acabar(Resultado.RECUSADO)
		return
	_comecar(alvo.lugar_de_uso(), alvo.distancia_de_uso, alvo)


func parar() -> void:
	if _fazendo != Fazendo.NADA:
		_acabar(Resultado.INTERROMPIDO)


## Larga o caminho de agora e dá uns passos para um lado, para tentar por outro ângulo. Depois a rotina decide de novo.
func dar_a_volta() -> void:
	parar()
	if humano.ocupacao.ativa():
		return
	var frente := (_destino - humano.global_position).slide(Vector3.UP).normalized()
	var lado := frente.cross(Vector3.UP) * (1.0 if randf() < 0.5 else -1.0)
	for rumo: Vector3 in [lado, -lado, -frente]:
		var ponto: Vector3 = humano.global_position + rumo * Paciencia.tabela.dando_a_volta.metros
		if pernas.tem_caminho(humano.global_position, ponto):
			_fazendo = Fazendo.DANDO_A_VOLTA
			_espera = Paciencia.segundos_de("dando_a_volta")
			pernas.comecar(ponto, 0.3)
			return


## Para um pouco para dar atenção a alguém, e depois continua o que fazia.
func dar_atencao(a_quem: Humano) -> void:
	humano.atencao.prestar(a_quem, TEMPO_DE_ATENCAO)
	if ligada and not humano.vida.morta():
		esperar_um_pouco(TEMPO_DE_ATENCAO)
		humano.olhar_para(a_quem.global_position)


## Interrompe o que fazia por alguns segundos, sem desistir.
func esperar_um_pouco(segundos: float) -> void:
	if not ligada:
		return
	_atencao = segundos
	pernas.pausar()
	set_physics_process(true)


## Sai da frente de quem vem andando, para ninguém ficar preso atrás de um NPC parado.
func dar_passagem(rumo: Vector3) -> void:
	if not ligada or _fazendo != Fazendo.NADA or humano.vida.morta() or humano.ocupacao.ativa() or humano.arremesso.preso() or humano.carregador.de_mao_dada() != null:
		return
	var lado := rumo.cross(Vector3.UP).normalized() * 0.9
	for passo: Vector3 in [lado, -lado, rumo.normalized() * 1.6]:
		if pernas.tem_caminho(humano.global_position, humano.global_position + passo):
			ir_ate(humano.global_position + passo, 0.2)
			if humano.anda_de_lado:
				_abrindo_caminho = true
				humano.encarar(humano.global_position - rumo.normalized() * DISTANCIA_DE_QUEM_PASSA)
			return


func esta_indo() -> bool:
	return _fazendo == Fazendo.INDO


## Os metros que ainda tem de andar até o lugar, pelo caminho, e não em linha reta: quem contorna um muro avança. INF enquanto não há mapa de caminhos.
func falta_ate(lugar: Vector3) -> float:
	var pontos := NavigationServer3D.map_get_path(pernas.caminho.get_navigation_map(), humano.global_position, lugar, true)
	if pontos.is_empty():
		return INF
	var soma := 0.0
	var de := humano.global_position
	for ponto in pontos:
		soma += Pernas.distancia_entre(de, ponto)
		de = ponto
	return soma + Pernas.distancia_entre(de, lugar)


## Conseguiu uma parte do que queria: a conta de quem não avança recomeça.
func avancou() -> void:
	_paciencia.esquecer()


## O que falta para cumprir a última ordem de ir a algum lugar, como Rotina.o_que_falta.
func falta_chegar() -> Array:
	return ["indo", _indo_a, falta_ate(_destino)] if _indo_a != null else []


# ---------- rotinas e pedidos

## A rotina de sempre da pessoa, pelo nome do arquivo.
func definir_rotina(nome: String) -> void:
	_lista = null
	passar_para(null if nome == "" else Rotina.criar(nome))
	_espera = randf_range(1.0, 4.0) # para nem todos começarem juntos


## Troca o que está fazendo pelo que foi pedido, ou diz por que não dá. Tanto faz se quem pediu é o jogador ou outro NPC.
func obedecer(ordem: Rotina) -> void:
	if humano.vida.morta():
		return
	var impedimento := ordem.impedimento(humano)
	if impedimento != "":
		humano.fala.dizer(impedimento)
		return
	_atencao = 0.0
	if not ordem.cumprir_ja(self):
		_lista = null
		passar_para(ordem)
	if ordem.resposta() != "":
		humano.fala.dizer(ordem.resposta())


## Passa para outra atividade, sem responder a ninguém. Se cumpre um passo de uma lista, a outra atividade fica no lugar dele.
func passar_para(nova: Rotina) -> void:
	var antiga := _rotina
	_rotina = null # para quem sai não reagir à interrupção
	parar()
	if antiga != null:
		antiga.ao_sair(self)
	_rotina = nova
	_espera = 0.0
	_indo_a = null
	_paciencia.esquecer()
	set_physics_process(nova != null)


## O pedido deu certo: vai ao próximo passo, se houver, ou volta a fazer o que quiser.
func concluir(dizendo := "") -> void:
	if dizendo != "":
		humano.fala.dizer(dizendo)
	if tem_lista() and _lista.passos.size() > 1:
		_lista.passos.pop_front()
		_lista.feitos += 1
		_comecar_passo()
		return
	if tem_lista() and dizendo == "":
		humano.fala.dizer(Textos.de("falas.pronto"))
	liberar()


## O pedido não deu certo: diz o motivo, esquece os passos que faltam e volta a fazer o que quiser.
func desistir(motivo: String) -> void:
	humano.fala.dizer(explicar(motivo))
	liberar()


## O motivo, com o passo em que parou, se eram vários.
func explicar(motivo: String) -> String:
	return "%s %s" % [_lista.onde_parou(), motivo] if tem_lista() else motivo


func seguir_lista(lista: Rotina) -> void:
	_lista = lista
	_comecar_passo()


func tem_lista() -> bool:
	return _lista != null


## Volta a fazer o que quiser. O que tinha nos braços era do serviço, então larga. O que leva em uma mão só é dela.
func liberar() -> void:
	if humano.carregador.esta_carregando():
		humano.carregador.soltar()
	definir_rotina(humano.rotina)


func esta_seguindo(quem: Humano) -> bool:
	return _rotina is SEGUIR and _rotina.lider == quem


func esta_esperando() -> bool:
	return _rotina is ESPERAR and not _rotina is IR_PARA


# ---------- progresso

func guardar(mundo: Mundo) -> Dictionary:
	if tem_lista():
		_lista.passos[0] = _rotina # um passo pode ter virado outra rotina, como chamar ajuda, que vira levar
		return _lista.para_guardar(mundo)
	return _rotina.para_guardar(mundo) if _rotina != null else {}


func restaurar(estado: Dictionary, mundo: Mundo) -> void:
	var guardada := Rotina.de_guardada(estado, mundo)
	if guardada != null:
		passar_para(guardada)


# ---------- por dentro

func _comecar_passo() -> void:
	var passo: Rotina = _lista.passos[0]
	var impedimento := passo.impedimento(humano)
	if impedimento != "":
		desistir(impedimento)
	else:
		passar_para(passo)


func _comecar(lugar: Vector3, perto: float, alvo: Interagivel) -> void:
	if _fazendo != Fazendo.NADA and alvo != _alvo:
		_acabar(Resultado.INTERROMPIDO)
	_fazendo = Fazendo.INDO
	_alvo = alvo
	_indo_a = alvo if alvo != null else lugar
	_destino = lugar
	_espera = 0.0
	_saidas_sem_espaco = 0
	pernas.comecar(lugar, perto, alvo)
	set_physics_process(true)


func _acabar(resultado: Resultado) -> void:
	_fazendo = Fazendo.NADA
	if _abrindo_caminho:
		_abrindo_caminho = false
		humano.parar_de_encarar()
	pernas.parar()
	if _alvo != null:
		_alvo.liberar(humano)
		_alvo = null
	if _rotina != null:
		_espera = _rotina.pausa(humano)
		_rotina.ao_terminar(self, resultado)
	set_physics_process(_fazendo != Fazendo.NADA or _rotina != null)
	terminou.emit(resultado)


func _physics_process(delta: float) -> void:
	if not ligada:
		return
	if _atencao > 0.0:
		_atencao -= delta
		pernas.pausar()
		return
	_espera -= delta
	match _fazendo:
		Fazendo.NADA:
			if _rotina == null:
				set_physics_process(false)
			elif _espera <= 0.0 and not humano.carregador.pega.ativa(): # a mão ainda está no objeto
				_decidir()
		Fazendo.INDO:
			if _rotina != null:
				_rotina.durante(self, delta)
			_sem_rumo += delta
			if _fazendo == Fazendo.INDO and humano.minha_vez(PASSOS_POR_RUMO):
				_ir(_sem_rumo)
				_sem_rumo = 0.0
		Fazendo.CHEGANDO:
			if _espera <= 0.0:
				_acabar(_usar_o_alvo())
		Fazendo.DANDO_A_VOLTA:
			if _espera <= 0.0 or pernas.andar(delta) != Pernas.Andamento.INDO:
				_fazendo = Fazendo.NADA
				_espera = 0.0
				pernas.parar()
	if _rotina != null and _fazendo != Fazendo.DANDO_A_VOLTA:
		_conferir_se_avanca(delta)


## Ninguém fica preso em uma ordem: quem não avança tenta de outro jeito e, se não der, desiste e diz o motivo.
func _conferir_se_avanca(delta: float) -> void:
	_sem_conferir += delta
	if _sem_conferir < TEMPO_ENTRE_CONFERENCIAS:
		return
	var espera := _rotina.o_que_falta(self)
	var andamento := _paciencia.passar(_sem_conferir, espera)
	_sem_conferir = 0.0
	if andamento == Paciencia.Andamento.TENTA_DE_NOVO:
		_rotina.tentar_de_outro_jeito(self)
	elif andamento == Paciencia.Andamento.DESISTE:
		_rotina.sem_saida(self, espera[0])


## A pausa vem depois da decisão, porque depende dela: quem acabou de falar espera ser ouvido.
func _decidir() -> void:
	var atual := _rotina
	atual.decidir(self)
	if _rotina == atual and _fazendo == Fazendo.NADA:
		_espera = atual.pausa(humano)


func _ir(delta: float) -> void:
	if _alvo != null and not _alvo.is_inside_tree():
		_acabar(Resultado.RECUSADO)
		return
	if humano.ocupacao.chegou():
		_sair_do_posto()
		return
	if _alvo != null:
		_destino = _alvo.lugar_de_uso() # outra pessoa pode ter levado o objeto
		pernas.mudar_destino(_destino)
	match pernas.andar(delta):
		Pernas.Andamento.SEM_CAMINHO:
			_acabar(Resultado.SEM_CAMINHO)
		Pernas.Andamento.CHEGOU when _alvo == null:
			_acabar(Resultado.FEZ)
		Pernas.Andamento.CHEGOU:
			pernas.pausar()
			humano.olhar_para(_alvo.global_position)
			_fazendo = Fazendo.CHEGANDO
			_espera = TEMPO_PARA_VIRAR


func _sair_do_posto() -> void:
	if _espera > 0.0 or humano.ocupacao.deixar():
		return
	_espera = TEMPO_ENTRE_SAIDAS
	_saidas_sem_espaco += 1
	if _saidas_sem_espaco >= TENTATIVAS_DE_SAIR:
		_acabar(Resultado.SEM_CAMINHO)


func _usar_o_alvo() -> Resultado:
	if not _alvo.is_inside_tree() or not pernas.ao_alcance(_alvo.lugar_de_uso()) or not _alvo.aceita(humano):
		return Resultado.RECUSADO
	return Resultado.FEZ if _alvo.interagir(humano) else Resultado.RECUSADO
