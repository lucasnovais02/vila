class_name Manobra
extends Node
## Os movimentos do corpo todo que a pessoa escolhe fazer: pular uma cerca, subir em um muro ou escada, rolar, esquivar, e o corpo de quem pega e põe.
## Nenhum obstáculo é conhecido aqui. Ela mede o que está na frente e escolhe o movimento pela altura.
## O caminho do corpo vem gravado no movimento, e é esticado ou encolhido para o tamanho de verdade.

## Acabou, até o fim ou interrompida.
signal acabou

const TABELA := "res://dados/manobras.json"
## Até onde procura um obstáculo, e a altura em que procura. Em metros.
const ALCANCE := 1.3
const ALTURA_DA_PROCURA := 0.5
## Mais baixo que o primeiro, o pulo comum resolve. Até o segundo, passa por cima de um salto, se for fino. Até o terceiro, sobe com um impulso. Até o último, se pendura.
const BAIXO := 0.55
const CERCA := 1.15
const MURO := 1.65
const MAIS_ALTO := 2.3
## Funduras de uma cerca, da mais fina à mais grossa. Mais que a última, sobe em vez de saltar.
const FINAS: Array[float] = [0.3, 0.5, 0.7]
## Com alguém no lugar em que ia subir, tenta mais para o lado: quantos metros, do que mais convém ao que menos: a meio metro os ombros se tocam. O pé precisa de quanto mais, para fora, e o desnível que ainda é a mesma beirada.
const DE_LADO: Array[float] = [0.0, 0.65, -0.65, 0.5, -0.5, 0.9, -0.9]
const PE_PARA_FORA := 0.15
const MESMA_ALTURA := 0.04
const TEMPO_PARA_ENCOSTAR := 0.2
## No movimento gravado, quantos metros antes e depois do obstáculo o corpo já está no alto.
const LARGURA_DO_SALTO := Vector2(1.0, 0.8)
## A mão se apoia com o meio da palma a esta distância da beirada, e chega e sai neste tempo, em segundos.
const DEPOIS_DA_BEIRADA := 0.07
const TEMPO_DA_MAO := 0.1
## A mão que larga sobe tanto por metro que o corpo anda, até tantos metros, e o pulso leva tantos metros para se soltar.
const SOBE_AO_LARGAR := 0.8
const SOBE_ATE := 0.12
const SOLTA_O_PULSO := 0.15
## Na escada, a mão que passa do último degrau vai para a vara: quantos metros acima dele ela já está toda lá, e a que distância da escada ela larga.
const ACIMA_DO_DEGRAU := 0.2
const LONGE_DA_VARA := Vector2(0.12, 0.3)
## Que parte da subida o corpo leva para sair do chão e chegar ao primeiro degrau.
const DO_CHAO := 0.15

static var tabela: Dictionary = Tabela.ler(TABELA)

@export var humano: Humano

## Cada passo tem "acao". "mover" recebe o andamento, de 0 a 1, e diz onde o corpo fica. "pelo_chao" é o rumo de quem só desliza, e uma parede segura.
## "dura" troca a duração, "ao_contrario" faz de trás para a frente, e "desde" começa no meio do movimento. "de" e "ate" são o trecho do movimento que se usa, e "embalo", a rapidez com que ela entra e sai, em m/s. "apoio" diz onde cada mão encosta: ver Maos.apoiar. "parede" é a beirada do que ela sobe.
var _passos: Array[Dictionary] = []
var _passo := {}
var _tempo := 0.0
var _dura := 0.0
var _de_onde := Vector3.ZERO
var _andou := 0.0
## Na escalada, em que ponto do movimento ela está: o ritmo muda no caminho, e o tempo não basta para saber.
var _ponto := 0.0

@onready var _escalada := Escalada.new(humano)


func _ready() -> void:
	set_physics_process(false)


func preso() -> bool:
	return is_physics_processing()


## Não se apoia em nada: braços e pernas saem de dentro das paredes, como andando.
func desvia() -> bool:
	return preso() and tabela.get(_passo.get("acao", ""), {}).get("desvia", false)


