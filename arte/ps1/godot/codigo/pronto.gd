class_name Pronto extends Node3D
# Cenário pronto: cada câmera é uma imagem; o herói e os zumbis andam em 3D dentro dela.
# No desenho do cenário Y vai para o fundo; aqui x = X0 + x e z = -y.
const X0 := 200.0
const COMECO := Vector2(X0 - .7, -6.6)
const ABERTURA := 40.1
const CAMERAS := [
	[Vector3(X0 - .3, 2.5, 1.2), Vector3(X0 - .2, 3.3, -24.0), ABERTURA, Rect2(X0 - 12, -9.6, 24, 9.6)],
	[Vector3(X0 + 3.0, 2.9, -6.6), Vector3(X0 - 3.2, 1.0, -14.6), ABERTURA, Rect2(X0 - 12, -16.2, 24, 6.6)],
	[Vector3(X0 + 6.4, 2.8, -15.2), Vector3(X0 - 4.6, 1.35, -21.4), ABERTURA, Rect2(X0 - 14, -30, 28, 13.8)]]
const MORTOS := [Vector2(X0 - 2.0, -12.6), Vector2(X0 + 1.4, -16.6), Vector2(X0 - 6.0, -19.4), Vector2(X0 - 9.0, -21.0)]
const CASA := Vector2(X0 - 4.6, -25.0)                                          # canto da casa, virada 14 graus
const PATIO := [Rect2(-5.2, -7.2, 13.6, 4.4), Rect2(5.0, -7.2, 3.8, 5.7)]       # nas medidas da casa
const CLAREIRA := Rect2(X0 - 7.4, -13.0, 5.4, 3.7)
const TRATOR := [[X0 - 4.2, -11.65, 1.12], [X0 - 5.3, -11.0, .8], [X0 - 6.5, -10.35, .75]]
static var PORTA := para_mundo(Vector2(-1.6, -3.0))                            # em frente à varanda
var fundos: Array = []; var tela: MeshInstance3D; static var relevo := {}

static func no_pronto(p: Vector2) -> bool: return p.x > 150.0
static func trilha(z: float) -> float: return X0 - 1.2 + 1.5 * sin((-z - 3.0) * .115)
static func da_casa(p: Vector2) -> Vector2: var d := Vector2(p.x - CASA.x, CASA.y - p.y); return d.rotated(deg_to_rad(14))
static func para_mundo(q: Vector2) -> Vector2: var d := q.rotated(-deg_to_rad(14)); return Vector2(CASA.x + d.x, CASA.y - d.y)
static func prende(p: Vector2) -> Vector2:
	var z := clampf(p.y, -19.0, -5.8); var c := trilha(z)
	var L := [Vector2(clampf(p.x, c - 2.3, c + 2.3), z), p.clamp(CLAREIRA.position, CLAREIRA.end)]
	for r in PATIO: L.append(para_mundo(da_casa(p).clamp(r.position, r.end)))
	var melhor := p; var d := INF
	for q in L: if p.distance_squared_to(q) < d: d = p.distance_squared_to(q); melhor = q
	return melhor
static func altura(p: Vector2) -> float:
	if relevo.is_empty(): relevo = JSON.parse_string(FileAccess.get_file_as_string("res://arte/pronto/fazenda_chao.json"))
	var a: float = clampf((p.x - X0 - relevo.x0) / relevo.passo, 0, relevo.nx - 1.01); var b: float = clampf((-p.y - relevo.y0) / relevo.passo, 0, relevo.ny - 1.01)
	var i := int(a); var j := int(b); var n := int(relevo.nx); var H: Array = relevo.h
	return lerpf(lerpf(H[j * n + i], H[j * n + i + 1], a - i), lerpf(H[(j + 1) * n + i], H[(j + 1) * n + i + 1], a - i), b - j)
static func solidos() -> Array:
	var L := [AABB(Vector3(X0 - 5.2, 0, -12.5), Vector3(1.9, 1.75, 1.7)), AABB(Vector3(X0 - 7.4, .3, -11.6), Vector3(2.4, 1.4, 1.7))]
	for k in 10:                                                               # a casa é torta para os eixos: vai em fatias
		var frente := -.9 if k >= 5 else -.05; var p := para_mundo(Vector2(-4.1 + k, frente + .55)); L.append(AABB(Vector3(p.x - .5, 0, p.y - 4.0), Vector3(1.0, 7.0, 4.0)))
	return L

func _ready() -> void:
	tela = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE; tela.mesh = q; tela.extra_cull_margin = 16000; tela.visible = false; add_child(tela)
	for i in CAMERAS.size():
		var m := ShaderMaterial.new(); m.shader = load("res://codigo/pronto.gdshader")
		m.set_shader_parameter("tex", load("res://arte/pronto/fazenda_%d.png" % i)); m.set_shader_parameter("longe", load("res://arte/pronto/fazenda_%d_z.png" % i))
		m.set_shader_parameter("meia", tan(deg_to_rad(ABERTURA) / 2)); fundos.append(m); Mundo.lista.append(m)
func mostra(i: int) -> void:
	tela.visible = i >= 0
	if i >= 0: tela.material_override = fundos[i]
