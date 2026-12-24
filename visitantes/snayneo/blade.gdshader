shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float reveal=0.;
uniform float span=1.;
varying float along;
void vertex(){along=(VERTEX.y+.13)/(span+.13);}
void fragment(){

    float front=reveal*1.25-along;
    if(front<0.) discard;
    float rim=1.-smoothstep(0.,.22,front);
    ALBEDO=COLOR.rgb+vec3(1.,.38,.34)*rim*(1.-smoothstep(.9,1.,reveal));
}
