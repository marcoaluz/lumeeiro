shader_type spatial;
render_mode cull_disabled;
// Pétala do girassol-lampião: a curvatura inteira é calculada aqui (mesma conta de mata_petala). CUSTOM0 = ângulo e dobra (murcha, aberta); CUSTOM1 = azimute, ordem, concavidade; CUSTOM2 = base, babado, acaso.
#include "res://shaders/campo_comum.gdshaderinc"
uniform sampler2D petala_t : repeat_disable, filter_linear_mipmap_anisotropic;
uniform float abertura = 0.0; uniform float vida = 1.0; uniform float fase = 0.0;
uniform vec3 cor_base : source_color = vec3(0.86, 0.34, 0.03); uniform vec3 cor_ponta : source_color = vec3(1.0, 0.74, 0.10); uniform vec3 cor_veia : source_color = vec3(1.0, 0.55, 0.12);
varying vec3 wp; varying float ab; varying float sv; varying float cai; varying vec4 cc;
vec3 forma(vec2 p, vec4 k0, vec4 k1, vec4 k2, float L, float a, float t) {
	float s = clamp(p.y / max(L, 0.01), 0.0, 1.0); float murcho = 1.0 - a; float ph = mix(k0.x, k0.z, a), kp = mix(k0.y, k0.w, a); kp += 0.10 * sin(t * 0.8 + k2.w * 6.28) * (0.3 + 0.7 * a) + (1.0 - vida) * a * 0.9 * -sin(t * 7.0 + k2.w * 20.0) * 0.12 - (1.0 - vida) * a * 0.45; if (abs(kp) < 0.02) kp = 0.02;
	float an = ph + kp * s; vec2 c = vec2(sin(an) - sin(ph), cos(ph) - cos(an)) / kp * L; vec2 nn = vec2(-sin(an), cos(an)); float cup = mix(k1.z, k1.w, a) * 0.42; float larg = p.x * mix(0.62, 1.0, a); float be = cup * larg; float x = abs(cup) < 0.01 ? larg : sin(be) / cup; float y = abs(cup) < 0.01 ? 0.0 : (1.0 - cos(be)) / cup;
	float bo = s * s * abs(p.x) / 3.0; y += k2.z * bo * sin(p.y * 2.3 + sign(p.x) * 1.3 + k2.w * 9.0) * 0.6; y += murcho * (sin(p.y * 5.0 + p.x * 9.0 + k2.w * 30.0) * 0.10 + sin(p.x * 16.0 + p.y * 1.5) * 0.09) * smoothstep(0.0, 0.2, s);
	vec3 v = vec3(k2.x + c.x + nn.x * y, k2.y + c.y + nn.y * y, x); float q = k1.x; return vec3(v.x * cos(q) - v.z * sin(q), v.y, v.x * sin(q) + v.z * cos(q));
}
void vertex() {
	float o = CUSTOM1.y * 0.62; ab = smoothstep(o, o + 0.38, abertura); float L = UV2.x; float t = relogio + fase; vec2 p = vec2(VERTEX.x, VERTEX.z); vec3 v = forma(p, CUSTOM0, CUSTOM1, CUSTOM2, L, ab, t), dx = forma(p + vec2(0.03, 0.0), CUSTOM0, CUSTOM1, CUSTOM2, L, ab, t), dy = forma(p + vec2(0.0, 0.03), CUSTOM0, CUSTOM1, CUSTOM2, L, ab, t);
	NORMAL = seguro(cross(dx - v, dy - v), vec3(0.0, 1.0, 0.0)); cai = smoothstep(0.0, 0.16, (1.0 - vida) * 0.62 - CUSTOM2.w * 0.95 - 0.02) * step(0.5, abertura); float g = cai * cai; v.y = mix(v.y, 0.4 + v.y * 0.06, g); v.xz *= 1.0 + 0.5 * g; v.x += sin(g * 7.0 + CUSTOM2.w * 9.0) * g * 1.2; sv = VERTEX.z / L; cc = COLOR; VERTEX = v; wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz; vec3 d = foge(wp, sv * 0.8); VERTEX += d; wp += d;
}
void fragment() {
	if (IN_SHADOW_PASS) { if (rend(FRAGCOORD.xy) < 0.35 * ab) discard; } else if (vaza(wp, FRAGCOORD.xy)) discard;
	vec2 ua = clamp(UV, 0.004, 0.996) * 0.5; vec3 t = texture(petala_t, ua).rgb; float ve = t.r; float ac = ab * (1.0 - cai); float bord = potz(abs(UV.x * 2.0 - 1.0), 3.0); float lod = max(textureQueryLod(petala_t, ua).x, 0.0); float ep = exp2(min(lod, 5.0)) / 2048.0; vec2 inc = vec2(texture(petala_t, ua - vec2(ep, 0.0)).b - texture(petala_t, ua + vec2(ep, 0.0)).b, texture(petala_t, ua - vec2(0.0, ep)).b - texture(petala_t, ua + vec2(0.0, ep)).b) * 2.6;
	vec3 c = mix(cor_base, cor_ponta, smoothstep(0.05, 0.75, sv + (cc.b - 0.5) * 0.25)); c *= mix(0.80, 1.12, t.b); c = mix(c, cor_veia * 0.8, ve * 0.35); vec3 seca = mix(vec3(0.125, 0.085, 0.050), vec3(0.245, 0.170, 0.085), t.b) * mix(0.7, 1.2, cc.b); seca = mix(seca, vec3(0.06, 0.035, 0.02), ve * 0.5 + bord * 0.4); c = mix(seca, c, ac);
	float frente = smoothstep(0.0, 0.18, abertura * 1.35 - sv * 0.75 - cc.b * 0.12 - 0.18); float falha = 1.0 - (1.0 - vida) * (0.45 + 0.55 * step(0.35, fract(sin(floor(relogio * 9.0) + cc.b * 40.0) * 437.0))); float ar = 0.80 + 0.20 * sin(relogio * 1.6 - sv * 5.0 + fase); float cv = frente * ac * falha * ar; float crista = exp(-quad((sv - (abertura * 1.8 - 0.3)) / 0.09)) * step(0.02, abertura) * (1.0 - smoothstep(0.92, 1.0, abertura));
	float corre = potz(0.5 + 0.5 * sin(sv * 9.0 - relogio * 2.6 + cc.b * 3.0), 6.0); EMISSION = cor_veia * ve * (0.55 + 1.3 * corre) * cv + vec3(1.0, 0.36, 0.04) * potz(max(1.0 - sv, 0.0), 1.8) * cv * 0.85 + c * (0.42 + 0.35 * bord + 0.35 * corre) * cv + vec3(1.0, 0.72, 0.28) * crista * (0.3 + ve) * 4.0;
	vec3 N = FRONT_FACING ? NORMAL : -NORMAL; NORMAL = relevo(N, VERTEX, UV, clamp(inc * 0.5 + 0.5, 0.0, 1.0), FRONT_FACING ? 1.0 : -1.0); ALBEDO = c * mix(0.5, 1.0, cc.r); ROUGHNESS = mix(0.85, 0.45, ac); SPECULAR = 0.35; BACKLIGHT = vec3(0.80, 0.62, 0.28) * mix(0.35, 0.8, ac) * (1.0 - ve * 0.4); AO = cc.r; AO_LIGHT_AFFECT = 0.2;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
#include "res://shaders/campo_luz.gdshaderinc"
