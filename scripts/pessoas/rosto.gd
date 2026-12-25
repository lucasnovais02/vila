class_name Rosto
extends Node
## Escolhe a expressão pelo que acontece com a pessoa: vale a primeira situação verdadeira da lista em dados/expressoes.json, como no Wind Waker.
## Só existe em quem tem "expressoes" e uma cabeça que sabe mostrá-las. A forma de cada uma é da Expressao.

## O nome da forma que o rosto mostra agora.
var agora := Expressao.NEUTRA

var _humano: Humano
var _aparencia: Aparencia
var _partes: Array[Vector4] = Expressao.forma(Expressao.NEUTRA)
## O desenho já chegou na forma de agora, e não há o que mudar.
var _chegou := false
var _relogio := 0.0
var _vida := Vida.TOTAL
## Até quando dói, e até quando a cara de luta fica depois dela.
var _doi_ate := 0.0
var _lutou_ate := 0.0
## Os olhos vão antes da cabeça e, parados, dão um pulinho de vez em quando, como os da Scarlet (npc_z05): ver "olhos" na tabela.
var _olhos := Vector2.ZERO
var _pulinho := Vector2.ZERO
var _proximo_pulinho := 0.0
## O que cada nome de situação da tabela quer dizer.
var _verdade: Dictionary[String, Callable] = {
	"morta": func() -> bool: return _humano.vida.morta(),
	"apanhou": func() -> bool: return _relogio < _doi_ate or _humano.tombo.no_chao(),
	"caindo": func() -> bool: return not _humano.is_on_floor() and _humano.velocity.y < -float(_tabela().caindo_a),
	"golpeando": func() -> bool: return _humano.luta.golpeando(),
	"gesto": func() -> bool: return _tabela().gestos.has(_humano.animador.gesto()),
	"lutando": func() -> bool: return _relogio < _lutou_ate,
	"falando": func() -> bool: return _humano.fala.mexe_a_boca(),
	"cansada": func() -> bool: return _humano.vida.atual <= int(_tabela().cansada_com),
}


## Fora da tela, o rosto só se confere de tantos em tantos passos.
const PASSOS_SEM_VER := 6

## Segundos desde que o rosto se mexeu.
var _sem_mexer := 0.0


func _init(de_quem: Humano) -> void:
	name = "Rosto"
	_humano = de_quem


func _physics_process(delta: float) -> void:
	_relogio += delta
	_sem_mexer += delta
	if _humano.pausa.parada() and not _humano.minha_vez(PASSOS_SEM_VER):
		return
	delta = _sem_mexer
	_sem_mexer = 0.0
	if _humano.vida.atual < _vida:
		_doi_ate = _relogio + _tabela().doi_por
	_vida = _humano.vida.atual
	if _humano.luta.em_guarda:
		_lutou_ate = _relogio + _tabela().luta_fica
	var antes := agora
	agora = _escolher()
	if agora != antes or not _chegou or _aparencia != _humano.aparencia:
		_mostrar(Expressao.forma(agora), delta)
	if _aparencia.com_iris:
		_mexer_os_olhos(delta)


func _escolher() -> String:
	for situacao: Dictionary in _tabela().situacoes:
		if _verdade[situacao.quando].call():
			var formas: Array = [_tabela().gestos[_humano.animador.gesto()]] if situacao.quando == "gesto" else situacao.formas
			return formas[int(_relogio / float(_tabela().boca_troca)) % formas.size()]
	return Expressao.NEUTRA


## Vai de uma forma a outra em um instante. A força só se apaga quando o desenho já chegou no lugar do pintado.
func _mostrar(quer: Array[Vector4], delta: float) -> void:
	_aparencia = _humano.aparencia
	_chegou = true
	for i in quer.size():
		var alvo := quer[i]
		if i == quer.size() - 1:
			alvo.w = _partes[i].w # a força não anda aos poucos
		_partes[i] = _partes[i].lerp(alvo, minf(delta / float(_tabela().troca), 1.0))
		_chegou = _chegou and _partes[i].distance_to(alvo) < 0.02
	if _chegou:
		_partes = quer
	else:
		_partes[-1].w = 1.0
	_aparencia.expressar(_partes)


func _mexer_os_olhos(delta: float) -> void:
	var t: Dictionary = Expressao.tabela.olhos
	if _relogio >= _proximo_pulinho:
		_proximo_pulinho = _relogio + randf_range(t.pulinho_entre[0], t.pulinho_entre[1])
		_pulinho = Vector2(randf_range(-1.0, 1.0) * t.pulinho[0], randf_range(-1.0, 1.0) * t.pulinho[1]) if randf() < 0.5 and not _humano.luta.em_guarda else Vector2.ZERO
	var quer := _aparencia.falta_virar() * float(t.por_radiano) + _pulinho
	quer = Vector2(clampf(quer.x, -t.lado, t.lado), clampf(quer.y, -t.baixo, t.cima))
	var antes := _olhos
	_olhos = _olhos.lerp(quer, 1.0 - exp(-float(t.rapidez) * delta))
	if _olhos.distance_to(antes) > 0.002:
		_aparencia.mover_os_olhos(_olhos)
	else:
		_olhos = antes


static func _tabela() -> Dictionary:
	return Expressao.tabela.escolha
