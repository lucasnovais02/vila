@tool
class_name Montagem
## Monta a aparência de uma pessoa com peças de modelos diferentes. Cada peça existe em um arquivo só, e todas encaixam,
## porque fazer_pecas.mjs deixa o pescoço e os ossos iguais. Os ossos e os movimentos vêm do corpo, e as outras peças vestem
## o esqueleto dele. As cores são trocadas na hora, sem imagem nova. A pele de todas as peças fica da cor da do rosto.

const PASTA := "res://vila_modelos/%s"
const SOMBREADOR := preload("res://shaders/pessoa.gdshader")
const SILHUETA := preload("res://shaders/silhueta.gdshader")
const MARCA := preload("res://shaders/marca.gdshader")
## A silhueta e a marca vêm antes de tudo o que é transparente, e a marca vem primeiro.
const ORDEM_DA_MARCA := Material.RENDER_PRIORITY_MIN
const ORDEM_DA_SILHUETA := ORDEM_DA_MARCA + 1

## Uma linha por tipo de peça: as malhas que ela traz do seu modelo, e as pastas onde estão os modelos. Um nome só existe em uma pasta.
## Quem não tiver alguma das malhas fica sem ela.
static var partes: Dictionary = Tabela.ler("res://dados/partes.json")
## Um material por imagem, usado por todas as pessoas que têm aquela peça.
static var _materiais: Dictionary[Texture2D, ShaderMaterial] = {}
## Pinta de cor lisa quem está atrás de algo. Um só para todas as pessoas. Vazio, se estiver desligada na tabela.
static var _silhueta := _criar_silhueta(Tabela.ler("res://dados/silhueta.json"))
static var _marca := _criar_marca()


## Tudo vem da tabela. "pecas" diz os modelos: {"cabeca": "guild_tailor", "corpo": "fazendeiro"}. Essas duas são obrigatórias.
## Cabelo e roupa são peças a mais: {"calca": "calca_larga"}. Vazio é ficar sem. Cabelo só entra em cabeça careca.
## A pele que ela cobre some, para não atravessar o pano.
## "cores" diz só o que muda: {"cabelo": "#c9a24a", "camisa": "#3f5f7a"}. O nome dos tecidos é o do modelo de cada peça.
## "medidas" também: {"peso": 0.8, "altura": 1.04}. Zero é como o modelo veio, e a altura normal é 1.
static func montar(pecas: Dictionary, cores := {}, medidas := {}) -> Aparencia:
	var aparencia := Aparencia.new()
	aparencia.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var abertos: Dictionary[String, Node3D] = {}
	pecas = pecas.duplicate()
	for parte: String in pecas.keys():
		if pecas[parte] == "":
			pecas.erase(parte)
	for modelo: String in pecas.values():
		if not abertos.has(modelo):
			abertos[modelo] = _abrir(modelo)
	var base := abertos[pecas.corpo]
	aparencia.corpo = pecas.corpo
	aparencia.add_child(base)

	var do_rosto := _medidas(abertos[pecas.cabeca])
	var malhas: Array[MeshInstance3D] = []
	var coberto := 0
	for parte: String in pecas:
		var da_peca := _medidas(abertos[pecas[parte]])
		if _esta_por_baixo(parte, pecas, abertos) or partes[parte].get("so_em_careca", false) and not do_rosto.has("careca"):
			continue
		coberto |= int(da_peca.get("cobre", 0))
		for malha in _trazer(partes[parte].malhas, abertos[pecas[parte]], base):
			malha.material_override = _material_de(malha)
			if pecas[parte] != pecas.cabeca:
				malha.set_instance_shader_parameter("tom_da_pele", _tom(_pele(da_peca), _pele(do_rosto)))
			_tingir(malha, cores, da_peca)
			malha.set_instance_shader_parameter("facetas", float(da_peca.get("facetas", 0.0)))
			malhas.append(malha)
	_malha(base, "corpo").set_instance_shader_parameter("coberto", coberto)
	if do_rosto.has("pisca"):
		_piscar(_malha(base, "cabeca"), do_rosto)
	aparencia.com_expressoes = Expressao.serve(pecas.cabeca)
	if aparencia.com_expressoes:
		aparencia.com_iris = Expressao.tabela.cabecas[pecas.cabeca].get("iris", false)
		Expressao.preparar(_malha(base, "cabeca").material_override, pecas.cabeca)
	if do_rosto.has("chapeu"):
		_assentar_chapeu(base, do_rosto.chapeu)
	_medir(aparencia, malhas, medidas, _medidas(base))
	if _silhueta != null:
		_marcar_o_que_leva(base)

	for modelo: String in abertos:
		if abertos[modelo] != base:
			abertos[modelo].free()
	return aparencia


