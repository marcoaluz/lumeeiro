shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// a nova: casca de luz que varre a mata. Onde a casca corta o chão e os troncos nasce uma linha de luz.
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; uniform sampler2D prof : hint_depth_texture, filter_nearest; instance uniform vec4 par = vec4(1.0, 1.0, 0.0, 0.0); // raio, força, semente
instance uniform vec4 cor = vec4(1.0, 0.44, 0.08, 1.0);
varying vec3 v_w;
void vertex() { v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(prof, SCREEN_UV).r, 1.0); vec3 cena = (INV_VIEW_MATRIX * vec4(q.xyz / q.w, 1.0)).xyz; vec3 c = NODE_POSITION_WORLD; float R = par.x, d = length(cena - c); vec3 rd = nrm(v_w - CAMERA_POSITION_WORLD); float lc = length(cena - CAMERA_POSITION_WORLD);
	vec3 dn = (cena - c) / max(d, 0.001); float n = texture(ruido, dn.xz * 0.45 + dn.y * 0.25 + par.z).g; float larg = 0.28 + R * 0.035; float x = (d - R) + (n - 0.5) * larg * 1.1; float frente = exp(-potz(x / (larg * 0.45), 2.0)); float dentro = smoothstep(0.0, -R * 0.75, x) ; dentro = (1.0 - dentro) * step(x, 0.0); 
	vec3 oc = CAMERA_POSITION_WORLD - c; float b = dot(oc, rd), k = dot(oc, oc) - R * R, h = b * b - k; float casca = 0.0; if (h > 0.0) { h = sqrt(h); float p = length(oc + rd * -b) / R; float t1 = -b + h, t0 = -b - h; float vis = step(0.0, t1) * step(t1, lc) + step(0.0, t0) * step(t0, lc); casca = potz(clamp(p, 0.0, 1.0), 14.0) * smoothstep(1.0, 0.965, p) * 0.60 * vis + 0.02 * vis; }
	vec3 co = mix(cor.rgb, vec3(1.0, 0.72, 0.32), frente * 0.5); ALBEDO = (co * frente * 1.5 + cor.rgb * dentro * 0.045 * (0.5 + n) + cor.rgb * casca * (0.6 + 0.8 * n)) * par.y;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
