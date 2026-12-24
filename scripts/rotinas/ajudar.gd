extends Rotina
## Vai segurar uma carga pesada e fica nela. Depois que a carga sobe e volta ao chão, o serviço acabou.

const TEMPO_ENTRE_DECISOES := 1.0

var carga: CargaPesada
## Segundos que segura sozinha antes de cansar. Sorteada para cada pessoa: se fosse igual, duas que esperam
## uma pela outra desistiriam juntas, trocariam de caixa e continuariam esperando para sempre.
var paciencia := Paciencia.segundos_de("segurando")

var _ja_subiu := false
## Só acaba se continuar no chão por duas decisões seguidas: alguém pode estar só trocando de lado.
var _no_chao := false
var _alca: Alca
## Lados onde não deu para chegar, por ter algo encostado.
var _sem_acesso: Array[Alca] = []


func decidir(cabeca: Cabeca) -> void:
	if not is_instance_valid(carga) or not carga.is_inside_tree():
		cabeca.desistir(Textos.de("falas.caixa_sumiu"))
	elif _segurando(cabeca):
		if _ja_subiu and _no_chao and not carga.erguida():
			cabeca.concluir(Textos.de("falas.pronto"))
			return
		_ja_subiu = _ja_subiu or carga.erguida()
		_no_chao = not carga.erguida()
	elif cabeca.humano.carregador.item != null:
		cabeca.humano.carregador.soltar() # são precisas as duas mãos
	else:
		_alca = carga.alca_livre(cabeca.humano, _sem_acesso)
		if _alca != null:
			cabeca.usar(_alca)
		else:
			cabeca.desistir(Textos.de("falas.sem_onde_segurar") if _sem_acesso.is_empty() else Textos.de("falas.nao_chego"))


## Com o jogador ou um guia segurando, a direção é assunto deles, e ela aguenta o quanto for.
func o_que_falta(cabeca: Cabeca) -> Array:
	if not is_instance_valid(carga) or not carga.is_inside_tree():
		return []
	if not _segurando(cabeca):
		return super(cabeca)
	if carga.erguida():
		var manda := carga.quem_manda()
		return ["sem_rumo", carga, 0.0] if manda.cabeca.ligada and manda != carga.guia else []
	return [] if _ja_subiu else ["segurando", carga, 0.0, paciencia]


## Tenta por outro lado da caixa.
func tentar_de_outro_jeito(cabeca: Cabeca) -> void:
	_sem_acesso.append(_alca)
	cabeca.parar()


func sem_saida(cabeca: Cabeca, etapa: String) -> void:
	match etapa:
		"segurando":
			cansar(cabeca)
		"sem_rumo":
			cabeca.desistir(Textos.de("falas.sem_lugar_para_levar"))
		_:
			super(cabeca, etapa)


## Larga esta. Se outra pessoa está presa do mesmo jeito em outra caixa, vai ajudá-la, a não ser que tenha outros passos a cumprir.
func cansar(cabeca: Cabeca) -> void:
	for outra: CargaPesada in cabeca.get_tree().get_nodes_in_group(CargaPesada.GRUPO):
		if outra != carga and outra.espera_ajuda() and not cabeca.tem_lista():
			var ajuda := Rotina.criar("ajudar")
			ajuda.carga = outra
			cabeca.humano.fala.dizer(Textos.de("falas.vou_ajudar_ali"))
			cabeca.passar_para(ajuda)
			return
	cabeca.desistir(Textos.de("falas.cansei"))


func ao_terminar(_cabeca: Cabeca, resultado: Cabeca.Resultado) -> void:
	if resultado == Cabeca.Resultado.SEM_CAMINHO:
		_sem_acesso.append(_alca)


func ao_sair(cabeca: Cabeca) -> void:
	if _segurando(cabeca):
		cabeca.humano.ocupacao.soltar()


## Estar em um posto não basta: a pessoa pode estar sentada em um banco.
func _segurando(cabeca: Cabeca) -> bool:
	var alca := cabeca.humano.ocupacao.posto as Alca
	return alca != null and alca.carga == carga


func pausa(_humano: Humano) -> float:
	return TEMPO_ENTRE_DECISOES


func pedido() -> String:
	return Textos.de("ordens.ajude")


func resposta() -> String:
	return Textos.de("falas.vou_ajudar")


func guardar(mundo: Mundo) -> Dictionary:
	return {"carga": mundo.id_de(carga), "ja_subiu": _ja_subiu}


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	carga = mundo.item_de(int(estado.carga)) as CargaPesada
	_ja_subiu = estado.ja_subiu
	return carga != null
