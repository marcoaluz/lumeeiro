shader_type spatial;
render_mode diffuse_lambert_wrap;
// Pele do Sapo-Boi: relevo em três planos na pose de repouso, verniz de água que escorre, papo que vira balão aceso por dentro, glândulas de peçonha.
// CUSTOM0 = repouso xyz + papo; CUSTOM1 = normal de repouso + peçonha; UV = (boca, dorso); UV2 = lugar no retalho do papo (ou membrana do pé: y - 12).
uniform sampler2D rel : filter_linear_mipmap_anisotropic, repeat_enable; uniform float tempo = 0.0; uniform float papo = 0.0; uniform float luz = 0.0; uniform float peconha = 0.0; uniform float garganta = 0.0; uniform vec3 cor_garganta : source_color = vec3(0.35, 1.0, 0.45);
uniform float pisca = 0.0; uniform float molhado = 0.6; uniform float agua = -99.0; uniform float pulso = 0.0; uniform float apaga = 0.0; uniform float brilho = 1.0; uniform vec3 papo_c = vec3(0.0, 2.6, -8.4); uniform vec3 papo_raio = vec3(4.6); uniform mat3 papo_r = mat3(1.0); uniform vec3 papo_e = vec3(0.0, -0.42, -0.91); uniform vec3 papo_l = vec3(-1.0, 0.0, 0.0); uniform vec3 papo_u = vec3(0.0, 0.91, -0.42);
varying vec3 p0; varying vec3 n0; varying vec4 m; varying vec3 dv; varying float wy; varying float cheio;
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN
float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1130, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float rd(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado rente à câmera
vec3 quadro(vec3 n) { float a = 1.0 / max(1.0 + n.y, 1e-3); return nrm(vec3(1.0 - n.x * n.x * a, -n.x, -n.x * n.z * a)); } // a mesma conta de esculpe.quadro()
void vertex() {
	p0 = CUSTOM0.xyz; n0 = CUSTOM1.xyz; float ro = length(UV2); float th = min(ro, 1.15) * 2.30; vec3 d = nrm(papo_e * cos(th) + (papo_l * UV2.x + papo_u * UV2.y) / max(ro, 1e-4) * sin(th)); dv = d; vec3 g = papo_r * d; float w = clamp(CUSTOM0.w, 0.0, 1.0); float f = w * papo; f = f * f * (3.0 - 2.0 * f) * 0.5 + f * 0.5; cheio = f;
	vec3 alvo = papo_c + g * papo_raio * (1.0 + 0.018 * sin(tempo * 9.0 + d.x * 5.0) * papo); VERTEX = mix(VERTEX + NORMAL * w * pulso, alvo, f); NORMAL = nrm(mix(NORMAL, nrm(g / papo_raio), smoothstep(0.0, 0.55, f)));
	TANGENT = nrm(TANGENT - NORMAL * dot(TANGENT, NORMAL)); BINORMAL = cross(NORMAL, TANGENT); m = vec4(UV, UV2.y <= -10.9 ? UV2.y + 12.0 : 0.0, CUSTOM1.w); wy = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	float boca = clamp(m.x, 0.0, 1.0); float dorso = clamp(m.y, 0.0, 1.0); float web = clamp(m.z, 0.0, 1.0); float ch = clamp(cheio, 0.0, 1.0); vec3 n = nrm(n0); vec3 w = n * n; w *= w; w /= max(w.x + w.y + w.z, 1e-4); vec3 u = p0 * 0.25;
	vec4 a = texture(rel, u.zy), b = texture(rel, u.xz + 0.37), c = texture(rel, u.xy + 0.71); vec3 u2 = p0 * 0.93; vec4 a2 = texture(rel, u2.zy), b2 = texture(rel, u2.xz), c2 = texture(rel, u2.xy);
	vec3 g = w.x * vec3(0.0, a.g - 0.5, a.r - 0.5) + w.y * vec3(b.r - 0.5, 0.0, b.g - 0.5) + w.z * vec3(c.r - 0.5, c.g - 0.5, 0.0); vec3 g2 = w.x * vec3(0.0, a2.g - 0.5, a2.r - 0.5) + w.y * vec3(b2.r - 0.5, 0.0, b2.g - 0.5) + w.z * vec3(c2.r - 0.5, c2.g - 0.5, 0.0);
	float alt = w.x * a.b + w.y * b.b + w.z * c.b; float alt2 = w.x * a2.b + w.y * b2.b + w.z * c2.b; float tom = w.x * a.a + w.y * b.a + w.z * c.a;
	float forca = mix(0.62, 1.0, dorso) * (1.0 - 0.75 * boca) * (1.0 - 0.8 * ch) * (1.0 - 0.7 * web); vec3 gr = (g * 3.4 + g2 * 1.1) * forca;
	// água que escorre: listras que descem pelo flanco
	float cl = rd(vec3(p0.x * 1.7 + p0.z * 1.2, p0.y * 0.45 + tempo * 0.9, p0.z * 1.6 - p0.x)); float fio = smoothstep(0.52, 0.78, cl) * smoothstep(0.95, 0.55, abs(n.y)) * molhado; float poca = smoothstep(0.35, 0.75, rd(p0 * 0.8 + 3.0)) * molhado; gr *= 1.0 - 0.55 * max(fio, poca * 0.5);
	vec3 T0 = quadro(n); vec3 B0 = cross(n, T0); vec3 t = nrm(TANGENT); vec3 bt = nrm(BINORMAL); vec3 N = nrm(NORMAL); NORMAL = nrm(N - t * dot(gr, T0) - bt * dot(gr, B0));
	vec3 k = COLOR.rgb; float ao = COLOR.a; k *= mix(1.0, mix(0.42, 1.42, smoothstep(0.12, 0.85, alt)), forca) * mix(1.0, 0.80 + 0.36 * alt2, forca); k = mix(k, k * vec3(1.55, 1.18, 0.62) + vec3(0.012, 0.006, 0.0), tom * dorso * 0.75 * (1.0 - boca));
	float nv = clamp(dot(NORMAL, nrm(VIEW)), 0.0, 1.0); vec3 em = vec3(0.0); float ru = mix(mix(0.50, 0.30, alt), 0.15, clamp(fio + poca * 0.45, 0.0, 1.0)); ru = mix(ru, 0.24, boca); vec3 bl = k * vec3(0.55, 0.42, 0.22) * (0.25 + 0.6 * (1.0 - dorso));
	bl = mix(bl, vec3(0.42, 0.30, 0.10), web * 0.8); k = mix(k, k * 0.8 + vec3(0.05, 0.035, 0.010), web); if (web > 0.05) { float ve = smoothstep(0.07, 0.0, abs(rd(p0 * vec3(2.4, 1.0, 2.4)) - 0.5)); k *= 1.0 - 0.5 * ve * web; bl *= 1.0 - 0.6 * ve * web; }
	// papo: pele esticada, veias, luz por trás
	float mp = clamp(m.w, 0.0, 1.0); float acende = max(ch, smoothstep(0.0, 0.5, papo) * 0.0) * luz;
	if (ch > 0.01 || luz > 0.01) { float zona = max(ch, 0.0); vec3 q = dv * 2.6; float v1 = 1.0 - smoothstep(0.0, 0.085, abs(rd(q * 1.25 + rd(q * 2.0) * 0.8) - 0.5)); float v2 = 1.0 - smoothstep(0.0, 0.06, abs(rd(q * 3.1 + 9.0 + rd(q * 4.0) * 0.6) - 0.5)); float ve = clamp(v1 * 0.75 + v2 * 0.40, 0.0, 1.0); float man = smoothstep(0.50, 0.68, rd(q * 1.7 + 21.0)) * 0.55; float gra = 0.72 + 0.5 * alt;
		k = mix(k, vec3(0.20, 0.085, 0.020) * (1.0 - 0.6 * ve) * (1.0 - man), zona * 0.96); ru = mix(ru, 0.22, zona); float nuc = potz(nv, 1.7) * (0.55 + 0.45 * smoothstep(-0.9, 0.5, dot(dv, vec3(0.0, -0.55, -0.83)))); vec3 cor = mix(vec3(0.30, 0.09, 0.004), vec3(1.0, 0.20, 0.010), smoothstep(0.05, 0.55, nuc)); cor = mix(cor, vec3(1.0, 0.40, 0.055), smoothstep(0.50, 1.0, nuc)); em += cor * (0.10 + 1.70 * nuc) * (1.0 - 0.80 * ve) * (1.0 - man) * gra * acende; bl *= 1.0 - zona; }
	em += vec3(0.40, 1.0, 0.16) * mp * mp * peconha * (0.55 + 0.45 * sin(tempo * 5.0 + p0.z * 1.3)) * 1.1 * dorso; em += cor_garganta * garganta * boca * potz(smoothstep(-6.8, 1.0, p0.z), 1.6) * (0.45 + 0.75 * alt2) * 0.5;
	float raso = smoothstep(1.1, 0.0, wy - agua); k *= mix(1.0, 0.55, raso); ru = mix(ru, 0.10, raso * 0.8); k *= 1.0 - 0.5 * apaga; em *= 1.0 - apaga;
	k = mix(k, vec3(0.95, 0.82, 0.55), pisca * 0.55); em += vec3(1.0, 0.74, 0.42) * pisca * (0.10 + 0.55 * potz(1.0 - nv, 2.0));
	ALBEDO = k; ROUGHNESS = ru; SPECULAR = 0.55; CLEARCOAT = 0.75 * molhado; CLEARCOAT_ROUGHNESS = 0.16; BACKLIGHT = bl; AO = ao * mix(1.0, 0.55 + 0.45 * smoothstep(0.05, 0.5, alt), forca); AO_LIGHT_AFFECT = 0.45; RIM = 0.25; RIM_TINT = 0.6; EMISSION = em * brilho;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
