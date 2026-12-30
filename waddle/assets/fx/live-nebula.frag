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
void main(){ vec2 u=(UV-.5)*vec2(ASP,1.)*2.2; float t=time*.018; vec2 q=vec2(fbm(u+t),fbm(u+vec2(5.2,1.3)-t)); vec2 r=vec2(fbm(u+3.2*q+vec2(1.7,9.2)+t*1.7),fbm(u+3.2*q+vec2(8.3,2.8)-t)); float f=fbm(u+3.*r); vec3 c=mix(vec3(.012,.012,.03),c1.rgb*.65,clamp(f*f*2.6,0.,1.)); c=mix(c,c2.rgb*.8,clamp(length(q)*.55*f,0.,1.)); c+=c1.rgb*pow(max(r.x*f,0.),3.)*3.2*(1.+bass*1.2); c*=.35+1.25*f; for(int i=0;i<3;i++){ vec2 p=(UV*vec2(ASP,1.)+t*.15*float(i))*(20.+15.*float(i)); vec2 id=floor(p),g=fract(p)-.5,h=h22(id+float(i)); c+=smoothstep(.055,0.,length(g-(h-.5)*.8))*step(.76,h.x)*(.5+.5*sin(time*(.3+h.y)+h.y*30.)); } fragColor=vec4(c,1.)*qt_Opacity; }
