class_name Alca
extends Posto
## Onde uma pessoa segura uma CargaPesada. A pessoa fica presa a ela até soltar.

## Segundos para a mão ir à alça.
const TEMPO_PARA_PEGAR := 0.35
## Fecha a mão como no graveto, da mesma grossura: ver Pegadas.
const PEGADA := "graveto"
## Para onde a palma e os dedos apontam, vistos da alça: a mão entra por baixo da corda.
const PALMA := Vector3(0, 0.3, 1)
const DEDOS := Vector3(0, -1, 0.3)

@export var carga: CargaPesada

## Quanto a mão já foi, de 0 a 1.
var _pegou := 0.0


func animacao() -> String:
	if not carga.erguida():
		return "segurar"
	if rapidez() <= 0.1:
		return "carregar_parado"
	# quem segura olha para a carga: um vai de frente, e o outro, de costas ou de lado
	return ocupante.animador.passo_por_rumo(global_basis.inverse() * carga.get_real_velocity()).replace("andar", "carregar_andar")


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
	if ocupante.pega_na_alca and carga.onde_se_segura != Vector3.ZERO:
		_pegou = 0.0
		create_tween().tween_property(self, "_pegou", 1.0, TEMPO_PARA_PEGAR)
		ocupante.aparencia.apoiar_maos(na_corda)
		_fechar(ocupante, Pegadas.da_mao(PEGADA, ocupante.aparencia.corpo))
	else:
		ocupante.aparencia.segurar(carga, Maos.Jeito.FRENTE)
	carga.conferir_forca()


func ao_desocupar(quem: Humano) -> void:
	if quem.pega_na_alca and carga.onde_se_segura != Vector3.ZERO:
		quem.aparencia.apoiar_maos(Callable())
		_fechar(quem, {})
	else:
		quem.aparencia.largar()
	carga.perder(quem)


func _fechar(quem: Humano, pegada: Dictionary) -> void:
	for lado: String in Braco.LADOS:
		quem.aparencia.fechar_a_mao(lado, pegada)


## O contato de cada mão, como as Maos esperam. A corda sobe com a carga, e o tronco se curva até ela.
func na_corda(lado: String, _livre: Vector3) -> Dictionary:
	var onde := carga.onde_se_segura
	return {"ponto": global_transform * Vector3(onde.x * Braco.LADOS[lado], onde.y + carga.altura(), onde.z), "peso": smoothstep(0.0, 1.0, _pegou), "curvando": true,
			"palma": (global_basis * PALMA).normalized(), "dedos": (global_basis * DEDOS).normalized()}
