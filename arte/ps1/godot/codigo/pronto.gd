class_name Pronto extends Node3D
# A fazenda nova: 3D em poucos polígonos com textura de foto. Câmera fixa, que só desliza um pouco com ele.
# No desenho do cenário Y vai para o fundo; aqui x = X0 + x e z = -y.
const X0 := 200.0
const COMECO := Vector2(X0 - .7, -6.6)
const ABERTURA := 40.1
const CAMERAS := [
	[Vector3(X0 - .3, 2.5, 1.2), Vector3(X0 - .2, 3.3, -24.0), ABERTURA, Rect2(X0 - 12, -9.6, 24, 9.6)],
	[Vector3(X0 + 3.7, 3.0, -5.3), Vector3(X0 - 3.0, 1.0, -14.6), ABERTURA, Rect2(X0 - 12, -16.2, 24, 6.6)],
	[Vector3(X0 + 6.4, 2.8, -15.2), Vector3(X0 - 4.6, 1.35, -21.4), ABERTURA, Rect2(X0 - 14, -26.6, 15.0, 10.4)],
	[Vector3(X0 + 1.2, 3.2, -9.0), Vector3(X0 + 8.5, 1.0, -24.0), ABERTURA, Rect2(X0 + 1.0, -26.6, 22, 10.4)],
	[Vector3(X0 + 8.4, 3.0, -18.8), Vector3(X0 + 11.6, 1.2, -38.0), ABERTURA, Rect2(X0 + 3, -45, 22, 18.4)]]
const MORTOS := [Vector2(X0 - 2.0, -12.6), Vector2(X0 + 1.4, -16.6), Vector2(X0 - 6.0, -19.4), Vector2(X0 - 9.0, -21.0), Vector2(X0 + 14.6, -36.6)]
const CASA := Vector2(X0 - 4.6, -25.0)                                          # canto da casa, virada 14 graus
const PATIO := [Rect2(-5.2, -7.2, 13.6, 4.4), Rect2(5.0, -7.2, 3.8, 5.7)]       # nas medidas da casa
const CLAREIRA := Rect2(X0 - 7.4, -13.0, 5.4, 3.7)
const TRATOR := [[X0 - 4.2, -11.65, 1.12], [X0 - 5.3, -11.0, .8], [X0 - 6.5, -10.35, .75]]
static var PORTA := para_mundo(Vector2(2.4, -3.1))                             # no pé da escada da varanda
static var FUNDOS := para_mundo(Vector2(10.2, 5.4))                            # a porta da cozinha, do lado direito
const ESTRADA := [Vector2(X0 + .4, -13.6), Vector2(X0 + .9, -14.6), Vector2(X0 + 3.4, -17.6), Vector2(X0 + 7.2, -20.6), Vector2(X0 + 10.6, -25.5), Vector2(X0 + 13.2, -32.0), Vector2(X0 + 15.4, -38.0)]
var tela: Node3D; static var relevo := PackedFloat32Array()

static func no_pronto(p: Vector2) -> bool: return p.x > 150.0
static func trilha(z: float) -> float: return X0 - 1.2 + 1.5 * sin((-z - 3.0) * .115)
static func da_casa(p: Vector2) -> Vector2: var d := Vector2(p.x - CASA.x, CASA.y - p.y); return d.rotated(deg_to_rad(14))
static func para_mundo(q: Vector2) -> Vector2: var d := q.rotated(-deg_to_rad(14)); return Vector2(CASA.x + d.x, CASA.y - d.y)
static func prende(p: Vector2) -> Vector2:
	var z := clampf(p.y, -19.0, -6.4); var c := trilha(z)
	var q := Vector2(clampf(p.x, c - 2.3, c + 2.3), z); if q == p: return p
	var melhor := q; var d := p.distance_squared_to(q); var e := 0.0
	q = p.clamp(CLAREIRA.position, CLAREIRA.end); if q == p: return p
	e = p.distance_squared_to(q); if e < d: d = e; melhor = q
	var u := da_casa(p)
	for r: Rect2 in PATIO:
		q = para_mundo(u.clamp(r.position, r.end)); e = p.distance_squared_to(q)
		if e < d: d = e; melhor = q
	for k in ESTRADA.size() - 1:
		var c2 := Geometry2D.get_closest_point_to_segment(p, ESTRADA[k], ESTRADA[k + 1]); q = c2 + (p - c2).limit_length(1.7); e = p.distance_squared_to(q)
		if e < d: d = e; melhor = q
	q = para_mundo(u.clamp(Vector2(9.7, -2.5), Vector2(14.6, 6.6)))
	return q if p.distance_squared_to(q) < d else melhor
static func altura(p: Vector2) -> float:
	if p.y >= 0 or p.y <= -26 or absf(p.x - X0) >= 12: return 0.0
	if relevo.is_empty(): le_relevo()
	var a := clampf((p.x - X0 - RX) / RP, 0, RN - 1.01); var b := clampf((-p.y - RY) / RP, 0, RM - 1.01)
	var i := int(a); var j := int(b); var k := j * RN + i
	return lerpf(lerpf(relevo[k], relevo[k + 1], a - i), lerpf(relevo[k + RN], relevo[k + RN + 1], a - i), b - j)
