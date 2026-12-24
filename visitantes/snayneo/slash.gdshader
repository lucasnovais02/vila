shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,blend_mix,shadows_disabled;
void fragment(){
    float life=clamp(UV.x,0.,1.);
    float across=UV.y;
    float force=UV2.x;
    float soft=life*life*(3.-2.*life);

    float body=pow(across,mix(5.,1.7,soft));
    float edge=smoothstep(.80,.96,across)*(1.-smoothstep(.975,1.,across));
    ALBEDO=mix(mix(vec3(.80,.05,.16),vec3(1.,.42,.40),body),vec3(1.,.95,.92),edge*soft);
    ALPHA=clamp(body*.62+edge*.6,0.,1.)*soft*force;
}
