extends Rotina
## Leva, uma por vez, todas as caixas de um lugar para outro. Várias pessoas com a mesma ordem
## dividem o serviço: cada caixa e cada vaga é reservada por quem vai usá-la.

const TIPO := "caixa"
## A pessoa para antes da vaga e pousa a caixa à frente dela.
const DISTANCIA_DE_SOLTAR := 0.55
const TENTATIVAS := 4

var de: Lugar
var para: Lugar

var _indo_pegar: Carregavel
var _vaga: Variant
var _falhas := 0
var _entregues := 0


func decidir(cabeca: Cabeca) -> void:
	if not is_instance_valid(de) or not is_instance_valid(para) or not de.is_inside_tree() or not para.is_inside_tree():
		cabeca.desistir(Textos.de("falas.lugar_sumiu"))
	elif cabeca.humano.carregador.esta_carregando():
		_entregar(cabeca)
	else:
		cabeca.humano.carregador.soltar() # o que tinha em uma das mãos
		_buscar(cabeca)


func _buscar(cabeca: Cabeca) -> void:
	_largar_vaga(cabeca)
	var livres := de.soltos(TIPO).filter(func(caixa: Carregavel) -> bool: return caixa.pegar.esta_livre(cabeca.humano) and not para.contem(caixa.global_position))
	if livres.is_empty():
		if _entregues > 0:
			cabeca.concluir(Textos.de("falas.pronto"))
		else:
			cabeca.desistir(Textos.de("falas.sem_caixas", [de.nome]))
		return
	livres.sort_custom(func(a: Carregavel, b: Carregavel) -> bool:
		return cabeca.pernas.distancia_ate(a.global_position) < cabeca.pernas.distancia_ate(b.global_position))
	_indo_pegar = livres[0]
	cabeca.usar(_indo_pegar.pegar)


func _entregar(cabeca: Cabeca) -> void:
	_indo_pegar = null
	if _vaga == null:
		_vaga = para.reservar_vaga(cabeca.humano)
	if _vaga == null:
		cabeca.humano.carregador.soltar()
		cabeca.desistir(Textos.de("falas.nao_cabe_nada", [para.nome]))
	elif cabeca.pernas.distancia_ate(_vaga) > DISTANCIA_DE_SOLTAR + 0.15:
		cabeca.ir_ate(_vaga, DISTANCIA_DE_SOLTAR)
	elif cabeca.pernas.esta_de_frente_para(_vaga):
		cabeca.humano.carregador.pousar_em(_vaga) # a vaga só é liberada no próximo passo, com a caixa já no chão
		_entregues += 1
	else:
		cabeca.humano.olhar_para(_vaga)


## Outra pessoa pegou a caixa antes: não vai atrás dela.
func durante(cabeca: Cabeca, _delta: float) -> void:
	if _indo_pegar != null and (not is_instance_valid(_indo_pegar) or _indo_pegar.dono != null):
		cabeca.parar()


func ao_terminar(cabeca: Cabeca, resultado: Cabeca.Resultado) -> void:
	if resultado == Cabeca.Resultado.FEZ:
		_falhas = 0
	elif resultado != Cabeca.Resultado.INTERROMPIDO:
		_falhas += 1
		_largar_vaga(cabeca) # tenta outra
	if _falhas >= TENTATIVAS:
		sem_saida(cabeca, "indo")


func ao_sair(cabeca: Cabeca) -> void:
	_largar_vaga(cabeca)


func _largar_vaga(cabeca: Cabeca) -> void:
	_vaga = null
	if is_instance_valid(para):
		para.liberar_vaga(cabeca.humano)


func pausa(_humano: Humano) -> float:
	return Carregavel.TEMPO_PARA_POUSAR + 0.1


func pedido() -> String:
	return Textos.de("ordens.leve_caixas", [de.nome, para.nome])


func resposta() -> String:
	return Textos.de("falas.levo", [de.nome, para.nome])


func guardar(mundo: Mundo) -> Dictionary:
	return {"de": mundo.id_de(de), "para": mundo.id_de(para), "entregues": _entregues}


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	de = mundo.item_de(int(estado.de)) as Lugar
	para = mundo.item_de(int(estado.para)) as Lugar
	_entregues = int(estado.entregues)
	return de != null and para != null
