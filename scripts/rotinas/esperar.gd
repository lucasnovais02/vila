extends Rotina
## Fica parada, aqui mesmo ou em um lugar com nome. Se precisar sair da frente de alguém, volta.

const PERTO := 0.2
## Até onde vale como estar na vaga: o mais longe que as Pernas dizem que chegaram, e um pouco.
const NA_VAGA := PERTO + Pernas.FOLGA_NO_FIM + 0.05

var onde: Lugar

var _vaga: Variant
var _avisou := false


func decidir(cabeca: Cabeca) -> void:
	if onde == null:
		return
	if not is_instance_valid(onde) or not onde.is_inside_tree():
		cabeca.desistir(Textos.de("falas.lugar_sumiu"))
	elif _vaga == null:
		_vaga = onde.reservar_vaga(cabeca.humano)
		if _vaga == null:
			cabeca.desistir(Textos.de("falas.nao_cabe_gente", [onde.nome]))
	elif cabeca.pernas.distancia_ate(_vaga) > NA_VAGA:
		cabeca.ir_ate(_vaga, PERTO)
	elif not _avisou:
		_avisou = true
		ao_chegar(cabeca)


## Avisa, e continua ali.
func ao_chegar(cabeca: Cabeca) -> void:
	cabeca.humano.fala.dizer(Textos.de("falas.cheguei", [onde.nome]))


func durante(cabeca: Cabeca, _delta: float) -> void:
	if _vaga != null and not (is_instance_valid(onde) and onde.is_inside_tree()):
		cabeca.parar() # o lugar foi apagado: "decidir" conta


func ao_terminar(cabeca: Cabeca, resultado: Cabeca.Resultado) -> void:
	if resultado == Cabeca.Resultado.SEM_CAMINHO and onde != null:
		sem_saida(cabeca, "indo")


## Na vaga, ou aqui mesmo, espera o quanto for preciso. Quase nela e ainda andando, não: há quem rodeie os últimos centímetros sem nunca pisar no ponto.
func o_que_falta(cabeca: Cabeca) -> Array:
	if _vaga == null:
		return []
	var falta := cabeca.pernas.distancia_ate(_vaga)
	if falta > NA_VAGA:
		return ["indo", onde, cabeca.falta_ate(_vaga)]
	return ["chegando", onde, falta] if cabeca.pernas.esta_andando() else []


func tentar_de_outro_jeito(cabeca: Cabeca) -> void:
	if not _serve_aqui(cabeca):
		super(cabeca)


func sem_saida(cabeca: Cabeca, _etapa: String) -> void:
	if not _serve_aqui(cabeca):
		cabeca.desistir(Textos.de("falas.nao_chego_em", [onde.nome]))


## Não alcança o ponto da vaga, mas está em cima do tapete, ou quase nela: a vaga passa a ser onde está.
func _serve_aqui(cabeca: Cabeca) -> bool:
	if _vaga == null or not is_instance_valid(onde) or not (onde.contem(cabeca.humano.global_position) or cabeca.pernas.distancia_ate(_vaga) <= NA_VAGA):
		return false
	_vaga = cabeca.humano.global_position
	cabeca.parar()
	return true


func ao_sair(cabeca: Cabeca) -> void:
	if is_instance_valid(onde):
		onde.liberar_vaga(cabeca.humano)


func pausa(_humano: Humano) -> float:
	return 0.5


func pedido() -> String:
	return Textos.de("ordens.espere_em", [onde.nome]) if onde != null else Textos.de("ordens.espere_aqui")


func resposta() -> String:
	return Textos.de("falas.vou_esperar", [onde.nome]) if onde != null else Textos.de("falas.eu_espero")


func guardar(mundo: Mundo) -> Dictionary:
	return {"onde": mundo.id_de(onde)} if onde != null else {}


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	onde = mundo.item_de(int(estado.get("onde", 0))) as Lugar
	return onde != null or not estado.has("onde")
