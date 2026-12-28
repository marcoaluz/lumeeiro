shader_type spatial;
render_mode cull_disabled, diffuse_lambert;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "chefe_couraca.gdshaderinc"
// Laca vinho da lacraia (e a madeira com musgo da versão mansa). Gomos em MultiMesh: INSTANCE_CUSTOM = (curva, arfagem, brasa, semente).
uniform sampler2D grao_n : filter_linear_mipmap_anisotropic, repeat_enable; uniform float tempo = 0.0; uniform float brilho = 1.0; uniform float brasa = 1.0; uniform float veneno = 0.0; uniform float em_lote = 0.0; uniform float some = 0.0;
varying vec4 k; varying float fogo; varying float sem; varying vec3 pl; varying vec3 rn; varying mat3 giro; // repouso: posição, normal, e o giro até a tela
void vertex() {
	k = CUSTOM0; fogo = brasa; sem = 0.0; pl = VERTEX; rn = NORMAL; mat3 dob = mat3(1.0);
	if (em_lote > 0.5) { vec4 c = INSTANCE_CUSTOM; float z = VERTEX.z; float a = c.x * z, b = c.y * z; mat2 ra = mat2(vec2(cos(a), -sin(a)), vec2(sin(a), cos(a))); VERTEX.xz = ra * vec2(VERTEX.x, 0.0) + vec2(-c.x * z * z * 0.5, z); NORMAL.xz = ra * NORMAL.xz; VERTEX.y += c.y * z * z * 0.5; NORMAL.z -= NORMAL.y * b; fogo = c.z; sem = c.w; dob = mat3(vec3(ra[0].x, 0.0, ra[0].y), vec3(0.0, 1.0, -b), vec3(ra[1].x, 0.0, ra[1].y)); }
	giro = mat3(MODELVIEW_MATRIX) * dob;
}
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rd(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado quando passa rente à câmera, para não tapar a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	bool mad = k.w > 6.5; vec3 c = COLOR.rgb; float ao = COLOR.a; vec2 u = mad ? UV * vec2(3.0, 0.8) : pl.xz * 0.55 + sem * 3.7; vec3 n = texture(grao_n, u).rgb; float m = rd(pl.xz * 3.0 + sem * 17.0) * 0.6 + rd(pl.xz * 9.0) * 0.4;
	float poro = smoothstep(0.16, 0.05, length(fract(pl.xz * 6.0 + sem) - 0.5 + 0.3 * (vec2(h(floor(pl.xz * 6.0 + sem)), h(floor(pl.xz * 6.0 + sem) + 7.0)) - 0.5))) * smoothstep(0.8, 0.2, fwidth(pl.x) * 18.0);
	vec3 brilha = vec3(0.0); if (mad) { ALBEDO = c * (0.6 + 0.7 * m); ROUGHNESS = 0.92; SPECULAR = 0.2; NORMAL_MAP_DEPTH = 1.6; NORMAL = nrm(NORMAL + vec3((n.xy - 0.5) * 1.2, 0.0)); }
	else {
		float cav, rg; vec3 nl = NORMAL; vec3 nr = couraca(pl + sem * vec3(3.7, 1.3, 5.1), nrm(rn), 0.95, 0.60, cav, rg); NORMAL = nrm(giro * nr) * (FRONT_FACING ? 1.0 : -1.0); float nv = clamp(dot(NORMAL, nrm(VIEW)), 0.0, 1.0); float ct = clamp(dot(nrm(mix(NORMAL, nl, 0.75)), nrm(VIEW)), 0.0, 1.0);
		float claro = clamp(dot(c, vec3(1.6, 2.6, 1.0)), 0.0, 1.0); vec3 f = cor_pelicula(ct, 0.34 + 0.20 * m + 0.42 * claro + 0.04 * rg); float lisa = smoothstep(0.02, 0.10, c.r) * cav; f = f.r * vec3(1.0, 0.22, 0.08) + f.g * vec3(0.62, 0.20, 0.05) + f.b * vec3(0.42, 0.03, 0.30); // furta-cor só entre vinho, violeta e cobre: verde e azul são do herói
		ALBEDO = (c * (0.85 + 0.7 * m) + f * mix(0.06, 0.13, m) * lisa) * mix(0.4, 1.0, cav); METALLIC = 0.35 * lisa; ROUGHNESS = 0.24 + 0.20 * rg + 0.10 * (1.0 - cav); SPECULAR = 0.6; CLEARCOAT = 0.7; CLEARCOAT_ROUGHNESS = 0.12; ao *= mix(0.35, 1.0, cav);
		brilha = espelho(mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL), mat3(INV_VIEW_MATRIX) * nl, c * 1.4 + f * 0.24 * lisa, ROUGHNESS, nv) * ao; }
	AO = ao; AO_LIGHT_AFFECT = 0.5; float pul = 0.75 + 0.25 * sin(tempo * 4.0 + sem * 6.0); float fio = rd(vec2(UV.x * 40.0, UV.y * 14.0) + vec2(0.0, tempo * 0.35)); float b = k.x * k.x; vec3 e = mix(vec3(0.85, 0.11, 0.01), vec3(1.0, 0.48, 0.10), clamp(b * fogo * 0.5 * fio * 1.6, 0.0, 1.0)) * b * fogo * pul * (0.35 + 1.3 * fio * fio) * 1.7;
	if (k.w > 2.5 && k.w < 3.5) e = vec3(0.9, 0.30, 0.05) * (0.10 + 0.35 * fogo) * potz(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	if (k.w > 4.5 && k.w < 5.5) { float v = smoothstep(0.52, 0.68, k.z) * smoothstep(0.96, 0.74, k.z); e += vec3(1.0, 0.50, 0.06) * v * (0.25 + 2.2 * veneno) * (0.7 + 0.3 * sin(tempo * 9.0 + k.z * 20.0)); ALBEDO = mix(ALBEDO, vec3(0.5, 0.22, 0.03), v * 0.6); }
	EMISSION = e * brilho + brilha; if (some > 0.0 && h(floor(FRAGCOORD.xy)) < some) discard;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
