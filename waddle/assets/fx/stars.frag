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
void main(){ vec2 u=UV*vec2(ASP,1.); float a=0.; vec3 c=vec3(0.);
 for(int i=0;i<3;i++){ float f=float(i); vec2 p=u*(16.+f*13.)+f*7.; vec2 id=floor(p),q=fract(p)-.5,r=h22(id); q-=(r-.5)*.8; float tw=.45+.55*sin(time*(.5+r.x*2.2)+r.y*40.); float on=step(1.-.5*min(amount,2.),h2(id+2.)); float d=length(q); float g=on*tw*(smoothstep(.055,.0,d)+.22*smoothstep(.22,.0,d)*step(.8,r.x)); a+=g; c+=g*mix(vec3(1.),r.y>.6?c1.rgb:c2.rgb,.35*r.x); }
 float t=time*.11; float k=floor(t),ft=fract(t); vec2 s0=vec2(h1(k)*ASP*.8+.2*ASP,h1(k+4.)*.4), dir=normalize(vec2(-1.,.38+.3*h1(k+8.))); float go=smoothstep(0.,.16,ft); vec2 hd=s0+dir*go*1.1; vec2 w=u-hd; float al=dot(w,-dir),ac=abs(dot(w,vec2(dir.y,-dir.x))); float m=smoothstep(.0025,.0,ac)*smoothstep(.28,.0,al)*step(0.,al)*step(ft,.16)*(1.-go*.7);
 a+=m; c+=vec3(1.)*m; fragColor=vec4(c,clamp(a,0.,1.))*mix(1.,.35,UV.y)*qt_Opacity; }
