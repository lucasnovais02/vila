class_name Rotulo
extends Label3D
## Texto no mundo que mantém o mesmo tamanho na tela em qualquer zoom, e segue o tamanho da interface.

const GRUPO := "rotulos"
const ESCALA := 0.00055


func _ready() -> void:
	add_to_group(GRUPO)
	visibility_changed.connect(func() -> void: set_process(visible))
	set_process(visible)


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d() as CameraIsometrica
	if camera != null:
		pixel_size = camera.altura_visivel(global_position) * ESCALA * get_window().content_scale_factor
