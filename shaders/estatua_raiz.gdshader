shader_type spatial;
// pedestal de raiz viva: casca e musgo da mata pelos três lados, seiva que acende e o nome gravado em sinais
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
uniform sampler2D casca_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D casca_r : repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D musgo_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D musgo_r : repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D ruido : repeat_enable, filter_linear_mipmap; uniform sampler2D sinais : repeat_disable, filter_linear_mipmap_anisotropic;
uniform float acende = 0.0; uniform float floresce = 0.0; uniform float relogio = 0.0;
varying vec3 v_p; varying vec3 v_n;
void vertex() { v_p = VERTEX; v_n = NORMAL; }
vec4 tr(sampler2D s, vec3 p, vec3 w) { return texture(s, p.zy) * w.x + texture(s, p.xz) * w.y + texture(s, p.xy) * w.z; }
vec3 inclina(vec4 a, vec4 b, vec4 c, vec3 w, vec3 n, float f) { vec2 x = (a.xy - 0.5) * w.x, y = (b.xy - 0.5) * w.y, z = (c.xy - 0.5) * w.z; return nrm(n + 2.0 * f * vec3(y.x + z.x, x.y + z.y, x.x + y.y)); }
void fragment() {
	vec3 n = nrm(v_n); vec3 w = pow(abs(n), vec3(4.0)); w /= max(w.x + w.y + w.z, 1e-6); vec3 p = v_p * 0.30, q = v_p * 0.42; vec3 cc = tr(casca_c, p, w).rgb; vec4 ra = texture(casca_r, p.zy), rb = texture(casca_r, p.xz), rc = texture(casca_r, p.xy); float alt = ra.b * w.x + rb.b * w.y + rc.b * w.z; vec3 mc = tr(musgo_c, q, w).rgb; vec4 ma = texture(musgo_r, q.zy), mb = texture(musgo_r, q.xz), md = texture(musgo_r, q.xy); float malt = ma.b * w.x + mb.b * w.y + md.b * w.z; vec4 no = texture(ruido, v_p.xz * 0.05 + v_p.y * 0.03);
	float placa = UV2.x; float sin_ = texture(sinais, UV).r * step(0.01, UV.x) * step(UV.x, 0.99) * step(0.02, UV.y) * step(UV.y, 0.98) * placa; float aa = fwidth(sin_) * 0.8 + 0.01; float letra = smoothstep(0.5 - aa, 0.5 + aa, sin_), cava = smoothstep(0.22, 0.5, sin_);
	float wm = smoothstep(-0.12, 0.16, n.y * 0.80 - 0.74 + 0.40 * floresce + (no.r - 0.5) * 0.9 + (malt - 0.5) * 0.3 + (0.5 - alt) * 0.35) * (1.0 - placa); vec3 nm = mix(inclina(ra, rb, rc, w, n, mix(1.25, 0.35, placa)), inclina(ma, mb, md, w, n, 0.9), wm);
	vec3 col = cc * mix(vec3(0.75, 0.66, 0.58), vec3(1.05, 0.95, 0.80), no.g) * 0.95; col = mix(col, cc * vec3(1.35, 0.95, 0.62) + vec3(0.05, 0.022, 0.006), placa * 0.75); col = mix(col, mc * mix(vec3(0.42, 0.56, 0.30), vec3(0.80, 0.76, 0.42), no.b), wm); col *= 1.0 - 0.75 * cava * (1.0 - letra);
	mat3 m = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX); NORMAL = nrm(m * nm); vec2 dg = vec2(dFdx(sin_), dFdy(sin_)) / max(aa, 0.01) * 0.35 * cava; NORMAL = nrm(NORMAL + vec3(-dg.x, dg.y, 0.0)); float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float sulco = smoothstep(0.30, 0.08, alt) * (1.0 - wm) * (1.0 - placa); float corre = smoothstep(0.35, 0.85, texture(ruido, vec2(atan(v_p.x, v_p.z) * 0.8, v_p.y * 0.10 + relogio * 0.012)).r); float sobe = smoothstep(UV2.y - 0.05, UV2.y + 0.30, acende * 1.35); // a seiva desce da estátua para as raízes
	ALBEDO = col; ROUGHNESS = mix(mix(0.80, 0.48, placa), 0.92, wm); SPECULAR = 0.35; AO = COLOR.g * mix(0.4, 1.0, smoothstep(0.02, 0.6, mix(alt, malt, wm))) ; AO_LIGHT_AFFECT = 0.45; BACKLIGHT = mc * wm * 0.35;
	EMISSION = vec3(1.0, 0.44, 0.07) * sulco * (0.15 + corre) * acende * smoothstep(0.35, 1.0, UV2.y + 0.25) * 0.75 + mix(vec3(1.0, 0.36, 0.04), vec3(1.0, 0.72, 0.28), letra) * (letra * 1.7 + 0.10 * cava) * (0.03 + 0.97 * smoothstep(0.35, 0.85, acende)) * (0.90 + 0.10 * sin(relogio * 1.5 - UV.x * 5.0)) + col * vec3(0.05, 0.07, 0.08) * 0.6;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
