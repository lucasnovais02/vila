shader_type spatial;
// Usa a cor do vértice e varia um pouco o tom de cada cubo de 0,055 m.
// Assim o chão pode ter poucos polígonos e ainda mostrar os cubos.
uniform float cubo = 0.055;
uniform float variacao : hint_range(0.0, 0.5) = 0.13;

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

void fragment() {
	// entra meio cubo na superfície para pegar sempre o cubo certo
	ivec3 celula = ivec3(floor(posicao / cubo - normal_local * 0.5));
	ALBEDO = COLOR.rgb * (1.0 + (sorteio(celula) - 0.5) * 2.0 * variacao);
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
}
