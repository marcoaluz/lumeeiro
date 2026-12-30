extends Node
## Autoload: todo o som de Lumeeiro. Arquivos gerados por ferramentas/gerar_audio.py.
## API do contrato: tocar, musica, intensidade, estado, ouvinte, volumes.
## terra(nome) troca o ambiente, os sons soltos, o eco e os arquivos de cada tema: mata, brejo, campo, gruta, copa, cerne. Pode ser chamada com música tocando.
## Chefe: intensidade(0..1) abre a fúria; no Cerne ela está inteira em 0,5 e a terceira camada entra acima de 0,66. ultima() força a terceira, se um dia precisar.
## Som com variantes aceita o número: "pisco_voz" sorteia, "pisco_voz_3" toca aquela.
## Músicas de cena, por nome, em musica(): queda, resgate, sacrificio, epilogo (uma vez) e escolha (laço). momento() diz em que segundo está, para casar com a cena.
## Extras (opcionais): enxame(inimigos) cuida sozinho dos zumbidos; laco(id, ...) mantém um laço posicional; progresso(0..1) enche a mata de vida.
## Laços posicionais também funcionam por tocar(): chame a cada quadro com a posição; o laço some 0,2 s depois da última chamada.
## O som em 3D exige uma Camera3D ativa na janela raiz (regra do Godot); o ouvido é o transform dado a ouvinte().

const PASTA := "res://assets/audio/"
## tema: camadas (a primeira sempre soa), entrada = segundos de fusão, volta = retoma de onde parou
const TEMAS := {
	"titulo": {"c": ["mus_titulo"], "db": 0.0, "entra": 1.6}, "voo": {"c": ["mus_voo_base", "mus_voo_impulso"], "db": -1.0, "entra": 2.0, "volta": 120000.0 / 44100.0},
	"combate": {"c": ["mus_combate_base", "mus_combate_percussao", "mus_combate_metais"], "db": -3.0, "entra": 1.0}, "chefe": {"c": ["mus_chefe_base", "mus_chefe_furia"], "db": -3.0, "entra": 1.0},
	"espreita": {"c": ["mus_espreita"], "db": 0.0, "entra": 2.0}, "amanhecer": {"c": ["mus_amanhecer"], "db": 1.0, "entra": 1.0, "uma_vez": true}, "fim": {"c": ["mus_fim"], "db": 0.0, "entra": 1.6},
	"chegada": {"c": ["mus_titulo"], "db": 0.0, "entra": 1.6}, "final": {"c": ["mus_final"], "db": 1.0, "entra": 0.5, "uma_vez": true},
	# cenas da história do Breu. "amb": quanto do ambiente fica por baixo. sacrificio estoura em 14,0 s e cala até 17,1 s
	"queda": {"c": ["mus_queda"], "db": 0.0, "entra": 0.8, "uma_vez": true, "amb": 0.3}, "resgate": {"c": ["mus_resgate"], "db": 0.0, "entra": 1.2, "uma_vez": true, "amb": 0.6}, "escolha": {"c": ["mus_escolha"], "db": 0.0, "entra": 1.5, "amb": 0.25},
	"vigia": {"c": ["mus_vigia"], "db": -1.0, "entra": 0.3, "uma_vez": true, "amb": 0.4}, "rei_memoria": {"c": ["mus_rei_memoria"], "db": 0.0, "entra": 0.6, "uma_vez": true, "amb": 0.15}, "rei": {"c": ["mus_rei"], "db": 0.0, "entra": 0.3, "uma_vez": true, "amb": 0.1},
	# o ambiente de cada terra: a música de quem procura sementes, sem pressa. Quando a flor está perto de pegar, entra "voo"
	"calma": {"c": ["mus_calma"], "db": -1.5, "entra": 4.0},
	"sacrificio": {"c": ["mus_sacrificio"], "db": 0.0, "entra": 0.4, "uma_vez": true, "amb": 0.08}, "epilogo": {"c": ["mus_epilogo"], "db": 1.0, "entra": 0.3, "uma_vez": true, "amb": 0.35}}
## o que muda fora da mata: %s é a terra. "segue": o tema que entra sozinho por cima do fim deste
const TEMAS_TERRA := {"voo": {"c": ["mus_voo_%s_base", "mus_voo_%s_impulso"], "db": -1.0, "entra": 2.0}, "combate": {"c": ["mus_combate_%s_base", "mus_combate_%s_furia"], "db": -3.0, "entra": 1.0},
	"chefe": {"c": ["mus_chefe_%s_base", "mus_chefe_%s_furia"], "db": -3.0, "entra": 1.0}, "chegada": {"c": ["mus_chegada_%s"], "db": 0.0, "entra": 0.8, "uma_vez": true, "segue": "calma"},
	"calma": {"c": ["mus_calma_%s"], "db": -1.5, "entra": 4.0}}
## o que uma terra faz diferente das outras: o Breu tem três camadas
const TEMAS_SO := {"cerne": {"chefe": {"c": ["mus_chefe_%s_base", "mus_chefe_%s_furia", "mus_chefe_%s_ultima"], "db": -3.0, "entra": 1.0}}}
const COMPASSO := {"brejo": [162000.0 / 44100.0, 24.0], "campo": [84000.0 / 44100.0, 48.0], "gruta": [152000.0 / 44100.0, 24.0], "copa": [120000.0 / 44100.0, 32.0], "cerne": [99000.0 / 44100.0, 32.0]}  # do voo: segundos, quantos no laço
## ambiente: arquivo: [papel, volume no começo, volume com a terra acesa]. "ar" quase não liga para a ameaça; "bicho" se cala; "breu" some com a luz
const AMBIENTE := {"mata": {},
	"brejo": {"amb_brejo_ar": ["ar", 0.95, 0.95], "amb_brejo_bolhas": ["ar", 0.75, 1.0], "amb_brejo_insetos": ["bicho", 0.30, 1.0], "amb_brejo_coro": ["bicho", 0.35, 1.15]},
	"campo": {"amb_campo_vento": ["ar", 1.0, 0.9], "amb_campo_cigarras": ["bicho", 0.5, 1.0], "amb_campo_passaros": ["bicho", 0.35, 1.15], "amb_campo_zumbido": ["bicho", 0.45, 1.1]},
	"gruta": {"amb_gruta_ar": ["ar", 1.0, 0.85], "amb_gruta_gotas": ["ar", 1.0, 0.9], "amb_gruta_estalos": ["breu", 1.0, 0.75]},
	"copa": {"amb_copa_vento": ["ar", 1.0, 0.9], "amb_copa_folhas": ["ar", 0.7, 0.9], "amb_copa_trovao": ["ar", 1.0, 0.7]},
	"cerne": {"amb_cerne_ar": ["ar", 1.0, 0.8], "amb_cerne_madeira": ["breu", 1.0, 0.7], "amb_cerne_seiva": ["ar", 0.3, 1.15], "amb_cerne_gotas": ["ar", 0.8, 1.0]}}
## sons soltos: [nome, peso no começo, peso com a terra acesa, perto, longe, altura mínima e máxima (fração), cala com a ameaça]
const PONTOS := {
	"brejo": [["pt_ra", 0.25, 0.4, 8.0, 44.0, -0.15, 0.1, true], ["pt_bolha", 0.4, 0.25, 4.0, 26.0, -0.3, 0.0, false], ["pt_sapo", 0.1, 0.2, 8.0, 40.0, -0.12, 0.2, true], ["pt_grilo", 0.05, 0.1, 6.0, 30.0, -0.1, 0.4, true], ["pt_estalo", 0.2, 0.05, 10.0, 42.0, 0.0, 0.45, false]],
	"campo": [["pt_passaro", 0.25, 0.45, 26.0, 80.0, 0.1, 0.6, true], ["pt_cigarra", 0.3, 0.2, 14.0, 44.0, -0.1, 0.4, true], ["pt_zunido", 0.2, 0.25, 3.0, 14.0, -0.2, 0.4, true], ["pt_folha", 0.25, 0.1, 6.0, 36.0, -0.3, 0.1, false]],
	"gruta": [["pt_gota", 0.5, 0.5, 6.0, 46.0, -0.3, 0.5, false], ["pt_pedra", 0.3, 0.12, 14.0, 60.0, -0.1, 0.7, false], ["pt_cristal", 0.12, 0.38, 8.0, 40.0, -0.2, 0.5, true]],
	"copa": [["pt_rajada", 0.45, 0.4, 6.0, 30.0, -0.2, 0.5, false], ["pt_folha", 0.25, 0.35, 6.0, 36.0, -0.3, 0.3, false], ["pt_estalo", 0.15, 0.1, 10.0, 40.0, -0.3, 0.1, false], ["trovao_longe", 0.15, 0.08, 220.0, 420.0, 0.0, 0.3, false]],
	"cerne": [["pt_resina", 0.35, 0.5, 5.0, 40.0, -0.2, 0.5, false], ["pt_lenho", 0.4, 0.2, 16.0, 70.0, -0.1, 0.7, false], ["pt_estalo", 0.2, 0.15, 10.0, 44.0, -0.1, 0.6, false]]}