## Passa pelo que está na frente. Devolve falso se não há nada, ou se não é coisa de passar por cima.
func transpor() -> bool:
	var plano := _planejar()
	if plano.is_empty() or humano.carregador.item != null and _linha(plano.acao).maos.has(Empunhadura.DIREITA):
		return false # a mão direita está ocupada
	if not plano.has("rumo"):
		humano.fala.dizer(Textos.de("falas.sem_lugar_em_cima"))
		return true
	humano.passo.fixar_giro(atan2(plano.rumo.x, plano.rumo.z))
	if plano.has("passos"):
		_comecar(plano.passos)
	else:
		_comecar([plano])
	return true


## O caminho que o corpo faria se a pessoa passasse agora pelo que está na frente, ou o da manobra que está fazendo. Para os desenhos de conferência.
func prever(amostras := 16) -> PackedVector3Array:
	var pode := humano.pode_interagir() and not humano.carregador.esta_carregando()
	var plano := _passo if preso() else _planejar() if pode else {}
	var pontos := PackedVector3Array()
	for passo: Dictionary in plano.get("passos", [plano]):
		pontos.append_array(_amostrar(passo, amostras))
	return pontos


func _amostrar(plano: Dictionary, amostras: int) -> PackedVector3Array:
	var mover: Callable = plano.get("mover", Callable())
	var pontos := PackedVector3Array()
	if mover.is_valid():
		for q in amostras + 1:
			pontos.append(mover.call(lerpf(plano.get("de", 0.0), plano.get("ate", 1.0), float(q) / amostras)))
	return pontos


## Mede o que está na frente e escolhe como passar: {"acao", "rumo", "mover", "apoio", "parede"}, ou vazio. Só "acao", se daria para subir e não há lugar em cima.
func _planejar() -> Dictionary:
	var rumo := humano.global_basis.z
	var face := _raio(humano.global_position + Vector3.UP * ALTURA_DA_PROCURA, rumo * ALCANCE)
	if face.is_empty() or not face.collider is StaticBody3D or -rumo.dot(face.normal) < 0.7:
		return {}
	rumo = -(face.normal as Vector3).slide(Vector3.UP).normalized()
	var ponto := Vector3(face.position.x, humano.global_position.y, face.position.z)
	if not _raio_sem_gente(humano.global_position + Vector3.UP * (MAIS_ALTO + 0.1), rumo * ALCANCE).is_empty():
		return {}
	var altura := _altura_em(ponto + rumo * 0.03)
	if altura < BAIXO or altura > MAIS_ALTO:
		return {}
	if altura <= CERCA:
		for acao: String in ["pular_cerca_no_embalo", "pular_cerca"] if humano.no_embalo else ["pular_cerca"]: # sem espaço para sair correndo, vale o pulo curto
			for fundura in FINAS:
				var chegada: Vector3 = ponto + rumo * (fundura + tabela[acao].passa)
				if absf(_altura_em(ponto + rumo * fundura)) < 0.3 and absf(_altura_em(chegada)) < 0.3 and humano.cabe_em(chegada):
					return _plano(acao, ponto, rumo, altura, fundura, ponto.distance_to(humano.global_position))
	var acao := "subir_parede" if altura <= MURO else "subir_na_beirada"
	if not _escalada.sabe() and not humano.aparencia.levam.has(acao):
		return {}
	var livre := _lugar_em_cima(acao, ponto, rumo, altura)
	if not livre.is_finite():
		return {"acao": acao}
	if _escalada.sabe():
		return {"acao": acao, "rumo": rumo, "passos": _escalada.do_muro(livre, rumo, altura)}
	var plano := _plano(acao, livre, rumo, altura)
	if livre != ponto:
		plano.passos = [{"acao": acao, "chega": humano.global_position + livre - ponto, "rapidez": humano.velocidade_andando, "de_lado": true}, plano.duplicate()] as Array[Dictionary]
	return plano


## O ponto da beirada, o mais perto deste, em que a pessoa sobe e cabe em cima. INF se não há.
func _lugar_em_cima(acao: String, ponto: Vector3, rumo: Vector3, altura: float) -> Vector3:
	var de_lado := Vector3.UP.cross(rumo)
	for lado in DE_LADO:
		var aqui := ponto + de_lado * lado
		if not humano.cabe_em(aqui + rumo * tabela[acao].passa + Vector3.UP * altura):
			continue
		if lado == 0.0:
			return aqui
		var ponta := aqui + de_lado * signf(lado) * PE_PARA_FORA
		if absf(_altura_em(ponta + rumo * 0.03) - altura) < MESMA_ALTURA and humano.cabe_em(humano.global_position + aqui - ponto):
			return aqui
	return Vector3.INF


