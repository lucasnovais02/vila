class_name Interagivel
extends Area3D
## Algo com que uma pessoa pode interagir. É um nó filho do objeto: um banco de dois lugares
## tem dois, um por lugar. Cada tipo estende este script e diz o que acontece em "interagir".

## PEGAR tira o objeto do lugar e leva nas mãos. USAR é todo o resto: sentar, encher, abrir, falar.
## São botões separados, para a pessoa não pegar um balde quando queria sentar.
enum Modo { USAR, PEGAR }

const GRUPO := "interagiveis"

@export var modo := Modo.USAR
## O que aparece para o jogador: uma chave de dados/textos.json, como "acoes.sentar".
@export var acao := "acoes.usar"
## Tipo do objeto que precisa estar nas mãos. Vazio pede mãos livres.
@export var exige := ""
## Mesmo o que se leva em uma mão só atrapalha, como em uma escada.
@export var pede_as_duas_maos := false
## O que a pessoa diz quando falta o que o objeto exige: outra chave de dados/textos.json.
@export var aviso := ""
## A que distância de "lugar_de_uso" a pessoa já consegue usar.
@export var distancia_de_uso := 0.65

## Quem já está a caminho. Só os NPCs respeitam: o jogador chega e usa.
var _reservado_por: Humano


func _enter_tree() -> void:
	add_to_group(GRUPO)


func aceita(quem: Humano) -> bool:
	return quem.carregador.tipo_nas_maos() == exige \
			or exige == "" and modo == Modo.USAR and not pede_as_duas_maos and quem.carregador.na_mao() != null


## Verdadeiro se a pessoa só não consegue porque não tem nas mãos o que o objeto exige.
func falta_algo(quem: Humano) -> bool:
	return aviso != "" and quem.carregador.tipo_nas_maos() != exige


## O que a roda mostra para este alvo, sempre na mesma ordem. Com uma opção só, a roda nem abre.
func opcoes(quem: Humano) -> Array[Opcao]:
	return [Opcao.new(Textos.de(acao), interagir.bind(quem))]


## Falso esconde o texto do botão, mas o botão continua funcionando.
func mostra_dica() -> bool:
	return true


## Devolve se deu certo.
func interagir(_quem: Humano) -> bool:
	return false


## Até onde ir para usar. Pode ser o centro do objeto: a pessoa para na beira.
func lugar_de_uso() -> Vector3:
	return global_position


func esta_livre(para_quem: Humano) -> bool:
	return not is_instance_valid(_reservado_por) or _reservado_por == para_quem


func reservar(quem: Humano) -> bool:
	if not esta_livre(quem):
		return false
	_reservado_por = quem
	return true


func liberar(quem: Humano) -> void:
	if _reservado_por == quem:
		_reservado_por = null