## o eco do lugar: [sala, molhado] de perto e de longe
const ECO := {"mata": [[0.55, 0.07], [0.88, 0.34]], "brejo": [[0.5, 0.06], [0.82, 0.30]], "campo": [[0.3, 0.035], [0.6, 0.18]], "gruta": [[0.86, 0.20], [0.97, 0.46]], "copa": [[0.5, 0.05], [0.92, 0.36]], "cerne": [[0.78, 0.14], [0.95, 0.42]]}
## nome: [dB, alcance (unidades em volume cheio), prioridade 0..9, vozes ao mesmo tempo, variação de tom, quantas variantes]
const E := {
	"tiro": [-9.0, 14.0, 1, 3, 0.05, 3], "impacto": [-7.0, 14.0, 2, 3, 0.07, 3], "impacto_casca": [-6.0, 14.0, 2, 3, 0.07, 3], "investida": [-5.0, 16.0, 6, 2, 0.04, 1], "nova": [-2.5, 40.0, 9, 1, 0.0, 1],
	"morte_mutuca": [-4.0, 16.0, 4, 3, 0.09, 1], "morte_vespa": [-4.0, 18.0, 5, 3, 0.07, 1], "morte_bombardeiro": [-5.0, 26.0, 6, 2, 0.05, 1], "morte_bruxa": [-4.0, 26.0, 6, 2, 0.05, 1],
	"vespa_prepara": [-13.0, 18.0, 7, 3, 0.04, 1], "bombardeiro_prepara": [-6.0, 22.0, 7, 2, 0.04, 1], "brasa": [-6.0, 16.0, 4, 3, 0.08, 1], "brasa_explode": [-7.0, 24.0, 6, 3, 0.07, 1], "farpa": [-7.0, 14.0, 3, 3, 0.08, 1], "gosma_bate": [-6.0, 16.0, 4, 3, 0.09, 1],
	"dano": [-6.0, 20.0, 8, 2, 0.04, 1], "cura": [-6.0, 20.0, 6, 1, 0.0, 1], "recolhe": [-10.0, 20.0, 2, 4, 0.0, 1], "apaga": [-5.0, 20.0, 8, 1, 0.0, 1], "acende": [-5.0, 20.0, 8, 1, 0.0, 1], "batimento": [0.0, 20.0, 9, 2, 0.0, 1],
	"flor_acende": [0.0, 60.0, 9, 1, 0.0, 1], "flor_dano": [-4.0, 40.0, 7, 2, 0.05, 1], "melhoria": [-5.0, 30.0, 8, 1, 0.0, 1], "onda_comeca": [-3.0, 60.0, 8, 1, 0.0, 1], "onda_vence": [-3.0, 60.0, 8, 1, 0.0, 1],
	"louva_golpe": [-2.0, 34.0, 8, 2, 0.05, 1], "louva_salto": [-4.0, 34.0, 7, 2, 0.05, 1], "louva_asas": [-3.0, 34.0, 8, 1, 0.03, 1], "lacraia_cospe": [-4.0, 28.0, 7, 2, 0.06, 1], "chefe_cai": [-1.0, 60.0, 9, 1, 0.0, 1],
	"urutau_canto_longe": [-3.0, 400.0, 9, 1, 0.0, 1], "urutau_canto_medio": [1.0, 160.0, 9, 1, 0.0, 1], "urutau_canto_perto": [1.0, 90.0, 9, 1, 0.0, 1], "urutau_asas": [-1.0, 60.0, 8, 2, 0.05, 1], "urutau_mergulha": [0.0, 70.0, 9, 1, 0.03, 1], "urutau_grito": [-4.0, 80.0, 9, 1, 0.02, 1],
	"golpe_chao": [-2.0, 40.0, 8, 2, 0.05, 1], "passo_menu": [-2.0, 20.0, 3, 2, 0.02, 1], "clique": [-3.0, 20.0, 5, 2, 0.0, 1], "foto": [-3.0, 20.0, 5, 1, 0.0, 1], "morre": [-2.0, 30.0, 9, 1, 0.0, 1], "renasce": [-4.0, 30.0, 9, 1, 0.0, 1],
	"pt_grilo": [-13.0, 7.0, 0, 3, 0.05, 3], "pt_estalo": [-10.0, 10.0, 0, 2, 0.14, 3], "pt_folha": [-11.0, 9.0, 0, 3, 0.15, 3], "pt_sapo": [-11.0, 12.0, 0, 2, 0.07, 3],
	# bichos das quatro terras
	"libelula_prepara": [-5.0, 18.0, 7, 2, 0.04, 1], "libelula_ataca": [-7.0, 22.0, 6, 2, 0.05, 1], "barata_jato": [-6.0, 18.0, 6, 2, 0.05, 2], "gafanhoto_pula": [-3.0, 18.0, 5, 3, 0.06, 2], "abelha_prepara": [-13.0, 16.0, 6, 3, 0.05, 1], "aranhinha_pula": [-6.0, 16.0, 5, 3, 0.07, 2], "aleluia_nuvem": [-5.0, 26.0, 6, 2, 0.05, 1],
	"morte_libelula": [-4.0, 18.0, 5, 3, 0.07, 1], "morte_barata": [-2.0, 20.0, 5, 3, 0.07, 1], "morte_gafanhoto": [-2.0, 18.0, 5, 3, 0.08, 1], "morte_abelha": [-5.0, 16.0, 4, 3, 0.09, 1], "morte_aranhinha": [-3.0, 16.0, 4, 3, 0.09, 1], "morte_aleluia": [-4.0, 12.0, 2, 3, 0.10, 3],
	# brejo e Sapo-Boi
	"respingo": [-3.0, 26.0, 6, 2, 0.07, 1], "respingo_leve": [-7.0, 12.0, 2, 3, 0.10, 3], "bolhas": [-6.0, 18.0, 5, 2, 0.08, 2], "sapo_coaxa": [0.0, 80.0, 9, 1, 0.03, 1], "sapo_lingua": [-1.0, 36.0, 8, 2, 0.04, 1], "sapo_salto": [-3.0, 36.0, 8, 1, 0.04, 1], "sapo_cospe": [-4.0, 32.0, 7, 2, 0.05, 1], "sapo_mergulha": [-1.0, 44.0, 8, 1, 0.03, 1],
	# campo e Teiú
	"teiu_bote": [-1.0, 36.0, 8, 2, 0.04, 1], "teiu_rabada": [-2.0, 36.0, 8, 2, 0.05, 1], "teiu_irrompe": [0.0, 46.0, 9, 1, 0.03, 1], "teiu_sopro": [-8.0, 24.0, 5, 1, 0.05, 1], "cauda_solta": [-5.0, 40.0, 8, 1, 0.0, 1],
	# gruta e Tecelã
	"aranha_bote": [0.0, 34.0, 8, 2, 0.04, 1], "aranha_teia": [-2.0, 32.0, 7, 2, 0.05, 1], "aranha_fio": [-6.0, 32.0, 6, 1, 0.03, 1], "aranha_ovos": [-3.0, 34.0, 7, 1, 0.04, 1], "aranha_danca": [-3.0, 46.0, 8, 1, 0.0, 1], "vidro_racha": [-1.0, 50.0, 9, 2, 0.05, 1], "vagalumes_livres": [-1.0, 80.0, 9, 1, 0.0, 1], "teia_rompe": [-3.0, 24.0, 6, 2, 0.06, 1], "teia_gruda": [-5.0, 18.0, 6, 2, 0.06, 2],
	# copa, Mariposa e gavião
	"mariposa_asas": [-3.0, 46.0, 7, 2, 0.05, 2], "mariposa_po": [-6.0, 34.0, 7, 1, 0.04, 1], "mariposa_olhos": [-3.0, 60.0, 9, 1, 0.0, 1], "mariposa_canto": [-2.0, 90.0, 9, 1, 0.0, 1], "mariposa_rasante": [-2.0, 46.0, 8, 1, 0.03, 1], "raio_avisa": [-3.0, 40.0, 8, 2, 0.05, 1], "raio_cai": [0.0, 70.0, 9, 2, 0.06, 1], "trovao_longe": [-6.0, 400.0, 1, 1, 0.08, 1],
	"gaviao_grita": [-5.0, 90.0, 9, 1, 0.02, 1], "gaviao_mergulha": [-1.0, 60.0, 9, 1, 0.03, 1], "sombra_passa": [-4.0, 40.0, 7, 1, 0.04, 1],
	# luzes
	"polen": [-8.0, 20.0, 3, 5, 0.0, 1], "corrente_completa": [-4.0, 30.0, 7, 1, 0.0, 1], "casulo_abre": [-4.0, 24.0, 7, 1, 0.0, 1], "estrela_cai": [-3.0, 60.0, 7, 2, 0.02, 1], "cristal_acende": [-2.0, 60.0, 9, 1, 0.0, 1], "ninfeia_acende": [-2.0, 60.0, 9, 1, 0.0, 1], "girassol_acende": [-1.0, 60.0, 9, 1, 0.0, 1], "flor_da_lua_acende": [-0.5, 60.0, 9, 1, 0.0, 1], "flor_mae_abre": [-1.0, 120.0, 9, 1, 0.0, 1],
	"escudo_quebra": [-2.0, 34.0, 8, 1, 0.03, 1], "escudo_volta": [-7.0, 30.0, 6, 1, 0.0, 1], "companheira_tiro": [-11.0, 14.0, 1, 2, 0.05, 3], "terra_nova": [-2.0, 60.0, 9, 1, 0.0, 1],
	# avisos, respiros e recompensas
	"sapo_enche": [-5.0, 40.0, 8, 1, 0.03, 1], "sapo_mira": [-4.0, 34.0, 8, 1, 0.04, 1], "papo_estoura": [-3.0, 50.0, 9, 1, 0.03, 1], "teiu_sol": [-5.0, 34.0, 6, 1, 0.03, 1], "teiu_brasa": [-7.0, 32.0, 7, 2, 0.05, 1], "aranha_mira": [-3.0, 34.0, 8, 1, 0.04, 1], "aranha_espia": [-3.0, 40.0, 7, 1, 0.05, 1], "mariposa_engasga": [-1.0, 50.0, 8, 1, 0.02, 1],
	"estrela_some": [-6.0, 40.0, 3, 1, 0.0, 1], "corrente_comeca": [-7.0, 24.0, 5, 1, 0.0, 1], "corrente_perdida": [-7.0, 24.0, 5, 1, 0.0, 1], "teia_rasga": [-4.0, 26.0, 7, 2, 0.06, 1], "espreita_passou": [-5.0, 30.0, 7, 1, 0.0, 1], "lume_nasce": [-4.0, 40.0, 8, 1, 0.0, 1], "lume_da_terra": [-1.0, 80.0, 9, 1, 0.0, 1], "pousa": [-8.0, 9.0, 1, 2, 0.12, 3],
	"pt_ra": [-12.0, 12.0, 0, 2, 0.08, 3], "pt_bolha": [-8.0, 9.0, 0, 2, 0.14, 3], "pt_passaro": [-18.0, 30.0, 0, 2, 0.05, 4], "pt_cigarra": [-17.0, 14.0, 0, 1, 0.06, 2], "pt_zunido": [-14.0, 6.0, 0, 1, 0.10, 3], "pt_gota": [-7.0, 12.0, 0, 3, 0.10, 4], "pt_cristal": [-15.0, 14.0, 0, 1, 0.0, 3], "pt_pedra": [-6.0, 18.0, 0, 1, 0.12, 3], "pt_rajada": [-14.0, 12.0, 0, 2, 0.12, 3], "pt_resina": [-8.0, 11.0, 0, 3, 0.09, 3], "pt_lenho": [-8.0, 20.0, 0, 1, 0.10, 3],
	# o Breu: um som por aviso da regra. breu_apaga suga por 1,6 s e breu_onda é o anel; breu_cai é a descida e breu_pousa a pancada
	"breu_surge": [0.0, 50.0, 9, 1, 0.0, 1], "breu_passos": [-2.0, 30.0, 4, 2, 0.07, 3], "breu_corre": [-4.0, 42.0, 8, 1, 0.03, 1], "breu_devora": [0.0, 60.0, 9, 1, 0.0, 1], "breu_come": [-3.0, 50.0, 7, 2, 0.05, 1], "breu_onda": [0.0, 90.0, 9, 1, 0.0, 1], "breu_pousa": [0.0, 60.0, 9, 1, 0.03, 1], "breu_garra": [-3.0, 38.0, 8, 2, 0.04, 1], "breu_ferrao": [-3.0, 38.0, 8, 2, 0.04, 1], "breu_crava": [-1.0, 40.0, 8, 1, 0.03, 1], "breu_solta": [0.0, 36.0, 7, 1, 0.03, 1], "breu_varre": [-2.0, 40.0, 8, 1, 0.04, 1], "breu_cospe": [-2.0, 34.0, 8, 2, 0.05, 1],
	"breu_apaga": [0.0, 80.0, 9, 1, 0.0, 1], "breu_some": [-4.0, 44.0, 8, 1, 0.03, 1], "breu_cai": [-1.0, 70.0, 9, 1, 0.03, 1], "breu_ferido": [-1.0, 44.0, 8, 2, 0.05, 1], "breu_brilha": [-4.0, 60.0, 8, 1, 0.0, 1], "breu_refaz": [-1.0, 90.0, 9, 1, 0.0, 1], "breu_morre": [0.0, 90.0, 9, 1, 0.0, 1], "breu_risada": [-2.0, 90.0, 9, 1, 0.02, 1],
	# o Pisco e os filhotes
	"pisco_voz": [-12.0, 16.0, 5, 2, 0.03, 4], "pisco_susto": [-9.0, 24.0, 7, 1, 0.03, 1], "pisco_triste": [-10.0, 20.0, 7, 1, 0.02, 1], "pisco_da_luz": [-4.0, 40.0, 9, 1, 0.0, 1], "pisco_tiro": [-11.0, 14.0, 1, 2, 0.05, 3], "pisco_clarao": [-3.0, 34.0, 8, 1, 0.02, 1], "filhote": [-6.0, 16.0, 5, 2, 0.05, 3],
	# troca de casca, âmbar e poderes. ambar_1..4 sobem de nota; peça só "ambar" que a ordem sai certa
	"muda_racha": [-2.0, 30.0, 8, 1, 0.02, 1], "muda_estoura": [-2.0, 40.0, 9, 1, 0.0, 1], "muda_pronta": [-5.0, 30.0, 8, 1, 0.0, 1], "ambar_1": [-6.0, 20.0, 3, 3, 0.0, 1], "ambar_2": [-6.0, 20.0, 3, 3, 0.0, 1], "ambar_3": [-6.0, 20.0, 3, 3, 0.0, 1], "ambar_4": [-6.0, 20.0, 3, 3, 0.0, 1], "ambar_gasta": [-4.0, 20.0, 6, 1, 0.0, 1], "ambar_falta": [-5.0, 20.0, 6, 1, 0.0, 1],
	"chifre_carrega": [-8.0, 20.0, 7, 1, 0.0, 1], "chifre_solta": [-5.0, 30.0, 8, 1, 0.03, 1], "raio_luz": [-3.0, 26.0, 7, 2, 0.04, 1], "espinhos": [-2.0, 26.0, 7, 1, 0.04, 1],
	# os golpes especiais (Especial): trovao é cada salto ou queda do raio
	"especial_raio": [-2.0, 40.0, 9, 1, 0.02, 1], "especial_trovao": [-3.0, 40.0, 8, 1, 0.03, 1], "trovao": [-3.0, 60.0, 8, 3, 0.06, 3], "especial_abalo": [0.0, 46.0, 9, 1, 0.03, 1], "especial_abre": [-2.0, 40.0, 9, 1, 0.03, 1], "especial_enxame": [-3.0, 36.0, 8, 1, 0.02, 1], "especial_vaga": [-7.0, 24.0, 5, 3, 0.05, 3], "especial_sol_fim": [-1.0, 60.0, 9, 1, 0.03, 1],
	"especial_pronto": [-6.0, 20.0, 8, 1, 0.0, 1], "especial_falta": [-8.0, 20.0, 4, 1, 0.0, 1], "especial_aprende": [-3.0, 30.0, 9, 1, 0.0, 1],
	# os golpes novos dos chefes (Ataques)
	"louva_espinho": [-3.0, 40.0, 8, 3, 0.05, 1], "lacraia_bola": [-2.0, 46.0, 8, 1, 0.04, 1], "gosma_estoura": [-3.0, 34.0, 7, 3, 0.07, 1], "urutau_puxa": [-4.0, 70.0, 9, 1, 0.02, 1], "urutau_guincho": [-7.0, 80.0, 9, 1, 0.02, 1], "tonto": [-7.0, 20.0, 8, 1, 0.0, 1],
	"sapo_jato": [-4.0, 60.0, 9, 1, 0.03, 1], "teiu_ventania": [-3.0, 56.0, 9, 1, 0.03, 1], "breu_carrega": [-3.0, 60.0, 9, 1, 0.0, 1], "breu_laser": [-3.0, 70.0, 9, 2, 0.04, 2],
	# as cenas
	"explosao_luz": [-1.0, 200.0, 9, 1, 0.0, 1], "floresce": [-6.0, 40.0, 7, 1, 0.03, 1], "estatua_acende": [-4.0, 60.0, 9, 1, 0.0, 1], "gaiola_racha": [0.0, 60.0, 8, 2, 0.05, 1], "vigia_golpe": [-2.0, 60.0, 9, 1, 0.0, 1], "gaiola_quebra": [-2.0, 70.0, 9, 1, 0.0, 1], "lanterna_colonia_1": [-1.0, 60.0, 9, 1, 0.0, 1], "lanterna_colonia_2": [-1.0, 60.0, 9, 1, 0.0, 1], "lanterna_colonia_3": [-1.0, 60.0, 9, 1, 0.0, 1]}
