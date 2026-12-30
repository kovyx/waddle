#version 300 es
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
layout(location = 0) out vec4 fragColor;
void main() {
    vec2 uv = v_texcoord; vec4 p = texture(tex, uv); vec3 c = p.rgb; float l = dot(c, vec3(.299, .587, .114));
    c = vec3(1., .66, .12) * pow(l, .9) * (.93 + .07 * sin(gl_FragCoord.y * 3.14159));
    fragColor = vec4(clamp(c, 0., 1.), 1.);
}