func _plano(acao: String, ponto: Vector3, rumo: Vector3, altura: float, fundura := 0.0, longe := -1.0) -> Dictionary:
	if not humano.aparencia.levam.has(_movimento(acao)):
		return {}
	var beirada := ponto + Vector3.UP * altura
	var plano := {"acao": acao, "rumo": rumo, "parede": Transform3D(Basis(Vector3.UP.cross(rumo), Vector3.UP, rumo), beirada) if fundura == 0.0 else null,
			"apoio": _na_beirada(_linha(acao), beirada, rumo)}
	if tabela[acao].has("encosta") and tabela[acao].has("sai"):
		plano.merge(_no_embalo(acao, ponto, rumo, altura, fundura, longe))
	else:
		plano.mover = _pelo_caminho(acao, ponto, rumo, altura, fundura, longe)
	return plano


## O nome do movimento desta linha da tabela.
func _movimento(acao: String) -> String:
	return _linha(acao).get("movimento", acao)


## O que a tabela diz desta manobra, com o que muda neste corpo. Vazio para os passos da Escalada, que não têm linha nela.
func _linha(acao: String) -> Dictionary:
	return humano.aparencia.no_corpo(tabela.get(acao, {}))


## Passa a uma velocidade só, a que trazia. O movimento começa no ponto em que falta, até o obstáculo, a distância de verdade. Quem pula de mais perto perde só o começo, até "entra_ate".
func _no_embalo(acao: String, ponto: Vector3, rumo: Vector3, altura: float, fundura: float, longe: float) -> Dictionary:
	var linha: Dictionary = tabela[acao]
	var nome := _movimento(acao)
	var de := 0.0
	while de < linha.entra_ate and linha.encosta - humano.aparencia.caminho(nome, de).x > longe:
		de += 0.01
	var ate: float = linha.ate
	var depois: float = fundura + linha.passa
	var gravada: float = (longe + depois) / ((ate - de) * humano.aparencia.duracao(nome))
	var ritmo := clampf(Vector2(humano.velocity.x, humano.velocity.z).length() / gravada, linha.ritmo[0], linha.ritmo[1])
	var mover := func(instante: float) -> Vector3:
		var frente := lerpf(-longe, depois, inverse_lerp(de, ate, instante))
		return ponto + rumo * frente + Vector3.UP * maxf(0.0, altura - linha.livra) * _por_cima(frente, 0.0)
	return {"mover": mover, "de": de, "ate": ate, "ritmo": ritmo, "embalo": rumo * gravada * ritmo}


## "pe" é onde a escada toca o chão, com +Z para o lado em que ela encosta.
func subir_escada(pe: Transform3D, altura: float, meia_largura: float) -> void:
	_na_escada(pe, altura, meia_largura, false)


func descer_escada(pe: Transform3D, altura: float, meia_largura: float) -> void:
	_na_escada(pe, altura, meia_largura, true)


## Correndo, mergulha e levanta mais à frente. Passa por baixo do que é baixo.
func rolar() -> void:
	_pelo_chao("rolar")


## Sem rumo, ou com ele para trás, é um salto de costas. Para os lados e para a frente, um rolamento curto.
func esquivar(rumo := Vector3.ZERO) -> void:
	if rumo == Vector3.ZERO or humano.animador.passo_em_guarda(humano.global_basis.inverse() * rumo) == "guarda_tras":
		_pelo_chao("esquivar")
	else:
		humano.passo.fixar_giro(atan2(rumo.x, rumo.z))
		_pelo_chao("esquivar_rolando", rumo.normalized())


## Ninguém acerta quem está no meio de uma manobra. A esquiva só livra no começo.
func imune() -> bool:
	return preso() and _tempo < _regra("imune")


## A esquiva já serviu, e dá para defender ou golpear.
func pode_sair() -> bool:
	return preso() and falta_para_sair() <= 0.0


func falta_para_sair() -> float:
	return _regra("defende_em") - _tempo


## Um número da linha desta manobra, ou INF.
func _regra(qual: String) -> float:
	return _linha(_passo.get("acao", "")).get(qual, INF)


