// Partes comuns dos shaders da mata: a onda que acorda, relevo sem tangentes, vento.
uniform vec4 flores[5];            // xyz da flor acesa, w = raio que a luz já alcançou
uniform float forca[5];            // quanto cada flor está viva
uniform vec3 heroi = vec3(0.0, -99.0, 0.0);
uniform vec3 olho = vec3(0.0);     // câmera do jogo (nas sombras CAMERA é a da luz)
uniform float relogio = 0.0;
uniform sampler2D ruido_t : repeat_enable, filter_linear_mipmap;
uniform sampler2D altura_t : repeat_disable, filter_linear;

float quad(float x) { return x * x; }
vec3 seguro(vec3 v, vec3 n) { float l = length(v); return l > 1e-9 ? v / l : n; }
float altura_chao(vec2 p) { return textureLod(altura_t, (p * 2.0 + 544.5) / 1088.0, 0.0).r; }
// x = quanto a mata acordou aqui; y = crista da onda de luz passando
vec2 acorda(vec3 p) {
	vec2 r = vec2(0.0);
	for (int i = 0; i < 5; i++) {
		float d = distance(p.xz, flores[i].xz) + (p.y - flores[i].y) * 0.25; float R = flores[i].w;
		r.x = max(r.x, smoothstep(R, R - 16.0, d) * forca[i]);
		r.y = max(r.y, exp(-quad((d - R + 4.0) / 3.0)) * smoothstep(1.0, 8.0, R) * smoothstep(82.0, 55.0, R) * forca[i]);
	}
	return r;
}
vec3 desbota(vec3 c, float viva) { float l = dot(c, vec3(0.3, 0.55, 0.15)); return mix(mix(vec3(l), c, 0.62) * 0.80, mix(vec3(l), c, 1.14) * 1.08, viva); }
// n.xy = inclinação do mapa (0..1), sem precisar de tangente na malha
vec3 relevo(vec3 N, vec3 P, vec2 uv, vec2 xy, float k) {
	vec2 n = (xy * 2.0 - 1.0) * k; vec3 a = dFdx(P), b = dFdy(P); vec2 da = dFdx(uv), db = dFdy(uv);
	vec3 bp = cross(b, N), ap = cross(N, a); vec3 T = bp * da.x + ap * db.x; vec3 B = bp * da.y + ap * db.y;
	float s = sign(dot(cross(a, b), N)); float m = max(dot(T, T), dot(B, B)); if (m < 1e-24) return N;
	return seguro(N + (T * n.x + B * n.y) * inversesqrt(m) * s, N);
}
vec3 vento(vec3 p, float peso) {
	float a = sin(relogio * 0.9 + p.x * 0.11 + p.z * 0.07) + 0.5 * sin(relogio * 2.3 + p.x * 0.31 - p.z * 0.23);
	float b = sin(relogio * 3.7 + p.x * 1.7 + p.y * 1.3) * 0.25; return vec3(a * 0.55 + b, b * 0.4, a * 0.35 - b) * peso;
}
vec3 foge(vec3 p, float peso) { vec3 d = p - heroi; float l = length(d); return d / max(l, 0.3) * smoothstep(4.2, 0.6, l) * peso * vec3(1.0, 0.5, 1.0); }

// planta que ficou entre a câmera e o herói some em pontilhado, para nunca tapar quem joga
bool vaza(vec3 p, vec2 px) {
	vec3 ab = heroi - olho; float L = length(ab); float k = smoothstep(2.4, 0.9, distance(p, olho));
	if (L < 16.0) { float t = dot(p - olho, ab) / max(L * L, 0.01); if (t < 0.95) k = max(k, smoothstep(2.3, 1.1, length(p - olho - ab * clamp(t, 0.0, 1.0))) * smoothstep(0.95, 0.80, t) * 0.94); }
	return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < k;
}
// clareira aberta para as cenas (a colônia, a estátua): xy = centro no chão, z = raio, w = força (2 tira também as folhas secas). Fora das cenas w = 0
uniform vec4 clareira = vec4(0.0, 0.0, 1.0, 0.0);
float abre_clareira(vec3 o) { return 1.0 - min(clareira.w, 1.0) * (1.0 - smoothstep(clareira.z * 0.80, clareira.z, distance(o.xz, clareira.xy))); }
