extends Interagivel
## Falar com uma pessoa: ela para o que fazia, se vira e responde.

@export var dono: Humano


func aceita(_quem: Humano) -> bool:
	return not dono.vida.morta() # com as mãos ocupadas dá


func interagir(quem: Humano) -> bool:
	quem.olhar_para(dono.global_position)
	quem.atencao.prestar(dono, Cabeca.TEMPO_DE_ATENCAO)
	dono.cabeca.dar_atencao(quem)
	dono.fala.responder(dono.falas)
	return true


func opcoes(quem: Humano) -> Array[Opcao]:
	var todas := super(quem)
	todas.append_array(Pedidos.para_pessoa(dono, quem, dono.cabeca.obedecer))
	return todas


## A fala aparece no mesmo lugar do texto.
func mostra_dica() -> bool:
	return not dono.fala.ativa()
