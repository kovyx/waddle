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
float gl(vec2 id,vec2 q,float t){ q=floor(q*vec2(5.,7.)); if(q.x<.5||q.x>4.5||q.y<.5||q.y>6.5) return 0.; q.x=q.x>2.5&&h2(id+3.)>.45?5.-q.x:q.x; return step(.47,h2(q+id*7.7+floor(t*(.4+2.5*h2(id+1.))+h2(id)*9.))); }
void main(){ vec3 c=vec3(.0,.012,.008); vec3 k=mix(vec3(.15,1.,.45),c1.rgb,.35); for(int i=0;i<2;i++){ float f=float(i); float s=res.x/(12.+f*7.)/1.0; vec2 n=vec2(s,s/ASP*.72); vec2 p=UV*n; vec2 id=floor(p),q=fract(p); float r=h1(id.x+f*57.); float hd=fract(time*(.05+.11*r)+h1(id.x*1.7+f*9.))*1.7-.2; float y=(id.y+.5)/n.y; float d=(hd-y); float tr=step(0.,d)*exp(-d*(3.2+3.*r)); float g=gl(id+f*31.,q,time); float head=step(0.,d)*step(d,1.1/n.y); c+=(k*tr*.95+vec3(.55,.95,.7)*head)*g*(f<.5?.36:1.); } fragColor=vec4(c,1.)*qt_Opacity; }
