shader_type spatial;
// Usa a cor do vértice, desenha manchas de tom e varia um pouco cada cubo de 0,055 m.
// Assim o arquivo do chão guarda só a forma e continua pequeno em mapas grandes.
uniform float cubo = 0.055;
uniform float variacao : hint_range(0.0, 0.5) = 0.13;
// Força das manchas largas. A praça usa 0.
uniform float manchas : hint_range(0.0, 1.0) = 1.0;

varying vec3 posicao;
varying vec3 normal_local;

void vertex() {
	posicao = VERTEX;
	normal_local = NORMAL;
}

float sorteio(ivec3 c) {
	uint n = uint(c.x + 4096) * 73856093u ^ uint(c.y + 4096) * 19349663u ^ uint(c.z + 4096) * 83492791u;
	n = (n ^ (n >> 13u)) * 1274126177u;
	n ^= n >> 16u;
	return float(n & 65535u) / 65535.0;
}

// Sorteio suave, para formar manchas em vez de pontos.
float suave(vec2 p, int camada) {
	ivec2 i = ivec2(floor(p));
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(sorteio(ivec3(i.x, camada, i.y)), sorteio(ivec3(i.x + 1, camada, i.y)), f.x);
	float b = mix(sorteio(ivec3(i.x, camada, i.y + 1)), sorteio(ivec3(i.x + 1, camada, i.y + 1)), f.x);
	return mix(a, b, f.y);
}

void fragment() {
	// entra meio cubo na superfície para pegar sempre o cubo certo
	ivec3 celula = ivec3(floor(posicao / cubo - normal_local * 0.5));
	vec2 plano = vec2(celula.xz);
	float mancha = suave(plano * 0.045, 900) * 0.6 + suave(plano * 0.16, 901) * 0.4;
	// quatro tons bem marcados, como no resto do visual
	float tom = (floor(clamp((mancha - 0.2) / 0.6, 0.0, 0.999) * 4.0) - 1.5) * 0.12 * manchas;
	float grao = (sorteio(celula) - 0.5) * 2.0 * variacao;
	ALBEDO = COLOR.rgb * (1.0 + tom) * (1.0 + grao);
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
}
