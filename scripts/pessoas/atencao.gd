class_name Atencao
extends Node
## Escolhe para onde a pessoa olha. A cabeça vai antes do corpo, como em gente: para o oponente, para quem fala,
## para onde vai virar, para quem está bem perto e, parada, para o que está em volta, de tempos em tempos.
## "Quem está bem perto" é um sensor de proximidade, ideia do dono: fixa o olhar, mas só se o pescoço alcança, e descansa de vez em quando. Quem vira a cabeça é o Olhar.
## Ideia do Overgrowth, sugerida pelo dono. Ver pesquisa.md.

## Decide poucas vezes por segundo: o Olhar suaviza o resto.
const DECISOES_POR_SEGUNDO := 10.0
## Procurar quem está perto custa mais: só de tempos em tempos.
const PROCURAS_POR_SEGUNDO := 2.0

@export var humano: Humano

## Para onde olha agora, ou null para a frente. É o que os desenhos de conferência mostram.
var ponto: Variant = null

## Quem a derrubou, ou quem ela derrubou, e quanto falta para os dois deixarem de se olhar. Conta depois de quem caiu ficar em pé.
var _rival: Humano
var _rival_falta := 0.0
var _em_quem: Node3D
var _ate := 0.0
var _relogio := 0.0
## A olhadela de agora: um ponto, quanto falta para acabar e quanto falta para a próxima.
var _olhadela: Variant = null
var _olhadela_falta := 0.0
var _proxima_olhadela := 0.0
var _sorte := RandomNumberGenerator.new()
## Lutando ou virando, a cabeça tem pressa.
var _com_pressa := false
## Quem o sensor de proximidade fixou, quanto falta fixando e quanto falta descansando.
var _fixado: Humano
var _fixando := 0.0
var _descansando := 0.0
var _procura := 0.0
var _achado: Humano


func _ready() -> void:
	_sorte.seed = get_instance_id()
	_proxima_olhadela = _sorte.randf_range(0.0, 3.0)


## Olha para alguém, durante um tempo.
func prestar(em: Node3D, segundos: float) -> void:
	_em_quem = em
	_ate = segundos


## Um derrubou o outro: até quem caiu ficar em pé, e um pouco depois, os dois se olham.
func lembrar(rival: Humano) -> void:
	_rival = rival
	_rival_falta = Olhar.tabela.depois_do_tombo_segundos


func _physics_process(delta: float) -> void:
	_relogio += delta
	# a curva não espera a próxima decisão: a cabeça precisa sair na frente do corpo
	var curva_comecou := not _com_pressa and absf(humano.passo.curva_que_falta()) > deg_to_rad(Olhar.tabela.graus_de_curva)
	if _relogio < 1.0 / DECISOES_POR_SEGUNDO and not curva_comecou:
		return
	_ate -= _relogio
	_rival_falta -= _relogio
	_olhadela_falta -= _relogio
	_proxima_olhadela -= _relogio
	_fixando -= _relogio
	_descansando -= _relogio
	_procura -= _relogio
	_relogio = 0.0
	_com_pressa = humano.luta.em_guarda or humano.manobra.preso() # escalando, a cabeça larga logo o que olhava, senão leva o peito junto
	ponto = _decidir()
	humano.aparencia.olhar_para(ponto, _com_pressa, humano.fala.ativa(), ponto != null and _olha_o_rival())
	if ponto != null and _olha_o_rival():
		_virar_para_o_rival()


func _decidir() -> Variant:
	var t: Dictionary = Olhar.tabela
	if humano.vida.morta() or humano.manobra.preso():
		return null
	if _olha_o_rival():
		_com_pressa = true
		var cabeca := _rival.aparencia.mira("cabeca") # caído, ela não está na altura de sempre
		return Vector3(cabeca.x, cabeca.y, cabeca.z)
	if humano.tombo.preso():
		return null
	var oponente := humano.luta.encarando()
	if oponente != null:
		return _olhos(oponente)
	if _ate > 0.0 and _no_mapa(_em_quem):
		return _olhos(_em_quem)
	var falando := _quem_fala(t.perto_para_ouvir)
	if falando != null:
		return _olhos(falando)
	var curva := humano.passo.curva_que_falta()
	if absf(curva) > deg_to_rad(t.graus_de_curva):
		_com_pressa = true
		return humano.global_position + Vector3.UP * t.altura_dos_olhos + Vector3.BACK.rotated(Vector3.UP, humano.rotation.y + curva) * 3.0
	var perto := _sensor(t)
	if perto != null:
		return _olhos(perto)
	return _olhar_em_volta(t)


