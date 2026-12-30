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
void main(){ vec2 u=(UV-.5)*vec2(ASP,1.); vec3 c=vec3(.004,.005,.016)+c1.rgb*.035*(1.-length(u)); float sp=time*(.22); for(int i=0;i<18;i++){ float f=float(i); float z=fract(f/18.+sp); float s=mix(15.,.35,z),fd=z*smoothstep(1.,.88,z); vec2 p=u*s+f*17.3; vec2 id=floor(p),q=fract(p)-.5,r=h22(id); q-=(r-.5)*.7; vec2 dir=normalize(u+1e-4); float al=dot(q,dir),ac=dot(q,vec2(-dir.y,dir.x)); float ln=.05+.30*z*(1.+bass); float m=smoothstep(.022,.0,abs(ac))*smoothstep(ln,.0,abs(al))*step(.55,r.x); c+=m*fd*mix(vec3(.85,.92,1.),r.y>.5?c1.rgb:c2.rgb,.5)*1.35; } fragColor=vec4(c,1.)*qt_Opacity; }
