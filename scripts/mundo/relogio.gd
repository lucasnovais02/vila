class_name Relogio
extends Node
## A hora e o dia da vila. Qualquer peça pode ler "hora" ou escutar "hora_cheia".

## A cada hora completa, de 0 a 23.
signal hora_cheia(hora: int)

const HORAS_DO_DIA := 24.0

## Quantos minutos de verdade dura um dia inteiro do jogo.
@export var minutos_por_dia := 24.0
@export_range(0.0, 24.0) var hora := 8.0

var dia := 1


func _process(delta: float) -> void:
	avancar(delta * HORAS_DO_DIA / (minutos_por_dia * 60.0))


func avancar(horas: float) -> void:
	var antes := int(hora)
	hora += horas
	while hora >= HORAS_DO_DIA:
		hora -= HORAS_DO_DIA
		dia += 1
	if int(hora) != antes:
		hora_cheia.emit(int(hora))


## "08:30"
func texto() -> String:
	return "%02d:%02d" % [int(hora), int(fmod(hora, 1.0) * 60.0)]


func guardar() -> Dictionary:
	return {"dia": dia, "hora": hora}


func restaurar(estado: Dictionary) -> void:
	dia = int(estado.dia)
	hora = estado.hora
