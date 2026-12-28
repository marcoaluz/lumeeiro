shader_type spatial;
render_mode diffuse_lambert_wrap, specular_schlick_ggx;
#include "chefe_breu_comum.gdshaderinc"
// Casca do Breu. No escuro: verniz preto que não devolve nada, e um fio frio nas juntas. Na luz: a cutícula fluoresce como a de escorpião sob ultravioleta.
// CUSTOM0 = repouso + andar (0 ferrão .. 1 pinças); CUSTOM1 = normal de repouso + tipo (0 casca, 1 membrana, 2 veneno, 3 pente); COLOR = (quina, vão, velho, sombra); UV = (ao longo, junta); UV2 = (fino, sorteio)
uniform sampler2D rel : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D velho : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D reflexo : source_color, filter_linear_mipmap, repeat_enable;
uniform float racha = 0.0; uniform float veneno = 0.0; uniform float gole = -1.0; uniform float fome = 0.0; uniform float juntas = 1.0; uniform float raiva = 0.0; uniform vec3 tinta_reflexo = vec3(0.75, 0.90, 1.15); uniform float onda = -1.0;
varying vec4 v_p; varying vec4 v_n; varying vec3 v_w; varying vec3 v_nw;
void vertex() { v_p = CUSTOM0; v_n = CUSTOM1; v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; v_nw = mat3(MODEL_MATRIX) * NORMAL; }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec3 p = v_p.xyz, n0 = nrm(v_n.xyz); float andar = v_p.w, tipo = v_n.w; float mem = 1.0 - smoothstep(0.25, 0.75, abs(tipo - 1.0)), ven = 1.0 - smoothstep(0.25, 0.75, abs(tipo - 2.0)); float quina = COLOR.r, vao = COLOR.g, ao = COLOR.a, fino = max(UV2.x, 0.0), sombrio = step(UV2.x, -0.5); // sombrio: as quelíceras, laca escura que quase não acende
	vec3 w = n0 * n0; w *= w; w /= max(w.x + w.y + w.z, 1e-4); vec3 u = p * 0.235 + UV2.y * 3.0; vec4 x = texture(rel, u.zy), y = texture(rel, u.xz + 0.37), z = texture(rel, u.xy + 0.71);
	vec3 g = w.x * vec3(0.0, x.g - 0.5, x.r - 0.5) + w.y * vec3(y.r - 0.5, 0.0, y.g - 0.5) + w.z * vec3(z.r - 0.5, z.g - 0.5, 0.0); float grao = x.b * w.x + y.b * w.y + z.b * w.z; float veia = x.a * w.x + y.a * w.y + z.a * w.z;
	vec4 ve = tres(velho, p * 0.105 + UV2.y * 1.7, w), fn = tres(velho, p * 0.42, w); float casca = 1.0 - mem; float det = smoothstep(0.16, 0.025, length(fwidth(p))); // de longe o grão vira média, para não chuviscar
	// morte: a linha sobe da cauda às pinças; atrás dela a casca é cinza, e um tempo depois se desfaz
	float dm = morte - andar + (ve.r - 0.5) * 0.10 + (fn.b - 0.5) * 0.04; float cinza = smoothstep(0.02, 0.11, dm); float cai = smoothstep(0.17, 0.34, dm + (grao - 0.4) * 0.05); if (cai > 0.0 && mix(fn.a * 0.55 + fn.b * 0.45, ve.a, 0.35) < cai * 1.05) discard;
	float sm_ = clamp(some * 1.25 - (1.0 - ve.r) * 0.25, 0.0, 1.0); if (poeira(smoothstep(0.35, 1.0, sm_), FRAGCOORD.xy, fn.b)) discard;
	// relevo
	float liso = mix(1.0, 0.35, clamp(ven + smoothstep(0.75, 1.0, quina) * 0.5, 0.0, 1.0)); vec3 T0 = quadro(n0), B0 = cross(n0, T0), t = nrm(TANGENT), bt = nrm(BINORMAL), N = nrm(NORMAL); float rug = mix(1.25 * liso * mix(0.45, 1.15, smoothstep(0.25, 0.65, ve.r)) * mix(0.30, 1.0, det), 0.25, mem);
	float dobra = mem * sin(p.y * 17.0 + p.x * 5.0 + ve.r * 9.0) * 0.38; NORMAL = nrm(N - t * (dot(g, T0) * rug) - bt * (dot(g, B0) * rug + dobra)); float nv = clamp(dot(NORMAL, nrm(VIEW)), 0.0, 1.0), nvl = clamp(dot(N, nrm(VIEW)), 0.0, 1.0); vec3 nw = nrm((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	// o que o tempo deixou: cera baça, musgo seco nos vãos do dorso, talhos e riscos claros
	float topo = smoothstep(0.10, 0.75, n0.y); float cera = smoothstep(0.56, 0.78, ve.r + 0.22 * vao + 0.20 * COLOR.b * (0.4 + fn.b)) * casca * (1.0 - ven) * (0.35 + 0.65 * topo); float musgo = COLOR.b * smoothstep(0.55, 0.80, fn.r * 0.55 + (1.0 - grao) * 0.35 + vao * 0.4 + (ve.b - 0.5) * 0.4) * casca; float risco = max(ve.g, fn.g * 0.6) * casca * (1.0 - quina * 0.5);
	vec3 k = mix(vec3(0.0065, 0.0070, 0.0100), vec3(0.016, 0.013, 0.013), quina * 0.6); k = mix(k, vec3(0.012, 0.010, 0.013), mem); k = mix(k, vec3(0.040, 0.036, 0.027), cera * 0.65); k = mix(k, vec3(0.040, 0.041, 0.017) * (0.5 + fn.b), musgo * 0.9); k = mix(k, vec3(0.060, 0.055, 0.050), risco * 0.55); k = mix(k, vec3(0.030, 0.007, 0.006), sombrio * 0.8); k = mix(k, vec3(0.020, 0.008, 0.006), ven * smoothstep(0.45, 0.9, UV.x));
	vec2 ch = chega(v_w, nw, ve.r); float l = ch.x, lado = ch.y;
	float bacio = max(cera * 0.8, musgo); float ru = mix(0.20 + 0.16 * (1.0 - smoothstep(0.15, 0.6, grao)) + 0.10 * fn.b, 0.72, bacio); ru = mix(ru, 0.42, mem); ru = mix(ru, 0.10 + 0.10 * fn.b, ven); ru += (1.0 - l) * 0.10 + risco * 0.15 + 0.14 * (1.0 - det) * (1.0 - bacio);
	// luz
	float so = mix(0.35, 1.0, ao) * ao; float limpo = (1.0 - 0.72 * bacio) * (1.0 - 0.45 * risco); float veio = smoothstep(mix(0.12, 0.30, ve.r), 0.02, veia) * casca * mix(0.10, 1.0, smoothstep(0.36, 0.66, ve.r * 0.6 + fn.r * 0.4)); // a rede falha aqui e ali: não é vitral
	// miolo das placas quase negro; acendem a beira, a quilha, o grão e a veia. Uma segunda rede de veias, mais funda, desliza com o olhar: é ela que dá espessura
	float e1 = smoothstep(0.02, 0.38, l), e2 = smoothstep(0.16, 0.62, l), e3 = smoothstep(0.34, 0.95, l); float borda = potz(1.0 - nvl, 3.0); vec3 vv = nrm(VIEW); vec3 desliza = (T0 * dot(vv, t) + B0 * dot(vv, bt)) * 0.42 / max(nvl, 0.35); float funda = smoothstep(0.62, 0.05, tres(rel, u - desliza * 0.235, w).a) * casca; float gema = potz(smoothstep(0.50, 0.95, grao), 1.4);
	float q = e3 * (0.050 + 0.100 * smoothstep(0.35, 0.80, ve.r) + 0.62 * borda + 0.16 * funda * (0.4 + ve.r)) * mix(1.0, 0.45 + 1.05 * grao, det) + e2 * gema * (0.30 + 0.45 * borda) * casca * liso * mix(0.22, 1.0, det) + e1 * (quina * (0.40 + 1.00 * e3) + veio * (0.50 + 0.12 * e3) * mix(0.45, 1.0, det)) + e2 * potz(UV.y, 2.0) * 0.26 * casca; q *= limpo * (1.0 - 0.60 * vao) * mix(1.0, 0.20 + 0.6 * quina, sombrio);
	q = mix(q, (0.055 + 0.42 * borda + 0.10 * funda) * e1 * (0.6 + 0.8 * fn.b), mem); q = mix(q, (0.06 + 0.95 * borda + 0.55 * gema * det + 0.45 * quina) * e2 * mix(1.0, 0.30, smoothstep(0.50, 0.85, UV.x)), ven); float atras = potz(clamp(dot(-nrm(foco - v_w), nw), 0.0, 1.0), 1.5) * (fino * 0.45 + mem * 0.35); q = q * lado + atras * e2 * 0.30;
	vec3 em = ciano(max(q, 0.0) * so * 1.75) * forca_luz; float fura = clamp(mem + UV.y * 0.55 * (1.0 - quina), 0.0, 1.0); em = mix(em, (vec3(0.03, 0.62, 0.34) * (0.35 + 0.65 * ve.r) + vec3(0.42, 0.12, 0.85) * (borda + 0.35 * fn.r)) * max(q, 0.0) * so * 1.25 * forca_luz, fura * 0.62); // juntas: verde e violeta
	// no escuro: um fio frio respirando nas juntas, e a onda que corre por ele quando se mostra
	float fio = (UV.y * casca * 0.55 * smoothstep(0.25, 0.85, vao + UV.y * 0.5 + quina * 0.3) + mem * (0.30 + 0.7 * potz(1.0 - nvl, 1.5))) * juntas * (1.0 - e1 * 0.8); fio *= 0.70 + 0.30 * sin(tempo * 1.35 - andar * 7.0); em += vec3(0.010, 0.105, 0.200) * fio * 0.70 * so;
	if (onda > -0.5) { float o = exp(-potz((andar - onda) * 7.0, 2.0)); em += ciano(o * (veio * 0.8 + quina * 0.9 + UV.y * 0.8 + mem * 0.6 + 0.05)) * 0.9 * so; }
	em += vec3(0.20, 0.45, 0.62) * raiva * potz(1.0 - nvl, 3.0) * 0.10;
	// veneno: vidro do ferrão aceso por dentro
	float cor_v = smoothstep(0.0, 0.35, UV.x) * (1.0 - 0.75 * smoothstep(0.55, 0.95, UV.x)) + 0.9 * smoothstep(0.93, 1.0, UV.x); em += ven * vec3(0.10, 1.0, 0.66) * veneno * veneno * cor_v * (0.12 + 0.75 * potz(nvl, 1.6)) * (0.8 + 0.2 * sin(tempo * 7.0 + p.y * 3.0)) * (1.1 - 0.5 * grao);
	// rachas da luta (sobem com o dano) e o ouro que ele bebe da lanterna, correndo por baixo das placas
	float tri = smoothstep(racha * 0.36, racha * 0.36 - 0.07, ve.a + (1.0 - smoothstep(0.30, 0.62, fn.r + (UV2.y - 0.5) * 0.5)) * 0.5) * step(0.001, racha) * casca * (1.0 - cinza); em += vec3(0.30, 0.95, 1.0) * tri * (0.25 + 1.1 * l) * (0.75 + 0.25 * sin(tempo * 3.0 + p.z)); k *= 1.0 - 0.7 * tri;
	if (gole > -0.5) { float o = exp(-potz((andar - gole) * 9.0, 2.0)) + 0.06; em += vec3(1.0, 0.52, 0.12) * o * (veio * 1.1 + mem * 0.22 * potz(1.0 - nvl, 2.0) + UV.y * vao * 0.8 + vao * 0.35) * 1.3; }
	// morte
	if (morte > -0.5) { float fe = smoothstep(0.09, 0.0, abs(dm - 0.01)); float re = smoothstep(0.30, 0.02, min(ve.a, veia * 0.8 + 0.05)); float antes = smoothstep(-0.30, 0.0, dm) * (1.0 - cinza); em = em * (1.0 - cinza) + ciano(1.6) * (re * antes * 1.6 + fe * (0.35 + re)) + vec3(0.25, 0.85, 0.95) * re * cinza * exp(-max(dm - 0.05, 0.0) * 16.0) * 1.2; k = mix(k, vec3(0.105, 0.108, 0.112) * (0.45 + 0.9 * fn.b) * (0.35 + 0.65 * smoothstep(0.05, 0.4, ve.a)), cinza); ru = mix(ru, 0.95, cinza); em += ciano(2.2) * smoothstep(0.0, 0.05, cai) * smoothstep(0.24, 0.0, mix(fn.a * 0.55 + fn.b * 0.45, ve.a, 0.35) - cai * 1.05); }
	// verniz: o lugar refletido, quase nada no escuro
	float ver = (1.0 - bacio) * (1.0 - cinza) * (1.0 - mem * 0.6); vec3 rw = (INV_VIEW_MATRIX * vec4(reflect(-nrm(VIEW), NORMAL), 0.0)).xyz; float fr = 0.045 + 0.65 * potz(1.0 - nv, 5.0); vec3 re_ = textureLod(reflexo, vec2(atan(rw.x, -rw.z) * 0.1591549, acos(clamp(rw.y, -1.0, 1.0)) * 0.3183099), ru * 6.5).rgb * tinta_reflexo; em += re_ * fr * ver * ao * mix(0.16, 1.5, smoothstep(0.0, 0.6, l));
	float mudo = 1.0 - smoothstep(0.0, 0.75, sm_); em *= mudo; k *= mudo; em *= 1.0 - fome * 0.9 * (1.0 - UV.y); em += vec3(0.55, 0.95, 1.0) * pisca * (0.10 + 0.9 * potz(1.0 - nvl, 1.6)) * (1.0 - cinza);
	ALBEDO = k; ROUGHNESS = ru; SPECULAR = mix(0.62, 0.15, max(bacio, cinza)) * mix(0.26, 1.0, l) * mudo; CLEARCOAT = 0.55 * ver * mix(0.10, 1.0, l) * mudo; CLEARCOAT_ROUGHNESS = 0.14; AO = ao * mix(1.0, 0.55 + 0.45 * smoothstep(0.05, 0.4, grao), casca); AO_LIGHT_AFFECT = 0.55; BACKLIGHT = vec3(0.02, 0.10, 0.14) * (mem + fino) * l; EMISSION = em;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
