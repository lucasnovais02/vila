extends Interagivel
## Enche o balde de quem interage com o poço.


func aceita(quem: Humano) -> bool:
	return super.aceita(quem) and not _balde_de(quem).cheio


func interagir(quem: Humano) -> void:
	quem.olhar_para(global_position)
	_balde_de(quem).cheio = true


func _balde_de(quem: Humano) -> Balde:
	return quem.carregador.item as Balde
