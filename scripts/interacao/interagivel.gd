class_name Interagivel
extends Area3D
## Algo com que uma pessoa pode interagir. É um nó filho do objeto: um banco de dois lugares
## tem dois, um por lugar. Cada tipo estende este script e diz o que acontece em "interagir".

## PEGAR tira o objeto do lugar e leva nas mãos. USAR é todo o resto: sentar, encher, abrir, falar.
## São botões separados, para a pessoa não pegar um balde quando queria sentar.
enum Modo { USAR, PEGAR }

@export var modo := Modo.USAR
## O que aparece para o jogador, por exemplo "Sentar".
@export var acao := "Usar"
## Tipo do objeto que precisa estar nas mãos. Vazio pede mãos livres.
@export var exige := ""
## O que a pessoa diz quando falta o que o objeto exige.
@export var aviso := ""


func aceita(quem: Humano) -> bool:
	return quem.carregador.tipo_nas_maos() == exige


## Verdadeiro se a pessoa só não consegue porque não tem nas mãos o que o objeto exige.
func falta_algo(quem: Humano) -> bool:
	return aviso != "" and quem.carregador.tipo_nas_maos() != exige


func interagir(_quem: Humano) -> void:
	pass
