extends Rotina
## Leva, uma por vez, todas as caixas de um lugar para outro. Várias pessoas com a mesma ordem
## dividem o serviço: cada caixa e cada vaga é reservada por quem vai usá-la.

const TIPO := "caixa"
## A pessoa para antes da vaga e pousa a caixa à frente dela.
const DISTANCIA_DE_SOLTAR := 0.55
const TENTATIVAS := 4

var de: Lugar
var para: Lugar

var _vaga: Variant
var _falhas := 0
var _entregues := 0


func decidir(cabeca: Cabeca) -> void:
	if not is_instance_valid(de) or not is_instance_valid(para) or not de.is_inside_tree() or not para.is_inside_tree():
		cabeca.desistir("O lugar não existe mais.")
	elif cabeca.humano.carregador.esta_carregando():
		_entregar(cabeca)
	else:
		cabeca.humano.carregador.soltar() # o que tinha em uma das mãos
		_buscar(cabeca)


func _buscar(cabeca: Cabeca) -> void:
	_largar_vaga(cabeca)
	var livres := de.soltos(TIPO).filter(func(caixa: Carregavel) -> bool: return caixa.pegar.esta_livre(cabeca.humano))
	if livres.is_empty():
		cabeca.desistir("Pronto!" if _entregues > 0 else "Não há caixas em %s." % de.nome)
		return
	livres.sort_custom(func(a: Carregavel, b: Carregavel) -> bool:
		return cabeca.pernas.distancia_ate(a.global_position) < cabeca.pernas.distancia_ate(b.global_position))
	cabeca.usar(livres[0].pegar)


func _entregar(cabeca: Cabeca) -> void:
	if _vaga == null:
		_vaga = para.reservar_vaga(cabeca.humano)
	if _vaga == null:
		cabeca.humano.carregador.soltar()
		cabeca.desistir("Não cabe mais nada em %s." % para.nome)
	elif cabeca.pernas.distancia_ate(_vaga) > DISTANCIA_DE_SOLTAR + 0.15:
		cabeca.ir_ate(_vaga, DISTANCIA_DE_SOLTAR)
	elif cabeca.pernas.esta_de_frente_para(_vaga):
		cabeca.humano.carregador.pousar_em(_vaga) # a vaga só é liberada no próximo passo, com a caixa já no chão
		_entregues += 1
	else:
		cabeca.humano.olhar_para(_vaga)


func ao_terminar(cabeca: Cabeca, resultado: Cabeca.Resultado) -> void:
	if resultado == Cabeca.Resultado.FEZ:
		_falhas = 0
	elif resultado != Cabeca.Resultado.INTERROMPIDO:
		_falhas += 1
		_largar_vaga(cabeca) # tenta outra
	if _falhas >= TENTATIVAS:
		cabeca.humano.carregador.soltar()
		cabeca.desistir("Não consigo chegar.")


func ao_sair(cabeca: Cabeca) -> void:
	_largar_vaga(cabeca)


func _largar_vaga(cabeca: Cabeca) -> void:
	_vaga = null
	if is_instance_valid(para):
		para.liberar_vaga(cabeca.humano)


func pausa(_humano: Humano) -> float:
	return Carregavel.TEMPO_PARA_POUSAR + 0.1


func pedido() -> String:
	return "Leve as caixas de %s para %s." % [de.nome, para.nome]


func resposta() -> String:
	return "Levo de %s para %s." % [de.nome, para.nome]


func guardar(mundo: Mundo) -> Dictionary:
	return {"de": mundo.id_de(de), "para": mundo.id_de(para), "entregues": _entregues}


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	de = mundo.item_de(int(estado.de)) as Lugar
	para = mundo.item_de(int(estado.para)) as Lugar
	_entregues = int(estado.entregues)
	return de != null and para != null
