#version 300 es
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
layout(location = 0) out vec4 fragColor;
void main() {
    vec2 uv = v_texcoord; vec4 p = texture(tex, uv); vec3 c = p.rgb; float l = dot(c, vec3(.299, .587, .114));
    c = mix(vec3(.13, .11, .10), vec3(.96, .92, .83), l) * mix(vec3(1.), c / max(l, .08), .25);
    fragColor = vec4(clamp(c, 0., 1.), 1.);
}
