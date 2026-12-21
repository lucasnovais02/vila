class_name Manobra
extends Node
## Os movimentos do corpo todo que a pessoa escolhe fazer: pular uma cerca, subir em um muro ou escada, rolar, esquivar e abaixar para pegar.
## Nenhum obstáculo é conhecido aqui. Ela mede o que está na frente e escolhe o movimento pela altura.
## O caminho do corpo vem gravado no movimento, e é esticado ou encolhido para o tamanho de verdade.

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
const TEMPO_PARA_ENCOSTAR := 0.2
## No movimento gravado, quantos metros antes e depois do obstáculo o corpo já está no alto.
const LARGURA_DO_SALTO := Vector2(1.0, 0.8)

static var tabela: Dictionary = Tabela.ler(TABELA)

@export var humano: Humano

## Cada passo tem "acao". "mover" recebe o andamento, de 0 a 1, e diz onde o corpo fica. "pelo_chao" é o rumo de quem só desliza, e uma parede segura.
## "dura" troca a duração, e "ao_contrario" faz de trás para a frente.
var _passos: Array[Dictionary] = []
var _passo := {}
var _tempo := 0.0
var _dura := 0.0
var _de_onde := Vector3.ZERO
var _andou := 0.0


func _ready() -> void:
	set_physics_process(false)


func preso() -> bool:
	return is_physics_processing()


## Passa pelo que está na frente. Devolve falso se não há nada, ou se não é coisa de passar por cima.
func transpor() -> bool:
	var plano := _planejar()
	if plano.is_empty():
		return false
	humano.fixar_giro(atan2(plano.rumo.x, plano.rumo.z))
	_comecar([{"acao": plano.acao, "mover": plano.mover}])
	return true


## O caminho que o corpo faria se a pessoa passasse agora pelo que está na frente, ou o da manobra que está fazendo. Para os desenhos de conferência.
func prever(amostras := 16) -> PackedVector3Array:
	var pode := humano.pode_interagir() and not humano.carregador.esta_carregando()
	var mover: Callable = _passo.get("mover", Callable()) if preso() else _planejar().get("mover", Callable()) if pode else Callable()
	var pontos := PackedVector3Array()
	if mover.is_valid():
		for q in amostras + 1:
			pontos.append(mover.call(float(q) / amostras))
	return pontos


## Mede o que está na frente e escolhe como passar: {"acao", "rumo", "mover"}, ou vazio.
func _planejar() -> Dictionary:
	var rumo := humano.global_basis.z
	var face := _raio(humano.global_position + Vector3.UP * ALTURA_DA_PROCURA, rumo * ALCANCE)
	if face.is_empty() or not face.collider is StaticBody3D or -rumo.dot(face.normal) < 0.7:
		return {}
	rumo = -(face.normal as Vector3).slide(Vector3.UP).normalized()
	var ponto := Vector3(face.position.x, humano.global_position.y, face.position.z)
	if not _raio(humano.global_position + Vector3.UP * (MAIS_ALTO + 0.1), rumo * ALCANCE).is_empty():
		return {}
	var altura := _altura_em(ponto + rumo * 0.03)
	if altura < BAIXO or altura > MAIS_ALTO:
		return {}
	if altura <= CERCA:
		for fundura in FINAS:
			var chegada: Vector3 = ponto + rumo * (fundura + tabela.pular_cerca.passa)
			if absf(_altura_em(ponto + rumo * fundura)) < 0.3 and absf(_altura_em(chegada)) < 0.3 and humano.cabe_em(chegada):
				return _plano("pular_cerca", ponto, rumo, altura, fundura, ponto.distance_to(humano.global_position))
	var acao := "subir_parede" if altura <= MURO else "subir_na_beirada"
	if not humano.cabe_em(ponto + rumo * tabela[acao].passa + Vector3.UP * altura):
		return {}
	return _plano(acao, ponto, rumo, altura)


func _plano(acao: String, ponto: Vector3, rumo: Vector3, altura: float, fundura := 0.0, longe := -1.0) -> Dictionary:
	if not humano.aparencia.levam.has(acao):
		return {}
	return {"acao": acao, "rumo": rumo, "mover": _pelo_caminho(acao, ponto, rumo, altura, fundura, longe)}


## "pe" é onde a escada toca o chão, com +Z para o lado em que ela encosta.
func subir_escada(pe: Transform3D, altura: float) -> void:
	_na_escada(pe, altura, false)


func descer_escada(pe: Transform3D, altura: float) -> void:
	_na_escada(pe, altura, true)


