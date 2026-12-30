class_name Casa extends Node3D
## A casa de madeira velha: tábuas sobrepostas, um telhado só, varanda na frente toda.
## X = de lado, Z = para a câmera. 1 = 1 metro. O corpo vai de x -6,9 a 2,3 e de z -3,2 a 0.
const D := 36.0                  # pontos de textura por metro
const PISO := .55                # altura do assoalho da varanda
const VARANDA := Rect2(-7.1, 0.0, 9.5, 1.44)
const ESCADA := Rect2(-2.45, 1.44, 1.2, .66)
var sts := {}

const CHAO_ALTO := .8                                            # nenhum chão do jogo passa daqui: acima disso o raio nem precisa perguntar
static func altura(p: Vector2) -> float:
	if Dentro.dentro(p): return 0.0
	if Pronto.no_pronto(p): return Pronto.altura(p)
	if VARANDA.has_point(p): return PISO
	if p.x >= ESCADA.position.x and p.x <= ESCADA.end.x and p.y >= VARANDA.end.y and p.y <= ESCADA.end.y: return PISO * (ESCADA.end.y - p.y) / ESCADA.size.y
	if Fazenda.VARANDA2.has_point(p): return Fazenda.PISO2
	var v := Fazenda.VARANDA2; var e := Fazenda.ESCADA2
	if p.x >= e.position.x and p.x <= e.end.x and p.y >= v.end.y and p.y <= e.end.y: return Fazenda.PISO2 * (e.end.y - p.y) / e.size.y
	return 0.0

func _ready() -> void:
	monta()
	for t in sts:
		var o := MeshInstance3D.new(); o.mesh = sts[t].commit()
		var tex: Texture2D
		if t == "vidro":
			var im := Image.create(1, 1, false, Image.FORMAT_RGB8); im.fill(Color("15181b")); tex = ImageTexture.create_from_image(im)
		else: tex = load("res://arte/casa/%s.png" % t)
		var mat := Mundo.material(tex); mat.set_shader_parameter("torta", .1); o.material_override = mat; add_child(o)
	sts = {}

func st(t: String) -> SurfaceTool:
	if not sts.has(t):
		var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); sts[t] = s
	return sts[t]
func tam(t: String) -> Vector2:
	if t == "porta": return Vector2(48 * 36.0 / 34.0, 102)
	if t == "vidro": return Vector2.ONE
	return Vector2(load("res://arte/casa/%s.png" % t).get_size())
# quadrilatero: a b c d em volta; u e v em metros
func quad(t: String, P: Array, nrm: Vector3, cor := 1.0, deita := false) -> void:
	var s := st(t); var e1: Vector3 = (P[1] - P[0]).normalized() if P[1].distance_to(P[0]) > .01 else (P[2] - P[3]).normalized(); var e2: Vector3 = nrm.cross(e1).normalized()
	if e2.y > 0: e2 = -e2
	var uv := []
	for p in P:
		var q := Vector2((p - P[0]).dot(e1), (p - P[0]).dot(e2))
		if deita: q = Vector2(q.y, q.x)
		uv.append(q * D / tam(t))
	for i in [0, 1, 2, 0, 2, 3]:
		s.set_color(Color(cor, cor, cor)); s.set_normal(nrm.normalized()); s.set_uv(uv[i]); s.add_vertex(P[i])
func caixa(t: String, c: Vector3, sz: Vector3, cor := 1.0, rot := 0.0, deita := false) -> void:
	var B := Basis(Vector3(0, 0, 1), rot); var h := sz / 2
	var v := func(x, y, z): return c + B * Vector3(x * h.x, y * h.y, z * h.z)
	quad(t, [v.call(-1,1,1), v.call(1,1,1), v.call(1,-1,1), v.call(-1,-1,1)], B * Vector3(0,0,1), cor, deita)
	quad(t, [v.call(1,1,-1), v.call(-1,1,-1), v.call(-1,-1,-1), v.call(1,-1,-1)], B * Vector3(0,0,-1), cor * .8, deita)
	quad(t, [v.call(1,1,1), v.call(1,1,-1), v.call(1,-1,-1), v.call(1,-1,1)], B * Vector3(1,0,0), cor * .85, deita)
	quad(t, [v.call(-1,1,-1), v.call(-1,1,1), v.call(-1,-1,1), v.call(-1,-1,-1)], B * Vector3(-1,0,0), cor * .85, deita)
	quad(t, [v.call(-1,1,-1), v.call(1,1,-1), v.call(1,1,1), v.call(-1,1,1)], B * Vector3(0,1,0), cor, deita)
