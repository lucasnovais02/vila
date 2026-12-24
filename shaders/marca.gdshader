shader_type spatial;
// Não aparece: só marca no estêncil onde se vê o que uma pessoa carrega, para ela não virar silhueta atrás da própria caixa.
render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled;
stencil_mode write, compare_always, 1;

void fragment() {
	ALPHA = 0.0;
}
