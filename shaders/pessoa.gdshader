shader_type spatial;
// Marca onde a pessoa aparece. Fora dali, silhueta.gdshader pinta quem está atrás de algo.
stencil_mode write, compare_always, 1;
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

// A expressão, por cima da pintura: ver Rosto e dados/expressoes.json. Com força zero, no fim da linha do olho, nada é desenhado, e o rosto é o pintado.
// Medidas em metades da altura do olho. Sobrancelha: quanto sobem a ponta de dentro, o arco e a ponta de fora, e quanto as duas se juntam.
instance uniform vec4 sobrancelha = vec4(0.0);
// Largura, curva para cima, abertura, e que parte da abertura são dentes.
instance uniform vec4 boca = vec4(1.0, 0.0, 0.0, 0.0);
// Quanto a pálpebra de cima fecha, quanto a de baixo sobe, quanto a boca desce, e a força.
instance uniform vec4 olho = vec4(0.0);
// Só em cabeça com "iris" (iris.mjs). Quanto a íris vai para a esquerda da pessoa e para cima, em metades da largura do olho, e o tamanho dela.
instance uniform vec3 iris = vec3(0.0, 0.0, 1.0);
// O mesmo, pelo olhar: a expressão e ele se somam.
instance uniform vec2 olhar = vec2(0.0);
// Onde a cabeça tem isso pintado. Pontas da sobrancelha, dentro e fora; arco e grossura dela; meio, altura e meia largura da boca.
uniform vec4 pontas;
uniform vec2 arco_e_grossura;
uniform vec3 lugar_da_boca;
uniform vec3 cor_da_sobrancelha : source_color;
uniform vec3 cor_dos_labios : source_color;
uniform vec3 cor_da_boca : source_color;
uniform vec3 cor_dos_dentes : source_color;
uniform vec3 cor_da_lingua : source_color;

varying flat vec3 marca;
varying flat int fatia;
// Quanto a pálpebra está fechada, de 0 a 1.
varying float fechado;
// A pálpebra de verdade, feita pelo palpebra.mjs: 1 nela e 0 no resto, e a cor da pele em volta do olho.
// Na íris o primeiro número é -1, e os outros dizem onde o ponto está nela. No fundo do olho é -2 ou -3, e eles são a cor: ver iris.mjs.
varying vec4 folha;
// Aberta, ela espera dentro da cabeça.
const float GUARDADA = 0.05;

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

void vertex() {
	marca = COLOR.rgb;
	fatia = int(round(COLOR.a * 255.0));
	fechado = max(palpebra(TIME + pisca) * step(0.0001, pisca), olho.x);
	folha = CUSTOM0;
	if (folha.x > 0.5 && fechado < 0.7) {
		VERTEX -= NORMAL * GUARDADA;
	}
	if (folha.x < -0.5 && folha.x > -1.5) {
		float meio_olho = abs(folha.w);
		vec2 vai = folha.yz * (iris.z - 1.0) + (iris.xy + olhar) * meio_olho;
		VERTEX += TANGENT * vai.x + cross(NORMAL, TANGENT) * vai.y;
		UV2 += vec2(sign(folha.w), 2.0) * vai / meio_olho; // a pálpebra não anda com ela
	}
}

// A altura do meio da sobrancelha e a grossura dela em t, de 0, a ponta de dentro, a 1, a de fora.
vec2 fio(float t, vec4 muda) {
	float altura = mix(pontas.y + muda.x, pontas.w + muda.z, t) + (arco_e_grossura.x + muda.y) * 6.75 * t * t * (1.0 - t);
	// a ponta de dentro é redonda, e a de fora afina
	return vec2(altura, arco_e_grossura.y * mix(1.0, 0.25, smoothstep(0.55, 1.0, t)) * sqrt(mix(0.15, 1.0, smoothstep(0.0, 0.07, t))));
}

// De 0, fora, a 1, dentro de uma faixa, com a beirada macia.
float faixa(float longe, float meia, float macia) {
	return 1.0 - smoothstep(meia - macia, meia + macia, longe);
}

