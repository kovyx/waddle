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
void main(){ vec2 u=(UV-.5)*vec2(ASP,1.); float v=0.; vec2 gr=vec2(0.); for(int i=0;i<11;i++){ float f=float(i); vec2 p=vec2((h1(f)-.5)*ASP*.95+.13*sin(time*.13*(1.+h1(f+2.))+f),.72*sin(time*(.05+.055*h1(f+4.))+f*2.3)*.75); vec2 d=u-p; float r=.075+.075*h1(f+7.)+bass*.03; float w=r*r/(dot(d,d)+.0006); v+=w; gr-=2.*d*w/(dot(d,d)+.006); } vec3 bg=mix(c3.rgb*.35,c3.rgb*.75,UV.y)+c2.rgb*.10*smoothstep(.2,1.,v); float m=smoothstep(.97,1.05,v); vec3 n=normalize(vec3(-gr*.055/(max(v*v,.6)*sqrt(max(1.-.96/max(v,1.),.05))),1.)); float li=.5+.5*dot(n,normalize(vec3(-.4,-.7,.6))); vec3 b=mix(c2.rgb,c1.rgb,clamp(UV.y*1.1+.12*sin(time*.2+u.x*3.),0.,1.)); b*=.55+.65*li; b+=pow(max(dot(n,normalize(vec3(-.35,-.65,.75))),0.),34.)*.38; fragColor=vec4(mix(bg+b*.25*smoothstep(.45,1.,v),b,m),1.)*qt_Opacity; }
