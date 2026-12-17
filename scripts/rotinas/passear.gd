extends Rotina
## Anda por perto de onde mora no mapa e às vezes senta em um banco livre.

const CHANCE_DE_SENTAR := 0.4
const ALCANCE := 10.0


func decidir(cabeca: Cabeca) -> void:
	var humano := cabeca.humano
	if not humano.ocupacao.ativa() and randf() < CHANCE_DE_SENTAR:
		var assento := _assento_livre(humano)
		if assento != null:
			cabeca.usar(assento)
			return
	var casa: Vector3 = (humano.get_meta("planta", humano.global_transform) as Transform3D).origin
	var lugar := casa + Vector3(randf_range(-ALCANCE, ALCANCE), 0.0, randf_range(-ALCANCE, ALCANCE))
	var limite := Vector3.ONE * (Medidas.LIMITE_DO_MAPA - 1.0)
	cabeca.ir_ate(lugar.clamp(-limite, limite), 1.0)


func pausa(humano: Humano) -> float:
	return randf_range(10.0, 20.0) if humano.ocupacao.ativa() else super(humano)


func _assento_livre(humano: Humano) -> Assento:
	var livres := humano.get_tree().get_nodes_in_group(Interagivel.GRUPO).filter(func(opcao: Interagivel) -> bool:
		return opcao is Assento and opcao.esta_livre(humano) \
				and opcao.global_position.distance_to(humano.global_position) < ALCANCE * 2.0)
	return null if livres.is_empty() else livres.pick_random()
