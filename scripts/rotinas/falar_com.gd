extends Rotina
## Procura uma pessoa, para na frente dela e diz algo. É a base do recado e do aviso.

const PERTO := 1.1
const TEMPO_DE_OUVIR := 1.8
## Se a pessoa não para de se virar, depois destas tentativas fala de onde estiver.
const TENTATIVAS_DE_FRENTE := 3
## Segundos ao lado dela, tentando dar a volta. Depois disso, também fala de onde estiver.
const PACIENCIA_AO_LADO := 3.0

var destinatario: Humano

var _falou := false
var _tentativas := 0
var _ao_lado_ha := 0.0


func decidir(cabeca: Cabeca) -> void:
	if not is_instance_valid(destinatario) or not destinatario.is_inside_tree():
		cabeca.desistir("Não achei a pessoa.")
	elif destinatario.vida.morta():
		cabeca.desistir("%s não responde." % destinatario.nome)
	elif _falou:
		cabeca.humano.fala.calar() # para as duas falas não se embolarem
		depois_de_falar(cabeca)
	elif _esta_na_frente(cabeca):
		_falou = true
		cabeca.humano.olhar_para(destinatario.global_position)
		destinatario.cabeca.dar_atencao(cabeca.humano)
		cabeca.humano.fala.dizer(o_que_dizer())
	else:
		_tentativas += 1
		cabeca.ir_ate(_frente_dela(cabeca), 0.3)


func durante(cabeca: Cabeca, delta: float) -> void:
	if not is_instance_valid(destinatario):
		return
	_ao_lado_ha = _ao_lado_ha + delta if _ao_lado(cabeca) else 0.0
	if _ao_lado_ha < PACIENCIA_AO_LADO:
		cabeca.pernas.mudar_destino(_frente_dela(cabeca)) # ela pode estar andando
	else:
		_tentativas = TENTATIVAS_DE_FRENTE
		cabeca.pernas.mudar_destino(cabeca.humano.global_position)


func ao_terminar(cabeca: Cabeca, resultado: Cabeca.Resultado) -> void:
	if resultado != Cabeca.Resultado.SEM_CAMINHO:
		return
	if is_instance_valid(destinatario) and _ao_lado(cabeca):
		_tentativas = TENTATIVAS_DE_FRENTE # não conseguiu dar a volta nela: fala dali mesmo
	else:
		cabeca.desistir("Não consigo chegar em %s." % destinatario.nome)


func pausa(_humano: Humano) -> float:
	return TEMPO_DE_OUVIR if _falou else 0.1


func guardar(mundo: Mundo) -> Dictionary:
	return {"destinatario": mundo.id_de(destinatario)}


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	destinatario = mundo.item_de(int(estado.destinatario)) as Humano
	return destinatario != null


# ---------- o que cada conversa escreve

func o_que_dizer() -> String:
	return ""


func depois_de_falar(cabeca: Cabeca) -> void:
	cabeca.liberar()


# ---------- por dentro

func _esta_na_frente(cabeca: Cabeca) -> bool:
	if not _ao_lado(cabeca):
		return false
	var rumo := destinatario.global_position.direction_to(cabeca.humano.global_position).slide(Vector3.UP).normalized()
	return rumo.dot(destinatario.global_basis.z) > 0.5 or _tentativas >= TENTATIVAS_DE_FRENTE


func _ao_lado(cabeca: Cabeca) -> bool:
	return cabeca.pernas.distancia_ate(destinatario.global_position) <= PERTO + 0.5


## Um passo à frente da pessoa. Se ali há uma parede ou um banco, serve qualquer lado.
func _frente_dela(cabeca: Cabeca) -> Vector3:
	var frente := destinatario.global_position + destinatario.global_basis.z * PERTO
	return frente if cabeca.pernas.tem_caminho(cabeca.humano.global_position, frente) else destinatario.global_position
