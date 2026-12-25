class_name Escalada
extends RefCounted
## Subir em muro e em escada como gente sobe: chega andando, põe a mão, empurra com a perna, e sai andando. Só para o corpo que sabe "subir_muro": do homem_p11 em diante.
## Monta os passos que a Manobra faz. Cada passo tem:
## "chega": anda até este ponto antes de começar. "movimento", "de", "ate" e "ritmos": o trecho do gravado, e a rapidez em cada parte dele. "mover": onde o corpo fica em cada instante.
## "entra", "segundos": do lugar em que ela está até onde o movimento começa. "emenda": em quantos segundos a pose anterior vira esta. "maos" e "pes": onde cada um se apoia.
## "solta" e "para": de que instante em diante quem quer andar sai andando, e quem não quer para. "sai": ver manobras.json.
## Tudo é medido a partir da base do obstáculo: +Z para dentro dele, +Y para cima.

const TABELA := "res://dados/escalada.json"
## Quanto antes de se apoiar a mão ou o pé começa a ir para o lugar, e quanto depois ainda volta. Em partes do movimento.
const FOLGA := 0.07
## A mão e a ponta do pé: que distância ficam da face e de cima do que tocam. Na beirada, a mão fica um pouco para dentro. Em metros.
const PE_EM_CIMA := 0.04
const PE_NA_FACE := 0.05
const PE_DENTRO := 0.08
const MAO_DENTRO := 0.07
const MAO_NO_DEGRAU := 0.035
## Mais longe que isto, de lado, do ponto em que sobe, anda até lá em vez de escorregar.
const AO_LADO := 0.2
## O pé que vai do chão ao primeiro degrau passa por cima de uma linha reta.
const ARCO := 0.08

static var tabela: Dictionary = Tabela.ler(TABELA)

var humano: Humano


## O caminho de uma mão ou de um pé: onde ficou preso, em qual janela, e de onde saiu quando o passo começou.
class Membro:
	var janela := INF
	var preso := Vector3.ZERO
	var firme := false
	var saiu := Vector3.INF


func _init(de_quem: Humano) -> void:
	humano = de_quem


func sabe() -> bool:
	return humano.aparencia.sabe("subir_muro")


# ---------- muro

func do_muro(ponto: Vector3, rumo: Vector3, altura: float) -> Array[Dictionary]:
	var base := Transform3D(Basis(Vector3.UP.cross(rumo), Vector3.UP, rumo), ponto)
	var linhas: Array = tabela.muros.filter(func(muro: Dictionary) -> bool: return altura <= muro.ate)[0].passos
	var passos: Array[Dictionary] = []
	var z := 0.0
	for linha: Dictionary in linhas:
		var passo := _do_muro(linha, base, altura, z)
		passos.append(passo)
		z = (base.affine_inverse() * (passo.mover.call(passo.ate) as Vector3)).z
	_chegar_antes(passos, base, linhas[0].entra.longe)
	return passos