## Correndo, mergulha e levanta mais à frente. Passa por baixo do que é baixo.
func rolar() -> void:
	_pelo_chao("rolar")


func esquivar() -> void:
	_pelo_chao("esquivar")


## Devolve quanto demora até as mãos chegarem ao chão.
func abaixar() -> float:
	if not humano.aparencia.sabe("abaixar"):
		return 0.0
	_comecar([{"acao": "abaixar"}])
	return _dura


func cancelar() -> void:
	if preso():
		_passos.clear()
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


## De 0 a 1: quanto o corpo está em cima do obstáculo. Começa um metro antes e acaba pouco depois.
static func _por_cima(frente: float, encosta: float) -> float:
	return sin(PI * clampf((frente - encosta + LARGURA_DO_SALTO.x) / (LARGURA_DO_SALTO.x + LARGURA_DO_SALTO.y), 0.0, 1.0))


func _na_escada(pe: Transform3D, altura: float, descendo: bool) -> void:
	if not humano.aparencia.levam.has("topo_da_escada"):
		humano.fala.dizer("Não sei subir escada.")
		return
	var rumo := pe.basis.z.normalized()
	var do_topo := humano.aparencia.caminho("topo_da_escada", 1.0).y
	var comeco: Vector3 = pe.origin - rumo * tabela.topo_da_escada.encosta
	var sobe := altura - do_topo
	humano.fixar_giro(atan2(rumo.x, rumo.z))
	var degraus := {
		"acao": "subir_escada", "ao_contrario": descendo, "dura": sobe / humano.velocidade_na_escada,
		"mover": func(andamento: float) -> Vector3: return comeco + Vector3.UP * sobe * andamento,
	}
	var topo := {"acao": "topo_da_escada", "ao_contrario": descendo, "mover": _pelo_caminho("topo_da_escada", pe.origin + Vector3.UP * sobe, rumo, do_topo)}
	if descendo:
		_comecar([topo, degraus])
	else:
		_comecar([degraus, topo])


func _pelo_chao(acao: String) -> void:
	if humano.aparencia.levam.has(acao):
		_comecar([{"acao": acao, "pelo_chao": humano.global_basis.z}])
		humano.encolher(true)


# ---------- fazer

func _comecar(passos: Array[Dictionary]) -> void:
	humano.frear()
	_passos = passos
	set_physics_process(true)
	_proximo()


func _proximo() -> void:
	_passo = _passos.pop_front()
	_tempo = 0.0
	_andou = 0.0
	_de_onde = humano.global_position
	var feito := humano.animador.fazer(_passo.acao, tabela[_passo.acao].ritmo, _passo.get("ao_contrario", false))
	_dura = _passo.get("dura", feito)


func _physics_process(delta: float) -> void:
	_tempo += delta
	var ao_contrario: bool = _passo.get("ao_contrario", false)
	var andamento := minf(_tempo / _dura, 1.0)
	if ao_contrario:
		andamento = 1.0 - andamento
	if _passo.has("mover"):
		# começa de onde a pessoa está, e encosta aos poucos no caminho certo
		var certo: Vector3 = _passo.mover.call(andamento)
		var inicio: Vector3 = _passo.mover.call(1.0 if ao_contrario else 0.0)
		humano.global_position = (_de_onde + certo - inicio).lerp(certo, smoothstep(0.0, 1.0, _tempo / TEMPO_PARA_ENCOSTAR))
	elif _passo.has("pelo_chao"):
		var andou := humano.aparencia.caminho(_passo.acao, andamento).x
		humano.move_and_collide(_passo.pelo_chao * (andou - _andou))
		_andou = andou
	humano.virar_aos_poucos(delta)
	if _tempo < _dura:
		return
	if _passos.is_empty():
		_acabar()
	else:
		_proximo()


func _acabar() -> void:
	set_physics_process(false)
	humano.encolher(false)
	humano.animador.terminar()


# ---------- medir

## A altura do que está neste ponto, a partir dos pés da pessoa.
func _altura_em(ponto: Vector3) -> float:
	var chao := _raio(ponto + Vector3.UP * (MAIS_ALTO + 0.05), Vector3.DOWN * (MAIS_ALTO + 1.5))
	return chao.position.y - humano.global_position.y if not chao.is_empty() else -9.0


func _raio(de: Vector3, rumo: Vector3) -> Dictionary:
	var consulta := PhysicsRayQueryParameters3D.create(de, de + rumo, 1, [humano.get_rid()])
	return humano.get_world_3d().direct_space_state.intersect_ray(consulta)
