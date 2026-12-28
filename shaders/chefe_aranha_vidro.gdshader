shader_type spatial;
render_mode cull_disabled, depth_draw_always, specular_schlick_ggx;
#include "chefe_aranha_comum.gdshaderinc"
// O abdômen-lanterna. O raio entra pela faceta, dobra, e soma os vaga-lumes presos (lumes: posição e brilho no espaço do vidro) e a parede do fundo, lapidada.
// Na morte cada caco se solta sozinho: K = (centro do caco, sorteio); UV = (distância à borda, parte: 0 face, 1 chanfro, 2 lado, 3 costas).
const int NL = 36;
uniform vec4 lumes[NL]; uniform int quantos : hint_range(0, 36) = 36; uniform sampler2D mapa : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; uniform sampler2D tela : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec3 eixos = vec3(3.95, 3.7, 4.95); uniform float luz = 0.5; uniform float tempo = 0.0; uniform float pisca = 0.0; uniform float racha = 0.0; uniform vec3 golpe = vec3(1.5, 2.8, 1.0); uniform float solto = 0.0; uniform vec4 piso = vec4(0.0, 1.0, 0.0, 8.0); uniform float some = 0.0; uniform vec3 ambar : source_color = vec3(1.0, 0.63, 0.20); uniform vec3 fumo = vec3(0.20, 0.17, 0.46);
varying vec3 v_p; varying vec3 v_n; varying vec3 v_cam; varying flat vec4 v_k; varying vec3 v_o; varying float v_s;
void vertex() {
	v_k = CUSTOM0; v_o = VERTEX; vec3 p = VERTEX, n = NORMAL; float s = v_k.w; vec3 c = v_k.xyz; v_s = 0.0;
	if (solto > 0.0) { // cada caco voa, gira e assenta no chão
		vec3 up = piso.xyz; vec3 fora = nrm(c); float tt = max(solto - fract(s * 7.31) * 0.30, 0.0); vec3 vel = fora * (4.0 + 7.0 * s) + up * (2.0 + 6.0 * fract(s * 3.7)); float g = 13.0; float alt = dot(up, c) + piso.w - 0.12; float vy = dot(vel, up); float cai = (vy + sqrt(max(vy * vy + 2.0 * g * max(alt, 0.0), 0.0))) / g; float t2 = min(tt, cai); mat3 r = giro(nrm(vec3(fract(s * 13.0) - 0.5, fract(s * 29.0) - 0.5, fract(s * 53.0) - 0.45)), t2 * (2.0 + 7.0 * fract(s * 17.0)));
		p = c + r * (p - c) * (1.0 - some) + vel * t2 - up * 0.5 * g * t2 * t2; n = r * n; v_s = smoothstep(0.0, 0.10, tt); }
	else if (racha > 0.55) { vec3 fora = nrm(c); p += fora * (racha - 0.55) * (0.10 + 0.55 * s) + (p - c) * -0.03 * (racha - 0.55); }
	v_p = p; v_n = n; VERTEX = p; NORMAL = n; v_cam = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}
