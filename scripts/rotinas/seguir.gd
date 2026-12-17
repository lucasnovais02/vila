extends Rotina
## Acompanha alguém sem ficar preso. As saídas vão da mais natural para a mais forçada:
## parar a uma distância confortável, correr se ficar para trás, desviar e pular (na Cabeca),
## avisar que ficou para trás e, só fora da tela, reaparecer perto.

const PERTO := 1.7
const LONGE := 2.6
const CORRER := 4.5
const PERDIDO := 14.0
const TEMPO_ATE_REAPARECER := 4.0
const TEMPO_ENTRE_AVISOS := 8.0

var lider: Humano

var _tempo_perdido := 0.0
var _ultimo_aviso := -TEMPO_ENTRE_AVISOS


func decidir(cabeca: Cabeca) -> void:
	if not is_instance_valid(lider) or not lider.is_inside_tree():
		cabeca.liberar()
		return
	if cabeca.pernas.distancia_ate(lider.global_position) > LONGE:
		cabeca.ir_ate(lider.global_position, PERTO)
	else:
		cabeca.humano.olhar_para(lider.global_position)


func durante(cabeca: Cabeca, delta: float) -> void:
	if not is_instance_valid(lider) or not lider.is_inside_tree():
		cabeca.liberar()
		return
	var distancia := cabeca.pernas.distancia_ate(lider.global_position)
	cabeca.humano.correndo = distancia > CORRER or (lider.correndo and distancia > LONGE)
	cabeca.pernas.mudar_destino(lider.global_position)
	_tempo_perdido = _tempo_perdido + delta if distancia > PERDIDO or cabeca.pernas.esta_presa() else 0.0
	if _tempo_perdido > TEMPO_ATE_REAPARECER:
		_resolver(cabeca)


func ao_terminar(cabeca: Cabeca, resultado: Cabeca.Resultado) -> void:
	cabeca.humano.correndo = false
	if resultado == Cabeca.Resultado.SEM_CAMINHO:
		_resolver(cabeca)


func pausa(_humano: Humano) -> float:
	return 0.2


func pedido() -> String:
	return "%s está te chamando." % lider.nome


func resposta() -> String:
	return "Vamos!"


func guardar(mundo: Mundo) -> Dictionary:
	return {"lider": mundo.id_de(lider)}


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	lider = mundo.item_de(int(estado.lider)) as Humano
	return lider != null


## Nunca reaparece à vista: se dá para ver um dos dois lugares, só avisa.
func _resolver(cabeca: Cabeca) -> void:
	var lugar: Variant = null if cabeca.pernas.esta_na_tela(cabeca.humano.global_position) else _lugar_escondido(cabeca)
	if lugar != null:
		cabeca.humano.aparecer_em(lugar)
		_tempo_perdido = 0.0
	elif Time.get_ticks_msec() / 1000.0 - _ultimo_aviso > TEMPO_ENTRE_AVISOS:
		_ultimo_aviso = Time.get_ticks_msec() / 1000.0
		cabeca.humano.fala.dizer("Espera aí!")


## O ponto mais próximo do líder que está fora da tela e de onde dá para chegar até ele.
func _lugar_escondido(cabeca: Cabeca) -> Variant:
	for raio in range(4, 30, 2):
		for lado in 12:
			var ponto := lider.global_position + Vector3.FORWARD.rotated(Vector3.UP, TAU * lado / 12.0) * raio
			if not cabeca.pernas.esta_na_tela(ponto) and cabeca.pernas.tem_caminho(ponto, lider.global_position):
				return ponto
	return null
