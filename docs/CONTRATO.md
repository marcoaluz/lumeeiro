# Lumeeiro: contrato entre as partes
**O jogo:** aventura de ação em terceira pessoa, no ar, na escala de um inseto. Você é **Lumeeiro**, um besouro-cavaleiro: o último vaga-lume da mata. Veio a Noite Comprida e as cinco flores-lampião murcharam. Ele voa rasante entre raízes e cogumelos do tamanho de prédios, reacende cada flor, defende-a de ondas de inimigos, enfrenta chefes, e foge do **Urutau**, a ave-fantasma da mata brasileira, que caça pela luz. A luz do herói é a arma, a vida e o perigo: aceso, ele luta e é visto; apagado, ele some e o breu aperta. No fim, amanhece.
**Estilo de jogo:** voo em alta velocidade + combate com ondas e chefes + aventura em terceira pessoa + suspense. NÃO é quebra-cabeça. **Sem água** (nem poças, orvalho, chuva ou rio).
**A promessa:** gráfico de altíssima resolução no PC (Forward+, 4K). Referência de espírito: fotografia macro noturna premiada da Mata Atlântica, com um cavaleiro de carapaça iridescente no meio. Naturalista e rico, com luz pintada; nada de low-poly, plástico, desenho animado ou neon. Quase tudo é escuro e verde-azulado; a cor quente (âmbar do herói, das flores) é rara e por isso vale ouro.
**Lugar:** Mata Atlântica à noite: jequitibás, samambaias, musgo, cogumelos bioluminescentes, orquídeas, cipós, folhas caídas, líquen.

## Escala e mapa (`scripts/mapa.gd`, fonte da verdade; não editar)
1 unidade = 1 altura do herói. Mundo = círculo de raio 250; `Mapa.altura(x, z)` é o relevo; `Mapa.obstaculos()` são troncos, raízes em arco (voa-se por baixo), toras ocas (túneis de voo), cogumelos (haste + chapéu elipsoidal) e pedras. A colisão usa exatamente isso: a arte modela POR CIMA dessas formas (desvio visual de até ~0,4 unidade; mais que isso só em folhagem que se atravessa). `Mapa.FLORES`: 5 clareiras de raio 27; `Mapa.INICIO`; `Mapa.ARVORE`: a Árvore-Mãe, tronco de raio 24.
Câmera: 5 unidades atrás do herói, fov 62 a 85 conforme a velocidade; voa a 14 u/s, até 45 em rasante. Tudo é visto de muito perto e também de longe, em movimento.

## Estados (dicionários recebidos a cada quadro em mostrar(estado, dt))
**h (herói):** pos, vel, vel_local (no referencial do corpo), mira (direção), lume 0..1, vida 0..1, aceso, brilho 0..1 (luz atual, já suavizada), investida 0..1 (1 no início da arrancada com o chifre, cai a 0), atirando, nova 0..1 (explosão de luz), rasante 0..1 (voando colado nas superfícies), veloz 0..1, morto 0..1, t. Eventos: tiro, investida, nova, dano, cura, morte, renasce, apaga, acende, melhoria.
**e (inimigo):** id, tipo (mutuca, vespa, bombardeiro, bruxa), pos, vel, dir, vida 0..1, acao (voa, prepara, ataca, atordoado, morre), k 0..1 (andamento da ação), elite, escala, alvo, t. Eventos: dano, morte. Raio de colisão: mutuca 0,45; vespa 0,8; bombardeiro 1,2; bruxa 1,1. O nó já vem posicionado e virado (frente = -Z).
**c (chefe):** tipo, pos (chão sob ele, ou centro do corpo quando voa), dir, vida, fase, acao, k, alvo, olhar (direção do olhar do Urutau), abertura (está vulnerável), pts, vel, t.
- louva (louva-a-deus, altura 9): anda, golpe (k < 0.45 arma o bote, 0.45..0.6 golpeia à frente até 11 unidades, depois recolhe), gira (k < 0.42 abre as patas, 0.42..0.72 varre a volta inteira até 12 unidades e 8 de altura), salto (k), asas (abre as asas para assustar), some, surge, atordoado, morre.
- lacraia (26 gomos em c.pts, raio 1,6; cabeça = pts[0]): corre, enrola, cospe, bote (k < 0.45 ergue e mira, 0.45..0.6 se atira, depois fica cravada e aberta), atordoado, morre.
- urutau (envergadura 46; pousado 24 de altura): tronco (parado, parece um toco, olhos fechados), olha (abre os olhos amarelos enormes; c.olhar gira), voa, mergulha (k), pousa, grita, persegue, atordoado, morre.
**j (mundo):** h, cam (Transform3D), t, ameaca 0..1, prog 0..1 (flores acesas / 5).
Efeitos: `solta(nome, pos, dir, forca)` com tiro, impacto, impacto_casca, investida, nova, morte_mutuca, morte_vespa, morte_bombardeiro, morte_bruxa, dano, cura, poeira, brasa_explode, flor_acende, golpe_chao, melhoria, renasce; `projeteis([{pos, vel, tipo: fagulha|brasa|farpa|gosma, id}], dt)`; `fagulhas([{pos, id}], dt)` (gotas de luz que o herói recolhe).

## Donos (edite só o que é seu; crie arquivos novos à vontade)
Mata: `scripts/mata.gd`. Fotografia: `scripts/clima.gd`. Herói e inimigos: `scripts/heroi_modelo.gd`, `bicho_modelo.gd`, `efeitos.gd`. Chefes: `scripts/chefe_modelo.gd`. Som: `scripts/som.gd`, `ferramentas/gerar_audio.py`, `assets/audio/`. Telas: `scripts/interface.gd`. Diretor: todo o resto (mapa, regra, principal, dados, project.godot, testes/atelie.gd).
Mantenha exatamente as funções dos rascunhos. Shaders próprios com prefixo do seu setor (mata_, clima_, heroi_, chefe_).

## Desempenho (alvo: GTX 1660 a 60 qps em 1080p na qualidade 1; RTX 3070 em 4K na 2)
Até 3 milhões de triângulos na tela, uns 700 objetos desenhados; MultiMesh por setores de ~40 unidades com distância de sumiço; visibility_range; sombras só onde contam. Qualidade: 0 leve, 1 alta, 2 ultra.

## Ateliê (Vulkan por software; 960x540 leva poucos segundos por foto quando a cena é leve)
`TEMPO=400 oficina/ate5.sh <projeto> <saida> 960x540 --cams=inicio,mata,flor,aberta,tora,arvore,cogumelo,heroi,heroi_costas,mutuca,vespa,bombardeiro,bruxa,combate,louva,lacraia,urutau_tronco,urutau_voo --so=criaturas --prog=0.2 --ameaca=0 --sol=0 --qualidade=2 --acao=golpe --k=0.5 --passar=60`
Godot: `godot`; depois de criar class_name rode `--headless --import` (sempre com `timeout`). Script `-s` não carrega autoloads.
GDScript: (1) `if` de uma linha dentro de outro `if` de uma linha seguido de else/elif gruda no de dentro; (2) uma lambda de uma linha engole tudo que vier depois do `;` na mesma linha; (3) erro de script em `_init` de SceneTree deixa o processo preso: use sempre `timeout`.
A máquina tem 2 núcleos divididos entre 7 pessoas: poucas câmeras por vez, em 960x540; 2560x1440 só na foto final.
