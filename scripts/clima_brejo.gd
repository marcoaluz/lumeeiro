class_name ClimaBrejo
extends ClimaBrejoCopa
## Luz do Brejo: névoa verde-petróleo rente à água, lua baixa e grande atrás dela, feixes entre os mangues.
## Colunas da tabela: noite fechada, meio do caminho (0,4), brejo aceso, ameaça, amanhecer.
const TAB_B := {
	"lua_e": [2.0, 1.95, 1.75, 0.8, 0.0], "lua_luz": [1.15, 1.15, 1.10, 1.0, 1.0], "lua_cor": [Color(0.80, 0.95, 0.91), Color(0.84, 0.95, 0.90), Color(0.90, 0.95, 0.86), Color(0.70, 0.88, 0.78), Color(0.85, 0.95, 0.9)],
	"sol_e": [0.0, 0.0, 0.0, 0.0, 5.0], "sol_cor": [Color(1, 0.5, 0.25), Color(1, 0.5, 0.25), Color(1, 0.5, 0.25), Color(1, 0.5, 0.25), Color(1.0, 0.76, 0.46)],
	"horizonte": [Color(0.105, 0.285, 0.285), Color(0.125, 0.30, 0.285), Color(0.19, 0.335, 0.28), Color(0.13, 0.28, 0.215), Color(0.76, 0.68, 0.55)],
	"meio": [Color(0.055, 0.165, 0.195), Color(0.07, 0.18, 0.195), Color(0.10, 0.215, 0.205), Color(0.07, 0.165, 0.14), Color(0.50, 0.60, 0.62)],
	"zenite": [Color(0.03, 0.08, 0.11), Color(0.035, 0.09, 0.12), Color(0.05, 0.11, 0.13), Color(0.03, 0.07, 0.07), Color(0.30, 0.46, 0.60)],
	"chao": [Color(0.03, 0.08, 0.075), Color(0.05, 0.10, 0.08), Color(0.17, 0.15, 0.07), Color(0.04, 0.09, 0.06), Color(0.16, 0.17, 0.15)],
	"halo": [1.0, 1.0, 0.85, 0.5, 0.0], "estrelas": [0.8, 0.8, 0.8, 0.0, 0.0], "nuvens": [0.5, 0.45, 0.4, 1.0, 0.5], "quente": [0.0, 0.03, 0.07, 0.0, 0.03], "ceu_e": [1.0, 1.0, 1.0, 0.85, 1.0],
	"amb_e": [1.65, 1.65, 1.65, 1.25, 0.95], "corte": [0.27, 0.26, 0.25, 0.40, 0.20],
	"nev_d": [0.0078, 0.0072, 0.0064, 0.0170, 0.0060], "nev_cor": [Color(0.70, 0.94, 0.92), Color(0.75, 0.94, 0.89), Color(0.86, 0.94, 0.84), Color(0.62, 0.90, 0.72), Color(1.0, 0.94, 0.80)], "nev_amb": [0.36, 0.37, 0.39, 0.72, 0.26], "nev_lua": [0.58, 0.56, 0.50, 0.35, 0.0], "nev_sol": [0.0, 0.0, 0.0, 0.0, 1.0],
	"baixa": [0.060, 0.052, 0.044, 0.095, 0.050], "longe_d": [0.0056, 0.0050, 0.0044, 0.0115, 0.0050],
	"rec_e": [0.52, 0.54, 0.66, 0.30, 0.12], "rec_cor": [Color(0.55, 0.90, 0.82), Color(0.70, 0.90, 0.78), Color(1.0, 0.82, 0.50), Color(0.60, 0.86, 0.62), Color(1.0, 0.78, 0.55)],
	"flor_e": [1.1, 1.4, 2.3, 0.3, 0.4], "polen": [0.03, 0.45, 1.0, 0.0, 0.6], "ar": [0.85, 0.9, 1.0, 0.35, 1.0],
	"expo": [1.22, 1.20, 1.18, 1.46, 0.98], "contr": [1.15, 1.16, 1.15, 1.17, 1.20], "sat": [1.22, 1.26, 1.30, 0.70, 1.15],
	"vinheta": [0.34, 0.32, 0.28, 0.62, 0.20], "fecha": [0.0, 0.0, 0.0, 1.0, 0.0], "grao": [0.014, 0.012, 0.010, 0.032, 0.008], "tom_sombra": [Color(0.0, 0.008, 0.007), Color(0.001, 0.008, 0.007), Color(0.004, 0.008, 0.005), Color(0.001, 0.009, 0.005), Color(0.010, 0.007, 0.010)], "tom_luz": [Color(0.97, 1.0, 0.98), Color(1.0, 1.0, 0.96), Color(1.04, 1.0, 0.92), Color(0.96, 1.02, 0.95), Color(1.05, 1.0, 0.94)],
}
func _init() -> void: ceu_arq = "brejo_ceu"; lua_luz = Vector3(0.27, 0.50, -0.82); lua_vista = Vector3(0.27, 0.235, -0.93)
func tabela() -> Dictionary: return TAB_B
func _mais(_c: Camera3D) -> void: _p(["nevoa"], "espessura", 3.4); _p(["nevoa"], "bancos", 0.014); amb.volumetric_fog_anisotropy = 0.32; amb.volumetric_fog_sky_affect = 0.45; amb.fog_sky_affect = 0.18
func _espelha(m: ShaderMaterial) -> void: super(m); m.set_shader_parameter("vento_f", lerpf(1.0, 1.9, _agora.y))
