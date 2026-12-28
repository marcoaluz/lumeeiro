shader_type spatial;
render_mode cull_disabled;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// Pétala das flores-lampião: a curvatura inteira é calculada aqui. CUSTOM0 = ângulo e dobra (murcha, aberta); CUSTOM1 = azimute, ordem, concavidade; CUSTOM2 = base, babado, acaso.
#include "res://shaders/mata_comum.gdshaderinc"
uniform sampler2D petala_t : repeat_disable, filter_linear_mipmap_anisotropic;
uniform float abertura = 0.0; uniform float vida = 1.0; uniform float rede = 0.0; uniform float fase = 0.0;
uniform vec3 cor_base : source_color; uniform vec3 cor_ponta : source_color; uniform vec3 cor_veia : source_color; uniform vec3 cor_dentro : source_color; uniform float pintas = 0.0;
varying vec3 wp; varying float ab; varying float sv; varying float cai; varying vec4 cc;
vec3 forma(vec2 p, vec4 k0, vec4 k1, vec4 k2, float L, float a, float t) {
	float s = clamp(p.y / L, 0.0, 1.0); float murcho = 1.0 - a; float ph = mix(k0.x, k0.z, a), kp = mix(k0.y, k0.w, a); kp += 0.10 * sin(t * 0.8 + k2.w * 6.28) * (0.3 + 0.7 * a) + (1.0 - vida) * a * 0.9 * -sin(t * 7.0 + k2.w * 20.0) * 0.12 - (1.0 - vida) * a * 0.45; if (abs(kp) < 0.02) kp = 0.02;
	float an = ph + kp * s; vec2 c = vec2(sin(an) - sin(ph), cos(ph) - cos(an)) / kp * L; vec2 nn = vec2(-sin(an), cos(an)); float cup = mix(k1.z, k1.w, a) * 0.42; float larg = p.x * mix(0.62, 1.0, a); float be = cup * larg; float x = abs(cup) < 0.01 ? larg : sin(be) / cup; float y = abs(cup) < 0.01 ? 0.0 : (1.0 - cos(be)) / cup;
	float bo = s * s * abs(p.x) / 3.0; y += k2.z * bo * sin(p.y * 2.3 + sign(p.x) * 1.3 + k2.w * 9.0) * 0.6; y += murcho * (sin(p.y * 5.0 + p.x * 9.0 + k2.w * 30.0) * 0.10 + sin(p.x * 16.0 + p.y * 1.5) * 0.09) * smoothstep(0.0, 0.2, s);
	vec3 v = vec3(k2.x + c.x + nn.x * y, k2.y + c.y + nn.y * y, x); float q = k1.x; return vec3(v.x * cos(q) - v.z * sin(q), v.y, v.x * sin(q) + v.z * cos(q));
}
void vertex() {
	float o = CUSTOM1.y * 0.62; ab = smoothstep(o, o + 0.38, abertura); float L = UV2.x; float t = relogio + fase; vec2 p = vec2(VERTEX.x, VERTEX.z); vec3 v = forma(p, CUSTOM0, CUSTOM1, CUSTOM2, L, ab, t), dx = forma(p + vec2(0.03, 0.0), CUSTOM0, CUSTOM1, CUSTOM2, L, ab, t), dy = forma(p + vec2(0.0, 0.03), CUSTOM0, CUSTOM1, CUSTOM2, L, ab, t);
	NORMAL = seguro(cross(dx - v, dy - v), vec3(0.0, 1.0, 0.0)); cai = smoothstep(0.0, 0.16, (1.0 - vida) * 0.62 - CUSTOM2.w * 0.95 - 0.02) * step(0.5, abertura); float g = cai * cai; v.y = mix(v.y, 0.4 + v.y * 0.06, g); v.xz *= 1.0 + 0.5 * g; v.x += sin(g * 7.0 + CUSTOM2.w * 9.0) * g * 1.2; sv = VERTEX.z / L; cc = COLOR; VERTEX = v; wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz; vec3 d = foge(wp, sv * 0.8); VERTEX += d; wp += d;
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec3 t = texture(petala_t, UV).rgb; float ve = mix(t.r, t.g, rede); float h = cc.g; float ac = ab * (1.0 - cai); float bord = potz(abs(UV.x * 2.0 - 1.0), 3.0); vec3 c = mix(cor_base, cor_ponta, clamp(smoothstep(0.05, 0.95, sv) * 0.8 + bord * 0.3 + (cc.b - 0.5) * 0.25, 0.0, 1.0)); c = mix(c, cor_dentro, h * 0.75); c *= mix(0.72, 1.12, t.b);
	float pin = smoothstep(0.62, 0.70, texture(ruido_t, UV * vec2(1.6, 1.3) + cc.b).a) * smoothstep(0.75, 0.25, sv) * pintas; c = mix(c, cor_veia * 0.35, pin * 0.85); c = mix(c, cor_veia * 0.75, ve * 0.45); vec3 seca = vec3(0.115, 0.105, 0.098) * mix(0.55, 1.35, t.b) * mix(0.7, 1.2, cc.b); seca = mix(seca, vec3(0.05, 0.036, 0.03), ve * 0.55 + bord * 0.4); c = mix(seca, c, ac);
	float frente = smoothstep(0.0, 0.18, abertura * 1.35 - sv * 0.75 - cc.b * 0.12 - 0.18); float falha = 1.0 - (1.0 - vida) * (0.45 + 0.55 * step(0.35, fract(sin(floor(relogio * 9.0) + cc.b * 40.0) * 437.0))); float ar = 0.82 + 0.18 * sin(relogio * 1.6 - sv * 4.0 + fase);
	float cor_viva = frente * ac * falha * ar; EMISSION = cor_veia * ve * (1.0 - 0.45 * sv) * cor_viva * 1.25 + mix(cor_dentro, cor_base, 0.4) * potz(max(1.0 - sv, 0.0), 2.2) * cor_viva * 1.1 + c * 0.16 * cor_viva * (1.0 - pin) + cor_veia * exp(-quad((sv - (abertura * 1.8 - 0.3)) / 0.09)) * step(0.02, abertura) * (0.3 + ve) * 1.8;
	vec3 N = FRONT_FACING ? NORMAL : -NORMAL; vec2 dh = vec2(dFdx(t.b * 0.5 - ve * 0.6), dFdy(t.b * 0.5 - ve * 0.6)); vec3 X = dFdx(VERTEX), Y = dFdy(VERTEX); float j = dot(X, cross(Y, N)); N = abs(j) > 1e-12 ? seguro(N - clamp((cross(Y, N) * dh.x + cross(N, X) * dh.y) / j * 0.09, -mix(0.35, 1.2, ac), mix(0.35, 1.2, ac)), N) : N; NORMAL = N; ALBEDO = c * mix(0.5, 1.0, cc.r); ROUGHNESS = mix(0.85, 0.42, ac); SPECULAR = 0.4; BACKLIGHT = c * mix(0.25, 0.95, ac) * (1.0 - ve * 0.5); AO = cc.r; AO_LIGHT_AFFECT = 0.2;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
