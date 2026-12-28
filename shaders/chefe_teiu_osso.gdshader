shader_type spatial;
// Dentes (1), crista (2) e garras (3) do Teiú, com a cor no vértice.
uniform float tempo = 0.0; uniform float brasa = 0.0; uniform float some = 0.0; uniform float pisca = 0.0; uniform float brilho = 1.0; varying vec3 p0; varying float tipo;
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1130, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float rd(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado rente à câmera
void vertex() { p0 = CUSTOM0.xyz; tipo = CUSTOM1.w; }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec3 k = COLOR.rgb * (0.75 + 0.5 * rd(p0 * vec3(9.0, 3.0, 9.0))); vec3 em = vec3(0.0); if (tipo > 1.5 && tipo < 2.5) em = vec3(1.0, 0.17, 0.010) * smoothstep(0.10, 0.5, COLOR.r) * brasa * 1.2 * (0.75 + 0.25 * sin(p0.z * 0.85 + tempo * 3.2));
	if (some > 0.0) { float q = rd(p0 * 2.6) * 0.55 + rd(p0 * 7.0) * 0.25 + (38.0 - p0.z) / 38.0 * 0.9; if (q < some * 1.75) discard; }
	ALBEDO = mix(k, vec3(1.0, 0.9, 0.7), pisca * 0.4); ROUGHNESS = tipo > 1.5 && tipo < 2.5 ? 0.45 : 0.22; SPECULAR = 0.6; BACKLIGHT = k * 0.4; EMISSION = em * brilho;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
