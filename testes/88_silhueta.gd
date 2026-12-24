extends "res://testes/base.gd"
## Quem está atrás de algo aparece em silhueta. Aqui não há tela: confere as ligações. A cor na tela quem mede é "node testes/rodar.mjs fotos 30".


func testar() -> void:
	var silhueta := Montagem._silhueta
	conferir("a tabela liga a silhueta", silhueta != null)
	var tabela: Dictionary = Tabela.ler("res://dados/silhueta.json")
	var cor: Color = silhueta.get_shader_parameter("cor")
	conferir("a cor, a força e a folga são as da tabela", cor.is_equal_approx(Color(Color(tabela.cor), tabela.forca)) and is_equal_approx(silhueta.get_shader_parameter("folga"), tabela.folga), cor)
	conferir("desligada na tabela, não há segundo passo", Montagem._criar_silhueta(tabela.merged({"ligada": false}, true)) == null)

	var feita := mundo.criar(Pessoas.nova({"molde": "rapaz", "pecas": {"cabeca": "careca_homem_2", "corpo": "homem_p12"}}), Transform3D(Basis.IDENTITY, Vector3(0, 0.05, 6))) as Humano
	mundo.adicionar(feita)
	await quadros()
	var malhas := feita.aparencia.find_children("*", "MeshInstance3D", true, false)
	conferir("todas as peças usam a mesma silhueta", not malhas.is_empty() and malhas.all(func(m: MeshInstance3D) -> bool: return (m.material_override as ShaderMaterial).next_pass == silhueta), malhas.size())
	conferir("a marca vem antes da silhueta, e as duas antes do que é transparente", Montagem._marca.render_priority < silhueta.render_priority and silhueta.render_priority < 0)

	var caixa := mundo.criar("caixa", feita.global_transform) as Carregavel
	mundo.adicionar(caixa)
	conferir("no chão, a caixa é comum", _marcadas(caixa, null))
	feita.carregador.pegar(caixa, true)
	await esperar(0.5)
	conferir("nos braços, a caixa não faz de quem a leva uma silhueta", _marcadas(caixa, Montagem._marca))
	feita.carregador.soltar()
	await esperar(0.5)
	conferir("solta, volta a ser comum", _marcadas(caixa, null))
	var enxada := mundo.criar("enxada", feita.global_transform) as Carregavel
	mundo.adicionar(enxada)
	feita.carregador.pegar(enxada, true)
	await esperar(0.5)
	conferir("e a enxada na mão também não", _marcadas(enxada, Montagem._marca))
	feita.carregador.soltar()
	await _no_banco(feita)


## O banco tapa as pernas de quem senta nele, e o dono viu isso azul.
func _no_banco(primeira: Humano) -> void:
	var banco := mundo.criar("banco", Transform3D(Basis.IDENTITY, Vector3(0, 0, 12))) as Node3D
	mundo.adicionar(banco)
	var assentos := banco.find_children("*", "Assento", true, false)
	conferir("vazio, o banco é comum", _marcadas(banco, null))
	var segunda := mundo.criar(Pessoas.nova({"molde": "rapaz", "pecas": {"cabeca": "careca_homem_2", "corpo": "homem_p12"}}), Transform3D(Basis.IDENTITY, Vector3(3, 0.05, 14))) as Humano
	mundo.adicionar(segunda)
	segunda.cabeca.definir_rotina("")
	primeira.cabeca.definir_rotina("")
	primeira.ocupacao.ocupar(assentos[0])
	await esperar(0.1)
	conferir("quem senta não vira silhueta atrás do banco", _marcadas(banco, Montagem._marca))
	segunda.ocupacao.ocupar(assentos[1])
	await ate(func() -> bool: return primeira.ocupacao.chegou() and segunda.ocupacao.chegou(), 5.0)
	conferir("a primeira levanta", primeira.ocupacao.deixar())
	conferir("ainda saindo, sem silhueta", _marcadas(banco, Montagem._marca))
	await ate(func() -> bool: return not primeira.ocupacao.em_transicao(), 5.0)
	conferir("com a outra sentada, o banco continua marcado", _marcadas(banco, Montagem._marca))
	segunda.ocupacao.soltar()
	conferir("vazio de novo, volta a ser comum", _marcadas(banco, null))


func _marcadas(item: Node3D, marca: Material) -> bool:
	var malhas := item.find_children("*", "GeometryInstance3D", true, false)
	return not malhas.is_empty() and malhas.all(func(m: GeometryInstance3D) -> bool: return m.material_overlay == marca)
