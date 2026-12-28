shader_type spatial;
// Poeira, esporos, pólen e mosquitinhos: posição toda no vértice, num cubo que se repete em volta da câmera. Lente macro: cada grão vira um disco conforme o foco; com velocidade vira risco.
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "res://shaders/clima_comum.gdshaderinc"
uniform float caixa = 40.0;
uniform float t = 0.0;
uniform vec3 deriva = vec3(0.0);          // vento acumulado
uniform vec3 cam_vel = vec3(0.0);
uniform float obturador = 0.018;
uniform float foco = 6.0;
uniform float lente = 0.010;
uniform vec3 luz_dir = vec3(0.24, 0.55, -0.8);
uniform vec3 luz_cor : source_color = vec3(0.7, 0.85, 1.0);
uniform float luz_e = 1.0;
uniform float copa_vale = 1.0;            // no amanhecer a copa horizontal deixa de mandar
uniform vec3 fundo_cor : source_color = vec3(0.1, 0.2, 0.22);
uniform vec3 heroi = vec3(0.0);
uniform float heroi_e = 0.0;
uniform vec3 quente_cor : source_color = vec3(1.0, 0.6, 0.2);
uniform float grande = 1.0;
uniform float polen = 0.0;                // 0..1: pólen luminoso
uniform float apaga = 0.012;             // quanto a névoa come por unidade
uniform float vida = 1.0;                 // some na ameaça
varying float alfa; varying vec3 cor; varying float mole; varying vec2 pq;
void vertex() {
	vec4 s = INSTANCE_CUSTOM; vec3 sem = COLOR.rgb; float tipo = s.w; float f = s.x; vec3 cam = CAMERA_POSITION_WORLD;
	vec3 b = sem * caixa + deriva * (0.6 + 0.8 * s.y) + vec3(sin(t * (0.21 + f * 0.3) + f * 40.0), sin(t * (0.17 + s.y * 0.2) + f * 70.0) * 0.7, cos(t * (0.19 + s.z * 0.3) + s.y * 50.0)) * (0.7 + s.z);
	bool bicho = tipo > 1.5; bool pol = tipo > 0.5 && !bicho;
	if (bicho) b += vec3(sin(t * (5.0 + f * 4.0)) + sin(t * 2.3 + f * 9.0) * 1.4, sin(t * (6.0 + s.y * 4.0)) * 0.7 + cos(t * 1.7 + f * 20.0), cos(t * (4.6 + s.z * 4.0)) + sin(t * 1.9 + s.y * 31.0) * 1.3) * 0.42;
	vec3 r = mod(b - cam + caixa * 0.5, caixa) - caixa * 0.5; vec3 p = cam + r; float d = length(r); vec3 vd = r / max(d, 0.001);
	float borda = smoothstep(0.5, 0.36, max(max(abs(r.x), abs(r.y)), abs(r.z)) / caixa) * smoothstep(0.7, 2.4, d);
	float tam = bicho ? 0.030 : (pol ? mix(0.026, 0.055, s.y) : mix(0.008, 0.020, s.y * s.y)); tam *= grande; float px = d * 1.25 / VIEWPORT_SIZE.y * abs(1.0 / PROJECTION_MATRIX[1][1]);
	float coc = lente * min(abs(d - foco), 26.0) * min(foco / max(d, 0.5), 3.0) * 0.55; float raio = max(tam, px) + coc; mole = clamp(coc / raio, 0.0, 1.0);
	alfa = borda * clamp(tam * tam / (raio * raio), 0.0, 1.0) * mix(1.0, 0.10, smoothstep(0.70, 0.93, mole));
	float feixe = mix(1.0, copa_luz(p, luz_dir, 1.0), copa_vale); float fase = 0.25 + 2.2 * potz(max(dot(vd, luz_dir), 0.0), 3.0); float brilha = 0.55 + 0.45 * sin(t * (1.0 + f * 5.0) + f * 100.0);
	float dh = distance(p, heroi); vec3 qh = quente_cor * heroi_e / (1.0 + dh * dh * 0.16);
	cor = luz_cor * luz_e * feixe * fase * brilha * 4.0 + fundo_cor * 0.5 + qh * 2.6;
	if (pol) { float pisca = 0.35 + 0.65 * smoothstep(-0.3, 1.0, sin(t * (0.5 + f) + f * 80.0)); cor = cor * 0.5 + mix(quente_cor, vec3(1.0, 0.86, 0.46), s.z * 0.6) * polen * step(f, 0.15 + polen) * 5.5 * pisca; }
	if (bicho) cor *= 1.5;
	if (grande > 1.0) { cor *= 3.6; alfa *= smoothstep(16.0, 34.0, d); }
	cor *= vida * exp(-d * apaga);
	// riscado: do ponto de agora ao de um instante atrás, em relação à câmera
	vec3 vv = (VIEW_MATRIX * vec4(cam_vel, 0.0)).xyz * obturador; vec3 pv = (VIEW_MATRIX * vec4(p, 1.0)).xyz; vec2 a0 = pv.xy / max(-pv.z, 0.05); vec3 pv2 = pv + vv; vec2 a1 = pv2.xy / max(-pv2.z, 0.05); vec2 rz = (a1 - a0) * max(-pv.z, 0.05); float cz = min(length(rz), 2.6); vec2 e = cz > 0.0001 ? normalize(rz) : vec2(1.0, 0.0); vec2 n = vec2(-e.y, e.x);
	vec2 q = VERTEX.xy * 2.0; vec3 o = pv + vec3((e * q.x + n * q.y) * raio + e * sign(q.x) * cz * 0.5, 0.0); alfa *= raio / (raio + cz * 0.42); pq = q; float along = cz / (2.0 * raio); pq.x = q.x * (1.0 + along); mole = mix(mole, 0.0, clamp(along, 0.0, 1.0));
	COLOR.a = along; if (alfa < 0.0006 || pv.z > -0.2) { POSITION = vec4(2.0, 2.0, 2.0, 1.0); } else POSITION = PROJECTION_MATRIX * vec4(o, 1.0);
}
void fragment() {
	vec2 q = pq; q.x = sign(q.x) * max(abs(q.x) - COLOR.a, 0.0); float r = length(q); if (r > 1.0) discard;
	float disco = smoothstep(1.0, 0.86, r) * (0.62 + 0.5 * potz(r, 5.0)); float ponto = exp(-r * r * 3.2) * (1.0 - smoothstep(0.7, 1.0, r)) * 1.6;
	ALBEDO = cor * mix(ponto, disco, smoothstep(0.35, 0.85, mole)); ALPHA = alfa;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
