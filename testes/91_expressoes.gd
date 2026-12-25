extends "res://testes/base.gd"
## O rosto muda com o que acontece com a pessoa, e volta a ser o pintado. Os outros NPCs não mudam.

const QUEM := {"molde": "homem", "pecas": {"cabeca": "careca_homem_2", "corpo": "homem_p15"}, "falas": ["Olá, tudo bem com você?"], "firma_o_pe": true, "expressoes": true}
const LUGAR := Vector3(-20, 0, 20)

var _quem: Humano


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	_conferir_tabela()
	Pessoas.npcs["npc88"] = QUEM
	Pessoas.npcs["npc87"] = QUEM.merged({"expressoes": false}, true)
	_quem = mundo.criar("npc88", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	var outra := mundo.criar("npc87", Transform3D(Basis.IDENTITY, LUGAR + Vector3.RIGHT * 3.0)) as Humano
	mundo.adicionar(outra)
	for pessoa: Humano in [_quem, outra]:
		pessoa.cabeca.definir_rotina("")
	conferir("sem a coluna, a pessoa não tem a peça", outra.get_node_or_null("Rosto") == null)
	await esperar(0.5)
	conferir("parada, o rosto é o pintado", _forma() == Expressao.NEUTRA and _forca() == 0.0, [_forma(), _forca()])

	_quem.fala.dizer("Olá, tudo bem com você hoje?")
	var bocas := {}
	for i in 60:
		await physics_frame
		bocas[_forma()] = true
	conferir("falando, a boca troca de forma", bocas.size() >= 3 and bocas.keys().all(func(f: String) -> bool: return f.begins_with("conversa")), bocas.keys())
	await esperar(3.0)
	conferir("calou, o rosto volta ao pintado", _forca() == 0.0, _forma())

	_quem.gesticular("comemorar")
	await esperar(0.3)
	conferir("comemorando, alegria", _forma() == "alegria" and _forca() == 1.0, _forma())
	await esperar(4.0)

	_quem.luta.alternar_guarda()
	await esperar(0.5)
	conferir("em guarda, cara de luta", _forma() == "luta", _forma())
	_quem.luta.golpear("direto")
	await esperar(0.1)
	conferir("golpeando, esforço", _forma() == "esforco", _forma())
	await esperar(1.5)
	_quem.vida.atual -= 1
	await esperar(0.1)
	conferir("ferida, dor, mesmo em guarda", _forma() == "dor", _forma())
	await esperar(1.0)
	conferir("a dor passa, e volta a luta", _forma() == "luta", _forma())
	_quem.luta.sair_da_guarda()
	await esperar(1.5)
	conferir("a luta acaba, e o rosto volta", _forma() == Expressao.NEUTRA, _forma())

	_quem.vida.atual = 2
	await esperar(1.5)
	conferir("com pouca vida, cansaço", _forma() == "cansaco", _forma())
	_quem.vestir(Pessoas.aparencia_de("npc88"))
	await esperar(0.2)
	conferir("trocou de aparência, e a cara continua", _forca() == 1.0)
	_quem.morrer()
	await esperar(0.5)
	conferir("morta, olhos fechados", _forma() == "desmaiado", _forma())
	_quem.reviver()
	await esperar(6.0)
	conferir("reviveu, o rosto volta ao pintado", _forma() == Expressao.NEUTRA and _forca() == 0.0, _forma())


## Todo nome usado existe, e quem tem "expressoes" tem uma cabeça que serve.
func _conferir_tabela() -> void:
	var escolha: Dictionary = Expressao.tabela.escolha
	var usadas: Array = escolha.gestos.values()
	for situacao: Dictionary in escolha.situacoes:
		usadas.append_array(situacao.formas)
	conferir("toda forma usada existe", usadas.all(func(f: String) -> bool: return Expressao.tabela.formas.has(f)), usadas)
	var npcs := Tabela.ler("res://dados_do_jogo/npcs.json")
	var moldes := Tabela.ler("res://dados_do_jogo/moldes.json")
	for npc: String in npcs:
		if npcs[npc].get("expressoes", false):
			conferir("%s tem uma cabeça com expressões" % npc, Expressao.serve(npcs[npc].get("pecas", moldes[npcs[npc].molde].pecas).cabeca))


func _forma() -> String:
	return (_quem.get_node("Rosto") as Rosto).agora


## Zero é o rosto pintado, sem desenho por cima.
func _forca() -> float:
	var valor: Variant = (_quem.aparencia.find_child("cabeca", true, false) as MeshInstance3D).get_instance_shader_parameter("olho")
	return 0.0 if valor == null else (valor as Vector4).w
