shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
// Teia orbicular desenhada em conta polar: raios tortos, espiral em cordas retas que cedem no meio, orvalho que cintila com a luz do herói. O cartão vai de -borda a +borda raios.
#include "res://shaders/gruta_comum.gdshaderinc"
uniform float raios = 19.0; uniform float voltas = 15.0; uniform float fio = 0.016; uniform float borda = 1.42; uniform float gota = 1.0; uniform float brilho = 1.0;
instance uniform float semente = 0.0; instance uniform float rasgo = 0.0; instance uniform float acaso_t = 0.5;
varying vec3 wp; varying float raio;
float h1(float n) { return fract(sin(n * 12.9898 + semente * 78.233) * 43758.5453); }
void vertex() {
	raio = length(MODEL_MATRIX[0].xyz); vec2 p = VERTEX.xz * borda; float r = length(p); vec3 v = vec3(p.x, 0.0, p.y); float vivo = max(0.0, 1.0 - r * r * 0.7); wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz; vec3 n = nrm(MODEL_MATRIX[1].xyz); wp += n * vivo * (sin(relogio * 0.9 + semente * 20.0) * 0.05 + 0.10 + 0.02 * sin(relogio * 3.1 + r * 6.0)) * min(raio * 0.35, 4.0) + foge(wp, vivo * 1.1);
	float s = rasgo; if (s > 0.0) { float an = atan(p.y, p.x); float l = h1(floor(an * 1.9 + 9.0)); wp += vec3(0.0, -1.0, 0.0) * s * s * raio * (0.35 + 0.9 * l) * smoothstep(0.0, 0.6, 1.4 - r) + n * sin(an * 3.0 + l * 6.0) * s * raio * 0.40 + (MODEL_MATRIX[0].xyz * p.x + MODEL_MATRIX[2].xyz * p.y) * s * (0.30 * l - 0.05); }
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz; NORMAL = vec3(0.0, 1.0, 0.0);
}
float ang_raio(float k) { return (k + (h1(mod(k, raios) + 3.0) - 0.5) * 0.55) * 6.2831853 / raios; }
float risco(float d, float w, float px) { float l = max(w, px * 0.65); return smoothstep(l * 1.5, l * 0.35, d) * clamp(w / l * 1.25, 0.0, 1.0); }
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * borda; float r = length(p); float px = max(length(fwidth(p)) * 0.72, 1e-5); float w = fio / max(raio, 0.1); float an = atan(p.y, p.x); if (an < 0.0) an += 6.2831853; float k = floor(an / 6.2831853 * raios); float a0 = ang_raio(k - 1.0), a1 = ang_raio(k), a2 = ang_raio(k + 1.0), a3 = ang_raio(k + 2.0); float ka = k - 1.0; if (an >= a2) { a0 = a2; a1 = a3; ka = k + 1.0; } else if (an >= a1) { a0 = a1; a1 = a2; ka = k; } 
	float larg = max(a1 - a0, 0.02); float f = clamp((an - a0) / larg, 0.0, 1.0); float dr = min(an - a0, a1 - an) * r; dr = abs(dr); float qual = f < 0.5 ? ka : ka + 1.0; float hq = h1(mod(qual, raios)); float fim = 1.02 + 0.10 * hq; float ancora = step(0.52, hq) * step(r, borda * 0.99); float ray = risco(dr, w * 0.9, px) * max(step(r, fim), ancora);
	float meio = (a0 + a1) * 0.5; float co = r * cos(clamp(an - meio, -1.0, 1.0)) / max(cos(larg * 0.5), 0.2); co *= 1.0 + (0.020 + 0.030 * h1(ka + 31.0)) * (1.0 - (2.0 * f - 1.0) * (2.0 * f - 1.0)) * (1.0 + 2.0 * larg);
	float esp = 0.80 / voltas; float t = (co - 0.17) / esp + ka / raios; float id = floor(t + 0.5); float dt = abs(t - id) * esp; float ok = step(0.17, co) * step(co, 0.985) * step(0.10, h1(id * 7.0 + ka * 3.1)); float ring = risco(dt, w * 0.62, px) * ok; float cub = smoothstep(0.075, 0.06, r) * risco(abs(fract(r / 0.013) - 0.5) * 0.013, w * 0.5, px); float qd = r * cos(clamp(an - meio, -1.0, 1.0)) / max(cos(larg * 0.5), 0.2); float mold = risco(abs(qd - 1.0 + 0.02 * sin(ka * 3.0)), w * 1.3, px) * step(r, 1.12);
	// orvalho: contas ao longo da espiral
	float arc = f * larg * co * raio; float pass = 0.17; float gi = floor(arc / pass); float hg = h1(gi + id * 17.0 + ka * 5.0); vec2 dg = vec2((fract(arc / pass) - 0.5) * pass, dt * raio); float rg = mix(0.016, 0.046, hg * hg) * gota; float pr = px * raio; float rg2 = max(rg, pr * 0.8); float g = smoothstep(rg2, rg2 * 0.45, length(dg)) * clamp(rg * rg / (rg2 * rg2), 0.0, 1.0) * ok * step(0.34, hg) * step(0.0, gota - 0.01);
	float falha = smoothstep(0.24, 0.34, texture(ruido_t, p * 0.21 + semente).g + 0.10); float fu = 1.0; if (rasgo > 0.0) { float l = h1(ka + 77.0); fu = smoothstep(rasgo * 1.9 * (0.45 + 0.8 * l) - 0.12, rasgo * 1.9 * (0.45 + 0.8 * l), r + 0.15 * texture(ruido_t, p * 0.4).r) * (1.0 - smoothstep(0.55, 1.0, rasgo)); }
	float d = distance(wp, olho); float perto = smoothstep(0.3, 1.4, d); float al = clamp(max(max(ray, ring * 0.9), max(cub, mold)), 0.0, 1.0); float hd = distance(wp, heroi); float lz = 1.0 / (1.0 + hd * hd * 0.012); vec2 ac = acorda(wp); vec3 vd = nrm(wp - olho); float cin = potz(0.5 + 0.5 * sin(hg * 60.0 + dot(vd, vec3(31.0, 47.0, 23.0)) + relogio * (0.7 + hg)), 6.0);
	ALBEDO = vec3(0.70, 0.73, 0.80); ALPHA = clamp((al * 0.80 + g) * falha * perto * fu, 0.0, 1.0); ROUGHNESS = 0.35; SPECULAR = 0.6; EMISSION = (vec3(0.055, 0.075, 0.12) * al + vec3(1.0, 0.74, 0.42) * lz * (al * 0.22 + g * (0.5 + 5.0 * cin)) + vec3(0.35, 0.62, 1.0) * g * (0.10 + 0.8 * cin) * (0.35 + 0.65 * ac.x)) * brilho + OURO * ac.y * al * 1.5;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
void light() { DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * (0.30 + 0.9 * potz(max(dot(-VIEW, LIGHT), 0.0), 4.0)) / PI; }