# viga inclinada entre dois pontos
func viga(a: Vector3, b: Vector3, g: Vector2, t := "escura") -> void:
	var z := (b - a).normalized(); var x := Vector3.UP.cross(z).normalized() * g.x / 2; var y := z.cross(x).normalized() * g.y / 2
	for k in [[x, y], [y, -x], [-x, -y], [-y, x]]:
		var n: Vector3 = k[0]; var l: Vector3 = k[1]
		quad(t, [a + n + l, b + n + l, b + n - l, a + n - l], n.normalized(), .95, true)
var RT := RandomNumberGenerator.new()
# tabuas sobrepostas: cada uma sai da parede na borda de baixo
func forra(o: Vector3, dir: Vector3, nrm: Vector3, larg: float, de: float, ate: float, cor: float, empena := false) -> void:
	var s := st("lisa"); var passo := 8.0 / D; var y := de; var i := int(RT.randi() % 8)
	while y < ate - .03:
		var alto := minf(passo, ate - y); var i0 := 0.0; var i1 := 0.0
		if empena:
			i0 = larg * .5 * (y - de) / (ate - de); i1 = larg * .5 * (y + alto - de) / (ate - de)
		var cortes: Array = [0.0, 1.0]
		if not empena and RT.randf() < .6: cortes = [0.0, RT.randf_range(.25, .75), 1.0]
		for k in cortes.size() - 1:
			var u0 := lerpf(i0, larg - i0, cortes[k]) + (.006 if k > 0 else 0.0); var u1 := lerpf(i0, larg - i0, cortes[k+1])
			var t0 := lerpf(i1, larg - i1, cortes[k]) + (.006 if k > 0 else 0.0); var t1 := lerpf(i1, larg - i1, cortes[k+1])
			var sai := nrm * RT.randf_range(.085, .1); var torto0 := Vector3.UP * RT.randf_range(-.035, .008); var torto1 := Vector3.UP * RT.randf_range(-.035, .008)
			var bt0: Vector3 = o + dir * t0 + Vector3.UP * (y + alto) + nrm * .012
			var bt1: Vector3 = o + dir * t1 + Vector3.UP * (y + alto) + nrm * .012
			var bb1: Vector3 = o + dir * u1 + Vector3.UP * y + sai + torto1
			var bb0: Vector3 = o + dir * u0 + Vector3.UP * y + sai + torto0
			var du := RT.randf() * 3.0; var v0 := (i % 8) / 8.0; var v1 := v0 + 1.0 / 8.0; var W := 160.0 / D
			var P := [bt0, bt1, bb1, bb0]; var U := [Vector2(du + t0 / W, v0), Vector2(du + t1 / W, v0), Vector2(du + u1 / W, v1), Vector2(du + u0 / W, v1)]
			var c := cor * RT.randf_range(.9, 1.06)
			for j in [0, 1, 2, 0, 2, 3]:
				s.set_color(Color(c, c, c)); s.set_normal(nrm); s.set_uv(U[j]); s.add_vertex(P[j])
			# borda de baixo, na sombra
			var F0: Vector3 = o + dir * u0 + Vector3.UP * y + torto0; var F1: Vector3 = o + dir * u1 + Vector3.UP * y + torto1
			quad("escura", [bb0, bb1, F1, F0], Vector3(0,-1,0) + nrm * .01, .3)
			quad("escura", [bb1, bb0, F0, F1], Vector3(0,-1,0) + nrm * .01, .3)
		y += passo; i += 1
