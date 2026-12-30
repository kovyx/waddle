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
layout(binding=1) uniform sampler2D src;
vec3 drop(vec2 uv,float t){ vec2 g=vec2(9.,2.6); vec2 u=uv; u.y-=t*.055; float col=floor(u.x*g.x); u.y+=h1(col)*3.7; vec2 id=vec2(col,floor(u.y*g.y)); vec3 n=vec3(h22(id),h2(id+9.1)); vec2 st=fract(u*g)-vec2(.5,0.); float x=(n.x-.5)*.65; float w=uv.y*18.; x+=sin(w+sin(w))*(.45-abs(x))*(n.z-.5)*.6; float ti=fract(t*.13+n.z); float y=(smoothstep(0.,.86,ti)*smoothstep(1.,.86,ti)-.5)*.86+.5; y=1.-y; vec2 p=vec2(x,1.-y); vec2 dv=(st-p)*g.yx*vec2(1.,1.); float d=length((st-p)*vec2(1.,g.x/g.y)*vec2(1.,1.)); float m=smoothstep(.27,0.,d)*step(.34,n.x+n.y*.3+(amount-1.)*.3); float r=sqrt(smoothstep(0.,1.,1.-st.y+p.y-0.)); float cd=abs(st.x-x); float tr=smoothstep(.16*r,.06*r*r,cd)*smoothstep(.02,-.02,st.y-p.y)*step(.34,n.x+n.y*.3+(amount-1.)*.3)*smoothstep(-1.,.0,st.y-p.y); return vec3(m+ .0, tr, 0.); }
float still(vec2 uv,float t){ uv*=34.; vec2 id=floor(uv),q=fract(uv)-.5; vec3 n=vec3(h22(id),h2(id+4.)); vec2 p=(n.xy-.5)*.7; float f=fract(t*.04+n.z); f=smoothstep(0.,.03,f)*smoothstep(1.,.05,f); return smoothstep(.32,0.,length(q-p))*fract(n.z*10.)*f*min(amount,1.8); }
vec2 all(vec2 uv,float t){ vec3 a=drop(uv,t),b=drop(uv*1.85+3.1,t*1.1); float c=still(uv,t)*1.0+a.x+b.x*.8; return vec2(smoothstep(.28,1.,c),max(a.y,b.y)); }
void main(){ vec2 uv=UV*vec2(ASP,1.); float t=time; vec2 e=vec2(.0016,0.); vec2 c=all(uv,t); float cx=all(uv+e,t).x,cy=all(uv+e.yx,t).x; vec2 n=vec2(cx-c.x,cy-c.x); vec3 b=vec3(0.); float s=.0036*(1.-clamp(c.y*1.4+c.x*2.,0.,1.)); for(int i=0;i<12;i++){ float a=float(i)*2.4; float r=sqrt(float(i)+.5)/3.5; b+=texture(src,clamp(UV+n*.55+vec2(cos(a)/ASP,sin(a))*r*s*2.6,0.,1.)).rgb; } b/=12.; b*=1.-.10*(1.-c.y); b+=max(-(n.x+n.y),0.)*1.6; fragColor=vec4(b,1.)*qt_Opacity; }
