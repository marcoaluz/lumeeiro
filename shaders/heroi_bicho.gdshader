shader_type spatial;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "heroi_comum.gdshaderinc"
uniform vec3 cor_a : source_color = vec3(0.03); uniform vec3 cor_b : source_color = vec3(0.6); uniform vec3 cor_calor : source_color = vec3(1.0, 0.22, 0.03); uniform vec3 cor_olho : source_color = vec3(0.2, 1.0, 0.6); uniform vec3 cor_olho2 : source_color = vec3(0.8, 0.1, 0.4); uniform vec3 cor_pelo : source_color = vec3(0.2, 0.14, 0.08);
uniform float metal = 0.0; uniform float filme = 0.0; uniform float filme_t = 0.5; uniform float rug_base = 0.35; uniform float rachado = 0.0; uniform float listras = 0.0; uniform float olho_luz = 0.8; uniform float facetas = 13.0; uniform float escala_poros = 1.6; uniform float inchaco = 0.10; uniform float ferro = 0.0;
instance uniform vec4 pose = vec4(0.0, 0.0, 0.0, 0.0); // encolhe pernas, dobra abdômen, tremor, fase
instance uniform vec4 luz = vec4(0.0, 0.0, 0.0, 0.0);  // calor, dano, morre, elite
varying vec3 v_p; varying vec3 v_n; varying mat3 v_m;
mat3 rx(float a) { float s = sin(a), c = cos(a); return mat3(vec3(1, 0, 0), vec3(0, c, s), vec3(0, -s, c)); }
mat3 rz(float a) { float s = sin(a), c = cos(a); return mat3(vec3(c, s, 0), vec3(-s, c, 0), vec3(0, 0, 1)); }
void vertex() {
	v_p = VERTEX; v_n = NORMAL; float cod = floor(UV2.y + 0.001), w = UV2.y - cod; vec3 piv = vec3(UV, UV2.x); mat3 r = mat3(1.0); float lado = sign(VERTEX.x + 0.0001);
	if (cod > 0.5 && cod < 3.5) { float k = cod - 2.0; float bal = 0.10 * sin(TIME * 5.0 + cod * 2.1 + lado * 0.8 + pose.w) ; r = rz(-lado * pose.x * 0.55 * (0.4 + w)) * rx(-(pose.x * (0.75 + 0.35 * k) + bal * w) * (0.45 + 0.75 * w)); if (luz.z > 0.0) { r = rz(-lado * luz.z * 1.3 * (0.3 + w)) * r; } }
	else if (cod > 3.5 && cod < 4.5) { r = rx(pose.y * (0.35 + 0.65 * w)); VERTEX += NORMAL * inchaco * luz.x * smoothstep(0.05, 0.5, w) * smoothstep(1.0, 0.7, w) * (0.85 + 0.15 * sin(TIME * 34.0)); }
	VERTEX = r * (VERTEX - piv) + piv; NORMAL = r * NORMAL; VERTEX += vec3(sin(TIME * 131.0 + VERTEX.z * 9.0), cos(TIME * 117.0 + VERTEX.z * 7.0), 0.0) * pose.z * 0.022; v_m = mat3(MODELVIEW_MATRIX) * r;
}
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); } // rente à câmera some em pontilhado: nunca tapa a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec3 n = nrm(v_n); float b = COLOR.b; float ao = COLOR.g; float calor = luz.x, dano = luz.y, elite = luz.w; float aceso = 1.0 - luz.z; vec3 nv = nrm(v_m * n); 
	if (luz.z > 0.25) { float q = texture(racha_tex, v_p.xz * 1.7 + v_p.y).g; if (q < (luz.z - 0.3) * 1.15) { discard; } }
	if (b > 0.9) { // olho composto
		vec3 ex = nrm(vec3(0.8 * sign(v_p.x), 0.25, -0.55)); vec3 e1 = nrm(cross(vec3(0.0, 1.0, 0.0), ex)), e2 = cross(ex, e1); vec2 uv = vec2(dot(n, e1), dot(n, e2)) * (1.0 + 0.5 * (1.0 - dot(n, ex))); vec3 h = hexa(uv * facetas); float aa = clamp(1.6 - fwidth(uv.x * facetas) * 2.6, 0.0, 1.0); float bo = mix(1.0, 0.35 + 0.65 * smoothstep(0.0, 0.09, h.z), aa);
		vec3 nf = nrm(nv + nrm(v_m * e1) * h.x * 0.6 * aa + nrm(v_m * e2) * h.y * 0.6 * aa); float c = clamp(dot(nv, VIEW), 0.0, 1.0); float fx = listras * smoothstep(0.62, 0.97, 0.5 + 0.5 * sin(uv.y * 9.0 + uv.x * 2.2 + 0.9)); vec3 co = mix(cor_olho, cor_olho2, fx); co = mix(co, cor_pelicula(c, 0.62 - 0.35 * fx + 0.12 * sin(uv.y * 5.0)) * 1.2, listras * 0.55); co = mix(co, vec3(1.0, 0.07, 0.03), elite * 0.65); float pup = smoothstep(0.90, 0.97, dot(nv, VIEW)); co *= 1.0 - 0.75 * pup * (1.0 - listras * 0.5);
		NORMAL = nf; ALBEDO = co * 0.5 * bo; ROUGHNESS = 0.15; CLEARCOAT = 1.0; CLEARCOAT_ROUGHNESS = 0.04; vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, nf); EMISSION = co * bo * olho_luz * (0.35 + 0.65 * potz(c, 1.5)) * aceso * (1.0 + calor * 1.2) + mata_em_volta(rw, 0.15) * (0.06 + 0.6 * potz(1.0 - c, 4.0)) + vec3(1.0, 0.8, 0.55) * dano; AO = ao;
	} else {
		vec3 w = pesos(n); float cav, rg; vec3 q = v_p * escala_poros; bool pelo = b > 0.62; vec3 nr = pelo ? n : relevo(q, n, w, 0.75, cav, rg); if (pelo) { cav = 1.0; rg = 0.5; } NORMAL = nrm(v_m * nr); float c = clamp(dot(nrm(NORMAL + nv), VIEW), 0.0, 1.0);
		float esp = pelo ? 0.0 : smoothstep(0.36, 0.5, b); float couro = pelo ? 1.0 : smoothstep(0.05, 0.25, b) * (1.0 - esp); vec3 base = mix(cor_a, cor_b, smoothstep(0.1, 0.9, COLOR.r)); vec3 f = cor_pelicula(c, filme_t + (COLOR.r - 0.5) * 0.35); base = mix(base, f * 0.7, filme * (1.0 - couro)); base = mix(base, cor_a * 0.6, couro * 0.8); if (pelo) { base = cor_pelo * (0.5 + 0.9 * COLOR.r); }
		float bras = 0.0; if (rachado > 0.0 && !pelo) { vec4 r = tri(racha_tex, v_p * 0.34, w); float g = 1.0 - smoothstep(0.03, 0.26, r.r); float g2 = (1.0 - smoothstep(0.02, 0.24, r.b)) * smoothstep(0.35, 0.65, r.g); float gg = max(g, g2 * 0.7) * rachado * (1.0 - couro * 0.6); ao *= 1.0 - 0.7 * gg; base *= 0.42 + 0.95 * smoothstep(0.25, 0.75, r.g * 0.6 + rg * 0.4) * mix(0.6, 1.0, cav); bras = potz(gg, 2.5) * (0.35 + 1.6 * calor + 0.15 * sin(TIME * 2.2 + v_p.z * 3.0 + pose.w)); }
		float met = metal * (1.0 - couro) * (1.0 - esp); float rug = mix(rug_base + 0.2 * (rg - 0.5) + 0.12 * (1.0 - cav), pelo ? 0.7 : 0.5, couro); base = mix(base, base * 1.6 + 0.01, smoothstep(0.55, 0.85, COLOR.a) * 0.5); base = mix(base, vec3(0.06, 0.03, 0.02), esp * (1.0 - ferro));
		vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL); float fr = potz(1.0 - c, 4.0); vec3 am = mata_em_volta(rw, rug); vec3 e = am * mix(vec3(0.04 + 0.5 * fr), base * 1.2 + 0.3 * fr, met) * mix(1.0, 0.45, couro) + base * vec3(0.05, 0.085, 0.095) * (0.6 + fr);
		if (pelo) { BACKLIGHT = base; e = base * vec3(0.11, 0.17, 0.19) * (0.4 + 1.4 * fr); }
		float ferv = 0.55 + 0.45 * sin(v_p.z * 12.0 - TIME * 9.0); float quente = esp * (0.08 + 1.35 * calor * (0.65 + 0.35 * ferv) * (0.45 + 0.55 * c)); vec3 cc = mix(cor_calor, vec3(1.0, 0.05, 0.02), elite * 0.4); vec3 bcor = mix(cc, vec3(1.0, 0.36, 0.03), clamp(calor * 0.40 * esp * c + bras * 0.2, 0.0, 0.7));
		ALBEDO = base; METALLIC = met; ROUGHNESS = rug; AO = ao * mix(cav, 1.0, 0.4); AO_LIGHT_AFFECT = 0.6; CLEARCOAT = 0.5 * (1.0 - couro); CLEARCOAT_ROUGHNESS = 0.18;
		EMISSION = e * ao + vec3(0.050, 0.088, 0.100) * potz(1.0 - c, 2.6) * (0.4 + 0.6 * ao) + bcor * (quente * ao + bras * 1.5) * aceso + vec3(1.0, 0.06, 0.03) * elite * (0.012 + 0.42 * fr) * aceso + vec3(1.0, 0.85, 0.62) * dano * (0.30 + 1.3 * fr);
	}
	if (luz.z > 0.25) { float q = texture(racha_tex, v_p.xz * 1.7 + v_p.y).g; float d = q - (luz.z - 0.3) * 1.15; EMISSION += vec3(1.0, 0.45, 0.12) * smoothstep(0.09, 0.0, d) * 3.0; }
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