func em_pe(x: float, z0: float, z1: float, base: float, beiral: float, cume: float, lado: float) -> void:
	var meio := (z0 + z1) / 2; var passo := 8.0 / D; var z := z1
	var alt := func(v): return lerpf(cume, beiral, absf(v - meio) / absf(z0 - meio))
	var xf := x - lado * .03
	quad("escura", [Vector3(xf,beiral,z0), Vector3(xf,beiral,z1), Vector3(xf,base,z1), Vector3(xf,base,z0)], Vector3(lado,0,0), .35)
	quad("escura", [Vector3(xf,cume,meio), Vector3(xf,cume,meio), Vector3(xf,beiral,z1), Vector3(xf,beiral,z0)], Vector3(lado,0,0), .35)
	while z < z0 - .01:
		var f := minf(z + passo, z0); var xx := x + lado * RT.randf_range(0.0, .025); var pe := base + RT.randf_range(0.0, .06)
		var a := f if lado < 0 else z; var b := z if lado < 0 else f
		a = z if lado < 0 else f; b = f if lado < 0 else z
		var P := [Vector3(xx, alt.call(a), a), Vector3(xx, alt.call(b), b), Vector3(xx, pe, b), Vector3(xx, pe, a)]
		var st0 := st("lisa"); var v0 := float(RT.randi() % 8) / 8.0; var u0 := RT.randf() * 3.0; var c := RT.randf_range(.8, 1.08)
		var U := []
		for k in 4: U.append(Vector2(u0 + P[k].y * D / 160.0, v0 + (0.0 if k == 0 or k == 3 else 1.0 / 8.0)))
		for k in [0,1,2,0,2,3]:
			st0.set_color(Color(c,c,c)); st0.set_normal(Vector3(lado,0,0)); st0.set_uv(U[k]); st0.add_vertex(P[k])
		z = f
