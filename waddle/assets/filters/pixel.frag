#version 300 es
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
layout(location = 0) out vec4 fragColor;
void main() {
    vec2 uv = v_texcoord; vec4 p = texture(tex, uv); vec3 c = p.rgb; float l = dot(c, vec3(.299, .587, .114));
    vec2 n = vec2(textureSize(tex, 0)) / 5.; c = texture(tex, (floor(uv * n) + .5) / n).rgb; c = floor(c * 15. + .5) / 15.;
    fragColor = vec4(clamp(c, 0., 1.), 1.);
}