## laços posicionais: [dB, alcance, tom de base, quantos ao mesmo tempo]
const L := {"zumbido_mutuca": [-15.0, 7.0, 1.0, 3], "zumbido_vespa": [-18.0, 9.0, 1.0, 3], "zumbido_bruxa": [-10.0, 13.0, 1.0, 2], "lacraia_corre": [-5.0, 24.0, 1.0, 1],
	"zumbido_libelula": [-12.0, 10.0, 1.0, 3], "zumbido_abelha": [-14.0, 7.0, 1.0, 3], "zumbido_aleluia": [-12.0, 9.0, 1.0, 2], "teiu_corre": [-4.0, 26.0, 1.0, 1], "teiu_cava": [-3.0, 30.0, 1.0, 1], "aranha_passos": [-3.0, 26.0, 1.0, 1], "mariposa_bebe": [-4.0, 40.0, 1.0, 1], "fatuo": [-14.0, 9.0, 1.0, 3]}
## nomes que tocam em ordem, um arquivo de cada vez: quantos são
const ORDEM := {"ambar": 4, "lanterna_colonia": 3}
## quem pode ser chamado a cada quadro sem virar metralhadora: segundos entre um e outro
const PAUSA := {"breu_passos": 0.3, "breu_come": 0.5}
const APELIDO := {"morte": "morre", "gosma": "gosma_bate", "aparece": "onda_comeca", "chefe_morre": "chefe_cai", "recolher": "recolhe"}
const ESCALA: Array[int] = [-12, -10, -7, -5, -2, 0, 2, 5, 7]  # Ré Mi Sol Lá Dó: serve à noite e ao amanhecer
## Protagonistas: barramento próprio ("Canto"), sem compressor e fora do abaixamento que eles mesmos provocam.
const GRANDES: Array[String] = ["urutau_canto_longe", "urutau_canto_medio", "urutau_canto_perto", "urutau_grito", "urutau_mergulha", "flor_acende", "nova", "morre", "chefe_cai",
	"sapo_coaxa", "vagalumes_livres", "mariposa_canto", "raio_cai", "gaviao_grita", "gaviao_mergulha", "cristal_acende", "ninfeia_acende", "girassol_acende", "flor_da_lua_acende", "flor_mae_abre", "terra_nova", "lume_da_terra", "papo_estoura",
	"breu_risada", "breu_refaz", "breu_morre", "breu_onda", "pisco_da_luz", "explosao_luz", "estatua_acende", "gaiola_quebra", "lanterna_colonia_1", "lanterna_colonia_2", "lanterna_colonia_3"]