func monta() -> void:
	RT.seed = 3
	var x0 := -6.9; var x1 := 2.3; var W := x1 - x0; var cx := (x0 + x1) / 2
	var y0 := .55; var y1 := 2.85; var F := 0.0; var A := -3.2; var cume := 4.35; var zc := (F + A) / 2
	# base de pedra
	quad("pedra", [Vector3(x0,y0,F), Vector3(x1,y0,F), Vector3(x1,0,F), Vector3(x0,0,F)], Vector3(0,0,1), .75)
	quad("pedra", [Vector3(x0,y0,A), Vector3(x0,y0,F), Vector3(x0,0,F), Vector3(x0,0,A)], Vector3(-1,0,0))
	quad("pedra", [Vector3(x1,y0,F), Vector3(x1,y0,A), Vector3(x1,0,A), Vector3(x1,0,F)], Vector3(1,0,0))
	quad("pedra", [Vector3(x1,y0,A), Vector3(x0,y0,A), Vector3(x0,0,A), Vector3(x1,0,A)], Vector3(0,0,-1), .8)
	forra(Vector3(x1,0,A), Vector3(-1,0,0), Vector3(0,0,-1), W, y0, y1, .85)
	# paredes: frente e direita deitadas, esquerda em pe
	forra(Vector3(x0,0,F), Vector3(1,0,0), Vector3(0,0,1), W, y0, y1, .92)
	forra(Vector3(x1,0,F), Vector3(0,0,-1), Vector3(1,0,0), F - A, y0, y1, 1.0)
	forra(Vector3(x1,0,F), Vector3(0,0,-1), Vector3(1,0,0), F - A, y1, cume, 1.0, true)
	em_pe(x0, F, A, y0, y1, cume, -1.0)
	for x in [x0, x1]:
		for z in [F, A]: caixa("escura", Vector3(x, (y0+y1)/2, z), Vector3(.16, y1-y0, .16), 1.15, 0, true)
	# um telhado so
	var bx0 := x0 - .28; var bx1 := x1 + .28
	quad("ripa", [Vector3(bx0,cume+.08,zc), Vector3(bx1,cume+.08,zc), Vector3(bx1,y1-.06,F+.3), Vector3(bx0,y1-.06,F+.3)], Vector3(0,1,1))
	quad("ripa", [Vector3(bx1,cume+.08,zc), Vector3(bx0,cume+.08,zc), Vector3(bx0,y1-.06,A-.3), Vector3(bx1,y1-.06,A-.3)], Vector3(0,1,-1), .8)
	for x in [bx0, bx1]:
		for z in [F+.3, A-.3]:
			var a := Vector3(x, cume+.04, zc); var b := Vector3(x, y1-.1, z)
			viga(a, b, Vector2(.09, .13))
	# varanda na frente toda
	quad("ripa", [Vector3(bx0-.05,y1,F+.22), Vector3(bx1+.05,y1,F+.22), Vector3(bx1+.05,2.4,1.65), Vector3(bx0-.05,2.4,1.65)], Vector3(0,1,.4), 1.05)
	caixa("escura", Vector3(cx,2.36,1.6), Vector3(bx1-bx0+.1,.1,.1), .8)
	caixa("escura", Vector3(cx,y0-.06,.72), Vector3(W+.2,.12,1.44), 1.2)
	for x in [x0+.05, -4.9, -2.9, -.85, .65, x1-.05]:
		caixa("escura", Vector3(x,(y0+2.35)/2,1.36), Vector3(.12,2.35-y0,.12), 1.05, 0, true)
		caixa("escura", Vector3(x,.22,1.3), Vector3(.24,.44,.2), .8, 0, true)
	for i in 3: caixa("escura", Vector3(-1.85, y0-.14-i*.17, 1.55+i*.22), Vector3(1.1,.07,.24), 1.1)
	for s in [-2.3, -1.4]: caixa("escura", Vector3(s,.24,1.75), Vector3(.08,.5,.55), .8)
	# porta vermelha
	caixa("escura", Vector3(-1.85,1.55,.09), Vector3(1.06,2.02,.05), 1.2, 0, true)
	caixa("porta", Vector3(-1.85,1.51,.12), Vector3(.86,1.92,.04))
	# porta solta do galpao
	caixa("vidro", Vector3(-4.3,1.55,.11), Vector3(.7,1.94,.02))
	var g := -.05
	for i in 4: caixa("lisa", Vector3(-4.43+i*.23,1.52+(i%2)*.03,.2), Vector3(.21,1.9-(i%3)*.07,.05), 1.2 - (i%2)*.14, g, true)
	for y in [1.15, 2.15]: caixa("escura", Vector3(-4.09-(y-1.5)*g,y,.25), Vector3(1.0,.13,.04), 1.3, g)
	# janelas
	for x in [-5.9, -3.1, .9]:
		caixa("escura", Vector3(x,1.7,.1), Vector3(.86,1.06,.06), 1.2, 0, true)
		caixa("vidro", Vector3(x,1.7,.14), Vector3(.66,.86,.02))
		caixa("escura", Vector3(x,1.7,.16), Vector3(.05,.86,.02), 1.1, 0, true); caixa("escura", Vector3(x,1.7,.16), Vector3(.66,.05,.02), 1.1)
	for i in 2: caixa("lisa", Vector3(-5.9,1.52+i*.38,.19), Vector3(1.02,.14,.03), 1.25, .22 - i*.38)
	# janela lateral, sotao e escada
	caixa("vidro", Vector3(x1+.09,1.75,-.85), Vector3(.02,.86,.62))
	for z in [-.5, -1.2]: caixa("escura", Vector3(x1+.11,1.75,z), Vector3(.05,1.02,.1), 1.2, 0, true)
	for y in [1.27, 2.23]: caixa("escura", Vector3(x1+.11,y,-.85), Vector3(.05,.1,.8), 1.2)
	for i in 3: caixa("escura", Vector3(x1+.11,3.25,zc-.24+i*.24), Vector3(.05,.82,.22), 1.45, 0, true)
	var pe := Vector3(x1+.55, 0, -.95); var topo := Vector3(x1+.17, 2.75, -1.35)
	for dz in [-.26, .26]:
		var a := pe + Vector3(0,0,dz); var b := topo + Vector3(0,0,dz)
		viga(a, b, Vector2(.07, .07))
	for i in 8: caixa("escura", pe.lerp(topo, (i+.6)/8.5), Vector3(.07,.05,.52), 1.4)
	# chamine
	caixa("tijolo", Vector3(-4.6,3.7,-2.3), Vector3(.52,2.5,.52)); caixa("tijolo", Vector3(-4.6,5.0,-2.3), Vector3(.64,.14,.64), .85)
