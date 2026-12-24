shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D paint : source_color,filter_linear_mipmap_anisotropic,repeat_disable;
#include "res://visitantes/snayneo/face.gdshaderinc"
void fragment(){
    vec3 col=face_color(paint,UV);
    vec3 n=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz);
    float light=smoothstep(-.26,.02,dot(n,normalize(vec3(-.88,.8,-.46))));
    float rim=pow(1.-abs(dot(normalize(NORMAL),normalize(VIEW))),3.);
    ALBEDO=col*mix(vec3(.84,.852,.923),vec3(1.10,1.041,.981),light)+vec3(1.,.91,.68)*rim*(.032+.215*light);
}