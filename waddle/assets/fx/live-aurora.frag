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
vec4 aur(vec2 uv){ vec3 c=vec3(0.); float a=0.; vec2 u=vec2(uv.x*ASP,uv.y); for(int i=0;i<3;i++){ float f=float(i); float w=fbm(vec2(u.x*1.1+f*3.7+time*.035,time*.05+f))*.55+.05*f-.05; float y=uv.y-w; float ray=.45+.55*no(vec2(u.x*16.+f*9.+sin(time*.12+f)*2.,time*.35)); float g=smoothstep(-.03,.02,-y+.24)*exp(-abs(y-.2)*6.5)*step(-.35,y)*ray*smoothstep(-.32,.1,y+.2); vec3 k=mix(mix(vec3(.2,1.,.62),c1.rgb,.5),mix(vec3(.62,.35,1.),c2.rgb,.45),clamp((.24-y)*2.2+f*.15,0.,1.)); g*=.62*(1.+bass*.8); c+=k*g; a+=g; } return vec4(c,a); }
void main(){ vec3 b=mix(vec3(.012,.02,.055),vec3(.03,.075,.13),UV.y); vec2 u=UV*vec2(ASP,1.)*30.; vec2 id=floor(u),q=fract(u)-.5,r=h22(id); b+=smoothstep(.06,.0,length(q-(r-.5)*.8))*step(.72,r.x)*(.4+.6*sin(time*(.4+r.y)+r.y*30.)); b+=aur(UV).rgb; float hill=.86-.10*fbm(vec2(UV.x*3.2,2.))-.02*no(vec2(UV.x*60.,0.)); b=mix(b,vec3(.008,.015,.03),smoothstep(hill-.002,hill+.002,UV.y)); fragColor=vec4(b,1.)*qt_Opacity; }