## Uma peça some se outra cobre tudo o que ela cobre e mais: os pés trocados, por exemplo, dentro de uma calça com sapato.
static func _esta_por_baixo(parte: String, pecas: Dictionary, abertos: Dictionary[String, Node3D]) -> bool:
	var cobre := int(_medidas(abertos[pecas[parte]]).get("cobre", 0))
	if cobre == 0:
		return false
	for outra: String in pecas:
		var da_outra := int(_medidas(abertos[pecas[outra]]).get("cobre", 0))
		if da_outra != cobre and da_outra & cobre == cobre:
			return true
	return false


## Os modelos que servem para uma peça, em ordem alfabética.
static func opcoes(parte: String) -> PackedStringArray:
	var nomes := PackedStringArray()
	for pasta: String in partes[parte].pastas:
		for arquivo in ResourceLoader.list_directory(PASTA % pasta):
			if arquivo.ends_with(".glb"):
				nomes.append(arquivo.get_basename())
	nomes.sort()
	return nomes


## O que o script de modelos gravou no arquivo: pele, tecidos que mudam de cor, tipo de corpo.
static func medidas_de(modelo: String) -> Dictionary:
	var aberto := _abrir(modelo)
	var medidas := _medidas(aberto)
	aberto.free()
	return medidas


static func _abrir(nome: String) -> Node3D:
	for parte: String in partes:
		for pasta: String in partes[parte].pastas:
			var arquivo := PASTA % pasta + "/%s.glb" % nome
			if ResourceLoader.exists(arquivo):
				return (load(arquivo) as PackedScene).instantiate() as Node3D
	push_error("Não achei a peça %s" % nome)
	return null


static func _medidas(modelo: Node3D) -> Dictionary:
	return modelo.find_child("pessoa", true, false).get_meta("extras")


static func _malha(modelo: Node3D, nome: String) -> MeshInstance3D:
	return modelo.find_child(nome, true, false) as MeshInstance3D


## Passa as malhas de uma peça para o esqueleto da base, no lugar das que ela tinha com o mesmo nome.
static func _trazer(nomes: Array, de: Node3D, base: Node3D) -> Array[MeshInstance3D]:
	var malhas: Array[MeshInstance3D] = []
	var esqueleto := base.find_children("*", "Skeleton3D", true, false)[0]
	for nome: String in nomes:
		var malha := _malha(de, nome)
		if de != base:
			var sai := _malha(base, nome)
			if sai != null:
				sai.free()
			if malha != null:
				var modelo := malha
				malha = MeshInstance3D.new()
				malha.name = nome
				malha.mesh = modelo.mesh
				malha.skin = modelo.skin
				esqueleto.add_child(malha)
				malha.skeleton = NodePath("..")
		if malha != null:
			malhas.append(malha)
	return malhas


## O sombreador fecha a pálpebra sozinho, então não custa nada ao processador. Cada pessoa começa em um ponto diferente.
static func _piscar(rosto: MeshInstance3D, do_rosto: Dictionary) -> void:
	(rosto.material_override as ShaderMaterial).set_shader_parameter("pele", _pele(do_rosto).linear_to_srgb())
	rosto.set_instance_shader_parameter("pisca", randf_range(1.0, 100.0))


## O lugar do chapéu vem em relação ao osso da cabeça: três números de lugar e um de tamanho.
static func _assentar_chapeu(modelo: Node3D, medida: Array) -> void:
	var ponto := modelo.find_child("ponto_cabeca", true, false) as Node3D
	var direcao := ponto.transform.basis.orthonormalized()
	ponto.transform = Transform3D(direcao.scaled(Vector3.ONE * float(medida[3])), direcao * Vector3(medida[0], medida[1], medida[2]))


static func _pele(medidas: Dictionary) -> Color:
	return Color8(int(medidas.pele[0]), int(medidas.pele[1]), int(medidas.pele[2])).srgb_to_linear()


static func _tom(de: Color, para: Color) -> Vector3:
	return Vector3(para.r / de.r, para.g / de.g, para.b / de.b)


