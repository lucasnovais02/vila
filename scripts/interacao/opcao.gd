class_name Opcao
extends RefCounted
## Uma fatia da roda de opções. Faz algo ou abre outra roda.

var nome: String
## O que acontece ao escolher.
var fazer: Callable
## Por que não dá agora. Vazio quando dá. A opção aparece apagada em vez de sumir,
## para cada uma ficar sempre no mesmo lugar da roda.
var impedimento: String
## Se preenchida, escolher abre outra roda, com este título e as opções que a função devolver.
var proximas: Callable
var titulo := ""


func _init(qual: String, acao: Callable, por_que_nao := "") -> void:
	nome = qual
	fazer = acao
	impedimento = por_que_nao


static func com_roda(qual: String, pergunta: String, opcoes: Callable, por_que_nao := "") -> Opcao:
	var opcao := Opcao.new(qual, Callable(), por_que_nao)
	opcao.titulo = pergunta
	opcao.proximas = opcoes
	return opcao
