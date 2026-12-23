extends Rotina
## Anda por perto de onde mora no mapa e às vezes senta em um banco livre.

const CHANCE_DE_SENTAR := 0.4
const ALCANCE := 10.0
## Metros do limite do mapa.
const LONGE_DA_BEIRA := 1.0


func decidir(cabeca: Cabeca) -> void:
	var humano := cabeca.humano
	if not humano.ocupacao.ativa() and randf() < CHANCE_DE_SENTAR:
		var assento := _assento_livre(humano)
		if assento != null:
			cabeca.usar(assento)
			return
	var casa: Vector3 = (humano.get_meta("planta", humano.global_transform) as Transform3D).origin
	var lugar := casa + Vector3(randf_range(-ALCANCE, ALCANCE), 0.0, randf_range(-ALCANCE, ALCANCE))
	cabeca.ir_ate(Quadrados.prender(lugar, Quadrados.MARGEM + LONGE_DA_BEIRA), 1.0)


## Ninguém pediu nada: se um passeio não dá certo, escolhe outro, sem reclamar.
func o_que_falta(cabeca: Cabeca) -> Array:
	return super(cabeca) if cabeca.esta_indo() else []


func tentar_de_outro_jeito(cabeca: Cabeca) -> void:
	cabeca.parar()


func pausa(humano: Humano) -> float:
	return randf_range(10.0, 20.0) if humano.ocupacao.ativa() else super(humano)


func _assento_livre(humano: Humano) -> Assento:
	var livres := humano.get_tree().get_nodes_in_group(Interagivel.GRUPO).filter(func(opcao: Interagivel) -> bool:
		return opcao is Assento and opcao.esta_livre(humano) \
				and opcao.global_position.distance_to(humano.global_position) < ALCANCE * 2.0)
	return null if livres.is_empty() else livres.pick_random()
