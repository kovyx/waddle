#version 300 es
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
layout(location = 0) out vec4 fragColor;
void main() {
    vec2 uv = v_texcoord; vec4 p = texture(tex, uv); vec3 c = p.rgb; float l = dot(c, vec3(.299, .587, .114));
    vec2 q = uv * 2. - 1.; q *= 1. + .035 * dot(q.yx, q.yx); vec2 u = q * .5 + .5; float o = step(0., u.x) * step(u.x, 1.) * step(0., u.y) * step(u.y, 1.); c = vec3(texture(tex, u + vec2(.0011, 0.)).r, texture(tex, u).g, texture(tex, u - vec2(.0011, 0.)).b); c *= .90 + .10 * sin(gl_FragCoord.y * 2.1); c *= 1.12 - .34 * dot(q, q) * .5; c *= o;
    fragColor = vec4(clamp(c, 0., 1.), 1.);
}
