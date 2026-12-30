#version 300 es
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
layout(location = 0) out vec4 fragColor;
void main() {
    vec2 uv = v_texcoord; vec4 p = texture(tex, uv); vec3 c = p.rgb; float l = dot(c, vec3(.299, .587, .114));
    vec3 b = vec3(0.); vec2 px = 1. / vec2(textureSize(tex, 0)); for (int i = 0; i < 16; i++) { float a = float(i) * 2.4, r = sqrt(float(i) + .5) * 2.6; b += texture(tex, clamp(uv + vec2(cos(a), sin(a)) * r * px, 0., 1.)).rgb; } b /= 16.; c = 1. - (1. - c) * (1. - b * b * .55); c *= vec3(1.03, .99, 1.02);
    fragColor = vec4(clamp(c, 0., 1.), 1.);
}
