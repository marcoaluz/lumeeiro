shader_type canvas_item;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// A cena sai de foco como numa lente macro: discos de luz, e não uma névoa lisa.
uniform sampler2D cena : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float foco = 0.0; // 0 nítido, 1 fora de foco
uniform float raio = 34.0;
uniform float escuro = 0.5;
uniform vec3 tinta = vec3(0.012, 0.035, 0.032);
uniform vec4 lados = vec4(0.0);
float r2(vec2 q) { return fract(sin(dot(q, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE; float esc = (1.0 / px.y) / 1080.0; vec3 soma = vec3(0.0); float peso = 0.0; float gira = r2(FRAGCOORD.xy) * 0.5;
	for (int i = 0; i < 28; i++) {
		float f = (float(i) + 0.5) / 28.0; float r = sqrt(f) * raio * esc * foco; float a = float(i) * 2.39996 + gira;
		vec3 c = textureLod(cena, SCREEN_UV + vec2(cos(a), sin(a)) * r * px, clamp(foco * log2(1.0 + raio * esc * 0.17), 0.0, 5.0)).rgb;
		float w = 0.35 + potz(max(c.r, max(c.g, c.b)), 3.0) * 5.0; soma += c * w; peso += w;
	}
	vec3 c = soma / peso; vec2 v = (UV - 0.5) * 2.0;
	vec4 s = clamp(vec4(1.0 - UV.x / 0.7, 1.0 - (1.0 - UV.x) / 0.7, 1.0 - UV.y / 0.7, 1.0 - (1.0 - UV.y) / 0.7), vec4(0.0), vec4(1.0)); s = s * s * (3.0 - 2.0 * s) * lados;
	float e = 1.0 - (1.0 - escuro) * (1.0 - 0.35 * smoothstep(0.3, 1.9, dot(v, v))) * (1.0 - s.x) * (1.0 - s.y) * (1.0 - s.z) * (1.0 - s.w);
	c = c / (1.0 + max(c.r, max(c.g, c.b)) * 0.9 * foco); // segura o branco do amanhecer para as letras aparecerem
	c = mix(c, tinta, e * foco) + (r2(FRAGCOORD.xy + 7.0) - 0.5) / 200.0;
	COLOR = vec4(c, 1.0);
}
