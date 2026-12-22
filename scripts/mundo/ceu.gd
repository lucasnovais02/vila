extends Node
## Muda o sol, a luz geral e o fundo conforme a hora. À noite, a mesma luz vira a lua.

## Uma linha por momento do dia, em ordem. Entre duas linhas, os valores mudam aos poucos.
## Colunas: hora, altura e direção da luz em graus, cor e força da luz, cor e força da luz geral, fundo.
## Quando a luz vai a zero, a direção pula do sol para a lua sem ninguém ver.
const MOMENTOS := [
	[0.0, 50.0, -105.0, Color(0.55, 0.66, 1.0), 0.45, Color(0.36, 0.44, 0.75), 0.5, Color(0.09, 0.11, 0.2)],
	[4.5, 35.0, -125.0, Color(0.55, 0.66, 1.0), 0.4, Color(0.38, 0.45, 0.74), 0.5, Color(0.12, 0.14, 0.24)],
	[5.4, 30.0, -130.0, Color(0.55, 0.66, 1.0), 0.0, Color(0.5, 0.5, 0.74), 0.5, Color(0.36, 0.31, 0.38)],
	[5.5, 6.0, 35.0, Color(1.0, 0.6, 0.42), 0.0, Color(0.5, 0.5, 0.74), 0.5, Color(0.37, 0.32, 0.38)],
	[6.5, 14.0, 27.0, Color(1.0, 0.7, 0.5), 1.2, Color(0.6, 0.6, 0.82), 0.5, Color(0.72, 0.56, 0.5)],
	[8.0, 32.0, 15.0, Color(1.0, 0.86, 0.68), 1.5, Color(0.66, 0.7, 0.88), 0.55, Color(0.7, 0.67, 0.62)],
	[12.0, 62.0, -23.0, Color(1.0, 0.96, 0.88), 1.25, Color(0.7, 0.76, 0.9), 0.5, Color(0.64, 0.7, 0.7)],
	[15.0, 45.0, -53.0, Color(1.0, 0.9, 0.74), 1.55, Color(0.67, 0.72, 0.88), 0.52, Color(0.69, 0.64, 0.57)],
	[17.0, 28.0, -71.0, Color(1.0, 0.79, 0.54), 1.9, Color(0.62, 0.66, 0.86), 0.55, Color(0.71, 0.56, 0.47)],
	[18.5, 17.0, -83.0, Color(1.0, 0.66, 0.36), 2.2, Color(0.66, 0.62, 0.74), 0.55, Color(0.66, 0.46, 0.36)],
	[19.1, 11.0, -87.0, Color(1.0, 0.56, 0.32), 1.5, Color(0.56, 0.54, 0.72), 0.55, Color(0.45, 0.32, 0.32)],
	[19.5, 8.0, -89.0, Color(1.0, 0.5, 0.35), 0.0, Color(0.46, 0.49, 0.74), 0.5, Color(0.24, 0.2, 0.3)],
	[19.6, 30.0, -75.0, Color(0.55, 0.66, 1.0), 0.0, Color(0.45, 0.49, 0.75), 0.5, Color(0.23, 0.2, 0.3)],
	[20.5, 38.0, -81.0, Color(0.55, 0.66, 1.0), 0.4, Color(0.38, 0.45, 0.75), 0.5, Color(0.12, 0.13, 0.24)],
	[24.0, 50.0, -105.0, Color(0.55, 0.66, 1.0), 0.45, Color(0.36, 0.44, 0.75), 0.5, Color(0.09, 0.11, 0.2)],
]

@export var relogio: Relogio
@export var luz: DirectionalLight3D
## Luz fraca que só ilumina as pessoas, para elas não sumirem no escuro. O chão não muda.
@export var luz_das_pessoas: DirectionalLight3D
@export_range(0.0, 2.0) var forca_nas_pessoas := 0.7
@export var ambiente: WorldEnvironment


func _process(_delta: float) -> void:
	var i := 1
	while MOMENTOS[i][0] < relogio.hora:
		i += 1
	var antes: Array = MOMENTOS[i - 1]
	var depois: Array = MOMENTOS[i]
	var quanto := inverse_lerp(antes[0], depois[0], relogio.hora)
	var agora := range(antes.size()).map(func(coluna: int) -> Variant: return lerp(antes[coluna], depois[coluna], quanto))
	luz.rotation_degrees = Vector3(-agora[1], agora[2], 0.0)
	luz.light_color = agora[3]
	luz.light_energy = agora[4]
	luz.visible = agora[4] > 0.001
	# Quanto mais fraca a luz do céu, mais forte a das pessoas.
	luz_das_pessoas.light_energy = forca_nas_pessoas * (1.0 - smoothstep(0.5, 1.2, agora[4]))
	luz_das_pessoas.visible = luz_das_pessoas.light_energy > 0.001
	ambiente.environment.ambient_light_color = agora[5]
	ambiente.environment.ambient_light_energy = agora[6]
	ambiente.environment.background_color = agora[7]