## "z" é onde o passo anterior deixou o corpo.
func _do_muro(linha: Dictionary, base: Transform3D, altura: float, z: float) -> Dictionary:
	var nome: String = linha.movimento
	var aparencia := humano.aparencia
	var de: float = linha.get("de", 0.0)
	var ate: float = linha.get("ate", 1.0)
	var mover: Callable
	if linha.has("corpo"):
		var comeca := _na_curva(linha.corpo, de) if linha.has("emenda") else z
		mover = func(instante: float) -> Vector3: return base * Vector3(0, aparencia.caminho(nome, instante).y * altura / aparencia.altura, z + _na_curva(linha.corpo, instante) - comeca)
	else:
		# preso à beirada: o que muda com a altura do muro é por onde se entra no movimento
		var fim := aparencia.caminho(nome, 1.0).y
		while de < ate and altura - fim + aparencia.caminho(nome, de).y < linha.comeca_a:
			de += 0.005
		mover = func(instante: float) -> Vector3:
			var agora := aparencia.caminho(nome, instante)
			return base * Vector3(0, altura - fim + agora.y, agora.x - linha.encosta + smoothstep(linha.avanca[0], 1.0, instante) * linha.avanca[1])
	var passo := {"movimento": nome, "de": de, "ate": ate, "ritmos": linha.ritmos, "mover": mover, "rumo": base.basis.z, "emenda": linha.get("emenda", 0.0),
			"parede": base.translated_local(Vector3.UP * altura), "sai": linha.get("sai", {}), "para": linha.get("para", INF), "solta": linha.get("solta", INF)}
	if linha.has("entra"):
		_entrar(passo, linha.entra)
	var apoios := func(lista: Dictionary, da_mao: bool) -> Callable:
		return _apoiar(passo, lista, "Fingers" if da_mao else "Toe", func(onde: String, lado: String, livre: Vector3) -> Vector3: return base * _no_muro(onde, base.affine_inverse() * livre, altura, da_mao, linha.get("abre", 0.0) * Braco.LADOS[lado]))
	passo.maos = _com_a_palma(apoios.call(linha.get("maos", {}), true), base.basis * Vector3.DOWN, base.basis.z)
	passo.pes = apoios.call(linha.pes, false)
	return passo


func _no_muro(onde: String, livre: Vector3, altura: float, da_mao: bool, abre: float) -> Vector3:
	var x := abre if abre != 0.0 and da_mao else livre.x
	match onde:
		"beirada": return Vector3(x, altura, MAO_DENTRO)
		"alto": return Vector3(x, altura + (0.0 if da_mao else PE_EM_CIMA), maxf(livre.z, PE_DENTRO))
		"parede": return Vector3(x, livre.y, -PE_NA_FACE)
	return Vector3(x, PE_EM_CIMA, livre.z)


# ---------- escada

## Sobe de degrau em degrau. O alto manda: o movimento de subir acaba onde o do topo começa, e começa no degrau que couber.
func da_escada(pe: Transform3D, altura: float, descendo: bool) -> Array[Dictionary]:
	var t: Dictionary = tabela.escada
	var aparencia := humano.aparencia
	var do_topo := aparencia.caminho("topo_da_escada", 1.0).y
	var por_volta: float = t.degrau * 2.0
	# em que volta o pé que fica no chão empurra, com o outro já no degrau
	var de := -INF
	var falta := INF
	for comeco: float in t.comecos:
		for volta in range(-ceili(altura / por_volta), 1):
			var y: float = altura - do_topo + (volta + comeco) * por_volta
			if absf(y) < absf(falta):
				falta = y
				de = volta + comeco
	var comum := {"pe": pe, "rumo": pe.basis.z.normalized(), "parede": null}
	var subir := comum.merged({"movimento": t.degraus.movimento, "de": de, "ate": 0.0, "ritmos": t.degraus.ritmos, "folga": t.degraus.folga,
			"mover": func(instante: float) -> Vector3: return pe * Vector3(0, altura - do_topo + instante * por_volta - falta * (1.0 - smoothstep(de, de + t.sobe_o_corpo, instante)), -t.encosta)})
	var topo := comum.merged({"movimento": t.topo.movimento, "de": 0.0, "ate": 1.0, "ritmos": t.topo.ritmos, "solta": t.topo.solta, "para": t.topo.para, "sai": t.topo.sai,
			"mover": func(instante: float) -> Vector3:
				var agora := aparencia.caminho("topo_da_escada", instante)
				return pe * Vector3(0, altura - do_topo + agora.y, agora.x * (t.encosta + t.topo.passa) / aparencia.caminho("topo_da_escada", 1.0).x - t.encosta)})
	if descendo:
		_inverter(topo, subir)
	for passo: Dictionary in [subir, topo]:
		var linha: Dictionary = t.degraus if passo == subir else t.topo
		var lugar := func(onde: String, lado: String, livre: Vector3, da_mao: bool) -> Vector3: return pe * _na_escada(onde, lado, pe.affine_inverse() * livre, altura, da_mao)
		passo.maos = _na_vara_ou_degrau(_apoiar(passo, linha.maos, "Fingers", lugar.bind(true)), pe)
		passo.pes = _apoiar(passo, linha.pes, "Toe", lugar.bind(false))
		passo.pegada = t.pegada
	if descendo and humano.emenda_trocas:
		topo.maos = _da_vara_ao_degrau(topo.maos, pe, altura)
	if descendo:
		_entrar(topo, {"segundos": t.entra})
		return [topo, subir]
	_entrar(subir, {"segundos": t.entra})
	var passos: Array[Dictionary] = [subir, topo]
	_chegar_antes(passos, pe, t.longe)
	return passos


