shader_type spatial;
// Pessoas montadas por peças. A imagem e o material são um só para todas, e as cores são de cada pessoa.
// Onde há pele, a quarta cor da imagem é cheia. Cabelo e tecidos são marcados na malha: vermelho, verde e azul.

uniform sampler2D imagem : source_color, filter_linear_mipmap_anisotropic;
instance uniform vec3 tom_da_pele = vec3(1.0);
// A cor nova, já dividida pelo brilho médio da original. O quarto número liga a troca.
instance uniform vec4 cor_0 = vec4(0.0);
instance uniform vec4 cor_1 = vec4(0.0);
instance uniform vec4 cor_2 = vec4(0.0);

varying flat vec3 marca;

void vertex() {
	marca = COLOR.rgb;
}

// Da imagem fica só a luz e a sombra, e a cor é a nova.
vec3 tingir(vec3 cor, vec4 nova, float onde) {
	float luz = dot(cor, vec3(0.2126, 0.7152, 0.0722));
	return mix(cor, nova.rgb * luz, nova.a * step(0.5, onde));
}

void fragment() {
	vec4 cor = texture(imagem, UV);
	vec3 pintada = cor.rgb * mix(vec3(1.0), tom_da_pele, smoothstep(0.35, 0.9, cor.a));
	pintada = tingir(pintada, cor_0, marca.r);
	pintada = tingir(pintada, cor_1, marca.g);
	pintada = tingir(pintada, cor_2, marca.b);
	ALBEDO = pintada;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
