extends "res://scripts/rotinas/tentar_erguer.gd"
## Ergue uma carga pesada com a ajuda de alguém e a leva até um lugar, dando a direção ao grupo.
## Se o jogador segurar junto, a direção é dele.

const PERTO := 0.35
const PRESA_POR := 5.0
## Já em cima do lugar, se algo impede de chegar ao meio dele, está bom assim.
const PRESA_NO_LUGAR_POR := 0.8
const TEMPO_ENTRE_PASSOS := 0.1
## Metros à frente em que procura algo no caminho, como uma caixa pequena, que não está no mapa de caminhos.
const OLHA_ATE := 1.2

var para: Lugar

var _rota := PackedVector3Array()
var _presa_ha := 0.0
## Por que lado está dando a volta em algo, e se está.
var _lado := 1.0
var _desviando := false


func decidir(cabeca: Cabeca) -> void:
	if is_instance_valid(carga) and not is_instance_valid(carga.guia):
		carga.guia = cabeca.humano
	if not is_instance_valid(para) or not para.is_inside_tree():
		cabeca.desistir("O lugar não existe mais.")
	elif not _na_direcao(cabeca):
		super(cabeca)
	elif Pernas.distancia_entre(carga.global_position, para.global_position) < PERTO:
		cabeca.desistir("Pronto!")
	else:
		_ja_subiu = true
		_guiar(cabeca)


func _na_direcao(cabeca: Cabeca) -> bool:
	return is_instance_valid(carga) and carga.is_inside_tree() and carga.erguida() and carga.quem_manda() == cabeca.humano


func _guiar(cabeca: Cabeca) -> void:
	if _rota.is_empty():
		_rota = _caminho(cabeca.humano)
		if _rota.is_empty():
			cabeca.desistir(_sem_caminho())
			return
	while _rota.size() > 1 and Pernas.distancia_entre(carga.global_position, _rota[0]) < PERTO:
		_rota.remove_at(0)
	cabeca.humano.direcao = _rumo_livre((_rota[0] - carga.global_position).slide(Vector3.UP))
	_presa_ha = _presa_ha + TEMPO_ENTRE_PASSOS if carga.rapidez() < 0.1 else 0.0
	if para.contem(carga.global_position):
		if _presa_ha > PRESA_NO_LUGAR_POR:
			cabeca.desistir("Pronto!")
	elif _presa_ha > PRESA_POR:
		cabeca.desistir("A caixa ficou presa.")


## Terminada a volta, a rota é refeita, porque o grupo já não está nela.
func _rumo_livre(falta: Vector3) -> Vector3:
	var rumo := falta.normalized()
	var livre := carga.desviar(rumo, minf(falta.length(), OLHA_ATE), _lado)
	if livre != rumo:
		_lado = signf(rumo.cross(livre).y)
	elif _desviando:
		_rota.clear()
	_desviando = livre != rumo
	return livre


func _caminhos(quem: Humano) -> Caminhos:
	return quem.get_tree().get_first_node_in_group(Caminhos.GRUPO)


func _caminho(quem: Humano) -> PackedVector3Array:
	return _caminhos(quem).rota_larga(carga.global_position, para.global_position)


func _sem_caminho() -> String:
	return "Não há caminho largo até %s." % para.nome


func impedimento(quem: Humano) -> String:
	if not is_instance_valid(carga) or not is_instance_valid(para) or not _caminhos(quem).sabe_do_grupo():
		return ""
	return _sem_caminho() if _caminho(quem).is_empty() else ""


func ao_sair(cabeca: Cabeca) -> void:
	cabeca.humano.direcao = Vector3.ZERO
	if is_instance_valid(carga) and carga.guia == cabeca.humano:
		carga.guia = null
	super(cabeca)


func pausa(humano: Humano) -> float:
	return TEMPO_ENTRE_PASSOS if carga.erguida() else super(humano)


func pedido() -> String:
	return "Leve a caixa grande para %s." % para.nome


func resposta() -> String:
	return "Vou tentar levar para %s." % para.nome


func guardar(mundo: Mundo) -> Dictionary:
	return super(mundo).merged({"para": mundo.id_de(para)})


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	para = mundo.item_de(int(estado.para)) as Lugar
	return super(estado, mundo) and para != null
