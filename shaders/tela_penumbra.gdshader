shader_type canvas_item;
// Escurece (ou clareia, no amanhecer) só o lado onde há letras. Nenhuma caixa.
uniform vec3 cor = vec3(0.012, 0.035, 0.032);
uniform vec4 lados = vec4(0.0); // esquerda, direita, cima, baixo
uniform float tudo = 0.0;
uniform float centro = 0.0;
uniform float alcance = 0.62;
uniform float vinheta = 0.0;
uniform float ver = 1.0;
float r2(vec2 q) { return fract(sin(dot(q, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 u = UV; float a = tudo;
	vec4 s = vec4(1.0 - u.x / alcance, 1.0 - (1.0 - u.x) / alcance, 1.0 - u.y / alcance, 1.0 - (1.0 - u.y) / alcance);
	s = smoothstep(vec4(0.0), vec4(1.0), clamp(s, vec4(0.0), vec4(1.0))) * lados;
	a = 1.0 - (1.0 - a) * (1.0 - s.x) * (1.0 - s.y) * (1.0 - s.z) * (1.0 - s.w);
	vec2 c = (u - 0.5) * vec2(1.7, 2.3); a = 1.0 - (1.0 - a) * (1.0 - centro * exp(-dot(c, c) * 1.6));
	vec2 v = (u - 0.5) * 2.0; a = 1.0 - (1.0 - a) * (1.0 - vinheta * smoothstep(0.35, 1.9, dot(v, v)));
	COLOR = vec4(cor, clamp(a * ver + (r2(FRAGCOORD.xy) - 0.5) / 160.0 * step(0.004, a * ver), 0.0, 1.0));
}
