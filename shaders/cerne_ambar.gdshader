shader_type spatial;
// Bolha de âmbar: dá para ver lá dentro. O raio refratado caminha pela pedra e encontra o que ficou preso (bicho, folha, semente ou só bolhas de ar).
// COR r = altura, b = casca de madeira embaixo. custom: x acaso, y o que há dentro (0..1).
#include "res://shaders/cerne_comum.gdshaderinc"
uniform sampler2D lenho_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 wp; varying vec3 lp; varying vec3 lo; varying vec4 cu; varying float tam;
void vertex() { cu = INSTANCE_CUSTOM; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; tam = max(length(MODEL_MATRIX[1].xyz), 1e-3); lp = VERTEX; lo = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; }
float elip(vec3 p, vec3 r) { return (length(p / r) - 1.0) * min(r.x, min(r.y, r.z)); }
float perna(vec3 p, vec3 a, vec3 b, float r) { vec3 pa = p - a, ba = b - a; return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0)) - r; }
mat3 giro(vec3 a) { vec3 s = sin(a), c = cos(a); return mat3(vec3(c.y * c.z, c.y * s.z, -s.y), vec3(s.x * s.y * c.z - c.x * s.z, s.x * s.y * s.z + c.x * c.z, s.x * c.y), vec3(c.x * s.y * c.z + s.x * s.z, c.x * s.y * s.z - s.x * c.z, c.x * c.y)); }
float bicho(vec3 p) {
	vec3 q = vec3(abs(p.x), p.yz); float d = elip(p - vec3(0.0, 0.02, -0.36), vec3(0.09, 0.08, 0.08)); d = min(d, elip(p - vec3(0.0, 0.03, -0.17), vec3(0.11, 0.10, 0.13))); d = min(d, elip(p - vec3(0.0, 0.0, 0.14), vec3(0.13, 0.12, 0.23)));
	for (int i = 0; i < 3; i++) { float z = float(i) - 1.0; vec3 a = vec3(0.07, -0.02, -0.17 + z * 0.07), b = vec3(0.30, 0.10, -0.17 + z * 0.22), c = vec3(0.44, -0.20, -0.17 + z * 0.34); d = min(d, min(perna(q, a, b, 0.014), perna(q, b, c, 0.010))); }
	d = min(d, perna(q, vec3(0.03, 0.06, -0.42), vec3(0.16, 0.20, -0.66), 0.008)); return min(d, elip(vec3(q.x - 0.20, p.y - 0.12 - q.x * 0.25, p.z - 0.16), vec3(0.11, 0.012, 0.30)));
}
float folha(vec3 p) { p.y -= 0.9 * p.x * p.x - 0.35 * p.z * p.z; float w = 0.22 * sqrt(max(0.0, 1.0 - potz(p.x / 0.46, 2.0))) * (1.0 - 0.45 * p.x); return max(max(abs(p.y) - 0.012, abs(p.z) - w), abs(p.x) - 0.46); }
float semente(vec3 p) { float a = atan(p.z, p.x); return min(elip(p + vec3(0.0, 0.16, 0.0), vec3(0.12, 0.20, 0.12) * (1.0 + 0.06 * cos(a * 8.0))), min(perna(p, vec3(0.0, 0.0, 0.0), vec3(0.03, 0.34, 0.02), 0.012), max(abs(length(p - vec3(0.03, 0.34, 0.02)) - 0.20) - 0.010, 0.16 - p.y + 0.10 * abs(sin(a * 9.0))))); }
float dentro(vec3 p, float k) { return k < 1.0 ? bicho(p) : (k < 2.0 ? folha(p) : (k < 3.0 ? semente(p) : (k < 4.0 ? bicho(p * 1.5) / 1.5 : 1.0))); }
void fragment() {
	vec4 cv = clamp(COLOR, 0.0, 1.0); vec4 g = texture(ruido_t, lp.xz * 0.9 + lp.y * 0.5 + cu.x * 3.0); vec3 V = VIEW; vec3 N = nrm(NORMAL + (g.rgb - 0.5) * 0.16); float nv = clamp(dot(N, V), 0.0, 1.0); float fres = potz(1.0 - nv, 4.0); vec2 a = acorda(wp); float lume = lume_perto(wp); vec2 sv = seiva_em(wp); float hd = distance(wp, heroi);
	vec3 no = nrm(lp); vec3 rd = nrm(lp - lo); vec3 rf = refract(rd, nrm(no + (g.rgb - 0.5) * 0.10), 0.72); if (dot(rf, rf) < 0.01) rf = rd; float corda = max(0.12, -2.0 * dot(rf, lp)); float esp = min(corda, 2.0);
	mat3 M = giro(cu.xzw * vec3(2.6, 6.2, 1.6) - vec3(1.3, 0.0, 0.8)); float k = floor(cu.y * 5.0); float t = 0.05; float hit = -1.0; float perto = 9.0; for (int i = 0; i < 20; i++) { float h = dentro(M * (lp + rf * t) * 1.05, k); perto = min(perto, h); if (h < 0.006) { hit = t; break; } t += max(h * 0.85, 0.014); if (t > esp) break; }
	float te = hit > 0.0 ? hit : esp; vec3 abs_ = exp(-vec3(0.30, 1.05, 3.4) * te * (0.75 + 0.35 * min(tam / 4.0, 1.0)));
	// bolhas, discos de tensão e véus, em duas fundezas
	vec3 p1 = lp + rf * 0.22, p2 = lp + rf * 0.75; float b1 = texture(ruido_t, vec2(p1.x + p1.z * 0.6, p1.y * 0.8) * 0.75 + cu.x).b, b2 = texture(ruido_t, vec2(p2.z - p2.x * 0.5, p2.y * 0.6) * 0.50 + cu.z).r; float veu = smoothstep(0.35, 0.85, b2); float cint = smoothstep(0.52, 0.86, b1) * 0.35 + potz(1.0 - abs(b2 - 0.5) * 2.0, 22.0) * 0.6;
	float bolha = smoothstep(0.70, 0.86, texture(ruido_t, p2.xz * 1.7 + p2.y * 0.9 + cu.z).a) * 0.5;
	vec3 mel = vec3(1.0, 0.56, 0.12); float luz = 0.20 + heroi_e * 1.05 * exp(-max(hd - tam, 0.0) / 5.0) + 0.85 * lume + 0.22 * a.x + 0.95 * sv.x; float alto = smoothstep(-1.0, 1.1, lp.y);
	vec3 em = mel * abs_ * (0.35 + 0.75 * veu + 1.1 * cint + 1.4 * bolha) * luz * (0.55 + 0.7 * (1.0 - nv)) * mix(0.55, 1.2, alto); if (hit > 0.0) em *= 0.05; else em *= mix(1.0, 0.55, smoothstep(0.09, 0.0, perto));
	em += mix(mel, vec3(1.0, 0.86, 0.6), 0.5) * fres * 0.10 * (0.4 + luz) + OURO * a.y * (0.25 + cint) + vec3(1.0, 0.8, 0.45) * sv.y * 1.2;
	vec3 mad = texture(lenho_c, wp.xz / 5.0 + wp.y * 0.1).rgb * 0.45; float wm = smoothstep(0.35, 0.75, cv.b + (g.a - 0.5) * 0.5); float dh = wp.y - altura_chao(wp.xz); wm = max(wm, smoothstep(0.7, 0.0, dh + (g.r - 0.5) * 1.2) * 0.8);
	ALBEDO = mix(vec3(0.040, 0.012, 0.002) * (0.4 + abs_.g), mad, wm); EMISSION = em * (1.0 - wm * 0.9) * (1.0 - 0.75 * breu); NORMAL = N; ROUGHNESS = mix(0.26 + 0.10 * g.g, 0.75, wm); SPECULAR = 0.42; BACKLIGHT = mel * 0.35 * (1.0 - wm); AO = mix(0.4, 1.0, smoothstep(-0.2, 1.6, dh)); AO_LIGHT_AFFECT = 0.3;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