const VOZES := 28; const PLANAS := 12

var _fluxo := {}; var _mus := {}; var _tema := ""; var _pedido := {}; var _terra := "mata"; var _ecos: Array[AudioEffectReverb] = []
var _vz: Array[Dictionary] = []; var _pl: Array[Dictionary] = []
var _lacos := {}; var _amb := {}; var _voo := {}
var _ouvido := AudioListener3D.new(); var _cam := Transform3D.IDENTITY; var _tem_ouvido := false
var _sem_tela := DisplayServer.get_name() == "headless"
var _t := 0.0; var _t_estado := -9.0; var _t_ponto := 3.0; var _bate := 0.0
var _int := 0.0; var _ultima := 0.0; var _t_ambar := -9.0; var _n_ambar := 0; var _veloz := 0.0; var _prog := 0.0; var _flores := 0; var _prog_dado := false
var _ameaca := 0.0; var _aceso := true; var _morto := 0.0
var _silencio_ate := -1.0; var _quieto := 0.0; var _abaixos: Array = []; var _ab_mus := 0.0; var _ab_efe := 0.0; var _corte := 20500.0
var _vel := Vector3.ZERO; var _ras := 0.0; var _inv := 0.0; var _vida := 1.0; var _tom_asas := 0.9; var _resto := 0.0
var _fila := 0; var _t_gota := -9.0; var _seq := 0; var _ultimo := {}; var _roda := {}; var _avisado := {}
var _lpf := AudioEffectLowPassFilter.new(); var _amp_mus := AudioEffectAmplify.new(); var _amps: Array[AudioEffectAmplify] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_barramentos()
	for t: String in TEMAS: for c: String in TEMAS[t].c: _pede(c)
	for n: String in E:
		for k in int(E[n][5]): _carrega(n if int(E[n][5]) == 1 else "%s_%d" % [n, k + 1])
	for n: String in L: _carrega(n, true)
	for i in VOZES:
		var p := AudioStreamPlayer3D.new(); p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE; p.attenuation_filter_cutoff_hz = 3600.0; add_child(p)
		_vz.append({"p": p, "n": "", "pri": -1, "t": 0.0, "laco": false})
	for i in PLANAS:
		var p := AudioStreamPlayer.new(); add_child(p); _pl.append({"p": p, "n": "", "pri": -1, "t": 0.0, "laco": false})
	for n: String in ["amb_vento", "amb_folhas", "amb_breu", "amb_grilos", "amb_sapos", "amb_vida"]: _amb[n] = _plano_laco(n, "Ambiente")
	for n: String in ["asas", "vento_voo", "vento_rasante"]: _voo[n] = _plano_laco(n, "Seco")
	add_child(_ouvido); volumes()

func _barramentos() -> void:
	# No Godot um barramento só envia para outro à sua esquerda: a ordem importa.
	for b: Array in [["Musica", "Master"], ["Efeitos", "Master"], ["Ambiente", "Efeitos"], ["Perto", "Efeitos"], ["Longe", "Efeitos"], ["Canto", "Master"], ["Seco", "Efeitos"], ["Voz", "Master"]]:
		if AudioServer.get_bus_index(b[0]) >= 0: continue
		AudioServer.add_bus(); var i := AudioServer.bus_count - 1; AudioServer.set_bus_name(i, b[0]); AudioServer.set_bus_send(i, b[1])
	var mu := AudioServer.get_bus_index("Musica"); _lpf.cutoff_hz = 20500.0; _lpf.resonance = 0.4; AudioServer.add_bus_effect(mu, _lpf); AudioServer.add_bus_effect(mu, _amp_mus)
	for b: String in ["Perto", "Longe", "Ambiente", "Seco"]: var a := AudioEffectAmplify.new(); AudioServer.add_bus_effect(AudioServer.get_bus_index(b), a); _amps.append(a)
	for r: Array in [["Perto", 0.55, 0.07, 1.0], ["Longe", 0.88, 0.34, 0.8]]:  # a mata devolve mais o que vem de longe
		var v := AudioEffectReverb.new(); v.room_size = r[1]; v.damping = 0.62; v.wet = r[2]; v.dry = r[3]; v.spread = 1.0; v.hipass = 0.12; v.predelay_msec = 38.0; v.predelay_feedback = 0.18; AudioServer.add_bus_effect(AudioServer.get_bus_index(r[0]), v); _ecos.append(v)
	# quem narra fala por cima da história: duas repetições baixas e escuras e uma sala grande, com a palavra seca na frente para se entender tudo
	var vz := AudioServer.get_bus_index("Voz"); var dl := AudioEffectDelay.new(); dl.dry = 1.0; dl.tap1_active = true; dl.tap1_delay_ms = 260.0; dl.tap1_level_db = -15.0; dl.tap1_pan = -0.35; dl.tap2_active = true; dl.tap2_delay_ms = 520.0; dl.tap2_level_db = -20.0; dl.tap2_pan = 0.35; dl.feedback_active = true; dl.feedback_delay_ms = 520.0; dl.feedback_level_db = -13.0; dl.feedback_lowpass = 2600.0; AudioServer.add_bus_effect(vz, dl)
	var sl := AudioEffectReverb.new(); sl.room_size = 0.86; sl.damping = 0.5; sl.wet = 0.20; sl.dry = 1.0; sl.spread = 1.0; sl.hipass = 0.16; sl.predelay_msec = 55.0; sl.predelay_feedback = 0.0; AudioServer.add_bus_effect(vz, sl)
	var c := AudioEffectCompressor.new(); c.threshold = -15.0; c.ratio = 3.0; c.attack_us = 1500.0; c.release_ms = 160.0; c.gain = 2.5; AudioServer.add_bus_effect(AudioServer.get_bus_index("Efeitos"), c)
	var l := AudioEffectHardLimiter.new(); l.ceiling_db = -1.0; l.release = 0.12; AudioServer.add_bus_effect(0, l)

