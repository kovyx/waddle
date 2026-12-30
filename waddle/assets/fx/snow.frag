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
void main(){ float a=0.; vec2 u=UV*vec2(ASP,1.);
 for(int i=0;i<8;i++){ float f=float(i),s=3.+f*2.3; vec2 p=u*s; p.y-=time*(.16+.05*h1(f))*s*.35; p.x+=sin(time*.35+f*1.7+p.y*.6)*.35+f*3.1+time*.04*f; vec2 id=floor(p),q=fract(p)-.5; vec2 r=h22(id+f*13.); q-=(r-.5)*.62; q.x+=sin(time*.9+r.x*40.)*.07; float z=.03+.05*r.y*r.y+.008*f*r.x; float on=step(1.-.55*min(amount,2.),h2(id+f*3.3));
  a+=on*smoothstep(z,z*.25,length(q))*(.92-f*.07)*(i<2?.55:1.); }
 put(vec3(1.),a); }
