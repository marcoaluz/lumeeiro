class_name CameraVoo
extends Camera3D
## Câmera do voo: persegue o besouro com mola, abre o campo com a velocidade, desvia de troncos e treme nas pancadas.
var yaw := 0.0; var pitch := -0.06; var _pos := Vector3.ZERO; var _atraso := Vector3.ZERO; var _dist := 5.2; var _rola := 0.0; var _trauma := 0.0; var _soco := 0.0; var _t := 0.0; var _olha := Vector3.ZERO; var solta := false; var recua := 0.0; var _rec := 0.0; var tonta := 0.0 # tonta: 0..1, o mundo balança; recua: 0..1, abre espaço para bicho enorme caber no quadro
func _init() -> void: fov = 64; near = 0.08; far = 900.0
func frente() -> Vector3: return Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))
func aponta(d: Vector3) -> void: yaw = atan2(-d.x, -d.z); pitch = clampf(asin(clampf(d.y, -1, 1)), -1.35, 1.35)
func gira(d: Vector2) -> void: yaw = wrapf(yaw - d.x, -PI, PI); pitch = clampf(pitch - d.y, -1.35, 1.35)
func treme(f: float) -> void: Dados.vibra(f); _trauma = minf(1.0, maxf(_trauma, f)) if Dados.opcoes.get("tremor", true) else 0.0
func soco(f: float) -> void:
	_soco = f; if f >= 0.5: Dados.vibra(f * 0.35)
func corta(p: Vector3) -> void: _atraso = Vector3.ZERO; _dist = 5.2; _pos = p
## p: herói já interpolado; vel: velocidade; v: 0..1 veloz; inv: investida; perto: 0..1 aproxima (escondido no breu)
func segue(p: Vector3, vel: Vector3, v: float, inv: float, perto: float, dt: float) -> void:
	_t += dt; var f := frente(); var dir := f.cross(Vector3.UP).normalized(); var cima := dir.cross(f)
	_atraso = _atraso.lerp((-vel * 0.052).limit_length(2.6), 1.0 - exp(-dt * 5.0)); _rec = lerpf(_rec, recua, 1.0 - exp(-dt * 1.6)); var quer := lerpf(5.4 + 0.9 * v, 3.7, perto) + 4.4 * _rec
	var foco := p + cima * (lerpf(1.25, 0.95, perto) + 0.9 * _rec) + dir * 0.0; var livre := quer
	for k in 12: # encurta se houver tronco no caminho
		var q := foco - f * quer * (k + 1) / 12.0; if (Mapa.colide(q, 0.35)[1] as Vector3).length() > 0.02: livre = quer * maxf(k, 2.6) / 12.0; break
	_dist = lerpf(_dist, livre, 1.0 - exp(-dt * (22.0 if livre < _dist else 3.5))); var o := foco - f * _dist + _atraso * clampf(_dist / quer, 0, 1) + cima * 0.9 * (1.0 - smoothstep(1.2, 3.2, _dist)) # encurralada, sobe e olha por cima do casco
	o = Mapa.colide(o, 0.3)[0]; var lado := vel.dot(dir); _rola = lerpf(_rola, clampf(-lado * 0.0065, -0.17, 0.17), 1.0 - exp(-dt * 4.0))
	_trauma = maxf(0, _trauma - dt * 1.5); _soco = lerpf(_soco, 0.0, 1.0 - exp(-dt * 7.0)); var tr := _trauma * _trauma
	fov = lerpf(fov, 64.0 + 19.0 * v + 11.0 * inv + _soco * 12.0 - 8.0 * perto, 1.0 - exp(-dt * (9.0 if inv > 0 else 4.5)))
	global_transform = Transform3D(Basis.looking_at(f, Vector3.UP) * Basis(Vector3.BACK, _rola + tr * 0.09 * sin(_t * 41.0) + tonta * (0.20 if Dados.opcoes.get("tremor", true) else 0.05) * sin(_t * 3.4)), o); rotate_object_local(Vector3.RIGHT, tr * 0.05 * sin(_t * 53.0 + 1.0)); rotate_object_local(Vector3.UP, tr * 0.05 * sin(_t * 47.0 + 2.0)); _pos = o
## enquadramento de cinema: vai suave até `o` olhando `alvo`
func cinema(o: Vector3, alvo: Vector3, campo: float, dt: float, vel := 2.0) -> void:
	_t += dt; _pos = _pos.lerp(o, 1.0 - exp(-dt * vel)); _olha = _olha.lerp(alvo, 1.0 - exp(-dt * vel * 1.4)); fov = lerpf(fov, campo, 1.0 - exp(-dt * vel)); if _pos.distance_to(_olha) > 0.1: look_at_from_position(_pos, _olha)
func corta_cinema(o: Vector3, alvo: Vector3, campo: float) -> void: _pos = o; _olha = alvo; fov = campo; look_at_from_position(o, alvo)
## voo livre do modo foto
func livre(mv: Vector3, giro: Vector2, dt: float) -> void:
	yaw = wrapf(yaw - giro.x, -PI, PI); pitch = clampf(pitch - giro.y, -1.5, 1.5); global_position = Mapa.colide(global_position + global_basis * mv * dt * 6.0, 0.25)[0]; global_basis = Basis.looking_at(frente(), Vector3.UP)