static var RX := 0.0; static var RY := 0.0; static var RP := 1.0; static var RN := 1; static var RM := 1
static func le_relevo() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://arte/pronto/fazenda_chao.json"))
	RX = d.x0; RY = d.y0; RP = d.passo; RN = int(d.nx); RM = int(d.ny); relevo = PackedFloat32Array(d.h)
static func solidos() -> Array:
	var L := [AABB(Vector3(X0 - 5.2, 0, -12.5), Vector3(1.9, 1.75, 1.7)), AABB(Vector3(X0 - 7.4, .3, -11.6), Vector3(2.4, 1.4, 1.7))]
	for k in 14:                                                               # a casa é torta para os eixos: vai em fatias
		var x := -4.1 + k; var frente := -.05 if x < .6 else 3.0 if x < 4.6 else -.9
		for f in 2: var p := para_mundo(Vector2(x, frente + .4 + f * 3.0)); L.append(AABB(Vector3(p.x - .5, 0, p.y - 3.0), Vector3(1.0, 7.0, 3.0)))
	L.append(AABB(Vector3(X0 + 12.6, 0, -47), Vector3(10, 6, 5)))                 # celeiro
	return L

const RECORTE := ["fileira", "milho0", "milho1", "milho2", "capim", "seca", "arvore0", "arvore1", "pinhal0", "pinhal1", "pinhal2", "serra2", "roda", "estrada", "trilha"]
const SERRA := {"pinhal0": .034, "pinhal1": .020, "pinhal2": .010, "serra2": .004}
var partes := {}; var montada := false
static var tintas := {}
func tinta(t: String) -> ShaderMaterial:
	if tintas.has(t):
		if not tintas[t] in Mundo.lista: Mundo.lista.append(tintas[t]); tintas[t].set_shader_parameter("grade", Mundo.tela)
		return tintas[t]
	var m := ShaderMaterial.new(); m.shader = load("res://codigo/%s.gdshader" % ("fazenda" if t in RECORTE else "fazenda_cheia")); m.set_shader_parameter("tex", load("res://arte/fazenda_ps1/%s.png" % ("fileira" if t == "base" else t.trim_suffix("_c"))))
	m.set_shader_parameter("grade", Mundo.tela); m.set_shader_parameter("neblina", Mundo.NEBLINA); m.set_shader_parameter("alcance", Vector2(9, 105 if t in ["celeiro", "telha_c", "caixote_c", "arvore0", "arvore1"] else 58)); m.set_shader_parameter("fundo", 1.0 if SERRA.has(t) else 0.0)
	Mundo.lista.append(m); tintas[t] = m; return m
func prepara() -> void:                                          # só carrega quando ele vai para a fazenda
	if montada: return
	montada = true; tela = MeshInstance3D.new(); add_child(tela); tela.position.x = X0
	for n: String in ["base", "c0", "c1", "c2", "c3", "c4"] + SERRA.keys():
		var o := MeshInstance3D.new(); o.mesh = load("res://arte/fazenda_ps1/%s.res" % n); tela.add_child(o); partes[n] = o
		for k in o.mesh.get_surface_count(): o.set_surface_override_material(k, tinta(o.mesh.surface_get_name(k)))
		if SERRA.has(n): o.position.z = -9
func mostra(i: int) -> void:
	if i < 0 and not montada: return
	prepara(); tela.visible = i >= 0
	for k in CAMERAS.size(): partes["c%d" % k].visible = k == i
var qual := -1; var desvio := 0.0; var volta := 0.0
## Desliza até 55 cm com ele e vira só o que precisa para não perder o homem. Mirando, fica parada.
func segue(cam: Camera3D, n: int, h: Vector2, dt: float, mirando: bool, largo: float) -> void:
	if mirando and n == qual: return
	var q: Array = CAMERAS[n]; var lado := (q[1] - q[0] as Vector3).cross(Vector3.UP).normalized(); var r: Rect2 = q[3]
	var quer := clampf(Vector2(lado.x, lado.z).dot(h - r.get_center()) * .10, -.55, .55); var gira := 0.0
	var a := Vector2(q[1].x - q[0].x, q[1].z - q[0].z).angle_to(h - Vector2(q[0].x, q[0].z) - Vector2(lado.x, lado.z) * quer); var folga := atan(tan(deg_to_rad(ABERTURA) / 2) * maxf(largo, Mundo.LARGO_MINIMO)) - .17; gira = -signf(a) * minf(.62, maxf(0, absf(a) - folga))
	if n != qual: qual = n; desvio = quer; volta = gira
	desvio = lerpf(desvio, quer, 1 - exp(-3 * dt)); volta = lerpf(volta, gira, 1 - exp(-4 * dt))
	for f in SERRA: partes[f].rotation.y = desvio * SERRA[f] / .55
	cam.position = q[0] + lado * desvio; cam.look_at(q[1] + lado * desvio * .55); cam.rotate_y(volta)
