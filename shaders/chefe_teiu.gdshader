shader_type spatial;
render_mode diffuse_lambert_wrap;
// Couro do Teiú. pata = 0: mapa do corpo (cada escama com a sua cor); pata = 1: ladrilho das patas em três planos. As faixas de ouro viram brasa.
// CUSTOM0 = repouso xyz + papada; CUSTOM1 = normal de repouso + tipo (0 escama, 1 boca, 2 carne do toco).
uniform sampler2D cor : source_color, filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D rel : filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D couro : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float pata = 0.0; uniform float tempo = 0.0; uniform float brasa = 0.0; uniform float cauda_brasa = 0.0; uniform float corre_brasa = 0.0; uniform float garganta = 0.0; uniform float papada = 0.0; uniform float pisca = 0.0; uniform float some = 0.0; uniform float cinza = 0.0; uniform float brilho = 1.0;
varying vec3 p0; varying vec3 n0; varying float tipo;
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN
float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1130, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float rd(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado rente à câmera
vec3 quadro(vec3 n) { float a = 1.0 / max(1.0 + n.y, 1e-3); return nrm(vec3(1.0 - n.x * n.x * a, -n.x, -n.x * n.z * a)); } // a mesma conta de esculpe.quadro()
void vertex() { p0 = CUSTOM0.xyz; n0 = CUSTOM1.xyz; tipo = CUSTOM1.w; VERTEX += NORMAL * clamp(CUSTOM0.w, 0.0, 1.0) * papada; }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec3 n = nrm(n0); vec3 k; vec3 g; float alt; float ouro; float a; float ao = COLOR.a; float boca = smoothstep(0.2, 0.8, tipo);
	if (pata < 0.5) {
		vec4 c = texture(cor, UV); vec3 r = texture(rel, UV).rgb; vec2 e = p0.xy / max(length(p0.xy), 0.02); float l = p0.x < 0.0 ? -1.0 : 1.0; g = (l * vec3(e.y, -e.x, 0.0) * (r.r - 0.5) + vec3(0.0, 0.0, 1.0) * (r.g - 0.5)) * 2.4; k = c.rgb * COLOR.rgb; alt = r.b; a = c.a; ouro = smoothstep(0.05, 0.22, c.r);
	} else {
		vec3 w = n * n; w *= w; w /= max(w.x + w.y + w.z, 1e-4); vec3 u = p0 * 0.25; vec4 x = texture(couro, u.zy), y = texture(couro, u.xz + 0.37), z = texture(couro, u.xy + 0.71); g = (w.x * vec3(0.0, x.g - 0.5, x.r - 0.5) + w.y * vec3(y.r - 0.5, 0.0, y.g - 0.5) + w.z * vec3(z.r - 0.5, z.g - 0.5, 0.0)) * 5.2; alt = w.x * x.b + w.y * y.b + w.z * z.b; float id = w.x > max(w.y, w.z) ? x.a : (w.y > w.z ? y.a : z.a);
		float lim = mix(0.965, 0.80, smoothstep(0.30, 0.85, UV.x)); lim = mix(lim, 0.55, clamp(UV.y, 0.0, 1.0) * 0.7); ouro = smoothstep(lim - 0.02, lim + 0.02, id); vec3 au = mix(vec3(0.60, 0.35, 0.08), vec3(0.80, 0.60, 0.26), fract(id * 17.0)); k = mix(vec3(0.020, 0.019, 0.022), au, ouro) * mix(0.16, 1.15, smoothstep(0.10, 0.80, alt)) * COLOR.rgb; a = mix(0.45 * smoothstep(0.35, 0.05, alt), 0.55 + 0.4 * alt, ouro);
	}
	float escama = 1.0 - boca; g *= escama; k = mix(k, COLOR.rgb, boca); a *= escama; vec3 T0 = quadro(n); vec3 B0 = cross(n, T0); vec3 t = nrm(TANGENT); vec3 bt = nrm(BINORMAL); vec3 N = nrm(NORMAL);
	NORMAL = nrm(N - t * dot(g, T0) * 1.15 - bt * dot(g, B0) * 1.15); float nv = clamp(dot(NORMAL, nrm(VIEW)), 0.0, 1.0); float pe = rd(p0 * 1.1); k *= mix(1.0, 0.72 + 0.5 * pe, escama); k += vec3(0.012, 0.020, 0.045) * potz(1.0 - nv, 3.0) * (1.0 - ouro) * escama; k = mix(k, k * 0.35 + vec3(0.02), cinza * escama);
	// brasa: ouro inteiro acende, o preto só racha nas juntas; uma onda corre da cauda à cabeça
	float ond = 0.72 + 0.28 * sin(p0.z * 0.85 + tempo * 3.2); float fogo = (brasa * ond + cauda_brasa * smoothstep(18.0, 27.0, p0.z) * (0.8 + 0.2 * sin(tempo * 17.0))) * a * (0.55 + 0.9 * rd(p0 * 1.7 + vec3(0.0, -tempo * 0.7, 0.0))); fogo += corre_brasa * a * 3.0 * exp(-potz((p0.z - 40.0 + corre_brasa * 44.0) / 2.6, 2.0)) * step(0.001, corre_brasa); fogo = max(fogo, 0.0);
	fogo *= 0.30 + 0.95 * a * a; vec3 em = mix(mix(vec3(0.55, 0.030, 0.001), vec3(1.0, 0.27, 0.008), smoothstep(0.03, 0.40, fogo)), vec3(1.0, 0.52, 0.060), smoothstep(0.6, 1.6, fogo)) * fogo * 1.9; k = mix(k, k * vec3(0.70, 0.38, 0.10), clamp(fogo * 1.3, 0.0, 1.0) * 0.8);
	float ru = mix(0.33, 0.44, ouro) + 0.16 * (1.0 - smoothstep(0.1, 0.6, alt)) + 0.08 * pe; ru = mix(ru, 0.26, boca); if (boca > 0.5) { ao *= 1.0; em += vec3(1.0, 0.16, 0.012) * garganta * potz(smoothstep(1.8, 5.6, p0.z), 1.8) * 1.0 * step(tipo, 1.5); }
	if (some > 0.0) { float q = rd(p0 * 2.6) * 0.55 + rd(p0 * 7.0) * 0.25 + (38.0 - p0.z) / 38.0 * 0.9; float s = some * 1.75; if (q < s) discard; em += vec3(1.0, 0.50, 0.10) * smoothstep(0.20, 0.0, q - s) * 5.0; }
	k = mix(k, vec3(1.0, 0.86, 0.60), pisca * 0.5); em += vec3(1.0, 0.70, 0.35) * pisca * (0.10 + 0.6 * potz(1.0 - nv, 2.0));
	ALBEDO = k; ROUGHNESS = ru; SPECULAR = 0.55; CLEARCOAT = 0.35 * escama; CLEARCOAT_ROUGHNESS = 0.28; AO = ao * mix(1.0, 0.45 + 0.55 * smoothstep(0.05, 0.45, alt), escama); AO_LIGHT_AFFECT = 0.4; RIM = 0.15; RIM_TINT = 0.5; BACKLIGHT = k * 0.10; EMISSION = em * brilho;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