## Devolve quanto demora até as mãos chegarem ao chão.
func abaixar() -> float:
	if not humano.aparencia.sabe("abaixar"):
		return 0.0
	_comecar([{"acao": "abaixar"}])
	return _dura


## Pegar e pôr: anda até "chega", se for um lugar, e o resto quem faz é "guia", chamada a cada passo da física até devolver que acabou. Ver Pega.
func pegar(chega: Vector3, rapidez: float, guia: Callable) -> void:
	var passos: Array[Dictionary] = [{"acao": "pegar", "guia": guia}]
	if chega.is_finite():
		passos.push_front({"acao": "pegar", "chega": chega, "rapidez": rapidez})
	_comecar(passos)


func cancelar() -> void:
	if preso():
		_passos.clear()
		if _passo.has("chega"):
			set_physics_process(false)
			acabou.emit()
		elif _passo.has("ritmos"):
			_largar()
		else:
			_acabar()


# ---------- montar os passos

## O caminho gravado, com o obstáculo no lugar certo: até encostar, vai a distância de verdade, e depois, o que falta para passar.
## O que passa por cima, sem subir, ganha altura se o obstáculo for mais alto que o do movimento gravado, que "livra" na tabela.
func _pelo_caminho(acao: String, ponto: Vector3, rumo: Vector3, altura: float, fundura := 0.0, longe := -1.0) -> Callable:
	var encosta: float = tabela[acao].encosta
	var depois: float = fundura + tabela[acao].passa
	var antes := encosta if longe < 0.0 else longe
	var aparencia := humano.aparencia
	var fim := aparencia.caminho(acao, 1.0)
	var a_mais := maxf(0.0, altura - tabela[acao].livra) if tabela[acao].has("livra") else 0.0
	return func(andamento: float) -> Vector3:
		var agora := aparencia.caminho(acao, andamento)
		var frente := agora.x * antes / encosta if agora.x < encosta else antes + (agora.x - encosta) / (fim.x - encosta) * depois
		var sobe := agora.y * altura / fim.y if fim.y > 0.0 else a_mais * _por_cima(agora.x, encosta)
		return ponto + rumo * (frente - antes) + Vector3.UP * sobe


## A mão pousa na beirada e fica onde pousou. "maos" diz, para cada uma, de que ponto a que ponto do movimento, de 0 a 1.
## "pousa" é como ela pousa, neste corpo: "para_fora", quantos graus os dedos se viram para o lado dela; "cotovelo", para onde ele aponta, para fora, para cima e para a frente; "larga", a quantos metros do corpo depois da beirada ela sai do lugar; e "pulso", até quantos graus ele dobra, apoiado e já solto. Sem isto, os dedos ficam para a frente, e o corpo que passa quebra o pulso para trás.
func _na_beirada(linha: Dictionary, beirada: Vector3, rumo: Vector3) -> Callable:
	var maos: Dictionary = linha.maos
	var pousa: Dictionary = linha.get("pousa", {})
	var de_lado := Vector3.UP.cross(rumo)
	var pousou: Dictionary[String, float] = {}
	return func(lado: String, mao: Vector3) -> Dictionary:
		if not maos.has(lado):
			return {}
		var agora := _instante()
		var folga := TEMPO_DA_MAO / _dura
		var peso := smoothstep(maos[lado][0] - folga, maos[lado][0], agora) * (1.0 - smoothstep(maos[lado][1], maos[lado][1] + folga, agora))
		if agora < maos[lado][0] or not pousou.has(lado):
			pousou[lado] = (mao - beirada).dot(de_lado)
		var contato := {"ponto": beirada + rumo * DEPOIS_DA_BEIRADA + de_lado * pousou[lado], "palma": Vector3.DOWN, "peso": peso,
				"dedos": rumo.rotated(Vector3.UP, deg_to_rad(pousa.get("para_fora", 0.0)) * Braco.LADOS[lado])}
		if not pousa.is_empty():
			# ao largar, ela sobe e vai com o corpo, com o pulso solto: caindo dali, atravessaria o que está embaixo
			var passou := maxf(0.0, (humano.global_position - beirada).dot(rumo) - pousa.larga)
			contato.ponto += rumo * passou + Vector3.UP * minf(passou * SOBE_AO_LARGAR, SOBE_ATE)
			contato.pulso = lerpf(pousa.pulso[0], pousa.pulso[1], smoothstep(0.0, SOLTA_O_PULSO, passou))
			contato.cotovelo = de_lado * pousa.cotovelo[0] * Braco.LADOS[lado] + Vector3.UP * pousa.cotovelo[1] + rumo * pousa.cotovelo[2]
		return contato


