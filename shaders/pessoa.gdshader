shader_type spatial;
// Pessoas montadas por peças. A imagem e o material são um só para todas, e as cores são de cada pessoa.
// Onde há pele, a quarta cor da imagem é cheia. Cabelo e tecidos são marcados na malha: vermelho, verde e azul.

uniform sampler2D imagem : source_color, filter_linear_mipmap_anisotropic;
instance uniform vec3 tom_da_pele = vec3(1.0);
// Fatias do corpo cobertas pela roupa, uma por casa do número. A malha diz na quarta cor em que fatia está, e zero não se esconde.
instance uniform int coberto = 0;
// Zero não pisca. Outro número é de onde no tempo esta pessoa começa, para ninguém piscar junto. O segundo UV diz onde está o olho.
instance uniform float pisca = 0.0;
// De 0, pele lisa, a 1, cada triângulo com a sua luz, como na Cargo Girl.
instance uniform float facetas = 0.0;
uniform vec3 pele : source_color = vec3(1.0);
uniform vec3 cor_dos_cilios : source_color = vec3(0.11, 0.07, 0.07);
// A cor nova, já dividida pelo brilho médio da original. O quarto número liga a troca.
instance uniform vec4 cor_0 = vec4(0.0);
instance uniform vec4 cor_1 = vec4(0.0);
instance uniform vec4 cor_2 = vec4(0.0);

varying flat vec3 marca;
varying flat int fatia;

void vertex() {
	marca = COLOR.rgb;
	fatia = int(round(COLOR.a * 255.0));
}

// Da imagem fica só a luz e a sombra, e a cor é a nova.
vec3 tingir(vec3 cor, vec4 nova, float onde) {
	float luz = dot(cor, vec3(0.2126, 0.7152, 0.0722));
	return mix(cor, nova.rgb * luz, nova.a * step(0.5, onde));
}

const float ENTRE_PISCADAS = 4.2;
const float DURA = 0.17;

// De 0, aberto, a 1, fechado. De três em três, pisca duas vezes seguidas.
float palpebra(float tempo) {
	float neste = mod(tempo, ENTRE_PISCADAS);
	float fecha = 1.0 - abs(neste / DURA * 2.0 - 1.0);
	if (mod(floor(tempo / ENTRE_PISCADAS), 3.0) < 1.0) {
		fecha = max(fecha, 1.0 - abs((neste - DURA * 1.6) / DURA * 2.0 - 1.0));
	}
	return smoothstep(0.0, 0.7, fecha);
}

void fragment() {
	if (fatia > 0 && ((coberto >> (fatia - 1)) & 1) == 1) {
		discard;
	}
	vec4 cor = texture(imagem, UV);
	if (pisca > 0.0 && pow(UV2.x, 4.0) + pow(UV2.y, 4.0) < 1.0) {
		float fechado = palpebra(TIME + pisca);
		float beirada = mix(1.1, -0.82 + 0.3 * UV2.x * UV2.x, fechado);
		if (UV2.y > beirada && fechado > 0.0) {
			cor = vec4(UV2.y < beirada + 0.26 ? cor_dos_cilios : pele, 1.0);
		}
	}
	vec3 pintada = cor.rgb * mix(vec3(1.0), tom_da_pele, smoothstep(0.35, 0.9, cor.a));
	pintada = tingir(pintada, cor_0, marca.r);
	pintada = tingir(pintada, cor_1, marca.g);
	pintada = tingir(pintada, cor_2, marca.b);
	ALBEDO = pintada;
	if (facetas > 0.0) {
		vec3 reta = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
		NORMAL = normalize(mix(NORMAL, reta * sign(dot(reta, VIEW)), facetas));
	}
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
