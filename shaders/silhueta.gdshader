shader_type spatial;
// O segundo passo das pessoas: pinta de cor lisa a parte que está atrás de algo. Um material só para todas.
// O estêncil vale 1 onde se vê alguma pessoa (pessoa.gdshader) ou o que ela carrega (marca.gdshader), e ali não se pinta.
// Pintar também marca: cada ponto é pintado uma vez, e braço sobre tronco não fica mais forte.
render_mode unshaded, depth_draw_never, depth_test_inverted, shadows_disabled, fog_disabled;
stencil_mode read, write, compare_not_equal, 1;

// A quarta cor é a força. Os valores vêm de dados/silhueta.json.
uniform vec4 cor : source_color;
// Metros à frente da pessoa, na direção da câmera, que não a escondem: o chão no pé, a grama.
uniform float folga;

void vertex() {
	vec4 ponto = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	// anda na linha do olhar, para não sair do lugar na tela
	if (PROJECTION_MATRIX[3][3] == 1.0) {
		ponto.z += folga;
	} else {
		ponto.xyz *= max(1.0 - folga / length(ponto.xyz), 0.1);
	}
	POSITION = PROJECTION_MATRIX * ponto;
}

void fragment() {
	ALBEDO = cor.rgb;
	ALPHA = cor.a;
}
