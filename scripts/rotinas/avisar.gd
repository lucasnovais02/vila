extends "res://scripts/rotinas/falar_com.gd"
## Procura quem deu uma ordem para contar o que aconteceu.

var aviso := ""


func o_que_dizer() -> String:
	return aviso


func guardar(mundo: Mundo) -> Dictionary:
	return super(mundo).merged({"aviso": aviso})


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	aviso = estado.aviso
	return super(estado, mundo)
