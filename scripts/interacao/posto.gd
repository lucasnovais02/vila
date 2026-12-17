class_name Posto
extends Interagivel
## Um lugar de um objeto que prende uma pessoa enquanto ela o usa: um assento, uma alça, uma bancada.
## Fica no chão, onde a pessoa fica, com +Z para onde ela olha. Cabe uma pessoa em cada.

var ocupante: Humano


func _exit_tree() -> void:
	if ocupante != null:
		ocupante.ocupacao.soltar()


func aceita(quem: Humano) -> bool:
	return ocupante == null and super(quem)


func interagir(quem: Humano) -> bool:
	quem.ocupacao.ocupar(self)
	return true


func esta_livre(para_quem: Humano) -> bool:
	return ocupante == null and super(para_quem)


# ---------- o que cada tipo de posto escreve

## A ação que a pessoa mostra, e em que rapidez, em m/s.
func animacao() -> String:
	return "parado"


func rapidez() -> float:
	return 0.0


## Onde a pessoa pisa.
func onde_ficar() -> Vector3:
	return global_position


## Se andar também tira a pessoa do posto. Se não, só o botão.
func sai_andando() -> bool:
	return true


## Para onde a pessoa vai ao sair, ou null se não há espaço.
func saida(quem: Humano) -> Variant:
	return quem.global_position


## Chamadas quando alguém termina de chegar e quando sai.
func ao_ocupar() -> void:
	pass


func ao_desocupar(_quem: Humano) -> void:
	pass
