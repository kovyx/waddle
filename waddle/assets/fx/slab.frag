#version 440
// One rounded slab: colour or gradient, moving pattern, shine, a one or two colour edge that can run around, and a glow outside.
layout(location=0) in vec2 qt_TexCoord0;
layout(location=0) out vec4 fragColor;
layout(std140, binding=0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity; float time; vec2 size; float radius; float pad; float edge; float glow; float angle; float fill; float shine; float pattern; float amount; float runs; float rainbow; float beat;
    vec4 c1; vec4 c2; vec4 l1; vec4 l2; vec4 halo; vec4 pc; vec4 pd; vec4 sc;
};
float h2(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float no(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ float v=0.,a=.5; for(int i=0;i<4;i++){ v+=a*no(p); p=mat2(1.6,1.2,-1.2,1.6)*p+7.1; a*=.5; } return v; }
vec3 hue(float h){ return clamp(abs(mod(h*6.+vec3(0.,4.,2.),6.)-3.)-1.,0.,1.); }
vec4 over(vec4 a, vec3 c, float o){ return vec4(c*o + a.rgb*(1.-o), o + a.a*(1.-o)); }
void main(){
    vec2 px = qt_TexCoord0*(size+2.*pad)-pad, p = px-size*.5, q = abs(p)-size*.5+radius;
    float d = length(max(q,0.))+min(max(q.x,q.y),0.)-radius, in_ = clamp(.5-d,0.,1.);
    // inside
    vec4 c = c1;
    if (fill > .5) { vec2 dir = vec2(sin(angle),-cos(angle)); float t = fill > 1.5 ? length(p/size)*1.35 : dot(p,dir)/(abs(dir.x)*size.x+abs(dir.y)*size.y)+.5; c = mix(c1,c2,smoothstep(0.,1.,clamp(t,0.,1.))); }
    vec4 o = vec4(c.rgb*c.a,c.a);
    float m = 0.; vec3 pcol = pc.rgb;
    if (pattern > .5) {
        if (pattern < 1.5) m = (h2(floor(px)+floor(time*12.))-.35)*.5;                                                      // grain
        else if (pattern < 2.5) { vec2 g=mod(px+vec2(time*9.,time*5.),13.)-6.5; m = smoothstep(2.1,1.1,length(g))*.8; }     // dots
        else if (pattern < 3.5) { vec2 g=abs(mod(px+vec2(0.,time*9.),22.)-11.); m = smoothstep(10.,10.8,max(g.x,g.y))*.7; } // grid
        else if (pattern < 4.5) m = smoothstep(.0,.12,abs(fract((px.x+px.y)/22.-time*.5)-.5)-.25)*.55;                      // stripes
        else if (pattern < 5.5) { for (int i=0;i<4;i++){ float f=float(i); float y=size.y*(.35+.17*f)+sin(px.x*.012*(1.+f*.35)+time*(.7+f*.23)+f*1.9)*size.y*.09; m += smoothstep(0.,size.y*.5,px.y-y)*.0 + smoothstep(1.,-1.,y-px.y)*.17; } }  // waves
        else if (pattern < 6.5) { vec2 u=px/max(size.x,size.y)*2.6; float a=fbm(u+vec2(time*.16,time*.1)), b=fbm(u*1.3+vec2(-time*.12,time*.14)+a*1.7); pcol = mix(pc.rgb,pd.rgb,smoothstep(.3,.7,b)); m = smoothstep(.28,.78,a)*1.1; }           // aurora
        else if (pattern < 7.5) { vec2 g=px/17., id=floor(g); float n=h2(id); vec2 s=fract(g)-.5-(vec2(h2(id+3.),h2(id+8.))-.5)*.6; m = smoothstep(.13,.02,length(s))*step(.62,n)*(.45+.55*sin(time*(1.+n*2.)+n*40.)); pcol = mix(pc.rgb,pd.rgb,step(.85,n)); } // stars
        else { float y=mod(px.y-time*14.,4.); m = smoothstep(1.,2.,y)*.45; }                                                 // scan lines
        o = over(o, pcol, clamp(m*amount,0.,1.));
    }
    o = over(o, sc.rgb, sc.a*shine*clamp(1.-px.y/min(70.,size.y*.5),0.,1.));
    // edge
    if (edge > .01) {
        float a = atan(p.y/size.y,p.x/size.x)/6.2831853+time*runs, band = clamp(d+edge+.5,0.,1.);
        vec4 e = mix(l1,l2,.5+.5*cos(a*6.2831853)); if (rainbow > .5) e = vec4(hue(fract(a)),l1.a);
        o = over(o,e.rgb,e.a*band);
    }
    o *= in_;
    // glow
    if (glow > .5 && d > -1.) { float g = clamp(1.-max(d,0.)/glow,0.,1.); g = g*g*halo.a*(.75+beat); vec3 gl = rainbow > .5 ? hue(fract(atan(p.y/size.y,p.x/size.x)/6.2831853+time*runs)) : halo.rgb; o += vec4(gl*g,g)*(1.-in_); }
    fragColor = o*qt_Opacity;
}