## O mesmo caminho, de trás para a frente. Antes de montar os apoios, que precisam saber o sentido.
func _inverter(topo: Dictionary, subir: Dictionary) -> void:
	for passo: Dictionary in [topo, subir]:
		var de: float = passo.de
		passo.de = passo.ate
		passo.ate = de
		passo.erase("para")
	topo.de = tabela.escada.topo.para


func _na_escada(onde: String, lado: String, livre: Vector3, altura: float, da_mao: bool) -> Vector3:
	var fora: float = Braco.LADOS[lado]
	var t: Dictionary = tabela.escada
	match onde:
		"vara": return Vector3(fora * t.vara, livre.y, 0.0)
		"alto": return Vector3(livre.x, altura + PE_EM_CIMA, maxf(livre.z, PE_DENTRO + PE_EM_CIMA))
	# o alto conta como degrau. Abaixo do primeiro, é o chão
	var y: float = altura - maxf(0.0, roundf((altura - livre.y + (PE_EM_CIMA if not da_mao else 0.0)) / t.degrau)) * t.degrau
	return Vector3(fora * (t.mao if da_mao else t.pe), y if da_mao else maxf(y, 0.0) + PE_EM_CIMA, -MAO_NO_DEGRAU if da_mao else 0.0)


func _na_vara_ou_degrau(apoio: Callable, pe: Transform3D) -> Callable:
	return func(lado: String, livre: Vector3) -> Dictionary:
		var contato: Dictionary = apoio.call(lado, livre)
		if contato.is_empty():
			return contato
		var vara: bool = contato.onde == "vara"
		if contato.get("larga", false): # o ponto vai com a mão. Parado longe dela, o braço preso e o livre ficavam quase opostos, e a mistura dos dois trocava de lado em um quadro
			contato.ponto = livre.lerp(contato.ponto, contato.peso)
		return contato.merged({"palma": pe.basis * (Vector3(-Braco.LADOS[lado], 0, 0) if vara else Vector3.BACK), "dedos": pe.basis * (Vector3.BACK if vara else Vector3.UP)})


## Descendo, a mão que larga a vara vai direto ao degrau, em arco. Sem isto ela passava pela pose livre, quase oposta à presa, e ia a 13 m/s por um quadro.
## Os degraus são contados de cima: em "desce_ao_degrau".
func _da_vara_ao_degrau(apoio: Callable, pe: Transform3D, altura: float) -> Callable:
	var linha: Dictionary = tabela.escada.topo
	var na_vara := {}
	return func(lado: String, livre: Vector3) -> Dictionary:
		var contato: Dictionary = apoio.call(lado, livre)
		var instante := humano.manobra.instante()
		var pousa: float = linha.maos[lado][0][1]
		var larga: float = linha.maos[lado][1][0]
		if instante >= larga and contato.get("onde", "") == "vara":
			na_vara[lado] = contato
		if instante >= larga or instante <= pousa or not na_vara.has(lado) or not humano.manobra.preso():
			return contato
		var parte := smoothstep(larga, pousa, instante)
		var degrau := {"palma": pe.basis * Vector3.BACK, "dedos": pe.basis * Vector3.UP,
				"ponto": pe * Vector3(Braco.LADOS[lado] * tabela.escada.mao, altura - linha.desce_ao_degrau[lado] * tabela.escada.degrau, -MAO_NO_DEGRAU)}
		return {"onde": "degrau", "peso": 1.0,
				"ponto": (na_vara[lado].ponto as Vector3).lerp(degrau.ponto, parte) - pe.basis.z * linha.arco * sin(PI * parte),
				"palma": (na_vara[lado].palma as Vector3).slerp(degrau.palma, parte), "dedos": (na_vara[lado].dedos as Vector3).slerp(degrau.dedos, parte)}


