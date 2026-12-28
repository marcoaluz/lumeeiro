shader_type spatial;
render_mode cull_disabled, diffuse_lambert;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// Laca vinho da lacraia (e a madeira com musgo da versão mansa). Gomos em MultiMesh: INSTANCE_CUSTOM = (curva, arfagem, brasa, semente).
uniform sampler2D grao_n : filter_linear_mipmap_anisotropic, repeat_enable; uniform float tempo = 0.0; uniform float brilho = 1.0; uniform float brasa = 1.0; uniform float veneno = 0.0; uniform float em_lote = 0.0; uniform float some = 0.0;
varying vec4 k; varying float fogo; varying float sem; varying vec3 pl;
void vertex() {
	k = CUSTOM0; fogo = brasa; sem = 0.0; pl = VERTEX;
	if (em_lote > 0.5) { vec4 c = INSTANCE_CUSTOM; float z = VERTEX.z; float a = c.x * z, b = c.y * z; mat2 ra = mat2(vec2(cos(a), -sin(a)), vec2(sin(a), cos(a))); VERTEX.xz = ra * vec2(VERTEX.x, 0.0) + vec2(-c.x * z * z * 0.5, z); NORMAL.xz = ra * NORMAL.xz; VERTEX.y += c.y * z * z * 0.5; NORMAL.z -= NORMAL.y * b; fogo = c.z; sem = c.w; }
}
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rd(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado quando passa rente à câmera, para não tapar a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	bool mad = k.w > 6.5; vec3 c = COLOR.rgb; float ao = COLOR.a; vec2 u = mad ? UV * vec2(3.0, 0.8) : pl.xz * 0.55 + sem * 3.7; vec3 n = texture(grao_n, u).rgb; float m = rd(pl.xz * 3.0 + sem * 17.0) * 0.6 + rd(pl.xz * 9.0) * 0.4;
	float poro = smoothstep(0.16, 0.05, length(fract(pl.xz * 6.0 + sem) - 0.5 + 0.3 * (vec2(h(floor(pl.xz * 6.0 + sem)), h(floor(pl.xz * 6.0 + sem) + 7.0)) - 0.5))) * smoothstep(0.8, 0.2, fwidth(pl.x) * 18.0);
	if (mad) { ALBEDO = c * (0.6 + 0.7 * m); ROUGHNESS = 0.92; SPECULAR = 0.2; NORMAL_MAP_DEPTH = 1.6; }
	else {
		float fr = potz(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0); ALBEDO = c * (0.65 + 0.55 * m) * (1.0 - poro * 0.6) + vec3(0.045, 0.008, 0.03) * fr; ROUGHNESS = mix(0.34, 0.50, m) + poro * 0.3; SPECULAR = 0.65; CLEARCOAT = 0.6; CLEARCOAT_ROUGHNESS = 0.18; NORMAL_MAP_DEPTH = 0.05; }
	NORMAL_MAP = n; AO = ao; AO_LIGHT_AFFECT = 0.5; float pul = 0.75 + 0.25 * sin(tempo * 4.0 + sem * 6.0); float fio = rd(vec2(UV.x * 40.0, UV.y * 14.0) + vec2(0.0, tempo * 0.35)); float b = k.x * k.x; vec3 e = mix(vec3(0.85, 0.11, 0.01), vec3(1.0, 0.48, 0.10), clamp(b * fogo * 0.5 * fio * 1.6, 0.0, 1.0)) * b * fogo * pul * (0.35 + 1.3 * fio * fio) * 1.7;
	if (k.w > 2.5 && k.w < 3.5) e = vec3(0.9, 0.30, 0.05) * (0.10 + 0.35 * fogo) * potz(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	if (k.w > 4.5 && k.w < 5.5) { float v = smoothstep(0.52, 0.68, k.z) * smoothstep(0.96, 0.74, k.z); e += vec3(1.0, 0.50, 0.06) * v * (0.25 + 2.2 * veneno) * (0.7 + 0.3 * sin(tempo * 9.0 + k.z * 20.0)); ALBEDO = mix(ALBEDO, vec3(0.5, 0.22, 0.03), v * 0.6); }
	EMISSION = e * brilho; if (some > 0.0 && h(floor(FRAGCOORD.xy)) < some) discard;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
