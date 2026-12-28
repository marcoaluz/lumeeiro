shader_type canvas_item;
render_mode blend_add;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// Clarão macio, com ruído fino para não marcar degraus no escuro.
uniform vec3 cor = vec3(1.0, 0.70, 0.28);
uniform float forca = 1.0;
uniform float nucleo = 0.0;
float r2(vec2 q) { return fract(sin(dot(q, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	float d = length(UV - 0.5) * 2.0; float f = max(1.0 - d, 0.0);
	float g = f * f * f * 0.55 + potz(f, 9.0) * 0.75; float n = nucleo * exp(-d * d * 900.0);
	vec3 c = cor * g * forca + mix(cor, vec3(1.0, 0.97, 0.86), 0.8) * n * forca;
	c += (r2(FRAGCOORD.xy + fract(TIME)) - 0.5) / 255.0 * step(0.001, f);
	COLOR = vec4(max(c, vec3(0.0)), COLOR.a);
}