## Nos degraus, o movimento já põe a mão no lugar. Acima do último não há degrau, e ela segura a vara, por fora.
func _nas_varas(pe: Transform3D, altura: float, meia_largura: float) -> Callable:
	return func(lado: String, mao: Vector3) -> Dictionary:
		var daqui := pe.affine_inverse() * mao
		var fora: float = Braco.LADOS[lado]
		var peso := smoothstep(0.0, ACIMA_DO_DEGRAU, daqui.y - altura) * (1.0 - smoothstep(LONGE_DA_VARA.x, LONGE_DA_VARA.y, absf(daqui.z)))
		return {"ponto": pe * Vector3(fora * meia_largura, daqui.y, 0.0), "palma": pe.basis * Vector3(-fora, 0, 0), "dedos": pe.basis * Vector3.BACK, "peso": peso}


## De 0 a 1: quanto o corpo está em cima do obstáculo. Começa um metro antes e acaba pouco depois.
static func _por_cima(frente: float, encosta: float) -> float:
	return sin(PI * clampf((frente - encosta + LARGURA_DO_SALTO.x) / (LARGURA_DO_SALTO.x + LARGURA_DO_SALTO.y), 0.0, 1.0))


## O movimento de subir acaba onde o do topo começa, e o do topo tem o último degrau como medida. Por isso, em uma escada de outra altura, ele começa mais adiante ou mais atrás.
func _na_escada(pe: Transform3D, altura: float, meia_largura: float, descendo: bool) -> void:
	if not humano.aparencia.levam.has("topo_da_escada"):
		humano.fala.dizer(Textos.de("falas.nao_sei_escada"))
		return
	var rumo := pe.basis.z.normalized()
	humano.passo.fixar_giro(atan2(rumo.x, rumo.z))
	if _escalada.sabe():
		_comecar(_escalada.da_escada(pe, altura, descendo))
		return
	var do_topo := humano.aparencia.caminho("topo_da_escada", 1.0).y
	var comeco: Vector3 = pe.origin - rumo * tabela.topo_da_escada.encosta 
	var primeiro: float = tabela.subir_escada.comeca
	var sobe: float = altura - do_topo - primeiro
	var dura := sobe / humano.velocidade_na_escada
	var apoio := _nas_varas(pe, altura, meia_largura)
	var degraus := {
		"acao": "subir_escada", "ao_contrario": descendo, "dura": dura, "apoio": apoio,
		"desde": fposmod(-dura * tabela.subir_escada.ritmo / humano.aparencia.duracao("subir_escada"), 1.0),
		"mover": func(andamento: float) -> Vector3: return comeco + Vector3.UP * (primeiro + sobe * andamento) * smoothstep(0.0, DO_CHAO, andamento),
	}
	var topo := {"acao": "topo_da_escada", "ao_contrario": descendo, "mover": _pelo_caminho("topo_da_escada", pe.origin + Vector3.UP * (altura - do_topo), rumo, do_topo), "apoio": apoio}
	if descendo:
		_comecar([topo, degraus])
	else:
		_comecar([degraus, topo])


func _pelo_chao(acao: String, rumo := humano.global_basis.z) -> void:
	var linha := _linha(acao)
	if humano.aparencia.levam.has(_movimento(acao)):
		_comecar([{"acao": acao, "pelo_chao": rumo * linha.get("estica", 1.0), "ate": linha.get("ate", 1.0)}])
		humano.estatura.encolher(true)


# ---------- fazer

func _comecar(passos: Array[Dictionary]) -> void:
	humano.uso.interromper()
	humano.frear()
	_passos = passos
	set_physics_process(true)
	_proximo()