vec3 expressar(vec3 cor, vec2 onde) {
	float ponto = fwidth(onde.y) * 0.7;
	// apaga a sobrancelha pintada, sem tocar nos cílios, e desenha a outra
	float t = (onde.x - pontas.x) / (pontas.z - pontas.x);
	vec2 antiga = fio(clamp(t, 0.0, 1.0), vec4(0.0));
	float apaga = faixa(abs(onde.y - antiga.x), arco_e_grossura.y * 0.5 + 0.35, 0.25) * faixa(abs(t - 0.5), 0.6, 0.05) * smoothstep(0.95, 1.1, onde.y);
	cor = mix(cor, pele, apaga);
	// a ponta de dentro anda, a de fora fica
	t = (onde.x - pontas.x + sobrancelha.w) / (pontas.z - pontas.x + sobrancelha.w);
	vec2 nova = fio(clamp(t, 0.0, 1.0), sobrancelha);
	cor = mix(cor, cor_da_sobrancelha, faixa(abs(onde.y - nova.x), nova.y * 0.5, ponto) * faixa(abs(t - 0.5), 0.5, ponto * 0.2));

	vec2 na_boca = vec2(onde.x - lugar_da_boca.x, onde.y - lugar_da_boca.y);
	float larga = lugar_da_boca.z;
	vec2 perto = pow(abs(vec2(na_boca.x / (larga + 0.6), (na_boca.y + 0.15) / 0.95)), vec2(4.0));
	cor = mix(cor, pele, 1.0 - smoothstep(0.4, 1.0, perto.x + perto.y));
	na_boca.y += olho.z;
	larga *= boca.x;
	float s = na_boca.x / larga;
	float linha = boca.y * (s * s - 0.4);
	float vao = boca.z * sqrt(max(1.0 - s * s, 0.0));
	float cima = linha + vao * 0.3;
	float baixo = linha - vao * 0.7;
	float dentro = faixa(abs(s), 1.0, ponto * 0.3);
	// o lábio de baixo é só uma sombra embaixo da boca, como na pintura
	float sombra = baixo - 0.42 - na_boca.y;
	cor = mix(cor, mix(pele, cor_dos_labios, 0.5), 0.45 * exp(-sombra * sombra / 0.02) * (1.0 - smoothstep(0.2, 0.62, abs(s))));
	if (boca.z > 0.0) {
		float cheia = smoothstep(-ponto, ponto, cima - na_boca.y) * smoothstep(-ponto, ponto, na_boca.y - baixo) * dentro;
		// a língua, no fundo, e os dentes de cima, que somem antes dos cantos
		float lingua = length(vec2(s / 0.62, (na_boca.y - baixo) / max(boca.z * 0.34, 0.01)));
		vec3 cor_de_dentro = mix(cor_da_lingua, cor_da_boca, smoothstep(0.75, 1.0, lingua));
		float dentes = boca.z * boca.w * (1.0 - smoothstep(0.45, 0.85, abs(s)));
		cor_de_dentro = mix(cor_de_dentro, cor_dos_dentes, smoothstep(-ponto, ponto, na_boca.y - cima + dentes) * step(0.001, dentes));
		cor = mix(cor, cor_de_dentro, cheia);
	}
	// o traço é um só, o de cima, grosso no meio e fino nos cantos. O de baixo mal aparece
	float fino = 1.0 - 0.75 * s * s;
	cor = mix(cor, cor_dos_labios, 0.45 * faixa(abs(na_boca.y - baixo), 0.05 * fino, ponto) * dentro);
	return mix(cor, cor_dos_labios, faixa(abs(na_boca.y - cima), 0.11 * fino, ponto) * dentro);
}

void fragment() {
	if (fatia > 0 && ((coberto >> (fatia - 1)) & 1) == 1) {
		discard;
	}
	vec4 cor = texture(imagem, UV);
	vec3 da_palpebra = folha.x > 0.5 ? pow(folha.yzw, vec3(2.2)) : pele;
	if (folha.x > 0.5) {
		cor = vec4(da_palpebra, 1.0);
	} else if (folha.x < -1.5) {
		cor.rgb = max(cor.rgb * step(-2.5, folha.x), pow(folha.yzw, vec3(2.2)) * (1.0 - 0.45 * smoothstep(0.0, 0.9, UV2.y))); // a sombra da pálpebra de cima
	}
	float no_olho = pow(UV2.x / 1.08, 4.0) + pow(UV2.y / 1.08, 4.0);
	if ((pisca > 0.0 || olho.w > 0.0) && no_olho < 1.0) {
		vec4 aberto = cor;
		float ponto = fwidth(UV2.y) * 0.7;
		float beirada = mix(1.1, -0.82 + 0.3 * UV2.x * UV2.x, fechado);
		// a de baixo sobe sem cílios, e a de cima para nela
		float de_baixo = mix(-1.1, 0.1, olho.y) - 0.25 * UV2.x * UV2.x * olho.y;
		if (olho.y > 0.0) {
			beirada = max(beirada, de_baixo);
			if (UV2.y < de_baixo) {
				cor = vec4(mix(pele, cor_dos_labios, 0.45 * smoothstep(de_baixo - 0.2, de_baixo, UV2.y)), 1.0);
			}
		}
		if (UV2.y > beirada && fechado > 0.0) {
			// os cílios são grossos no meio do lado de fora e somem nos cantos
			float grossos = 0.26 * sqrt(max(1.0 - UV2.x * UV2.x, 0.0));
			cor = vec4(mix(cor_dos_cilios, da_palpebra, smoothstep(-ponto, ponto, UV2.y - beirada - grossos)), 1.0);
		}
		// a pálpebra acaba aos poucos na pele em volta
		cor = mix(aberto, cor, 1.0 - smoothstep(0.7, 1.0, no_olho) * step(0.5, fechado));
	}
	if (olho.w > 0.0 && UV2.x < 4.0) {
		cor.rgb = expressar(cor.rgb, vec2(UV2.x * 2.0, UV2.y));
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
