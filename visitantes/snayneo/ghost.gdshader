shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_always,shadows_disabled;
uniform float power=0.;
void fragment(){
    float rim=1.-abs(dot(normalize(NORMAL),normalize(VIEW)));
    ALBEDO=mix(vec3(.72,.02,.12),vec3(1.,.38,.42),rim);
    ALPHA=power*(.35+.65*rim);
}
