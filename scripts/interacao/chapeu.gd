class_name Chapeu
extends Carregavel
## Um objeto de carregar que também vai na cabeça. Quem põe e tira é o Vestuario da pessoa.

## No mapa, o número da pessoa que começa usando este chapéu. Zero se ele começa no chão.
@export var usado_por := 0

var _veio_do_progresso := false


func _ready() -> void:
	super()
	for malha: VisualInstance3D in find_children("*", "VisualInstance3D", true, false):
		malha.set_layer_mask_value(Aparencia.CAMADA_DAS_PESSOAS, true) # de noite, aparece junto com quem usa
	_comecar_na_cabeca.call_deferred() # depois que o mapa e o progresso estiverem prontos


func dados_do_mapa() -> Dictionary:
	return {"usado_por": usado_por}


func restaurar(estado: Dictionary, mundo: Mundo) -> void:
	super(estado, mundo)
	_veio_do_progresso = true


func _comecar_na_cabeca() -> void:
	if usado_por == 0 or _veio_do_progresso or dono != null or not get_parent() is Mundo:
		return
	var pessoa := (get_parent() as Mundo).item_de(usado_por) as Humano
	if pessoa != null:
		pessoa.vestuario.vestir(self)
