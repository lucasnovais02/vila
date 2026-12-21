class_name Alca
extends Posto
## Onde uma pessoa segura uma CargaPesada. A pessoa fica presa a ela até soltar.

@export var carga: CargaPesada


func animacao() -> String:
	if not carga.erguida():
		return "segurar"
	return "carregar_andar" if rapidez() > 0.1 else "carregar_parado"


func rapidez() -> float:
	return carga.rapidez()


## No chão, mesmo que a carga esteja apoiada em cima de outra coisa.
func onde_ficar() -> Vector3:
	var alto := global_position + Vector3.UP * 0.6
	var raio := PhysicsRayQueryParameters3D.create(alto, alto + Vector3.DOWN * 1.5, 1, [carga.get_rid()])
	if ocupante != null:
		raio.exclude = [carga.get_rid(), ocupante.get_rid()]
	var chao := get_world_3d().direct_space_state.intersect_ray(raio)
	return chao.position if not chao.is_empty() else global_position


func sai_andando() -> bool:
	return false # andar com ela nas mãos move a carga


func ao_ocupar() -> void:
	ocupante.aparencia.segurar(carga, Maos.Jeito.FRENTE)
	carga.conferir_forca()


func ao_desocupar(quem: Humano) -> void:
	quem.aparencia.largar()
	carga.perder(quem)
