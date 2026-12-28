shader_type spatial;
// Sementes de dente-de-leão soltas no vento: cruzam a vista de vez em quando, acesas pelo sol. Três cartões cruzados; o desenho sai todo da conta.
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
uniform float t = 0.0; uniform vec3 caixa = vec3(90.0, 46.0, 90.0); uniform vec3 luz_dir = vec3(0.36, 0.44, -0.82); uniform vec3 luz_cor : source_color = vec3(1.0, 0.85, 0.6); uniform vec3 fundo_cor : source_color = vec3(0.5, 0.6, 0.7); uniform float luz_e = 1.0;
varying float alfa; varying vec3 cor; varying float px;
void vertex() {
	vec4 s = INSTANCE_CUSTOM; vec3 cam = CAMERA_POSITION_WORLD; float a = t * (0.35 + s.x * 0.3) + s.y * 40.0; vec3 b = s.xyz * caixa + vec3(t * (1.5 + s.w) + sin(a) * 1.6, sin(a * 0.7) * 2.6 + t * 0.12 * (s.x - 0.4), t * (0.6 + s.z * 0.5) + cos(a * 0.8) * 1.6); vec3 r = mod(b - cam + caixa * 0.5, caixa) - caixa * 0.5; float d = length(r); vec3 p = cam + r;
	vec2 e = VERTEX.xy * 1.0; float tam = 0.75 + 0.5 * s.w; float in_ = sin(a * 1.3) * 0.35; vec4 v = VIEW_MATRIX * vec4(p, 1.0); vec2 q = mat2(vec2(cos(in_), sin(in_)), vec2(-sin(in_), cos(in_))) * e; v.xy += q * tam; px = d / max(VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1][1]) * 0.5 * tam, 1.0);
	alfa = smoothstep(0.5, 0.40, max(max(abs(r.x), abs(r.z)) / caixa.x, abs(r.y) / caixa.y)) * smoothstep(1.6, 3.4, d); float ms = max(dot(r / max(d, 0.01), luz_dir), 0.0); cor = luz_cor * luz_e * (0.34 + 1.9 * ms * ms * ms) + fundo_cor * 0.35; POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0; p.y = -p.y; float w = max(0.010, px * 0.9); float ca = 0.010 / w; float haste = smoothstep(w, w * 0.3, abs(p.x)) * step(-0.62, p.y) * step(p.y, 0.18) * ca; float sem = smoothstep(1.0, 0.6, length(vec2(p.x / 0.045, (p.y + 0.72) / 0.13)));
	vec2 c = p - vec2(0.0, 0.16); float r = length(c); float an = atan(c.x, c.y); float leque = smoothstep(1.32, 1.18, abs(an)); float n = 15.0; float k = an * n / 2.6; float dl = abs(fract(k) - 0.5); dl = (0.5 - dl) * 2.6 / n * r; float co = 0.72 + 0.08 * fract(sin(floor(k) * 12.9) * 437.5); float fio = smoothstep(w, w * 0.3, dl) * ca * smoothstep(co, co - 0.06, r) * leque; float pen = 0.07 * smoothstep(0.3, 0.68, r) * smoothstep(0.80, 0.70, r) * leque;
	ALBEDO = mix(cor, cor * vec3(0.30, 0.17, 0.08), sem); ALPHA = clamp(max(max(haste, fio) * 0.95, max(pen, sem)), 0.0, 1.0) * alfa;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