func volumes() -> void:
	var d := get_node_or_null("/root/Dados"); var o: Dictionary = d.opcoes if d else {}
	for b: Array in [["Musica", "musica"], ["Efeitos", "efeitos"], ["Canto", "efeitos"], ["Voz", "narracao"]]:
		var v := clampf(float(o.get(b[1], 0.8)), 0.0, 1.0); var i := AudioServer.get_bus_index(b[0]); AudioServer.set_bus_mute(i, v < 0.005); AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.001, v)))

func ouvinte(t: Transform3D) -> void:
	if not t.origin.is_finite(): return
	_cam = t.orthonormalized(); _ouvido.global_transform = _cam
	if not _tem_ouvido: _tem_ouvido = true; _ouvido.make_current()

# ------------------------------------------------------------------ terras
## Muda a terra: ambiente, sons soltos, eco e os arquivos de cada tema. Com música tocando, passa de uma para a outra em fusão.
func terra(nome: String) -> void:
	if not AMBIENTE.has(nome): push_warning("Terra desconhecida: " + nome); return
	if nome == _terra: return
	_terra = nome; _prog = 0.0; _prog_dado = false; _flores = 0; _quieto = 0.0; _t_ponto = 2.5
	for i in 2: _ecos[i].room_size = ECO[nome][i][0]; _ecos[i].wet = ECO[nome][i][1]
	if _mudo(): return
	if nome != "mata": for t: String in TEMAS_TERRA: for c: String in _dados_tema(t).c: _pede(c % nome)
	for n: String in AMBIENTE[nome]: if not _amb.has(n): _amb[n] = _plano_laco(n, "Ambiente")
	if _tema != "": var t := _tema; _tema = ""; musica(t)

func _da_terra(tema: String) -> bool: return _terra != "mata" and TEMAS_TERRA.has(tema)
func _dados_tema(tema: String) -> Dictionary:
	if not _da_terra(tema): return TEMAS[tema]
	var so: Dictionary = TEMAS_SO.get(_terra, {}); return so.get(tema, TEMAS_TERRA[tema])

# ------------------------------------------------------------------ carregar
func _pede(c: String) -> void:
	if _fluxo.has(c) or _pedido.has(c) or not ResourceLoader.exists(PASTA + c + ".ogg"): return
	ResourceLoader.load_threaded_request(PASTA + c + ".ogg"); _pedido[c] = true
func _carrega(n: String, laco_ := false) -> AudioStream:
	if _fluxo.has(n): return _fluxo[n]
	var c := PASTA + n + ".ogg"; var s: AudioStream = null
	if _pedido.has(n): s = ResourceLoader.load_threaded_get(c); _pedido.erase(n)
	elif ResourceLoader.exists(c): s = load(c)
	if s is AudioStreamOggVorbis: (s as AudioStreamOggVorbis).loop = laco_
	_fluxo[n] = s; return s

func _plano_laco(n: String, bus: String) -> Dictionary:
	var p := AudioStreamPlayer.new(); p.stream = _carrega(n, true); p.bus = bus; p.volume_db = -80.0; add_child(p); return {"p": p, "v": 0.0}

## Volume suave de um laço plano; em silêncio ele para de gastar processador.
func _ajusta(d: Dictionary, alvo: float, dt: float, sobe := 5.0, desce := 4.0) -> void:
	var p: AudioStreamPlayer = d.p; d.v = lerpf(d.v, alvo, 1.0 - exp(-dt * (sobe if alvo > float(d.v) else desce)))
	if float(d.v) < 0.0008 and alvo <= 0.0008:
		if p.playing: p.stop()
		return
	if not p.playing and p.stream: p.play(randf() * p.stream.get_length() * 0.9)
	_vol(p, linear_to_db(maxf(0.0001, d.v)))

## Só mexe no motor quando a mudança se ouve. Cada ajuste de volume faz o Godot trocar um bloco que a thread de áudio está lendo e
## apagá-lo 2 quadros depois; a milhares de quadros por segundo (sem tela, sem limite) isso derruba o motor. Por isso também o passo de 60 Hz.
func _vol(p: AudioStreamPlayer, d: float) -> void: if absf(p.volume_db - d) > 0.1: p.volume_db = d
func _tom(p: AudioStreamPlayer, k: float) -> void: if absf(p.pitch_scale - k) > 0.003: p.pitch_scale = k

# ------------------------------------------------------------------ efeitos
## Testes sem tela e sem limite de quadros (robôs acelerados) ficam mudos: ali o Godot 4.5 tropeça na própria thread de áudio (ver _vol).
## Para ouvir ou gravar sem tela, use --max-fps 60 ou Engine.max_fps = 60.
func _mudo() -> bool: return _sem_tela and Engine.max_fps == 0

func tocar(nome: String, pos := Vector3.INF, db := 0.0, tom := 1.0) -> void:
	if _mudo(): return
	var n: String = APELIDO.get(nome, nome)
	if L.has(n): _laco_solto(n, pos, db, tom); return
	if n == "urutau_canto": var d := pos.distance_to(_cam.origin) if pos.is_finite() else 200.0; n = "urutau_canto_perto" if d < 60.0 else ("urutau_canto_medio" if d < 150.0 else "urutau_canto_longe")
	if n == "recolhe": _fila = mini(_fila + 1, 7); return
	if n == "ambar":  # sobe um degrau a cada gota; depois da quarta continua subindo no tom
		_n_ambar = _n_ambar + 1 if _t - _t_ambar < 1.6 else 0; _t_ambar = _t; n = "ambar_%d" % (mini(_n_ambar, 3) + 1); tom *= pow(2.0, float([0, 0, 0, 0, 3, 5, 7][mini(_n_ambar, 6)]) / 12.0)
	elif n == "lanterna_colonia": n = "lanterna_colonia_%d" % (mini(_flores, 2) + 1)
	elif n == "breu_apaga" and _t - float(_ultimo.get(n, -9.0)) < 2.5: n = "breu_onda"  # a segunda chamada do mesmo golpe é o anel
	elif n == "golpe_chao" and _t - float(_ultimo.get("breu_cai", -9.0)) < 2.2: _ultimo.erase("breu_cai"); _dispara("breu_pousa", pos, 0.0, 1.0)
	if PAUSA.has(n) and _t - float(_ultimo.get(n, -9.0)) < float(PAUSA[n]): return
	var fixa := 0
	if not E.has(n):  # "pisco_voz_3": a variante pedida, e não sorteada
		var corte := n.rfind("_"); var k := n.substr(corte + 1).to_int(); var base := n.left(corte)
		if E.has(base) and k >= 1 and k <= int(E[base][5]): n = base; fixa = k
	if not E.has(n):
		if not _avisado.has(n): _avisado[n] = true; push_warning("Som desconhecido: " + n)
		return
	match n:
		"flor_acende": _flores += 1; _abaixar(-7.0, -4.0, 4.2)
		"nova": _abaixar(-6.0, 0.0, 1.3)
		"morre": _abaixar(-9.0, -5.0, 2.6)
		"urutau_grito", "urutau_mergulha": _abaixar(-6.0, -3.0, 1.8); _silencio_ate = maxf(_silencio_ate, _t + 9.0)
		"gaviao_grita", "gaviao_mergulha": _abaixar(-5.0, -3.0, 1.6); _silencio_ate = maxf(_silencio_ate, _t + 6.0)
		"cristal_acende", "ninfeia_acende", "girassol_acende", "flor_da_lua_acende": _flores += 1; _abaixar(-7.0, -4.0, 4.2)
		"flor_mae_abre":  # no epílogo quem manda é a música
			if _tema == "epilogo": db -= 10.0
			else: _abaixar(-14.0, -8.0, 7.5)
		"estatua_acende", "floresce": if _tema == "epilogo": db -= 4.0
		"vagalumes_livres": _abaixar(-10.0, -6.0, 5.0)
		"lume_da_terra": _abaixar(-12.0, -6.0, 4.0)
		"papo_estoura": _abaixar(-4.0, -2.0, 0.9)
		"mariposa_canto": _abaixar(-7.0, -3.0, 3.6)
		"mariposa_olhos": _abaixar(-5.0, -3.0, 2.8)
		"terra_nova": _abaixar(-5.0, -2.0, 2.6)
		"sapo_coaxa": _abaixar(-5.0, -2.0, 1.5); _silencio_ate = maxf(_silencio_ate, _t + 3.0)
		"raio_cai": _abaixar(-5.0, -3.0, 1.0)
		"urutau_canto_longe", "urutau_canto_medio", "urutau_canto_perto": _abaixar(-17.0, -6.0, 8.0); _silencio_ate = _t + 15.0
		"lanterna_colonia_1", "lanterna_colonia_2", "lanterna_colonia_3": _flores += 1; _abaixar(-9.0, -4.0, 4.0)
		"breu_surge", "breu_onda": _abaixar(-5.0, -2.0, 2.0)
		"breu_risada": _abaixar(-7.0, -3.0, 2.4); _silencio_ate = maxf(_silencio_ate, _t + 5.0)
		"breu_refaz": _abaixar(-7.0, -4.0, 4.6)
		"breu_morre":  # no sacrifício ele se desfaz por baixo da flauta
			if _tema == "sacrificio": db -= 8.0
			else: _abaixar(-10.0, -5.0, 7.5)
		"breu_cai", "breu_brilha": _abaixar(-3.0, -1.0, 0.9)
		"gaiola_quebra": _abaixar(-6.0, -3.0, 2.0)
		"explosao_luz": if _tema != "sacrificio": _abaixar(-14.0, -8.0, 5.0)  # naquela música o silêncio já está escrito
	_dispara(n, pos, db, tom, fixa)

