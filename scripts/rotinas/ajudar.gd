extends Rotina
## Vai segurar uma carga pesada e fica nela. Depois que a carga sobe e volta ao chão, o serviço acabou.

const TEMPO_ENTRE_DECISOES := 1.0
## Sorteada para cada pessoa. Se fosse igual, duas que esperam uma pela outra desistiriam juntas,
## trocariam de caixa e continuariam esperando para sempre.
const PACIENCIA_MINIMA := 20.0
const PACIENCIA_MAXIMA := 40.0

var carga: CargaPesada
## Segundos que segura sozinha antes de cansar.
var paciencia := randf_range(PACIENCIA_MINIMA, PACIENCIA_MAXIMA)

var _ja_subiu := false
## Só acaba se continuar no chão por duas decisões seguidas: alguém pode estar só trocando de lado.
var _no_chao := false
var _segurando_ha := 0.0
var _alca: Alca
## Lados onde não deu para chegar, por ter algo encostado.
var _sem_acesso: Array[Alca] = []


func decidir(cabeca: Cabeca) -> void:
	if not is_instance_valid(carga) or not carga.is_inside_tree():
		cabeca.desistir("A caixa sumiu.")
	elif _segurando(cabeca):
		if _ja_subiu and _no_chao and not carga.erguida():
			cabeca.desistir("Pronto!")
			return
		_ja_subiu = _ja_subiu or carga.erguida()
		_no_chao = not carga.erguida()
		_segurando_ha = _segurando_ha + TEMPO_ENTRE_DECISOES if _no_chao and not _ja_subiu else 0.0
		if _segurando_ha > paciencia:
			cansar(cabeca)
	elif cabeca.humano.carregador.esta_carregando():
		cabeca.humano.carregador.soltar() # são precisas as duas mãos
	else:
		_alca = carga.alca_livre(cabeca.humano, _sem_acesso)
		if _alca != null:
			cabeca.usar(_alca)
		else:
			cabeca.desistir("Não tem onde segurar." if _sem_acesso.is_empty() else "Não consigo chegar.")


## Larga esta. Se outra pessoa está presa do mesmo jeito em outra caixa, vai ajudá-la.
func cansar(cabeca: Cabeca) -> void:
	for outra: CargaPesada in cabeca.get_tree().get_nodes_in_group(CargaPesada.GRUPO):
		if outra != carga and outra.espera_ajuda():
			var ajuda := Rotina.criar("ajudar")
			ajuda.carga = outra
			cabeca.humano.fala.dizer("Vou ajudar ali.")
			cabeca.passar_para(ajuda)
			return
	cabeca.desistir("Cansei de esperar.")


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
	return "Ajude com a caixa grande."


func resposta() -> String:
	return "Vou ajudar!"


func guardar(mundo: Mundo) -> Dictionary:
	return {"carga": mundo.id_de(carga), "ja_subiu": _ja_subiu}


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	carga = mundo.item_de(int(estado.carga)) as CargaPesada
	_ja_subiu = estado.ja_subiu
	return carga != null
