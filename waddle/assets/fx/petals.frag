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
 for(int i=0;i<6;i++){ float f=float(i),s=3.6+f*1.5; vec2 p=u*s; p.y-=time*(.10+.03*h1(f+2.))*s*.42; p.x-=time*(.07+.02*f)+sin(time*.3+f+p.y)*.25; p+=f*5.3; vec2 id=floor(p),q=fract(p)-.5,r=h22(id+f*3.); if(h2(id+f)<1.-.36*min(amount,2.)) continue; q-=(r-.5)*.5; float an=time*(.5+r.x)+r.y*6.28; q=mat2(cos(an),-sin(an),sin(an),cos(an))*q; q.x/=.35+.65*abs(cos(time*(.8+r.y)+r.x*9.)); float z=.085+.05*r.y; q/=z; float d=length(vec2(q.x*1.55,q.y+.28*abs(q.x)*0.-.32*q.x*q.x)); float notch=smoothstep(.0,.12,length(vec2(q.x,q.y-1.02))-.16); float m=smoothstep(1.,.88,d)*notch; vec3 k=mix(vec3(1.,.76,.84),vec3(1.,.93,.95),.5+.5*q.y); k=mix(k,c1.rgb,.12); float o=m*(.95-f*.1); c=mix(c,k,o); a=max(a,o); }
 put(c,a); }