# ---------- o que serve aos dois

## Se está longe, vem andando ou correndo, como já vinha, até onde o movimento começa. Se vai subir mais para o lado, primeiro anda até lá.
func _chegar_antes(passos: Array[Dictionary], base: Transform3D, longe: float) -> void:
	var aqui := base.affine_inverse() * humano.global_position
	var ao_lado := absf(aqui.x) > AO_LADO
	if -aqui.z > longe or ao_lado:
		passos.push_front({"chega": base * Vector3(0.0 if ao_lado else aqui.x, aqui.y, maxf(aqui.z, -longe)), "rapidez": maxf(humano.velocity.length(), humano.velocidade_andando), "de_lado": ao_lado})


## Do lugar em que ela está até onde o movimento começa. "mergulha": quanto o corpo desce antes de pular. "pe_sai": em que parte da entrada o pé larga o chão, se já não vai a um apoio logo.
func _entrar(passo: Dictionary, como: Dictionary) -> void:
	passo.segundos = como.segundos
	passo.emenda = como.segundos
	passo.pe_sai = como.get("pe_sai", 0.1)
	var mergulha: float = como.get("mergulha", 0.0)
	var chega: Vector3 = passo.mover.call(passo.de)
	passo.entra = func(saiu: Vector3, parte: float) -> Vector3:
		var onde := saiu.lerp(chega, smoothstep(0.0, 1.0, parte))
		onde.y = lerpf(saiu.y, chega.y, smoothstep(0.35, 1.0, parte) if mergulha > 0.0 else parte * parte) - mergulha * sin(PI * minf(parte / 0.7, 1.0))
		return onde


## Diz, em cada quadro, onde a mão ou o pé se apoia: antes da janela vai chegando, nela fica onde pousou, e depois solta. "lugar" leva um ponto qualquer ao apoio mais perto. "osso" é a ponta: Fingers ou Toe.
## Na entrada, sai de onde estava e vai para o primeiro apoio.
func _apoiar(passo: Dictionary, lista: Dictionary, osso: String, lugar: Callable) -> Callable:
	var membros: Dictionary[String, Membro] = {}
	var mover: Callable = passo.mover # é por ele que se sabe se ainda é a vez deste passo. Guardar o passo inteiro o prenderia na memória
	var de_volta: bool = passo.ate < passo.de
	var folga: float = passo.get("folga", FOLGA)
	return func(lado: String, livre: Vector3) -> Dictionary:
		if not humano.manobra.fazendo(mover):
			return {}
		var membro: Membro = membros.get_or_add(lado, Membro.new())
		if membro.saiu == Vector3.INF:
			membro.saiu = livre
		var instante := humano.manobra.instante()
		var janela := _janela(lista.get(lado, []), instante, folga)
		if humano.manobra.entrando() < 1.0:
			return _na_entrada(membro, janela, humano.manobra.entrando(), humano.manobra.ponta(osso + lado), lugar, lado, osso == "Toe")
		if janela.is_empty():
			membro.firme = false
			return {}
		if membro.janela != janela[0]:
			membro.janela = janela[0]
			membro.firme = false
		var dentro: bool = instante >= janela[0] and instante <= janela[1]
		if not membro.firme:
			membro.preso = lugar.call(janela[2], lado, livre)
		var chegando: bool = instante > janela[1] if de_volta else instante < janela[0]
		var peso := smoothstep(janela[0] - janela[3], janela[0], instante) * (1.0 - smoothstep(janela[1], janela[1] + janela[4], instante))
		if membro.firme and chegando:
			peso = 1.0 # já veio preso da entrada
		membro.firme = membro.firme or dentro
		return {"ponto": membro.preso, "peso": peso, "onde": janela[2], "larga": not dentro and not chegando}


