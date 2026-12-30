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
void main(){ vec2 u=UV; vec3 c=mix(c3.rgb*.75,mix(c3.rgb,c1.rgb,.28),u.y*.8+.2*u.x); for(int i=0;i<7;i++){ float f=float(i); float y=.24+f*.105+.075*sin(u.x*(1.9+f*.32)+time*(.16+f*.025)+f*1.6)+.045*sin(u.x*4.3-time*.13+f*2.4)*(1.+bass); float d=u.y-y; vec3 k=mix(c1.rgb,c2.rgb,f/6.); k=mix(c3.rgb,k,.32+.075*f); float m=smoothstep(-.0012,.0012,d); c=mix(c,k*(1.-.45*smoothstep(0.,.34,d)),m*.62); c+=k*.45*exp(-abs(d)*230.)*.6; c*=1.-.22*exp(-max(-d,0.)*40.)*(1.-m); } fragColor=vec4(c+(h2(UV*res)-.5)*.012,1.)*qt_Opacity; }