func _dispara(n: String, pos: Vector3, db: float, tom: float, fixa := 0) -> void:
	var e: Array = E[n]; var em3d := pos.is_finite() and _tem_ouvido; var dist := pos.distance_to(_cam.origin) if em3d else 0.0
	if _t - float(_ultimo.get(n, -9.0)) < 0.035 and int(e[2]) < 8: return  # dois iguais no mesmo instante só somam volume
	var vol := clampf(float(e[0]) + db, -40.0, 6.0); var al := float(e[1])
	if em3d and int(e[2]) < 8 and vol - 20.0 * log(maxf(1.0, dist / al)) / log(10.0) < -46.0: return
	var v := _voz(_vz if em3d else _pl, n, int(e[2]), int(e[3]))
	if v.is_empty(): return
	_ultimo[n] = _t; var k := int(e[5]); var arq := n
	if fixa > 0: arq = "%s_%d" % [n, fixa]
	elif k > 1: _roda[n] = (int(_roda.get(n, randi() % k)) + 1 + (randi() % (k - 1))) % k; arq = "%s_%d" % [n, int(_roda[n]) + 1]
	var s := _carrega(arq)
	if s == null: return
	v.n = n; v.pri = int(e[2]); v.t = _t; v.laco = false; var ton := clampf(tom * (1.0 + randf_range(-1.0, 1.0) * float(e[4])), 0.25, 4.0)
	if em3d:
		var p: AudioStreamPlayer3D = v.p; p.stream = s; p.pitch_scale = ton; p.global_position = pos; p.bus = "Canto" if n in GRANDES else ("Longe" if dist > 26.0 else "Perto")
		p.panning_strength = 0.55 if al >= 60.0 else 0.9; _regula(p, vol, al, dist); p.play()
	else:
		var p: AudioStreamPlayer = v.p; p.stream = s; p.pitch_scale = ton; p.volume_db = vol; p.bus = "Canto" if n in GRANDES else "Seco"; p.play()

## Volume, alcance e abafamento por distância. O filtro do Godot depende do ganho final, então compensamos para que dependa só da distância.
func _regula(p: AudioStreamPlayer3D, vol: float, al: float, dist: float) -> void:
	p.volume_db = vol; p.max_db = clampf(vol, -24.0, 6.0); p.unit_size = al
	var g := minf(db_to_linear(minf(vol, vol - 20.0 * log(maxf(0.05, dist / al)) / log(10.0))), 1.0); var quer := -26.0 * clampf((dist - al * 0.5) / maxf(110.0, al), 0.0, 1.0)
	p.attenuation_filter_db = clampf(quer / maxf(0.05, 1.0 - g), -60.0, 0.0)

## Escolhe a voz: livre; senão a mais antiga do mesmo som (se passou do limite dele); senão a menos importante.
func _voz(lista: Array[Dictionary], n: String, pri: int, limite: int) -> Dictionary:
	var livre := {}; var velha := {}; var fraca := {}; var iguais := 0
	for v: Dictionary in lista:
		if not v.p.playing:
			v.pri = -1; v.n = ""
			if livre.is_empty(): livre = v
		elif not v.laco:
			if v.n == n: iguais += 1; if velha.is_empty() or float(v.t) < float(velha.t): velha = v
			if fraca.is_empty() or int(v.pri) < int(fraca.pri) or (int(v.pri) == int(fraca.pri) and float(v.t) < float(fraca.t)): fraca = v
	if iguais >= limite: return velha
	if not livre.is_empty(): return livre
	return fraca if not fraca.is_empty() and int(fraca.pri) <= pri else {}

## Gotas de luz: cada uma sobe um degrau; muitas de uma vez viram arpejo, cada vez mais baixinho.
func _gotas() -> void:
	if _fila <= 0 or _t - _t_gota < 0.062: return
	_seq = _seq + 1 if _t - _t_gota < 1.3 else 0; _t_gota = _t; _fila -= 1
	var i := _seq if _seq < ESCALA.size() else ESCALA.size() - 1 - (_seq % 3); _dispara("recolhe", Vector3.INF, -minf(7.0, _seq * 0.8), pow(2.0, ESCALA[i] / 12.0))

# ------------------------------------------------------------------ laços posicionais
## Mantém (ou cria) o laço 'id'. Chame a cada quadro; sem chamada por 0,2 s ele some.
func laco(id: Variant, nome: String, pos: Vector3, db := 0.0, tom := 1.0) -> void:
	if not L.has(nome) or not pos.is_finite() or not _tem_ouvido or _mudo(): return
	var l: Dictionary = _lacos.get(id, {}); var c: Array = L[nome]
	if l.is_empty():
		var d := pos.distance_to(_cam.origin); var n := 0; var pior: Variant = null; var pd := d
		for k: Variant in _lacos: if _lacos[k].n == nome and not _lacos[k].sai: n += 1; var q: float = _lacos[k].pos.distance_to(_cam.origin); if q > pd + 4.0: pd = q; pior = k
		if n >= int(c[3]):
			if pior == null: return
			_lacos[pior].sai = true
		var v := _voz(_vz, nome, 4, 99)
		if v.is_empty(): return
		var p: AudioStreamPlayer3D = v.p; p.stop(); p.stream = _carrega(nome, true); p.bus = "Perto"; p.panning_strength = 1.0; v.n = nome; v.pri = 4; v.t = _t; v.laco = true
		l = {"v": v, "n": nome, "g": 0.0, "pos": pos, "tom": tom, "sai": false, "rad": 0.0}; _lacos[id] = l; p.global_position = pos; p.volume_db = -60.0; p.play(randf() * p.stream.get_length() * 0.95)
	l.alvo = pos; l.db = db; l.quer = tom; l.t = _t

func _laco_solto(nome: String, pos: Vector3, db: float, tom: float) -> void:
	if not pos.is_finite(): return
	var id := ""; var m := 9.0  # reconhece de quem é o zumbido pela vizinhança
	for k: Variant in _lacos:
		var l: Dictionary = _lacos[k]
		if k is String and l.n == nome and not l.sai and float(l.t) < _t and l.pos.distance_to(pos) < m: m = l.pos.distance_to(pos); id = k
	if id == "": id = "%s#%d" % [nome, randi()]
	laco(id, nome, pos, db, tom)

