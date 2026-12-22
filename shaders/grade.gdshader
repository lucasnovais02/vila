shader_type spatial;
// Linhas de régua a cada 10 cm, mais fortes a cada 50 cm, medidas a partir do centro do objeto. Para o estúdio.
uniform vec3 fundo : source_color = vec3(0.55);
uniform vec3 linha : source_color = vec3(0.4);
uniform vec3 linha_forte : source_color = vec3(0.2);
// 1 é parede: a luz e a sombra não mudam a cor. 0 é chão: mostra a sombra de quem pisa.
uniform float propria_luz = 0.0;
varying vec3 lugar;
varying vec3 lado;

void vertex() {
	lugar = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - vec3(MODEL_MATRIX[3].x, 0.0, MODEL_MATRIX[3].z);
	lado = abs(NORMAL);
}

float risco(vec2 p, float passo, float grossura) {
	vec2 longe = abs(fract(p / passo + 0.5) - 0.5) * passo;
	vec2 fio = max(fwidth(p), vec2(0.0001));
	vec2 r = 1.0 - smoothstep(vec2(grossura) - fio * 0.5, vec2(grossura) + fio * 0.5, longe);
	return max(r.x, r.y);
}

void fragment() {
	vec2 p = lado.y > 0.5 ? lugar.xz : lado.x > 0.5 ? lugar.zy : lugar.xy;
	vec3 cor = mix(fundo, linha, risco(p, 0.1, 0.0015));
	cor = mix(cor, linha_forte, risco(p, 0.5, 0.004));
	ALBEDO = cor * (1.0 - propria_luz);
	EMISSION = cor * propria_luz;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
