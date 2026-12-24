class_name Rotina
extends RefCounted
## O que a pessoa está fazendo: por conta própria, como passear, ou a pedido, como levar caixas.
## Cada rotina é um arquivo nesta pasta. A coluna "rotina" das tabelas diz qual a pessoa faz quando está livre,
## e os Pedidos criam as outras. Toda ordem é feita destas peças, venha do jogador ou de outro NPC.

const PASTA := "res://scripts/rotinas/%s.gd"


static func criar(nome: String) -> Rotina:
	return (load(PASTA % nome) as GDScript).new()


# ---------- o que cada rotina escreve

## Dá a próxima ordem para a cabeça.
func decidir(_cabeca: Cabeca) -> void:
	pass


## Para a ordem que acaba no mesmo instante, como largar: cumpre ao ouvir, sem tomar o lugar do que a pessoa fazia, e devolve verdadeiro.
func cumprir_ja(_cabeca: Cabeca) -> bool:
	return false


## Chamada o tempo todo enquanto a pessoa cumpre uma ordem.
func durante(_cabeca: Cabeca, _delta: float) -> void:
	pass


## Chamada quando a ordem acaba, com o resultado.
func ao_terminar(_cabeca: Cabeca, _resultado: Cabeca.Resultado) -> void:
	pass


## Chamada quando a pessoa troca esta rotina por outra.
func ao_sair(_cabeca: Cabeca) -> void:
	pass


## O que ela ainda espera conseguir, para a Paciencia saber se avança: [etapa, de que coisa, quanto falta], e às vezes os segundos no lugar dos da tabela.
## A etapa é uma linha de dados/paciencia.json. Vazio se não falta nada, e aí pode durar o quanto quiser.
func o_que_falta(cabeca: Cabeca) -> Array:
	return cabeca.falta_chegar()


## Chamada quando não avança por um tempo, antes de desistir.
func tentar_de_outro_jeito(cabeca: Cabeca) -> void:
	cabeca.dar_a_volta()


## Chamada quando já tentou o bastante nesta etapa. Precisa acabar com a ordem ou mudar o que está fazendo.
func sem_saida(cabeca: Cabeca, _etapa: String) -> void:
	cabeca.desistir(Textos.de("falas.nao_chego"))


## Quantos segundos esperar antes da próxima decisão.
func pausa(_humano: Humano) -> float:
	return randf_range(3.0, 8.0)


## Por que não dá para fazer isto, ou vazio. Perguntado antes de aceitar o pedido, para ninguém ir à toa.
func impedimento(_quem: Humano) -> String:
	return ""


## Como alguém pede isto a outra pessoa.
func pedido() -> String:
	return ""


## O que a pessoa responde ao aceitar.
func resposta() -> String:
	return ""


## Os dados para continuar depois, e a volta deles. "restaurar" devolve falso se não dá mais para continuar.
func guardar(_mundo: Mundo) -> Dictionary:
	return {}


func restaurar(_estado: Dictionary, _mundo: Mundo) -> bool:
	return true


# ---------- o que várias usam

## Quem ela procura saiu do mapa ou morreu: conta e desiste. Devolve se desistiu.
func _desiste_da_pessoa(cabeca: Cabeca, quem: Humano) -> bool:
	if not is_instance_valid(quem) or not quem.is_inside_tree():
		cabeca.desistir(Textos.de("falas.nao_achei"))
	elif quem.vida.morta():
		cabeca.desistir(Textos.de("falas.nao_responde", [quem.nome]))
	else:
		return false
	return true


# ---------- progresso

func para_guardar(mundo: Mundo) -> Dictionary:
	var nome := (get_script() as GDScript).resource_path.get_file().get_basename()
	return {"rotina": nome, "dados": guardar(mundo)}


static func de_guardada(guardado: Dictionary, mundo: Mundo) -> Rotina:
	if not ResourceLoader.exists(PASTA % guardado.get("rotina", "")):
		return null
	var rotina := criar(guardado.rotina)
	return rotina if rotina.restaurar(guardado.dados, mundo) else null