func _mover_lacos(dt: float) -> void:
	for k: Variant in _lacos.keys():
		var l: Dictionary = _lacos[k]; var p: AudioStreamPlayer3D = l.v.p; var c: Array = L[l.n]
		if _t - float(l.t) > 0.2: l.sai = true
		l.g = move_toward(l.g, 0.0 if l.sai else 1.0, dt * 6.0)
		if l.sai and l.g <= 0.0: p.stop(); l.v.laco = false; l.v.pri = -1; _lacos.erase(k); continue
		var antes: float = l.pos.distance_to(_cam.origin); l.pos = l.pos.lerp(l.alvo, 1.0 - exp(-dt * 30.0)); var d: float = l.pos.distance_to(_cam.origin)
		l.rad = lerpf(l.rad, clampf((d - antes) / maxf(dt, 0.001), -60.0, 60.0), 1.0 - exp(-dt * 8.0)); l.tom = lerpf(l.tom, l.quer, 1.0 - exp(-dt * 9.0))
		p.global_position = l.pos; p.pitch_scale = clampf(float(l.tom) * float(c[2]) * (1.0 - float(l.rad) / 260.0), 0.3, 3.0); _regula(p, float(c[0]) + float(l.db) + linear_to_db(maxf(0.001, l.g)), float(c[1]), d)

## Zumbidos de todos os inimigos: passe a lista inteira a cada quadro (dicionários do contrato); só os mais próximos soam.
func enxame(lista: Array) -> void:
	for e: Dictionary in lista:
		var tipo := String(e.get("tipo", "")); var acao := String(e.get("acao", "voa")); var pos: Vector3 = e.get("pos", Vector3.INF)
		if acao == "morre" or not pos.is_finite() or pos.distance_to(_cam.origin) > 75.0: continue
		var n: String = {"mutuca": "zumbido_mutuca", "vespa": "zumbido_vespa", "bombardeiro": "zumbido_vespa", "bruxa": "zumbido_bruxa", "libelula": "zumbido_libelula", "abelha": "zumbido_abelha", "aleluia": "zumbido_aleluia", "barata": "zumbido_vespa"}.get(tipo, "")
		if n == "" or acao in ["chao", "pula"]: continue
		var tom := (0.92 + 0.16 * fposmod(float(int(e.get("id", 0)) * 7 % 10), 10.0) / 10.0) / sqrt(maxf(0.3, float(e.get("escala", 1.0)))); var v: Vector3 = e.get("vel", Vector3.ZERO); tom *= 0.94 + 0.12 * clampf(v.length() / 20.0, 0.0, 1.5)
		if tipo == "bombardeiro": tom *= 0.62
		elif tipo == "barata": tom *= 0.5
		if bool(e.get("elite", false)): tom *= 0.86
		if acao == "prepara": tom *= 1.0 + 0.35 * float(e.get("k", 0.0))
		elif acao == "ataca": tom *= 1.28
		elif acao == "atordoado": tom *= 0.7
		laco("e%s" % e.get("id", 0), n, pos, 2.0 if acao == "ataca" else 0.0, tom)

# ------------------------------------------------------------------ música
func musica(tema: String) -> void:
	if tema == _tema: return
	if tema != "" and not TEMAS.has(tema): push_warning("Tema desconhecido: " + tema); return
	if tema == "titulo": _flores = 0
	if tema != "chefe": _ultima = 0.0
	if _mudo(): return
	var rapido := 1.6
	var ch := tema + "_" + _terra if _da_terra(tema) else tema
	if tema != "": rapido = float(_dados_tema(tema).entra); _abre(tema, ch)
	for t: String in _mus: _mus[t].alvo = 1.0 if t == ch else 0.0; _mus[t].passo = 1.0 / maxf(0.2, rapido)
	_tema = tema

func _abre(tema: String, ch: String) -> void:
	var d := _dados_tema(tema)
	if not _mus.has(ch):
		var s := AudioStreamSynchronized.new(); s.stream_count = d.c.size(); var cam: Array[float] = []
		for i in d.c.size():
			var arq: String = d.c[i]; s.set_sync_stream(i, _carrega(arq % _terra if "%s" in arq else arq, not d.has("uma_vez"))); cam.append(1.0 if i == 0 else 0.0); s.set_sync_stream_volume(i, 0.0 if i == 0 else -60.0)
		var p := AudioStreamPlayer.new(); p.stream = s; p.bus = "Musica"; p.volume_db = -80.0; add_child(p); _mus[ch] = {"p": p, "s": s, "v": 0.0, "alvo": 1.0, "passo": 1.0, "cam": cam, "pos": 0.0, "tema": tema, "d": d, "dur": s.get_sync_stream(0).get_length() if s.get_sync_stream(0) else 0.0, "terra": _terra if _da_terra(tema) else ""}
	var m: Dictionary = _mus[ch]
	if m.p.playing: return
	for i in range(1, m.cam.size()): m.cam[i] = _alvo_camada(tema, i); m.s.set_sync_stream_volume(i, linear_to_db(maxf(0.001, m.cam[i])))
	m.p.volume_db = -80.0; m.p.play(m.pos)

func intensidade(v: float) -> void: _int = clampf(v, 0.0, 1.0)
## Força a terceira camada do Breu (e a fúria junto), sem depender da intensidade; apaga-se quando a música muda. Nos outros chefes não faz nada.
func ultima(v := 1.0) -> void: _ultima = clampf(v, 0.0, 1.0)
## Segundo em que está a música atual (-1 sem música, ou quando a de uma vez acabou). Para casar cena e som: o estouro de "sacrificio" é em 14,0.
func momento() -> float:
	var m: Dictionary = _mus.get(_tema + "_" + _terra if _da_terra(_tema) else _tema, {})
	return m.p.get_playback_position() + AudioServer.get_time_since_last_mix() if not m.is_empty() and m.p.playing else -1.0

func _alvo_camada(tema: String, i: int) -> float:
	match tema:
		"combate": return smoothstep(0.2, 0.7, _int) if _terra != "mata" else (smoothstep(0.12, 0.45, _int) if i == 1 else smoothstep(0.5, 0.88, _int))
		"chefe":
			if not TEMAS_SO.has(_terra): return smoothstep(0.25, 0.75, _int)
			return maxf(smoothstep(0.1, 0.5, _int) if i == 1 else smoothstep(0.66, 0.9, _int), _ultima)
		"voo": return maxf(smoothstep(0.35, 0.85, _veloz), smoothstep(0.3, 0.9, _int))
	return 1.0

func _tocar_musica(dt: float) -> void:
	for t: String in _mus:
		var m: Dictionary = _mus[t]
		if not m.p.playing: continue
		m.v = move_toward(m.v, m.alvo, dt * float(m.passo)); _vol(m.p, float(m.d.db) + linear_to_db(maxf(0.0001, sin(float(m.v) * PI / 2.0))))  # fusão de potência constante
		if m.v <= 0.0 and m.alvo <= 0.0:
			if m.d.has("volta"): var b: float = m.d.volta; m.pos = fposmod(floorf(m.p.get_playback_position() / b) * b, b * 32.0)
			elif m.tema == "voo": var b: Array = COMPASSO[m.terra]; m.pos = fposmod(floorf(m.p.get_playback_position() / b[0]) * b[0], b[0] * b[1])
			m.p.stop(); continue
		for i in range(1, m.cam.size()):
			var a := _alvo_camada(m.tema, i)
			if absf(a - float(m.cam[i])) > 0.002: m.cam[i] = move_toward(m.cam[i], a, dt * (1.1 if a > float(m.cam[i]) else 0.4)); m.s.set_sync_stream_volume(i, linear_to_db(maxf(0.001, sin(float(m.cam[i]) * PI / 2.0))))
	if _tema == "chegada" and _da_terra(_tema):  # a chegada acaba sozinha: a música de voo entra por cima da cauda
		var q: Dictionary = _mus[_tema + "_" + _terra]
		if not q.p.playing or q.p.get_playback_position() > float(q.dur) - 2.6: musica(q.d.segue)
	var alvo := 20500.0 if _aceso else 1500.0
	if _morto > 0.3: alvo = 480.0
	_corte = exp(lerpf(log(_corte), log(alvo), 1.0 - exp(-dt * (2.2 if alvo > _corte else 5.0))))
	if absf(_lpf.cutoff_hz - _corte) > _corte * 0.004: _lpf.cutoff_hz = _corte

