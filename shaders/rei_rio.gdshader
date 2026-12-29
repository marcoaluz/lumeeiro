shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// a luz das terras correndo até o besouro: cada grão sai da parede do salão, faz uma curva e entra no peito dele. INSTANCE_CUSTOM = (fase, desvio, tamanho, acaso)
uniform vec3 alvo; uniform float forca = 0.0; uniform float relogio = 0.0;
varying vec3 v_cor; varying float v_a;
vec3 lugar(vec3 a, float u, vec4 c) { vec3 m = mix(a, alvo, 0.45) + vec3(0.0, 7.0 + 6.0 * c.y, 0.0); vec3 p = mix(mix(a, m, u), mix(m, alvo, u), u); float g = u * 9.0 + c.w * 6.2832; return p + vec3(cos(g), sin(g * 1.3), sin(g)) * (0.25 + 1.1 * c.y) * (1.0 - u); }
void vertex() {
	vec4 c = INSTANCE_CUSTOM; vec3 a = MODEL_MATRIX[3].xyz; float u = fract(c.x + relogio * (0.22 + 0.10 * c.w)); float e = u * u * (1.6 - 0.6 * u); vec3 p = lugar(a, e, c); vec3 d = lugar(a, min(e + 0.03, 1.0), c) - p; vec3 v = INV_VIEW_MATRIX[3].xyz - p; vec3 y = d / max(length(d), 0.0001); vec3 x = cross(y, v); x /= max(length(x), 0.0001);
	float t = mix(0.14, 0.34, c.z) * (1.0 - 0.6 * u); VERTEX = (VIEW_MATRIX * vec4(p + x * VERTEX.x * t + y * VERTEX.y * t * 7.0, 1.0)).xyz; POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
	v_cor = mix(COLOR.rgb, vec3(1.0, 0.66, 0.24), smoothstep(0.55, 0.95, u)); v_a = forca * smoothstep(0.0, 0.10, u) * smoothstep(1.0, 0.93, u);
}
void fragment() { vec2 q = UV * 2.0 - 1.0; float f = max(1.0 - length(q), 0.0); ALBEDO = clamp(v_cor * f * f * v_a * 1.7, vec3(0.0), vec3(60.0)); } // LIMPA: nada inválido, negativo ou estourado sai daqui
