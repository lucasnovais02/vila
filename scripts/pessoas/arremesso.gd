class_name Arremesso
extends Node
## Joga longe o que está nas mãos: mirar, jogar ou desistir. Serve ao jogador e, quando alguém mandar, aos NPCs.
## A força é a mesma para todos, e por isso o pesado vai perto e o leve vai longe. Os números estão em dados/arremesso.json.
## Quem voa e bate é a peça Voo, que o objeto ganha ao ser jogado.

## Abaixo disto, em passos da física, a queda é curta demais para corrigir a mira.
const PASSOS_PARA_CORRIGIR := 6
## Quanto a correção pode passar da rapidez de quem joga.
const FOLGA := 1.1
## A distância de quem não escolheu nenhuma.
const NO_MAXIMO := INF
## Metros livres na frente para o corpo acompanhar o braço até o fim.
const ESPACO := 0.6

## Metros à frente do ponto para onde olha quem mira andando: longe, para a mira não girar com os passos.
const LONGE := 1000.0

enum Fase { NADA, MIRANDO, JOGANDO, ACABANDO }

@export var humano: Humano
@export var numeros: JSON

var _fase := Fase.NADA
var _item: Carregavel
## O movimento do corpo, ou vazio para o que se joga com os dois braços.
var _movimento := ""
var _como: Dictionary = {}
## Segundos desde o começo da fase.
var _ha := 0.0
var _longe := NO_MAXIMO
## O ponto exato em que mira, como o meio de um alvo na parede. Infinito se mira só o chão.
var _ponto := Vector3.INF
## Para onde estava a mira quando o botão soltou. Ver "trajetoria".
var _mira: Dictionary = {}
## Com os dois braços: onde o objeto fica neles, e onde estava no começo da fase.
var _encaixe := Vector3.ZERO
var _de := Vector3.ZERO
## Pode andar enquanto mira: as pernas andam, e o tronco e os braços ficam na pose da mira.
var _andando := false


func _ready() -> void:
	set_physics_process(false)


## Da mira até o corpo voltar. Enquanto isso, a pessoa não começa outra coisa, e só anda se "mira_andando".
func preso() -> bool:
	return _fase != Fase.NADA


func mirando() -> bool:
	return _fase == Fase.MIRANDO


func mira_andando() -> bool:
	return mirando() and _andando


## O movimento leva o braço junto.
func do_corpo_todo() -> bool:
	return preso() and _movimento != ""


func tabela() -> Dictionary:
	return numeros.data


# ---------- o que se pede

## Devolve se começou. Vale até "jogar" ou "desistir". Com "andando", quem tem mira_andando pode andar enquanto isso.
func mirar(andando := false) -> bool:
	var item := humano.carregador.item
	if item == null or not humano.pode_interagir() or not humano.em_pe():
		return false
	humano.uso.interromper()
	humano.luta.sair_da_guarda()
	_item = item
	_movimento = _movimento_de_agora()
	_como = _numeros_de(_movimento)
	_longe = NO_MAXIMO
	_ponto = Vector3.INF
	_andando = andando and humano.mira_andando and humano.anda_de_lado
	_encaixe = item.encaixe_nas_maos(humano.aparencia).origin
	_mudar_de_fase(Fase.MIRANDO)
	set_physics_process(true)
	if _andando:
		apontar(humano.global_basis.z)
		if _movimento != "":
			humano.animador.mirar(_movimento, _como.ritmo, _como.mira_em)
	elif _movimento != "":
		humano.animador.fazer(_movimento, _como.ritmo)
	humano.carregador.acertar()
	return true


## Para que lado, e a quantos metros dela. Sem a distância, joga com toda a força. Com "ponto", vai reto nele, se a força chega.
func apontar(rumo: Vector3, longe := NO_MAXIMO, ponto := Vector3.INF) -> void:
	if mirando():
		humano.olhar_para(humano.global_position + rumo)
		if _andando:
			humano.encarar(humano.global_position + rumo.normalized() * LONGE)
		_longe = longe
		_ponto = ponto