## enquanto o narrador fala, música e bichos recuam; calou (ou pularam a cena), voltam
var _narrador: AudioStreamPlayer
func narra(quem: AudioStreamPlayer) -> void: _narrador = quem
func _abaixar(mus: float, efe: float, dur: float) -> void: _abaixos.append([_t + dur, mus, efe])

# ------------------------------------------------------------------ estado do herói e ambiente
func progresso(p: float) -> void: _prog = clampf(p, 0.0, 1.0); _prog_dado = true

func estado(h: Dictionary, ameaca: float, _dt: float) -> void:
	_t_estado = _t; _ameaca = clampf(ameaca, 0.0, 1.0); _aceso = bool(h.get("aceso", true)); _morto = float(h.get("morto", 0.0)); _veloz = float(h.get("veloz", 0.0))
	if h.has("prog"): progresso(float(h.prog))
	_vel = h.get("vel", Vector3.ZERO); _ras = float(h.get("rasante", 0.0)); _inv = float(h.get("investida", 0.0)); _vida = float(h.get("vida", 1.0))

func _heroi(dt: float) -> void:
	if _t - _t_estado > 0.25:  # pausa ou menu: as asas param
		for n: String in _voo: _ajusta(_voo[n], 0.0, dt, 1.0, 8.0)
		return
	var s := clampf(_vel.length() / 45.0, 0.0, 1.2); var viva := 1.0 - clampf(_morto * 3.0, 0.0, 1.0)
	_ajusta(_voo.asas, viva * (0.085 + 0.10 * s) * (1.0 if _aceso else 0.42) * (1.0 - 0.35 * _ras), dt, 7.0, 6.0); _tom_asas = lerpf(_tom_asas, clampf(0.86 + 0.5 * s + 0.22 * _inv + 0.05 * clampf(_vel.y / 14.0, -1.0, 1.0), 0.5, 2.0), 1.0 - exp(-dt * 7.0)); _tom(_voo.asas.p, _tom_asas)
	_ajusta(_voo.vento_voo, viva * (0.34 * pow(s, 1.5) + 0.12 * _inv), dt, 6.0, 4.0); _tom(_voo.vento_voo.p, 0.8 + 0.4 * s)
	_ajusta(_voo.vento_rasante, viva * 0.40 * _ras * (0.25 + 0.75 * s), dt, 9.0, 6.0); _tom(_voo.vento_rasante.p, 0.82 + 0.38 * s)
	# coração: no escuro com a ameaça por perto, ou por um fio de vida
	var medo := (0.25 + 0.75 * _ameaca) if not _aceso and _ameaca > 0.04 else 0.0; var pulso := maxf(medo, smoothstep(0.28, 0.08, _vida) * 0.6) * viva
	_bate -= dt
	if pulso > 0.02 and _bate <= 0.0: _bate = lerpf(1.08, 0.44, pulso); _dispara("batimento", Vector3.INF, lerpf(-13.0, -1.0, pulso), lerpf(0.94, 1.1, pulso))

func _ambiente(dt: float) -> void:
	if not _prog_dado: _prog = clampf(_flores / (5.0 if _terra == "mata" else 3.0), 0.0, 1.0)
	var fala := 0.0
	if _t - _t_estado < 0.5: fala = smoothstep(0.06, 0.32, _ameaca)
	if _t < _silencio_ate or _tema == "espreita": fala = 1.0
	_quieto = move_toward(_quieto, fala, dt * (3.0 if fala > _quieto else 0.12))  # calam de repente; voltam aos poucos, desconfiados
	var liga := 0.0 if _tema == "" else (0.5 if _tema in ["amanhecer", "fim"] else 1.0); var p := _prog if _tema != "titulo" else 0.7
	if _tema in ["combate", "chefe"]: liga = 0.6
	elif _tema in ["chegada", "final"]: liga = 0.7
	elif TEMAS.has(_tema): liga = float(TEMAS[_tema].get("amb", liga))
	var bichos := pow(1.0 - _quieto, 2.0) * liga; var aqui: Dictionary = AMBIENTE[_terra]
	for n: String in _amb:
		if aqui.has(n):
			var c: Array = aqui[n]; var v := lerpf(c[1], c[2], smoothstep(0.0, 0.8, p))
			_ajusta(_amb[n], v * (liga * (1.0 - 0.55 * _quieto) if c[0] == "ar" else (bichos if c[0] == "bicho" else liga * (1.0 - 0.2 * _quieto))), dt, 0.7, 1.6 if c[0] == "ar" else 6.0)
		elif _terra != "mata" or n.count("_") > 1: _ajusta(_amb[n], 0.0, dt, 0.7, 1.4)
	if _terra != "mata": _solto(dt, p, liga); return
	_ajusta(_amb.amb_vento, liga * (0.95 - 0.9 * _quieto), dt, 0.8, 1.6); _ajusta(_amb.amb_folhas, liga * 0.9 * (1.0 - _quieto), dt, 0.7, 3.0); _ajusta(_amb.amb_breu, bichos * (1.0 - 0.85 * smoothstep(0.0, 0.7, p)), dt, 0.7, 6.0)
	_ajusta(_amb.amb_grilos, bichos * (0.10 + 1.0 * smoothstep(0.02, 0.6, p)), dt, 0.6, 9.0); _ajusta(_amb.amb_sapos, bichos * smoothstep(0.12, 0.75, p) * 1.1, dt, 0.5, 6.0); _ajusta(_amb.amb_vida, bichos * smoothstep(0.3, 1.0, p) * 1.2, dt, 0.5, 6.0)
	_t_ponto -= dt
	if _t_ponto <= 0.0 and _tem_ouvido:
		_t_ponto = randf_range(2.2, 6.5) * lerpf(1.5, 0.7, p)
		if _quieto > 0.05 or liga < 0.6 or _t - _t_estado > 0.5: return
		var r := randf(); var n := "pt_estalo" if r < lerpf(0.42, 0.14, p) else ("pt_folha" if r < lerpf(0.86, 0.45, p) else ("pt_grilo" if r < lerpf(0.96, 0.75, p) else "pt_sapo")); var a := randf() * TAU
		_dispara(n, _cam.origin + Vector3(cos(a), randf_range(-0.12, 0.45), sin(a)) * randf_range(6.0, 42.0), randf_range(-4.0, 1.0), 1.0)

## Um som solto da terra, em volta do ouvido.
func _solto(dt: float, p: float, liga: float) -> void:
	_t_ponto -= dt
	if _t_ponto > 0.0 or not _tem_ouvido: return
	_t_ponto = randf_range(2.0, 5.5) * lerpf(1.35, 0.75, p)
	if liga < 0.6 or _t - _t_estado > 0.5: return
	var soma := 0.0; var a := randf() * TAU
	for q: Array in PONTOS[_terra]: soma += lerpf(q[1], q[2], p)
	var r := randf() * soma
	for q: Array in PONTOS[_terra]:
		r -= lerpf(q[1], q[2], p)
		if r > 0.0: continue
		if not (q[7] and _quieto > 0.05): _dispara(q[0], _cam.origin + Vector3(cos(a), randf_range(q[5], q[6]), sin(a)) * randf_range(q[3], q[4]), randf_range(-4.0, 1.0), 1.0)
		return

func _process(quadro: float) -> void:
	if _mudo(): return
	_t += quadro; _resto += quadro
	if _resto < 0.0155: return
	var dt := minf(_resto, 0.1); _resto = 0.0
	_gotas(); _mover_lacos(dt); _heroi(dt); _tocar_musica(dt); _ambiente(dt)
	if _t - _t_estado > 1.0: _aceso = true; _morto = 0.0; _ameaca = 0.0
	var m := 0.0; var e := 0.0
	if is_instance_valid(_narrador) and _narrador.playing: m = minf(m, -6.0); e = minf(e, -4.0)
	for i in range(_abaixos.size() - 1, -1, -1):
		if _t > float(_abaixos[i][0]): _abaixos.remove_at(i); continue
		m = minf(m, _abaixos[i][1]); e = minf(e, _abaixos[i][2])
	_ab_mus = lerpf(_ab_mus, m, 1.0 - exp(-dt * (9.0 if m < _ab_mus else 0.9))); _ab_efe = lerpf(_ab_efe, e, 1.0 - exp(-dt * (9.0 if e < _ab_efe else 1.5)))
	if absf(_amp_mus.volume_db - _ab_mus) > 0.02: _amp_mus.volume_db = _ab_mus
	if absf(_amps[0].volume_db - _ab_efe) > 0.02: for a: AudioEffectAmplify in _amps: a.volume_db = _ab_efe