func _proximo() -> void:
	_passo = _passos.pop_front()
	_tempo = 0.0
	_andou = 0.0
	_de_onde = humano.global_position
	if _passo.has("chega") or _passo.has("guia"):
		return
	if _passo.has("ritmos"):
		_comecar_a_guiar()
		return
	var feito := humano.animador.fazer(_movimento(_passo.acao), _passo.get("ritmo", _linha(_passo.acao).ritmo), _passo.get("ao_contrario", false), _passo.get("desde", _passo.get("de", 0.0)))
	humano.aparencia.apoiar_maos(_passo.get("apoio", Callable()), _passo.get("parede"))
	_dura = _passo.get("dura", feito * (_passo.get("ate", 1.0) - _passo.get("de", 0.0)))


## Em que ponto do movimento gravado ela está, de 0 a 1.
func _instante() -> float:
	return lerpf(_passo.get("de", 0.0), _passo.get("ate", 1.0), minf(_tempo / _dura, 1.0)) if _dura > 0.0 else 0.0


func _physics_process(delta: float) -> void:
	_tempo += delta
	if _passo.has("guia"):
		humano.passo.virar_aos_poucos(delta)
		if _passo.guia.call(delta):
			_acabar()
		return
	if _passo.has("chega") or _passo.has("ritmos"):
		humano.passo.virar_aos_poucos(delta)
		if _chegar(delta) if _passo.has("chega") else _guiar(delta):
			if _passos.is_empty():
				_largar()
			else:
				_proximo()
		return
	var ao_contrario: bool = _passo.get("ao_contrario", false)
	var andamento := _instante()
	if ao_contrario:
		andamento = 1.0 - andamento
	if _passo.has("mover"):
		# começa de onde a pessoa está, e encosta aos poucos no caminho certo
		var certo: Vector3 = _passo.mover.call(andamento)
		var inicio: Vector3 = _passo.mover.call(1.0 if ao_contrario else _passo.get("de", 0.0))
		humano.global_position = (_de_onde + certo - inicio).lerp(certo, smoothstep(0.0, 1.0, _tempo / TEMPO_PARA_ENCOSTAR))
	elif _passo.has("pelo_chao"):
		var andou := humano.aparencia.caminho(_movimento(_passo.acao), andamento).x
		humano.velocity = _passo.pelo_chao * (andou - _andou) / delta
		humano.move_and_slide() # sobe o degrau baixo do chão, que segurava a esquiva no lugar
		humano.velocity = Vector3.ZERO
		_andou = andou
	humano.passo.virar_aos_poucos(delta)
	if pode_sair():
		humano.luta.atender()
		if not preso():
			return
	if _tempo < _dura and not _pode_sair_andando():
		return
	if _passos.is_empty():
		_acabar()
	else:
		_proximo()


# ---------- escalada: os passos que a Escalada monta

func fazendo(mover: Callable) -> bool:
	return preso() and _passo.get("mover", Callable()) == mover


## Onde esta ponta, Fingers ou Toe, vai estar quando a entrada acabar.
func ponta(osso: String) -> Vector3:
	return _passo.pontas[osso]


## Em que ponto do movimento ela está. Na escada, conta as voltas, e pode ser negativo.
func instante() -> float:
	return _ponto


## De 0 a 1: do lugar em que ela estava até onde o movimento começa.
func entrando() -> float:
	return minf(_tempo / _passo.segundos, 1.0) if _passo.has("segundos") else 1.0


## Em que parte da entrada o pé larga o chão.
func pe_sai() -> float:
	return _passo.pe_sai


## Vem andando até o obstáculo.
func _chegar(delta: float) -> bool:
	var rumo := humano.global_basis.inverse() * (_passo.chega - humano.global_position as Vector3)
	humano.global_position = humano.global_position.move_toward(_passo.chega, _passo.rapidez * delta)
	humano.animador.encarando = humano.anda_de_lado and _passo.get("de_lado", false) # quem sabe andar de lado não tira os olhos do obstáculo
	humano.animador.mover(_passo.rapidez, false, rumo)
	return humano.global_position.is_equal_approx(_passo.chega)