## Vai para onde a curva mostrava neste instante.
func jogar() -> void:
	if not mirando():
		return
	_mira = trajetoria()
	humano.olhar_para(humano.global_position + humano.global_basis.z)
	if _andando:
		humano.parar_de_encarar()
		if _movimento != "":
			humano.animador.jogar_da_mira()
	_mudar_de_fase(Fase.JOGANDO)
	humano.animador.segurar(false)


## Volta a segurar como antes.
func desistir() -> void:
	if preso():
		var com_o_corpo := _movimento != "" and not mira_andando()
		interromper()
		if com_o_corpo:
			humano.animador.terminar()


## Para no meio, sem mexer no movimento: quem interrompe já começou outro.
func interromper() -> void:
	if not preso():
		return
	if _movimento == "" and is_instance_valid(_item) and humano.carregador.item == _item:
		_item.mudar_de_ponto(_item.get_parent(), Transform3D(_item.basis, _encaixe))
	if mira_andando():
		humano.parar_de_encarar()
		humano.animador.soltar_mira()
	_fase = Fase.NADA
	_item = null
	set_physics_process(false)
	humano.carregador.acertar()


# ---------- a conta

## O que ele vai fazer se for jogado agora: {"pontos", "fim", "passos", "rapidez" (com a direção), "alvo"}. O fim é o meio do objeto na primeira batida, e "alvo" é em que ele bate, ou null.
## Anda passo a passo, com a mesma gravidade e o mesmo passo da física, e por isso acerta. Depois da batida não prevê nada.
func trajetoria() -> Dictionary:
	var raio := _item.meia_grossura()
	var ponto := _sem_atravessar(_saida_prevista(), raio)
	var rapidez := _rapidez_para(ponto)
	var gravidade := humano.get_gravity()
	var passo := 1.0 / Engine.physics_ticks_per_second
	var consulta := _consulta(raio)
	var espaco := humano.get_world_3d().direct_space_state
	var conta := {"pontos": PackedVector3Array([ponto]), "passos": 0, "rapidez": rapidez, "alvo": null}
	for i in int(tabela().voo.dura_no_maximo / passo):
		rapidez += gravidade * passo
		consulta.transform.origin = ponto
		consulta.motion = rapidez * passo
		var livre := espaco.cast_motion(consulta)
		ponto += consulta.motion * livre[0]
		conta.passos += 1
		conta.pontos.append(ponto)
		if livre[0] < 1.0:
			consulta.transform.origin += consulta.motion * livre[1]
			var toque := espaco.get_rest_info(consulta)
			if not toque.is_empty():
				conta.alvo = instance_from_id(toque.collider_id)
			break
	conta.fim = ponto
	return conta


## A mesma energia para qualquer peso, dividida com o braço, que também se mexe.
func rapidez_maxima(peso: float) -> float:
	var forca: Dictionary = tabela().forca
	return sqrt(2.0 * forca.joules / (peso + forca.peso_do_braco))


## Até quantos metros isto chega, contando como se saísse do chão: na verdade vai um pouco mais longe.
func alcance(item: Carregavel) -> float:
	var graus := deg_to_rad(_numeros_de(_movimento_de_agora()).graus)
	return pow(rapidez_maxima(item.mass), 2.0) * sin(2.0 * graus) / humano.get_gravity().length()


## No ponto escolhido, ou em alguém que esteja na mira, reto e com toda a força. Sem ninguém, em curva, com toda a força ou só com a que falta para chegar ao ponto.
func _rapidez_para(de: Vector3) -> Vector3:
	var alvo := _reto(_ponto - de, rapidez_maxima(_item.mass)) if _ponto.is_finite() else Vector3.ZERO
	if alvo == Vector3.ZERO:
		alvo = _na_mira(de)
	if alvo != Vector3.ZERO:
		return alvo
	var graus := deg_to_rad(_como.graus)
	var frente := humano.global_basis.z
	var quanto := rapidez_maxima(_item.mass)
	if _longe != NO_MAXIMO:
		var falta := maxf(_longe - (de - humano.global_position).dot(frente), 0.1)
		var desce := de.y - humano.global_position.y - _item.meia_grossura()
		var precisa := falta / cos(graus) * sqrt(humano.get_gravity().length() / (2.0 * maxf(desce + falta * tan(graus), 0.01)))
		quanto = clampf(precisa, tabela().forca.rapidez_minima, quanto)
	return (frente * cos(graus) + Vector3.UP * sin(graus)) * quanto