## O tipo de corpo diz até onde cada medida vai. A altura muda a pessoa inteira, e as outras deformam todas as peças juntas.
static func _medir(aparencia: Aparencia, malhas: Array[MeshInstance3D], medidas: Dictionary, do_corpo: Dictionary) -> void:
	var limites: Dictionary = do_corpo.limites
	var carga := aparencia.find_child("ponto_carga", true, false) as Node3D
	for nome: String in medidas:
		if not limites.has(nome):
			push_warning("Medida desconhecida: %s" % nome)
			continue
		var valor := clampf(medidas[nome], limites[nome][0], limites[nome][1])
		if nome == "altura":
			aparencia.altura = valor
			continue
		for malha in malhas:
			var forma := malha.find_blend_shape_by_name(nome)
			if forma >= 0:
				malha.set_blend_shape_value(forma, valor)
		# a barriga não entra na caixa que a pessoa leva
		carga.position.z += maxf(valor, 0.0) * float(do_corpo.afasta_a_carga.get(nome, 0.0))


## A malha marca onde está o cabelo e cada tecido, nesta ordem.
static func _tingir(malha: MeshInstance3D, cores: Dictionary, da_peca: Dictionary) -> void:
	var nomes: Array = ["cabelo"] + da_peca.tecidos
	for qual in nomes.size():
		var brilho := float(da_peca.brilhos[qual])
		if cores.has(nomes[qual]) and brilho > 0.0:
			var nova := Color(cores[nomes[qual]]).srgb_to_linear()
			malha.set_instance_shader_parameter("cor_%d" % qual, Vector4(nova.r / brilho, nova.g / brilho, nova.b / brilho, 1.0))


static func _material_de(malha: MeshInstance3D) -> ShaderMaterial:
	var imagem := (malha.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture
	if not _materiais.has(imagem):
		var novo := ShaderMaterial.new()
		novo.shader = SOMBREADOR
		novo.set_shader_parameter("imagem", imagem)
		novo.next_pass = _silhueta
		_materiais[imagem] = novo
	return _materiais[imagem]


static func _criar_silhueta(tabela: Dictionary) -> ShaderMaterial:
	if not tabela.ligada:
		return null
	var nova := ShaderMaterial.new()
	nova.shader = SILHUETA
	nova.render_priority = ORDEM_DA_SILHUETA
	nova.set_shader_parameter("cor", Color(Color(tabela.cor), tabela.forca))
	nova.set_shader_parameter("folga", tabela.folga)
	return nova


static func _criar_marca() -> ShaderMaterial:
	var nova := ShaderMaterial.new()
	nova.shader = MARCA
	nova.render_priority = ORDEM_DA_MARCA
	return nova


## A caixa nos braços, a enxada na mão e o chapéu tapam a pessoa, e isso não é estar escondida. Fora dela, voltam a ser objetos comuns.
static func _marcar_o_que_leva(base: Node3D) -> void:
	for nome: String in ["ponto_carga", "ponto_cabeca"]:
		var ponto := base.find_child(nome, true, false)
		if ponto != null:
			_marcar_o_que_entra(ponto)
	# o ponto da mão só nasce quando a pessoa pega algo: a Aparencia prende um nó no osso, e o ponto dentro dele
	base.find_children("*", "Skeleton3D", true, false)[0].child_entered_tree.connect(_ao_prender_no_osso)


static func _ao_prender_no_osso(preso: Node) -> void:
	if preso is BoneAttachment3D and not preso.child_entered_tree.is_connected(_marcar_o_que_entra):
		preso.child_entered_tree.connect(_marcar_o_que_entra)


## Quem volta ao mapa passa aqui de novo, e não se liga duas vezes.
static func _marcar_o_que_entra(ponto: Node) -> void:
	var entra := marcar.bind(true)
	if not ponto.child_entered_tree.is_connected(entra):
		ponto.child_entered_tree.connect(entra)
		ponto.child_exiting_tree.connect(marcar.bind(false))


## O que está marcado não faz de ninguém uma silhueta. Marca-se também o banco em que ela senta: ver Ocupacao.
static func marcar(item: Node, sim: bool) -> void:
	for malha: GeometryInstance3D in item.find_children("*", "GeometryInstance3D", true, false):
		malha.material_overlay = _marca if sim else null
