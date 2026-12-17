class_name Rotulo
extends Label3D
## Texto no mundo que mantém o mesmo tamanho na tela em qualquer zoom.

const ESCALA := 0.00055


func _ready() -> void:
	visibility_changed.connect(func() -> void: set_process(visible))
	set_process(visible)


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera != null:
		pixel_size = camera.size * ESCALA