## A rapidez para acertar o peito de quem está na mira, ou zero se não há ninguém ao alcance. Sem isto, a curva passaria por cima de quem está perto.
func _na_mira(de: Vector3) -> Vector3:
	var como: Dictionary = tabela().alvo
	var melhor := cos(deg_to_rad(como.graus))
	var escolhida := Vector3.ZERO
	for outro: Node3D in get_tree().get_nodes_in_group(Luta.ALVOS):
		if outro == humano or not outro.call("aceita_golpe"):
			continue
		var ate := (outro.global_position - humano.global_position).slide(Vector3.UP)
		if _longe != NO_MAXIMO and absf(_longe - ate.length()) > como.perto_do_ponto:
			continue
		var de_frente := ate.normalized().dot(humano.global_basis.z)
		if de_frente < melhor:
			continue
		var peito: Vector4 = outro.call("mira", "peito")
		var rapidez := _reto(Vector3(peito.x, peito.y, peito.z) - de, rapidez_maxima(_item.mass))
		if rapidez != Vector3.ZERO:
			melhor = de_frente
			escolhida = rapidez
	return escolhida


## A mais baixa das duas curvas que passam por um ponto com esta rapidez. Zero se ele está longe demais.
func _reto(ate: Vector3, quanto: float) -> Vector3:
	var plano := ate.slide(Vector3.UP)
	var longe := maxf(plano.length(), 0.01)
	var g := humano.get_gravity().length()
	var dentro := pow(quanto, 4.0) - g * (g * longe * longe + 2.0 * ate.y * quanto * quanto)
	if dentro < 0.0:
		return Vector3.ZERO
	var graus := atan((quanto * quanto - sqrt(dentro)) / (g * longe))
	return (plano / longe * cos(graus) + Vector3.UP * sin(graus)) * quanto


## Onde o meio do objeto vai estar quando sair das mãos.
func _saida_prevista() -> Vector3:
	if _movimento == "":
		return humano.aparencia.ponto_carga.global_transform * (_encaixe + _vetor(_como.solta) + _item.basis * _item.meio_dele())
	return humano.global_transform * (_vetor(_como.sai_de) * humano.aparencia.altura)


## Do meio do corpo até o ponto, parando antes de parede ou de gente: quem joga colado em um muro não joga para dentro dele.
func _sem_atravessar(ponto: Vector3, raio: float) -> Vector3:
	var consulta := _consulta(raio)
	consulta.transform.origin = Vector3(humano.global_position.x, ponto.y, humano.global_position.z)
	consulta.motion = ponto - consulta.transform.origin
	return consulta.transform.origin + consulta.motion * humano.get_world_3d().direct_space_state.cast_motion(consulta)[0]


func _consulta(raio: float) -> PhysicsShapeQueryParameters3D:
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = SphereShape3D.new()
	consulta.shape.radius = raio
	consulta.collision_mask = _item.collision_mask
	consulta.exclude = [humano.get_rid(), _item.get_rid()]
	return consulta


# ---------- por dentro

func _movimento_de_agora() -> String:
	return "" if humano.carregador.esta_carregando() else _que_sabe()


func _numeros_de(movimento: String) -> Dictionary:
	return tabela().movimentos[movimento] if movimento != "" else tabela().bracos


## O primeiro da tabela que este corpo sabe. Sem nenhum, joga parado, como se fosse com os dois braços.
func _que_sabe() -> String:
	for nome: String in tabela().movimentos:
		if humano.aparencia.sabe(nome):
			return nome
	return ""


func _mudar_de_fase(nova: Fase) -> void:
	_fase = nova
	_ha = 0.0
	_de = _item.position


func _physics_process(delta: float) -> void:
	_ha += delta
	if _fase == Fase.ACABANDO:
		_acabar()
	elif humano.carregador.item != _item: # alguém tirou das mãos dela
		desistir()
	elif _movimento == "":
		_com_os_bracos()
	else:
		_com_o_corpo()


