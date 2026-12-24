uniform vec2 blink=vec2(0.);
uniform float cheer=0.;
uniform vec2 gaze=vec2(0.);
uniform float brow=0.;
uniform float tilt=0.;
uniform vec3 mouth=vec3(1.,1.,0.);

float lid_line(float x){
    float y=mix(371.,382.,smoothstep(130.,195.,x));
    y-=14.*smoothstep(225.,285.,x)+28.*smoothstep(265.,325.,x)+38.*smoothstep(305.,343.,x);
    return y;
}
float lash_top(float x){
    return 401.-16.*smoothstep(225.,285.,x)-30.*smoothstep(270.,325.,x)-53.*smoothstep(300.,343.,x);
}
vec3 face_color(sampler2D tex,vec2 uv){
    vec2 dx=dFdx(uv);vec2 dy=dFdy(uv);
    vec2 q=uv*2048.;
    if(q.x>782.||q.y>666.) return texture(tex,uv).rgb;
    vec3 skin=textureGrad(tex,vec2(395.,450.)/2048.,dx,dy).rgb;
    bool second=q.x>395.;
    float x=second?790.-q.x:q.x;
    float y=q.y;
    vec2 p=q;

    float lift=brow+tilt*clamp((x-230.)/110.,-1.,1.);
    lift*=smoothstep(60.,110.,x)*(1.-smoothstep(350.,385.,x));
    float root=484.-85.*pow(clamp((x-118.)/225.,0.,1.),1.5);
    if(y>root+min(lift,0.)&&x>60.&&x<385.) p.y=max(y-lift*(1.-smoothstep(530.,590.,y)),root);

    float open_line=lid_line(x);
    float inside=smoothstep(298.,308.,y)*smoothstep(open_line,open_line-10.,y)*smoothstep(140.,165.,x)*(1.-smoothstep(315.,335.,x));
    p-=gaze*(1.-smoothstep(52.,100.,length(vec2(x,y)-vec2(238.,340.))))*inside;

    if(q.x>285.&&q.x<505.&&q.y>35.&&q.y<180.){
        vec2 m=vec2((q.x-395.)/mouth.x,0.);
        float bend=mouth.z*(m.x*m.x/6084.-.35);

        m.y=(q.y-137.-30.*max(mouth.y-1.,0.)-bend)/mouth.y;
        p=vec2(clamp(395.+m.x,303.,487.),clamp(137.+m.y,86.,161.));
    }
    vec3 c=textureGrad(tex,p/2048.,dx,dy).rgb;

    float b=second?blink.y:blink.x;
    if(b>.002&&x>52.&&x<344.&&y>262.&&y<462.){
        float out_side=clamp((230.-x)/95.,0.,1.);
        float shut=302.+58.*out_side*out_side;
        shut=mix(shut,350.-20.*pow(abs(x-228.)/105.,2.),cheer);
        float down=b*max(0.,open_line-shut);
        float line=open_line-down;
        float from=y+down;
        float rim=lash_top(x)+28.+12.*smoothstep(290.,325.,x)+14.*smoothstep(178.,160.,x);

        float low=mix(276.,line,cheer*smoothstep(.45,1.,b));
        c=mix(c,skin,smoothstep(1.5,-1.5,y-low)*smoothstep(96.,114.,x)*smoothstep(262.,284.,y)*step(.001,cheer));
        float cover=smoothstep(-1.2,1.2,y-line);
        vec3 lid=textureGrad(tex,vec2(second?790.-x:x,from)/2048.,dx,dy).rgb;
        lid=mix(lid,skin,smoothstep(rim-5.,rim,from));
        float back=smoothstep(rim-6.,rim+2.,y)*step(.5,down)+(1.-step(.5,down));
        c=mix(c,mix(lid,c,back),cover);
    }
    return c;
}