vec2 dir_uv(vec3 d) { d = nrm(d); return vec2(atan(d.x, -d.z) * 0.1591549 + 0.5, acos(clamp(d.y, -1.0, 1.0)) * 0.3183099); }
vec4 mapa_em(vec3 q) { return textureLod(mapa, dir_uv(q), 0.0); } // (distância à borda da faceta, sorteio, veio, distância à trinca)
vec3 gruta(vec3 r) { return vec3(0.008, 0.010, 0.022) + vec3(0.30, 0.14, 0.85) * potz(clamp(dot(r, vec3(-0.72, 0.48, 0.50)), 0.0, 1.0), 14.0) * 1.3 + vec3(0.06, 0.55, 0.75) * potz(clamp(dot(r, vec3(0.80, 0.30, -0.52)), 0.0, 1.0), 18.0) * 1.2 + vec3(0.25, 0.28, 0.42) * potz(clamp(r.y, 0.0, 1.0), 6.0) * 0.35; } // o que a gruta reflete no vidro
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec3 dir = nrm(v_p - v_cam); vec3 n0 = nrm(v_n); float frente = dot(n0, dir) < 0.0 ? 1.0 : -1.0; n0 *= frente; vec3 mar = textureLod(ruido, v_o.xy * 0.11 + v_o.z * 0.07, 1.0).rgb - 0.5; vec3 n = nrm(n0 + mar * 0.10); float cs = clamp(-dot(n, dir), 0.0, 1.0); float fr = 0.04 + 0.96 * potz(1.0 - cs, 5.0); float bis = step(0.5, UV.y) * step(UV.y, 1.5);
	mat3 mm = mat3(MODEL_MATRIX); vec3 nv = nrm((VIEW_MATRIX * vec4(mm * n, 0.0)).xyz); NORMAL = nv; vec3 rw = nrm(mm * reflect(dir, n));
	vec3 d = refract(dir, n, 0.70); if (dot(d, d) < 0.1) d = dir; vec3 pe = v_o / eixos, de = d / eixos; float a = max(dot(de, de), 1e-5), b = dot(pe, de), c = dot(pe, pe) - 0.97; float t1 = max((-b + sqrt(max(b * b - a * c, 0.0))) / a, 0.05); vec3 q = v_o + d * t1; vec3 nq = nrm(-q / (eixos * eixos));
	vec4 mf = mapa_em(q), mp = mapa_em(v_o); float gema = mf.g; vec3 nb = nrm(nq + vec3(gema - 0.5, fract(gema * 7.7) - 0.5, fract(gema * 23.0) - 0.5) * 0.55); vec3 d2 = reflect(d, nb); // rebate na faceta do fundo
	vec3 vivo = vec3(0.0); float parede = 0.0; vec3 clar = mix(ambar, vec3(1.0, 0.93, 0.70), 0.70), hal = mix(ambar, vec3(1.0, 0.24, 0.02), 0.45);
	for (int i = 0; i < quantos; i++) { vec4 l = lumes[i]; vec3 r = l.xyz - v_o; float t = clamp(dot(r, d), 0.0, t1); vec3 z = r - d * t; float q2 = dot(z, z); float ha = 1.0 / (1.0 + q2 * 22.0); vivo += l.w * exp(-t * 0.10) * (clar * exp(-q2 * 70.0) * 20.0 + hal * ha * ha * 1.0);
		vec3 r2 = l.xyz - q; float qq = dot(r2, r2); parede += l.w / (1.0 + qq * 2.2); float t3 = max(dot(r2, d2), 0.0); vec3 z2 = r2 - d2 * t3; float q3 = dot(z2, z2); vivo += l.w * (hal * 0.30 / (1.0 + q3 * 30.0) * step(0.01, t3)) * 0.55; }
	float tm = clamp(-b / a, 0.0, t1); vec3 me = pe + de * tm; float ro = dot(me, me); float nev = exp(-ro * 2.1) * clamp(t1 / 6.0, 0.0, 1.0); vec3 nevoa = mix(vec3(0.42, 0.045, 0.03), vec3(1.0, 0.30, 0.03), exp(-ro * 3.0)) * nev * luz * (0.25 + 0.75 * luz * luz) * (0.92 + 0.08 * sin(tempo * 3.1)) * 1.7;
	float bf = mf.r * 0.8; float linha = smoothstep(0.085, 0.015, bf); vec3 fundo = hal * parede * (0.05 + 0.22 * gema * gema) * (1.0 - linha * 0.92) * (1.0 - mf.b * 0.8); vec2 suv = clamp(SCREEN_UV + nv.xy * vec2(-0.05, 0.05), vec2(0.002), vec2(0.998)); vec3 atras = textureLod(tela, suv, 2.5).rgb; atras = min(atras, vec3(4.0)) * fumo * 2.4 * (0.5 + 0.5 * gema) * (1.0 - linha * 0.7);
	float veio = mp.b; float dens = 1.0 - 0.90 * veio; vec3 den = nevoa * (1.0 - 0.45 * linha) * (0.78 + 0.45 * gema) + vivo + fundo + atras * 0.40 + fumo * 0.008; float cor_f = fract(v_k.w * 5.7); den *= dens * mix(0.45, 1.75, cor_f * cor_f); den += fumo * vec3(0.7, 0.5, 1.3) * 0.030 * (1.0 - cor_f) * (0.4 + luz); float aro = UV.x; float corte = bis > 0.5 ? 0.0 : smoothstep(0.16, 0.13, aro) * 0.0; den *= mix(1.0, 0.82, bis);
	if (v_s > 0.0) { float par = step(0.5, UV.y) * step(UV.y, 2.5); vec3 tras = min(textureLod(tela, suv, 0.6).rgb, vec3(4.0)); float pis = potz(clamp(dot(rw, nrm(vec3(sin(v_k.w * 40.0), 0.8, cos(v_k.w * 40.0)))), 0.0, 1.0), 20.0); vec3 caco = tras * vec3(0.62, 0.60, 0.85) + fumo * (0.015 + 0.20 * fr) + vec3(1.0, 0.27, 0.03) * par * (0.04 + 1.2 * exp(-solto * 2.4)) + vec3(1.0, 0.75, 0.42) * pis * (0.4 + 3.0 * exp(-solto * 0.7)); den = mix(den, caco, v_s); }
	vec3 em = den * (1.0 - fr) + gruta(rw) * (fr * 1.6 + 0.05 + 0.10 * bis);
	if (racha > 0.001 && v_s < 0.99) { float dg = length(v_o - golpe) + (mar.x + mar.y) * 2.6; float al = smoothstep(racha * 13.0, racha * 13.0 - 1.6, dg); if (al > 0.0) { float g = mp.a; float li = smoothstep(0.06 + 0.14 * racha, 0.012, g); em = mix(em, em * 0.35 + vec3(0.35, 0.42, 0.65) * 0.08, smoothstep(0.34, 0.0, g) * al * 0.5); em += mix(vec3(0.75, 0.85, 1.0) * 0.35, vec3(1.0, 0.80, 0.45) * 5.0, clamp(luz * 0.7 + racha, 0.0, 1.0)) * clamp(li, 0.0, 1.5) * al * (1.0 - v_s); } }
	ALBEDO = vec3(0.010, 0.010, 0.020); METALLIC = 0.0; SPECULAR = 0.65; ROUGHNESS = 0.07 + 0.10 * veio; EMISSION = em + vec3(0.85, 0.9, 1.0) * pisca * (0.10 + 0.9 * fr + 0.25 * bis);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.06, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