func _com_o_corpo() -> void:
	if mira_andando():
		return # quem para na pose é o AnimadorHumano
	var andou := humano.animador.instante() / humano.aparencia.duracao(_movimento)
	if mirando():
		humano.animador.segurar(andou >= _como.mira_em)
	elif andou >= _como.solta_em:
		_soltar()


## O corpo fica como estava, e os braços levam o objeto: para baixo e perto do peito, e depois para cima e para a frente.
func _com_os_bracos() -> void:
	var quanto := minf(_ha / (_como.arma if mirando() else _como.joga), 1.0)
	var ate := _encaixe + _vetor(_como.mira if mirando() else _como.solta)
	_item.position = _de.lerp(ate, smoothstep(0.0, 1.0, quanto) if mirando() else quanto * quanto)
	if not mirando() and quanto >= 1.0:
		_soltar()


func _soltar() -> void:
	var item := _item
	var meio := item.meio()
	var de := _sem_atravessar(meio, item.meia_grossura())
	_mudar_de_fase(Fase.ACABANDO) # antes de entregar, para não parecer que alguém tirou
	humano.carregador.entregar()
	item.global_position += de - meio
	var rapidez := _corrigir(de, rapidez_maxima(item.mass))
	if _vai_de_ponta(item):
		item.ser_lancado(rapidez, Vector3.ZERO, tabela(), float(_mira.passos) / Engine.physics_ticks_per_second)
	else:
		item.ser_lancado(rapidez, _giro(rapidez), tabela())


## O afiado que não dá voltas, como a flecha, vai sempre de ponta. O que dá, só se for bater em algo em que crava: no chão, chega deitado como os outros.
func _vai_de_ponta(item: Carregavel) -> bool:
	return Voo.afiado(item) and (tabela().voltas.get(item.tipo, 0) == 0 or is_instance_valid(_mira.alvo) and Materiais.crava(Materiais.item_de(_mira.alvo)))


## O movimento de verdade solta a alguns centímetros do previsto. A rapidez muda um pouco, para cair no mesmo lugar e no mesmo tempo.
func _corrigir(de: Vector3, maxima: float) -> Vector3:
	var passo := 1.0 / Engine.physics_ticks_per_second
	var passos: int = _mira.passos
	if passos < PASSOS_PARA_CORRIGIR:
		return _mira.rapidez
	var certa: Vector3 = (_mira.fim - de) / (passos * passo) - humano.get_gravity() * passo * (passos + 1) / 2.0
	return certa.limit_length(maxima * FOLGA)


## Quem gira dá as voltas da tabela e chega deitado ao chão, para a ponta não bater antes do meio.
func _giro(rapidez: Vector3) -> Vector3:
	var voltas: int = tabela().voltas.get(_item.tipo, 0)
	if voltas == 0:
		return Vector3.ZERO
	var frente := rapidez.slide(Vector3.UP).normalized()
	var ponta := _item.comprimento()
	var eixo := ponta.cross(frente).normalized() # a ponta de cima gira para a frente, sem sair do plano dela
	var falta := ponta.angle_to(frente)
	if eixo.dot(Vector3.UP.cross(frente)) < 0.0:
		eixo = -eixo
		falta = PI - falta
	falta += (voltas - 0.5) * TAU
	return eixo * falta * Engine.physics_ticks_per_second / _mira.passos


## Solto, o corpo segue o movimento até o fim. Quem quer andar larga antes, e quem está colado em algo não mergulha nele.
func _acabar() -> void:
	if _movimento == "":
		if _ha >= _como.larga:
			interromper()
		return
	var fim: float = humano.aparencia.duracao(_movimento) * (1.0 - _como.solta_em) / _como.ritmo
	if _ha >= fim or _ha >= _como.larga and humano.direcao != Vector3.ZERO or _sem_espaco():
		desistir()


func _sem_espaco() -> bool:
	return humano.test_move(humano.global_transform.translated(Vector3.UP * Passo.DEGRAU), humano.global_basis.z * ESPACO)


static func _vetor(lista: Array) -> Vector3:
	return Vector3(lista[0], lista[1], lista[2])
