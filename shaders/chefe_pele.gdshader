shader_type spatial;
render_mode cull_disabled;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// Bico (1), boca (2: y = fundura, zw = u,v), pálpebra (3), escamas da perna (4), garra (5).
uniform float papo = 0.0; uniform float garganta = 0.0; uniform float tempo = 0.0; uniform float brilho = 1.0;
varying vec4 k;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rd(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { k = CUSTOM0; }  // k.y pode extrapolar na borda com MSAA: sempre limitar antes de pow
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado quando passa rente à câmera, para não tapar a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec3 c = COLOR.rgb; float r = 0.6; float ky = clamp(k.y, 0.0, 1.0); float s = 0.4; vec3 em = vec3(0.0); float a = 0.0;
	if (k.x < 1.5) { c *= 0.45; r = 0.42; s = 0.4; }
	else if (k.x < 2.5) { float rugas = sin(k.w * 95.0 + sin(k.z * 9.0) * 1.2) * 0.5 + 0.5; float n = rd(k.zw * vec2(22.0, 40.0)); float veia = smoothstep(0.10, 0.0, abs(rd(k.zw * vec2(9.0, 16.0)) - 0.5)); c *= 0.62 + 0.45 * rugas * (1.0 - ky * 0.6) + n * 0.22; c = mix(c, vec3(0.20, 0.03, 0.05), veia * 0.4 * (1.0 - ky)); c *= mix(1.0, 0.16, smoothstep(0.15, 0.95, ky)) * mix(1.0, 0.62, smoothstep(0.0, 0.10, k.w) * step(k.w, 0.5)); r = 0.62 + n * 0.2; s = 0.3; a = potz(ky, 5.0) * exp(-k.z * k.z * 9.0) * 0.7; em = vec3(1.0, 0.34, 0.05) * a * (garganta * (0.10 + 0.04 * sin(tempo * 7.0 + k.z * 3.0)) + papo * 0.22); }
	else if (k.x < 3.5) { float ru = sin(UV.y * 70.0 + sin(UV.x * 14.0) * 0.8) * 0.5 + 0.5; c *= 0.34 + 0.18 * ru; r = 0.92; s = 0.06; }
	else if (k.x < 4.5) { vec2 u = vec2(UV.x * 5.0 + floor(UV.y) * 0.5, UV.y); vec2 f = fract(u) - 0.5; float e = smoothstep(0.5, 0.34, max(abs(f.x), abs(f.y))); c *= 0.35 + 0.85 * e * (0.8 + 0.4 * h(floor(u))); r = 0.55; s = 0.4; }
	else { r = 0.22; s = 0.55; }
	ALBEDO = c; ROUGHNESS = r; SPECULAR = s; EMISSION = em * brilho; if (k.x > 1.5 && k.x < 2.5) { AO = exp(-ky * 2.2); AO_LIGHT_AFFECT = 0.8; SPECULAR = 0.45 * exp(-ky * 2.0); r = 0.42; }
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
