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
 for(int i=0;i<6;i++){ float f=float(i),s=2.4+f*1.6; vec2 p=u*s; p.y+=time*(.07+.04*h1(f))*s*.5; p.x+=sin(time*.4+p.y*1.4+f)*.12+f*4.1; vec2 id=floor(p),q=fract(p)-.5,r=h22(id+f*7.); if(h2(id+f*2.)<1.-.34*min(amount,2.)) continue; float z=.06+.16*r.x; q-=(r-.5)*(.95-2.*z); float d=length(q)/z; float rim=smoothstep(.72,.97,d)*smoothstep(1.03,.97,d),hi=smoothstep(.32,.0,length(q/z-vec2(-.38,-.42))); float o=rim*.55+hi*.75+.05*step(d,1.); a+=o; c+=mix(vec3(1.),mix(c1.rgb,c2.rgb,.5+.5*q.x/z),.4)*o; }
 fragColor=vec4(min(c,vec3(1.)),clamp(a,0.,1.))*qt_Opacity; }
