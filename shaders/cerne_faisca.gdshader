shader_type spatial;
// Gotas de luz que a seiva solta: sobem em espiral devagar, do chão ao alto. COR rgb = sorteio, custom = acaso.
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "res://shaders/cerne_comum.gdshaderinc"
varying float al; varying vec3 cor; varying vec2 pq;
void vertex() {
	vec4 s = INSTANCE_CUSTOM; vec3 g = COLOR.rgb; float vel = mix(2.2, 7.5, s.x * s.x); float H = 150.0; float y = mod(g.y * H + relogio * vel, H); float r = 6.0 + 126.0 * sqrt(g.x); float an = g.z * TAU + relogio * 0.035 * (s.y - 0.3) + y * 0.010; vec3 p = vec3(cos(an) * r, 0.0, sin(an) * r); p += vec3(sin(relogio * (0.5 + s.z) + s.w * 40.0), 0.0, cos(relogio * (0.4 + s.y) + s.w * 70.0)) * 0.9; p.y = altura_chao(p.xz) + 0.4 + y; vec2 sv = seiva_em(vec3(p.x, p.y * 0.8, p.z)); float d = distance(p, CAMERA_POSITION_WORLD); float tam = mix(0.045, 0.17, s.w * s.w); float px = d * 1.4 / VIEWPORT_SIZE.y * abs(1.0 / PROJECTION_MATRIX[1][1]); float ra = max(tam, px); al = clamp(tam * tam / (ra * ra), 0.0, 1.0) * smoothstep(0.0, 3.0, y) * smoothstep(H, H * 0.7, y) * (0.45 + 0.55 * sin(relogio * (1.0 + s.y * 3.0) + s.z * 60.0)) * smoothstep(1.0, 4.0, d) * exp(-d * 0.005);
	cor = mix(vec3(1.0, 0.55, 0.16), vec3(1.0, 0.86, 0.52), s.z) * (4.0 * sv.x + 8.0 * sv.y) * (1.0 - 0.9 * breu); pq = VERTEX.xy * 2.0; vec4 v = VIEW_MATRIX * vec4(p, 1.0); v.xy += VERTEX.xy * 2.0 * ra * 1.8; if (sv.x + sv.y < 0.004) POSITION = vec4(2.0, 2.0, 2.0, 1.0); else POSITION = PROJECTION_MATRIX * v;
}
void fragment() { float r = length(pq); if (r > 1.0) discard; ALBEDO = cor * (exp(-r * r * 9.0) * 1.6 + 0.18 * (1.0 - r)); ALPHA = max(al, 0.0); ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); /* LIMPA: nada inválido, negativo ou estourado sai daqui */ }
