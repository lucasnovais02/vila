@tool
class_name Movimentos
## A tabela pai: todo movimento que uma pessoa pode ter, de dados/movimentos.json. O corpo só diz de onde vem cada um.
## Quem não tem um movimento usa a "reserva" dele, e nunca fica sem nenhum.

static var tabela: Dictionary = Tabela.ler("res://dados/movimentos.json")
static var _passos := _do_tipo("passo")
static var _em_pe := _do_tipo("em_pe")
static var _passagens := _do_tipo("passagem")


## Passos: ao trocar entre eles, a pessoa continua no mesmo pé.
static func e_passo(nome: String) -> bool:
	return _passos.has(nome)


## De pé no lugar. Entre estes e os passos, o pé apoiado fica onde pisou.
static func em_pe(nome: String) -> bool:
	return _em_pe.has(nome)


## Um movimento curto entre dois outros, como sentar. Devolve em qual ele acaba, ou vazio se não é um destes.
static func acaba_em(nome: String) -> String:
	return tabela[nome].acaba_em if _passagens.has(nome) else ""


## De qual movimento esta passagem sai. Vazio se não é uma, ou se sai de qualquer um, como o pouso.
static func sai_de(nome: String) -> String:
	return tabela[nome].get("de", "") if _passagens.has(nome) else ""


## O movimento curto entre estes dois, ou vazio.
static func passagem(de: String, para: String) -> String:
	for nome: String in _passagens:
		if de != "" and de != para and sai_de(nome) == de and acaba_em(nome) == para:
			return nome
	return ""


## O que alguém parado neste movimento faz de vez em quando.
static func variacoes(de: String) -> Array:
	return _passagens.keys().filter(func(nome: String) -> bool: return sai_de(nome) == de and tabela[nome].get("varia", false))


## As passagens que viram a pessoa no lugar: nome → radianos, com a esquerda positiva.
static func viradas() -> Dictionary:
	var achadas := {}
	for nome: String in _passagens:
		if tabela[nome].has("vira"):
			achadas[nome] = deg_to_rad(tabela[nome].vira)
	return achadas


static func ritmo(nome: String) -> float:
	return _linha(nome).get("ritmo", 1.0)


## O que usar no lugar deste, ou vazio.
static func reserva(nome: String) -> String:
	return _linha(nome).get("reserva", "")


## Segundos misturando com o movimento de antes, se ele tem um tempo só seu.
static func entra(nome: String, comum: float) -> float:
	return _linha(nome).get("entra", comum)


## Para que lado este passo anda, em radianos a partir da frente, ou INF. A esquerda da pessoa é +X.
static func rumo(nome: String) -> float:
	return deg_to_rad(_linha(nome).rumo) if _linha(nome).has("rumo") else INF


## Os que se repetem, mesmo que o modelo não diga.
static func que_repetem() -> Array:
	return tabela.keys().filter(func(nome: String) -> bool: return tabela[nome].get("repete", false))


static func _linha(nome: String) -> Dictionary:
	return tabela.get(nome, {})


static func _do_tipo(tipo: String) -> Dictionary:
	var achados := {}
	for nome: String in tabela:
		if tabela[nome].get("tipo", "") == tipo:
			achados[nome] = true
	return achados
