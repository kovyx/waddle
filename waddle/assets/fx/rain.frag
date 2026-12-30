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
 for(int i=0;i<5;i++){ float f=float(i),s=7.+f*6.; vec2 p=u*vec2(s*2.4,s*.20); p.x+=u.y*(1.1+f*.3); p.y-=time*(2.2-f*.18)*(1.+.25*f); float col=floor(p.x); p.y+=h1(col+f*31.)*23.; vec2 id=vec2(col,floor(p.y)); float r=h2(id+f*9.7); vec2 q=fract(p)-vec2(.5,0.);
  float on=step(1.-.42*min(amount,2.),r); a+=on*smoothstep(.07,.0,abs(q.x))*smoothstep(.0,.55,q.y)*smoothstep(.62,.55,q.y)*(.34-f*.045); }
 put(mix(vec3(.82,.9,1.),c1.rgb,.18),a); }
