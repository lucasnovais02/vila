extends Rotina
## Procura uma pessoa, para na frente dela e diz algo. É a base do recado e do aviso.

const PERTO := 1.1
const TEMPO_DE_OUVIR := 1.8
## Se a pessoa não para de se virar, depois destas tentativas fala de onde estiver.
const TENTATIVAS_DE_FRENTE := 3

var destinatario: Humano

var _falou := false
var _tentativas := 0
## Cansou de procurar a frente dela: ao lado já serve.
var _serve_de_lado := false


func decidir(cabeca: Cabeca) -> void:
	if _desiste_da_pessoa(cabeca, destinatario):
		return
	if _falou:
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


func durante(cabeca: Cabeca, _delta: float) -> void:
	if _desiste_da_pessoa(cabeca, destinatario):
		return
	if _serve_de_lado and _ao_lado(cabeca):
		cabeca.parar() # "decidir" fala
	else:
		cabeca.pernas.mudar_destino(_frente_dela(cabeca)) # ela pode estar andando


func ao_terminar(cabeca: Cabeca, resultado: Cabeca.Resultado) -> void:
	if resultado != Cabeca.Resultado.SEM_CAMINHO:
		return
	if _ao_lado(cabeca):
		_serve_de_lado = true # não conseguiu dar a volta nela: fala dali mesmo
	elif not cabeca.pernas.tem_caminho(cabeca.humano.global_position, destinatario.global_position):
		sem_saida(cabeca, "indo")
	# com caminho no mapa, foi só alguém ou algo na frente: "decidir" tenta de novo, e quem sabe a hora de desistir é a Paciencia


func o_que_falta(cabeca: Cabeca) -> Array:
	if _falou or not is_instance_valid(destinatario) or not destinatario.is_inside_tree():
		return []
	if _ao_lado(cabeca):
		return ["ao_lado", destinatario, 0.0]
	return ["indo", destinatario, cabeca.falta_ate(destinatario.global_position)]


func sem_saida(cabeca: Cabeca, etapa: String) -> void:
	if etapa == "ao_lado":
		_serve_de_lado = true
	else:
		cabeca.desistir(Textos.de("falas.nao_chego_em", [destinatario.nome]))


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
	return rumo.dot(destinatario.global_basis.z) > 0.5 or _serve_de_lado or _tentativas >= TENTATIVAS_DE_FRENTE


func _ao_lado(cabeca: Cabeca) -> bool:
	return cabeca.pernas.distancia_ate(destinatario.global_position) <= PERTO + 0.5


## Um passo à frente da pessoa. Se ali há uma parede ou um banco, serve qualquer lado.
func _frente_dela(cabeca: Cabeca) -> Vector3:
	var frente := destinatario.global_position + destinatario.global_basis.z * PERTO
	return frente if cabeca.pernas.tem_caminho(cabeca.humano.global_position, frente) else destinatario.global_position
