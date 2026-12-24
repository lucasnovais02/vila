class_name Contagem
extends Rotulo
## Temporário, para o desenvolvimento: "1 de 2" em cima da CargaPesada enquanto falta gente para erguê-la.
## Para tirar: apagar este arquivo e o nó Contagem das cenas. A carga não depende dele.

@export var carga: CargaPesada


func _ready() -> void:
	super()
	carga.gente_mudou.connect(_contar)
	_contar()


func _contar() -> void:
	visible = carga.espera_ajuda()
	text = Textos.de("mundo.contagem", [carga.pessoas_necessarias - carga.falta_gente(), carga.pessoas_necessarias])
