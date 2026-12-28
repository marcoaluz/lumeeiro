shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "chefe_mariposa_forma.gdshaderinc"
// Pó de luz. modo 1 (morte): cada grão mora num ponto da asa e se solta quando a borda chega nele; INSTANCE_CUSTOM = (x, z, hora de soltar 0..1, sorteio + 2 se for a asa de trás, sinal = lado).
// modo 0 (soltura contínua): a transformação traz o ponto e a velocidade de onde caiu; INSTANCE_CUSTOM = (hora em que nasceu, vida, tamanho, sorteio).
uniform float modo = 0.0; uniform float desfaz = 0.0; uniform float cena = 0.0; uniform float ritmo = 6.0; uniform vec3 vento = vec3(0.6, 2.4, 0.5); uniform vec3 quente : source_color = vec3(1.0, 0.66, 0.30); uniform vec3 frio : source_color = vec3(0.72, 0.82, 1.0); uniform mat4 corpo = mat4(1.0);
varying float v_b; varying vec2 v_q; varying float v_c;
void vertex() {
	vec4 c = INSTANCE_CUSTOM; vec3 w; float b; float tam; float s;
	if (modo > 0.5) { float lado = sign(c.w); float q = abs(c.w) - 1.0; float tr = step(2.0, q); s = q - tr * 2.0; vec3 p = asa_em(c.xy, tr); p.x *= lado; vec3 w0 = (corpo * vec4(p, 1.0)).xyz; float t = max(cena - c.z, 0.0) * ritmo; vec3 g = vec3(sin(t * 0.9 + s * 40.0), sin(t * 0.7 + s * 71.0) * 0.6, cos(t * 0.8 + s * 23.0)); w = w0 + vento * t * (0.45 + 0.9 * fract(s * 7.0)) + g * (0.25 + 0.55 * t) * min(t, 1.6) * 0.8 + nrm(w0 - (corpo * vec4(0.0, 0.0, 0.0, 1.0)).xyz) * (1.0 - exp(-t * 0.8)) * 1.6; b = smoothstep(0.0, 0.25, t) * exp(-t * 0.30) * 1.4; tam = 0.11 + 0.17 * fract(s * 13.0); if (t <= 0.0) b = 0.0; }
	else { float t = relogio - c.x; s = c.w; vec3 v = MODEL_MATRIX[0].xyz; vec3 o = MODEL_MATRIX[3].xyz; float d = (1.0 - exp(-t * 1.3)) / 1.3; w = o + v * d + vec3(sin(t * 1.3 + s * 40.0) * 0.35, -0.55, cos(t * 1.1 + s * 30.0) * 0.35) * t; float u = clamp(t / max(c.y, 0.01), 0.0, 1.0); b = (t < 0.0 || t > c.y) ? 0.0 : smoothstep(0.0, 0.12, u) * (1.0 - u) * 0.8; tam = c.z; }
	float cin = 0.35 + 0.65 * potz(0.5 + 0.5 * sin(relogio * (5.0 + 9.0 * s) + s * 90.0), 3.0); v_b = b * cin; v_c = fract(s * 31.0); vec4 cs = VIEW_MATRIX * vec4(w, 1.0); float dist = length(cs.xyz); tam = max(tam, dist * 0.0032); v_b *= smoothstep(0.7, 2.5, dist); v_q = VERTEX.xy * 2.0; POSITION = v_b <= 0.0 ? vec4(2.0, 2.0, 2.0, 1.0) : PROJECTION_MATRIX * (cs + vec4(VERTEX.xy * tam * 2.0, 0.0, 0.0));
}
void fragment() { float r = length(v_q); float n = exp(-r * r * 22.0), ha = max(1.0 - r, 0.0); vec3 c = mix(frio, quente, smoothstep(0.35, 0.65, v_c)); ALBEDO = clamp((mix(c, vec3(1.0), n * 0.7) * n * 3.2 + c * ha * ha * ha * 0.4) * v_b, vec3(0.0), vec3(60.0)); ALPHA = 1.0; } // LIMPA: soma sempre positiva e limitada
