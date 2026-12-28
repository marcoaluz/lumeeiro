shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
// Aguapé, limo e lentilha-d'água no lombo do sapo. CUSTOM0.w: 0 folha, 1 flor, 2 limo, 3 lentilha; CUSTOM1.xy = balanço, fase. `mola` vem do corpo que freia e pula.
uniform float tempo = 0.0; uniform vec3 mola = vec3(0.0); uniform float pisca = 0.0; uniform float apaga = 0.0; uniform float brilho = 1.0; varying vec2 tp; varying vec3 p0;
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rd(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado rente à câmera
void vertex() { float b = CUSTOM1.x, f = CUSTOM1.y * 6.283; VERTEX += b * (vec3(sin(tempo * 1.3 + f), 0.25 * sin(tempo * 1.7 + f * 2.0), cos(tempo * 1.1 + f)) * 0.07 + mola * (CUSTOM0.w > 1.5 ? 1.2 : 0.8)); tp = vec2(CUSTOM0.w, CUSTOM1.y); p0 = CUSTOM0.xyz; }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec3 k = COLOR.rgb; vec3 bl = k; float ru = 0.4; float s = 0.45; vec3 em = vec3(0.0); vec3 N = nrm(NORMAL); float cc = 0.0;
	if (tp.x < 0.5) { if (UV.x < 5.0) { vec2 u = UV; float arco = abs(u.x) * (1.0 + 1.1 * u.y * (1.9 - u.y)); float ve = smoothstep(0.22, 0.02, abs(fract(arco * 7.0) - 0.5) * 1.0 - 0.02 + 0.10); float meio = smoothstep(0.05, 0.0, abs(u.x)); k *= 0.72 + 0.5 * rd(u * 5.0 + tp.y * 9.0); k = mix(k, k * 1.6 + vec3(0.02, 0.03, 0.0), max(ve * 0.35, meio * 0.7)); float seco = smoothstep(0.62, 0.80, rd(u * 3.0 + tp.y * 31.0)); k = mix(k, vec3(0.20, 0.115, 0.03), seco * 0.7); } else k *= 0.8 + 0.4 * rd(p0.xz * 6.0); ru = 0.24; s = 0.55; cc = 0.6; bl = k * vec3(1.3, 1.5, 0.5); }
	else if (tp.x < 1.5) { float ve = smoothstep(0.10, 0.0, abs(fract(UV.x * 3.5 + 0.5) - 0.5)); k *= 1.0 - 0.30 * ve; ru = 0.55; bl = k * 1.1; em = k * 0.10; }
	else if (tp.x < 2.5) { k *= 0.7 + 0.5 * rd(p0.xy * 9.0); ru = 0.22; cc = 0.5; }
	else { ru = 0.28; cc = 0.5; k *= 0.85 + 0.3 * tp.y; }
	NORMAL = N; k *= 1.0 - 0.5 * apaga; ALBEDO = mix(k, vec3(1.0, 0.9, 0.6), pisca * 0.3); ROUGHNESS = ru; SPECULAR = s; CLEARCOAT = cc; CLEARCOAT_ROUGHNESS = 0.15; BACKLIGHT = bl * 0.8; EMISSION = em * brilho; AO = COLOR.a; AO_LIGHT_AFFECT = 0.4;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