## Quem já luta com outro não olha mais para quem derrubou. Quem morre não segura o olhar de ninguém.
func _olha_o_rival() -> bool:
	if not _no_mapa(_rival) or humano.vida.morta():
		return false
	if not _rival.vida.morta() and (humano.tombo.no_chao() or _rival.tombo.no_chao()):
		_rival_falta = Olhar.tabela.depois_do_tombo_segundos
	var encarado := humano.luta.encarando()
	return _rival_falta > 0.0 and (encarado == null or encarado == _rival) \
			and _rival.global_position.distance_to(humano.global_position) < Olhar.tabela.perto_para_reparar


## Derrubada pelas costas, levanta de costas para quem a derrubou: parada, vira o corpo para ele.
func _virar_para_o_rival() -> void:
	var rumo := (_rival.global_position - humano.global_position).slide(Vector3.UP)
	if not humano.tombo.preso() and humano.direcao == Vector3.ZERO and humano.global_basis.z.angle_to(rumo) > deg_to_rad(Olhar.tabela.graus_para_o_lado):
		humano.olhar_para(_rival.global_position)


## A pessoa mais perto que o pescoço alcança. Fixa um tempo e descansa um pouco, para não parecer que encara.
func _sensor(t: Dictionary) -> Humano:
	if _descansando > 0.0:
		return null
	if _procura <= 0.0:
		_procura = 1.0 / PROCURAS_POR_SEGUNDO
		_achado = _mais_perto(t.perto_para_fixar, deg_to_rad(t.graus_para_o_lado))
	var perto := _achado if _no_mapa(_achado) else null
	if perto != _fixado:
		_fixado = perto
		_fixando = _sorte.randf_range(t.fixar_segundos[0], t.fixar_segundos[1])
	if perto != null and _fixando <= 0.0:
		_fixado = null
		_descansando = _sorte.randf_range(t.descansar_segundos[0], t.descansar_segundos[1])
		return null
	return perto


## Parada, de vez em quando olha alguém por perto, ou só para um lado.
func _olhar_em_volta(t: Dictionary) -> Variant:
	if humano.direcao != Vector3.ZERO:
		return null
	if _olhadela != null and _olhadela_falta > 0.0:
		return _olhadela if _olhadela is Vector3 else _olhos(_olhadela) if _no_mapa(_olhadela) else null
	_olhadela = null
	if _proxima_olhadela > 0.0:
		return null
	_proxima_olhadela = _sorte.randf_range(t.entre_olhadelas_segundos[0], t.entre_olhadelas_segundos[1])
	_olhadela_falta = _sorte.randf_range(t.olhadela_segundos[0], t.olhadela_segundos[1])
	var alguem := _mais_perto(t.perto_para_reparar, PI)
	if alguem != null and _descansando <= 0.0 and _sorte.randf() < 0.6: # quem descansa não volta a olhar a mesma pessoa
		_olhadela = alguem
		return _olhos(alguem)
	var lado := deg_to_rad(_sorte.randf_range(-t.olhadela_graus, t.olhadela_graus))
	_olhadela = humano.global_position + Vector3.UP * (t.altura_dos_olhos - 0.3) + humano.global_basis.z.rotated(Vector3.UP, lado) * 4.0
	return _olhadela


## Quem foi apagado no Modo Editor ainda existe, para o Ctrl + Z. Sem tipo, porque quem foi liberado não passa por um.
func _no_mapa(quem: Variant) -> bool:
	return is_instance_valid(quem) and quem.is_inside_tree()


func _olhos(quem: Node3D) -> Vector3:
	return quem.global_position + Vector3.UP * Olhar.tabela.altura_dos_olhos


func _quem_fala(perto: float) -> Humano:
	for fala: Fala in get_tree().get_nodes_in_group(Fala.FALANDO):
		var outro := fala.get_parent() as Humano
		if outro != humano and fala.ativa() and outro.global_position.distance_to(humano.global_position) < perto:
			return outro
	return null


## A mais perto, até esta distância e este ângulo da frente.
func _mais_perto(perto: float, angulo: float) -> Humano:
	var escolhido: Humano = null
	var menor := perto
	for outro: Humano in get_tree().get_nodes_in_group(Humano.GRUPO):
		var rumo := (outro.global_position - humano.global_position).slide(Vector3.UP)
		if absf(rumo.x) > menor or absf(rumo.z) > menor: # longe demais, sem fazer conta
			continue
		var longe := rumo.length()
		if outro != humano and longe < menor and humano.global_basis.z.angle_to(rumo) <= angulo and not outro.vida.morta():
			menor = longe
			escolhido = outro
	return escolhido
