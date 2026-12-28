shader_type canvas_item;
// A lente e a película: vinheta, tom por estado, borrão radial de velocidade só nas bordas, leve aberração, grão com pontilhado (mata o degrau de cor no escuro).
render_mode unshaded, blend_disabled;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
uniform sampler2D tela : hint_screen_texture, filter_linear, repeat_disable;
uniform float vinheta = 0.35;
uniform float grao = 0.02;
uniform float aberra = 0.0;
uniform float veloz = 0.0;
uniform float fecha = 0.0;
uniform vec3 tom_sombra = vec3(0.0);
uniform vec3 tom_luz = vec3(1.0);
uniform float cor_vive = 1.0;
uniform float semente = 0.0;
uniform float grao_px = 1.0;
uniform int passos = 7;
float h(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
void fragment() {
	vec2 u = SCREEN_UV; vec2 asp = vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0); vec2 c = (u - 0.5) * asp; float r = length(c) / length(asp * 0.5); vec3 k;
	float bl = veloz * smoothstep(0.32, 1.0, r) * 0.055;
	if (bl > 0.0008) { k = vec3(0.0); float j = h(FRAGCOORD.xy + semente) ; for (int i = 0; i < passos; i++) k += texture(tela, u - (u - 0.5) * bl * (float(i) + j) / float(passos)).rgb; k /= float(passos); }
	else if (aberra > 0.0) { vec2 o = (u - 0.5) * aberra * r * r; k = vec3(texture(tela, u - o).r, texture(tela, u).g, texture(tela, u + o).b); }
	else k = texture(tela, u).rgb;
	float l = dot(k, vec3(0.2126, 0.7152, 0.0722)); k = mix(vec3(l), k, cor_vive);
	k = k * mix(vec3(1.0), tom_luz, smoothstep(0.08, 0.7, l)) + tom_sombra * potz(1.0 - clamp(l * 2.2, 0.0, 1.0), 2.0);
	float v = 1.0 - (vinheta + fecha * 0.35) * smoothstep(0.38 - fecha * 0.16, 1.12, r); k *= v;
	vec2 g = floor(FRAGCOORD.xy / grao_px); float n = h(g + semente) + h(g + semente + 71.7) - 1.0; k += n * (grao * (0.35 + 1.1 * sqrt(clamp(l, 0.0, 1.0)) * (1.0 - 0.6 * l)) + 0.0028);
	COLOR = vec4(k, 1.0);
}