func _comecar_a_guiar() -> void:
	var aparencia := humano.aparencia
	aparencia.emendar(_passo.get("emenda", 0.0))
	aparencia.soltar_os_pes()
	humano.animador.fazer(_passo.movimento)
	_ponto = _passo.de
	aparencia.por_no_ponto(_passo.movimento, _ponto, _passo.ate < _passo.de)
	var daqui := humano.global_position
	var vira := Basis(Vector3.UP, atan2(_passo.rumo.x, _passo.rumo.z)) * humano.global_basis.inverse()
	_passo.pontas = {}
	for osso: String in ["Fingers.L", "Fingers.R", "Toe.L", "Toe.R"]:
		_passo.pontas[osso] = _passo.mover.call(_ponto) + vira * (aparencia.junta(osso) - daqui)
	aparencia.apoiar_maos(_passo.maos, _passo.parede)
	aparencia.apoiar_pes(_passo.pes)
	for lado: String in Braco.LADOS:
		aparencia.fechar_a_mao(lado, _passo.get("pegada", {}))


## Anda no movimento, no ritmo de cada parte dele, e leva o corpo. Devolve se acabou.
func _guiar(delta: float) -> bool:
	var animacoes := humano.aparencia.animacoes
	if entrando() < 1.0:
		animacoes.speed_scale = 0.0
		humano.global_position = _passo.entra.call(_de_onde, entrando())
		return false
	var ritmo := Escalada.na_reta(_passo.ritmos, _ponto)
	_ponto = move_toward(_ponto, _passo.ate, ritmo * delta / humano.aparencia.duracao(_passo.movimento))
	animacoes.speed_scale = ritmo
	humano.global_position = _passo.mover.call(_ponto)
	return _ponto == _passo.ate or (_passo.has("para") and _ponto >= (_passo.solta if _quer_seguir() else _passo.para))


func _quer_seguir() -> bool:
	return humano.direcao.dot(_passo.rumo) > 0.5


## No alto, ou de volta ao chão: quem quer seguir sai andando, sem parar.
func _largar() -> void:
	set_physics_process(false)
	acabou.emit()
	var aparencia := humano.aparencia
	aparencia.apoiar_maos(Callable())
	aparencia.apoiar_pes(Callable())
	for lado: String in Braco.LADOS:
		aparencia.fechar_a_mao(lado, {})
	var segue: bool = _passo.ate > _passo.de and _quer_seguir()
	aparencia.emendar(Escalada.tabela.emenda.andando if segue else Escalada.tabela.emenda.parado)
	if segue:
		humano.velocity = _passo.rumo * humano.passo.velocidade_maxima()
		humano.animador.terminar_andando(humano.velocity.length(), _passo.sai)
	else:
		humano.animador.terminar()


# ---------- como acaba

## Já está quase em pé, e quer ir para algum lugar.
func _pode_sair_andando() -> bool:
	return humano.no_embalo and _instante() >= _regra("solta") and humano.direcao != Vector3.ZERO


func _acabar() -> void:
	if _pode_sair_andando():
		_passo.embalo = humano.global_basis.z * humano.velocidade_andando
	var embalo: Vector3 = _passo.get("embalo", Vector3.ZERO) if _tempo >= _dura or _pode_sair_andando() else Vector3.ZERO # interrompida no meio, para
	set_physics_process(false)
	acabou.emit()
	humano.estatura.encolher(false)
	humano.aparencia.apoiar_maos(Callable())
	if embalo != Vector3.ZERO and not humano.agachado:
		humano.velocity = embalo
		humano.animador.terminar_andando(humano.velocity.length(), _linha(_passo.acao).sai)
	else:
		humano.animador.terminar()


# ---------- medir

## A altura do que está neste ponto, a partir dos pés da pessoa.
func _altura_em(ponto: Vector3) -> float:
	var chao := _raio_sem_gente(ponto + Vector3.UP * (MAIS_ALTO + 0.05), Vector3.DOWN * (MAIS_ALTO + 1.5))
	return chao.position.y - humano.global_position.y if not chao.is_empty() else -9.0


func _raio(de: Vector3, rumo: Vector3, fora: Array[RID] = []) -> Dictionary:
	var consulta := PhysicsRayQueryParameters3D.create(de, de + rumo, 1, fora + [humano.get_rid()])
	return humano.get_world_3d().direct_space_state.intersect_ray(consulta)


## O tamanho do obstáculo não muda com quem está em cima dele. Se há lugar para mais um, quem diz é o cabe_em.
func _raio_sem_gente(de: Vector3, rumo: Vector3) -> Dictionary:
	var fora: Array[RID] = []
	var achou := _raio(de, rumo)
	while not achou.is_empty() and achou.collider is Humano:
		fora.append(achou.rid)
		achou = _raio(de, rumo, fora)
	return achou
