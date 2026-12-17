extends Interagivel
## Deixa o Carregavel, que é o pai deste nó, ser pego.


func interagir(quem: Humano) -> bool:
	return quem.carregador.pegar(get_parent() as Carregavel)
