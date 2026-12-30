#version 440
layout(location=0) in vec2 qt_TexCoord0;
layout(location=0) out vec4 fragColor;
layout(std140, binding=0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity; float time; float amount; float bass; vec4 c1; vec4 c2; vec4 c3; vec2 res;
};
float h1(float n){ return fract(sin(n*127.1)*43758.5453); }
float h2(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
vec2 h22(vec2 p){ float n=h2(p); return vec2(n,h2(p+n+17.3)); }
float no(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ float v=0.,a=.5; for(int i=0;i<5;i++){ v+=a*no(p); p=mat2(1.6,1.2,-1.2,1.6)*p+7.1; a*=.5; } return v; }
#define UV qt_TexCoord0
#define ASP (res.x/max(res.y,1.))
void put(vec3 c,float a){ a=clamp(a,0.,1.); fragColor=vec4(c*a,a)*qt_Opacity; }
void main(){ vec2 u=(UV-vec2(.5,.56))*vec2(ASP,1.); vec3 c=mix(vec3(.05,.01,.13),mix(vec3(.75,.12,.5),c1.rgb,.35),smoothstep(-.56,0.,u.y)); vec2 s=u-vec2(0.,-.115); float d=length(s); float cut=step(.0,sin((s.y+time*.012)*150.)+1.35-smoothstep(-.12,.2,s.y)*2.6); vec3 sun=mix(vec3(1.,.86,.3),vec3(1.,.16,.52),smoothstep(-.2,.2,s.y)); c+=sun*.42*exp(-max(d-.2,0.)*6.); c=mix(c,sun,smoothstep(.204,.2,d)*cut*step(u.y,0.)); vec2 st=UV*vec2(ASP,1.)*34.; vec2 id=floor(st),r=h22(id); c+=smoothstep(.07,0.,length(fract(st)-.5-(r-.5)*.8))*step(.86,r.x)*step(u.y,-.05)*step(.22,d); float m=fbm(vec2(u.x*3.+4.,1.))*.15*smoothstep(.1,.6,abs(u.x)); c=mix(c,vec3(.06,.015,.13),step(-m,u.y)*step(u.y,0.)); if(u.y>0.){ float z=.12/(u.y+.004); vec2 g=vec2(u.x*z*6.,z*5.+time*1.1); vec2 w=fwidth(g)*1.3; vec2 l=smoothstep(w+.03,vec2(0.),abs(fract(g-.5)-.5)); float k=max(l.x,l.y)*exp(-z*.16); c=mix(vec3(.05,.008,.12),vec3(.02,.0,.06),u.y*2.)+mix(vec3(1.,.18,.72),c2.rgb,.4)*k*(1.+bass*1.6)+vec3(.8,.15,.5)*exp(-u.y*26.)*.55; } fragColor=vec4(c,1.)*qt_Opacity; }