## O trecho de apoio que vale neste instante: [de, até, onde, folga de antes, folga de depois], ou vazio. Entre dois trechos vizinhos, cada um fica com metade do vão: senão a mão pula de um ao outro.
static func _janela(janelas: Array, instante: float, folga: float) -> Array:
	if not janelas.is_empty() and janelas[0] is float: # as mesmas em toda volta do movimento
		var volta := floorf(instante - janelas[0] + folga)
		janelas = [[janelas[0] + volta, janelas[1] + volta, "degrau"]]
	for i in janelas.size():
		var janela: Array = janelas[i]
		var antes := minf(folga, (janela[0] - janelas[i - 1][1]) / 2.0) if i > 0 else folga
		var depois := minf(folga, (janelas[i + 1][0] - janela[1]) / 2.0) if i < janelas.size() - 1 else folga
		if instante > janela[0] - antes and instante < janela[1] + depois:
			return [janela[0], janela[1], janela[2], antes, depois]
	return []


## Enquanto entra: quem já começa apoiado vai de onde estava ao apoio, o pé com um passo. O outro pé fica no chão até o corpo sair.
func _na_entrada(membro: Membro, janela: Array, parte: float, chega: Vector3, lugar: Callable, lado: String, do_pe: bool) -> Dictionary:
	if janela.is_empty():
		return {"ponto": membro.saiu, "peso": 1.0 - smoothstep(0.7, 1.0, parte), "onde": "chao"} if do_pe else {}
	if not membro.firme:
		membro.preso = lugar.call(janela[2], lado, chega)
		membro.janela = janela[0]
		membro.firme = true
	if not do_pe:
		return {"ponto": membro.preso, "peso": smoothstep(0.0, 0.8, parte), "onde": janela[2]}
	var foi := smoothstep(humano.manobra.pe_sai(), 1.0, parte)
	var ponto := membro.saiu.lerp(membro.preso, foi) + Vector3.UP * ARCO * sin(PI * foi)
	return {"ponto": ponto, "peso": 1.0, "onde": janela[2]}


func _com_a_palma(apoio: Callable, palma: Vector3, dedos: Vector3) -> Callable:
	return func(lado: String, livre: Vector3) -> Dictionary:
		var contato: Dictionary = apoio.call(lado, livre)
		return contato if contato.is_empty() else contato.merged({"palma": palma, "dedos": dedos})


## O valor de uma lista de [instante, valor]: em linha reta de um ao outro, ou em curva lisa.
static func na_reta(pontos: Array, instante: float) -> float:
	for i in range(1, pontos.size()):
		if instante < pontos[i][0]:
			return lerpf(pontos[i - 1][1], pontos[i][1], clampf(inverse_lerp(pontos[i - 1][0], pontos[i][0], instante), 0.0, 1.0))
	return pontos[-1][1]


static func _na_curva(pontos: Array, instante: float) -> float:
	var i := 0
	while i < pontos.size() - 2 and pontos[i + 1][0] < instante:
		i += 1
	var a: Array = pontos[i]
	var b: Array = pontos[mini(i + 1, pontos.size() - 1)]
	var antes: Array = pontos[maxi(i - 1, 0)]
	var depois: Array = pontos[mini(i + 2, pontos.size() - 1)]
	if a == b:
		return a[1]
	var t := clampf(inverse_lerp(a[0], b[0], instante), 0.0, 1.0)
	return cubic_interpolate_in_time(a[1], b[1], antes[1], depois[1], t, b[0] - a[0], antes[0] - a[0], depois[0] - a[0]) if antes != a and depois != b else lerpf(a[1], b[1], t)
