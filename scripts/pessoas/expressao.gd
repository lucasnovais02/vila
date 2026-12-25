@tool
class_name Expressao
## As expressões do rosto, de dados/expressoes.json: a forma de cada uma e onde cada cabeça tem a sobrancelha e a boca pintadas.
## Uma forma é o quanto muda a partir do rosto da pessoa, em metades da altura do olho. Quem desenha é o pessoa.gdshader, por cima da pintura.

const NEUTRA := "neutra"

static var tabela: Dictionary = Tabela.ler("res://dados/expressoes.json")


static func serve(cabeca: String) -> bool:
	return tabela.cabecas.has(cabeca)


## Diz ao material da cabeça onde está o que se apaga e se desenha de novo.
static func preparar(material: ShaderMaterial, cabeca: String) -> void:
	var dela: Dictionary = tabela.cabecas[cabeca]
	material.set_shader_parameter("pontas", Vector4(dela.pontas[0], dela.pontas[1], dela.pontas[2], dela.pontas[3]))
	material.set_shader_parameter("arco_e_grossura", Vector2(dela.arco, dela.grossura))
	material.set_shader_parameter("lugar_da_boca", Vector3(dela.boca[0], dela.boca[1], dela.boca[2]))
	material.set_shader_parameter("cor_da_sobrancelha", Color(dela.cores.sobrancelha))
	material.set_shader_parameter("cor_dos_labios", Color(dela.cores.labios))
	material.set_shader_parameter("cor_da_boca", Color(tabela.cores.boca))
	material.set_shader_parameter("cor_dos_dentes", Color(tabela.cores.dentes))
	material.set_shader_parameter("cor_da_lingua", Color(tabela.cores.lingua))


## A sobrancelha, a boca, a íris e o olho, como o sombreador espera. A força, no fim do olho, é zero só na neutra.
static func forma(nome: String) -> Array[Vector4]:
	var dela: Dictionary = tabela.formas[nome]
	return [
		Vector4(dela.get("dentro", 0.0), dela.get("meio", 0.0), dela.get("fora", 0.0), dela.get("junta", 0.0)),
		Vector4(dela.get("largura", 1.0), dela.get("curva", 0.0), dela.get("abre", 0.0), dela.get("dentes", 0.0)),
		Vector4(dela.get("olha", [0.0, 0.0])[0], dela.get("olha", [0.0, 0.0])[1], dela.get("iris", 1.0), 0.0),
		Vector4(dela.get("fecha", 0.0), dela.get("sobe", 0.0), dela.get("desce", 0.0), 0.0 if nome == NEUTRA else 1.0),
	]


static func mostrar(rosto: MeshInstance3D, partes: Array[Vector4]) -> void:
	rosto.set_instance_shader_parameter("sobrancelha", partes[0])
	rosto.set_instance_shader_parameter("boca", partes[1])
	rosto.set_instance_shader_parameter("iris", Vector3(partes[2].x, partes[2].y, partes[2].z))
	rosto.set_instance_shader_parameter("olho", partes[3])
