#[compute]
#version 450
// Guarda da imagem: um pixel com conta inválida (NaN ou infinito) seria espalhado pelo brilho e pelo desfoque até apagar a tela toda.
// Aqui, logo depois da cena e antes desses efeitos, o pixel ruim vira a média dos vizinhos bons.
layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;
layout(rgba16f, set = 0, binding = 0) uniform image2D cor;
layout(set = 0, binding = 1, std430) buffer Conta { uint ruins; uint x; uint y; uint estouro; uint negativo; uint a; uint b; uint c; } conta;
layout(push_constant, std430) uniform P { ivec2 tam; float teto; float conta_sim; } p;
bool ruim(vec4 c) { uvec4 b = floatBitsToUint(c) & uvec4(0x7f800000u); return b.x == 0x7f800000u || b.y == 0x7f800000u || b.z == 0x7f800000u || b.w == 0x7f800000u; } // olha os bits: isnan() pode ser otimizado e sumir
void main() {
	ivec2 q = ivec2(gl_GlobalInvocationID.xy); if (q.x >= p.tam.x || q.y >= p.tam.y) return;
	vec4 c = imageLoad(cor, q);
	if (ruim(c)) {
		if (p.conta_sim > 0.5) { atomicAdd(conta.ruins, 1u); conta.x = uint(q.x); conta.y = uint(q.y); }
		vec4 s = vec4(0.0); float n = 0.0;
		for (int i = -2; i <= 2; i++) for (int j = -2; j <= 2; j++) { ivec2 v = clamp(q + ivec2(i, j), ivec2(0), p.tam - 1); vec4 k = imageLoad(cor, v); if (!ruim(k)) { s += min(k, vec4(p.teto)); n += 1.0; } }
		imageStore(cor, q, n > 0.0 ? s / n : vec4(0.0, 0.0, 0.0, 1.0));
	} else if (max(c.r, max(c.g, c.b)) > p.teto || min(c.r, min(c.g, c.b)) < 0.0) {
		if (p.conta_sim > 0.5) { if (min(c.r, min(c.g, c.b)) < 0.0) atomicAdd(conta.negativo, 1u); else atomicAdd(conta.estouro, 1u); }
		imageStore(cor, q, vec4(clamp(c.rgb, vec3(0.0), vec3(p.teto)), c.a));
	}
}
