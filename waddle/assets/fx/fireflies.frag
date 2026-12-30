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
 for(int i=0;i<34;i++){ float f=float(i); if(f>17.*amount) break; float t=time*(.05+.05*h1(f)); vec2 p=vec2(ASP*fract(h1(f+3.)+.18*sin(t*2.1+f)+.12*cos(t*3.7+f*2.)),.22+.74*fract(h1(f+9.)+.13*sin(t*2.9+f*4.))); float gl=pow(.5+.5*sin(time*(.7+h1(f+5.))+f*8.),3.); float d=length(u-p); float g=gl*(.0000105/(d*d*d+.0000085)*.6+.16*exp(-d*26.)); vec3 k=mix(vec3(1.,.86,.42),c2.rgb,.3*h1(f+1.)); a+=g; c+=k*g; }
 fragColor=vec4(min(c,vec3(1.)),clamp(a,0.,1.))*qt_Opacity; }
