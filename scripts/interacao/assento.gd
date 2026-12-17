class_name Assento
extends Posto
## Um lugar de sentar. Fica no chão, embaixo do quadril de quem senta.
## O assento do móvel deve ter 0,44 m de altura.


func aceita(quem: Humano) -> bool:
	# Não dá para sentar atravessando o encosto.
	return to_local(quem.global_position).z > 0.0 and super(quem)


func lugar_de_uso() -> Vector3:
	return to_global(Vector3(0.0, 0.0, 0.75))


func animacao() -> String:
	return "sentado"


## O primeiro lugar livre na frente.
func saida(quem: Humano) -> Variant:
	for lado: float in [0.0, 0.4, -0.4, 0.8, -0.8]:
		var lugar := to_global(Vector3(lado, 0.02, 0.62))
		if quem.cabe_em(lugar):
			return lugar
	return null
