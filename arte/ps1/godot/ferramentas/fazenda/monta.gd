extends Node3D
# A fazenda nova em poucos poligonos, com textura de foto pequena. Quem usa e o assa.gd.
var S := {}; var R := RandomNumberGenerator.new(); var M := Transform3D.IDENTITY; var tris := 0
func st(t: String) -> SurfaceTool:
	if not S.has(t): var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); S[t] = s
	return S[t]
func quad(t: String, P: Array, U: Array, C: Array, nv = null) -> void:
	var s := st(t); var n: Vector3 = nv if nv != null else (P[1] - P[0]).cross(P[3] - P[0]).normalized() if P[0] != P[1] else (P[2] - P[0]).cross(P[3] - P[0]).normalized()
	for k in [0, 1, 2, 0, 2, 3]: var c: float = C[k]; s.set_color(Color(c, c, c)); s.set_uv(U[k]); s.set_normal((M.basis * n).normalized()); s.add_vertex(M * P[k])
	tris += 2
# coordenadas da casa: x para o lado, y para cima, z = -fundo
func p3(x: float, y: float, z: float) -> Vector3: return Vector3(x, z, -y)
# parede dividida em pedacos; base e beiral mais escuros. o = canto, d = direcao, n = para fora
func parede(t: String, o: Vector3, d: Vector3, n: Vector3, larg: float, h0: float, h1: float, tam: float, meio := -1.0, cume := 0.0) -> void:
	var nx := int(ceil(larg / 1.6)); var L := [h0]; var y := h0
	while y < h1 - .1: y = minf(y + 1.5, h1); L.append(y)
	for j in L.size() - 1:
		for i in nx:
			var a := larg * i / nx; var b := larg * (i + 1) / nx; var P := []; var U := []; var C := []
			for q in [[a, L[j + 1]], [b, L[j + 1]], [b, L[j]], [a, L[j]]]: P.append(o + d * q[0] + Vector3.UP * q[1]); U.append(Vector2(q[0], -q[1]) / tam); C.append(.62 if q[1] < h0 + .1 else .80 if q[1] > h1 - .1 and meio < 0 else 1.0)
			quad(t, P, U, C, n)
	if meio >= 0.0:
		for i in nx:
			var a := larg * i / nx; var b := larg * (i + 1) / nx; var fa := h1 + (cume - h1) * (1 - absf(a / larg * 2 - 1)); var fb := h1 + (cume - h1) * (1 - absf(b / larg * 2 - 1))
			var P := []; var U := []; var C := [.7, .7, 1.0, 1.0]
			for q in [[a, fa], [b, fb], [b, h1], [a, h1]]: P.append(o + d * q[0] + Vector3.UP * q[1]); U.append(Vector2(q[0], -q[1]) / tam)
			quad(t, P, U, C, n)
func caixa(t: String, c: Vector3, s: Vector3, cor := 1.0, B := Basis.IDENTITY, tam := 1.0, cheia := false) -> void:
	var h := s / 2
	for f in [[Vector3(1,0,0), Vector3(0,1,0), Vector3(0,0,1)], [Vector3(-1,0,0), Vector3(0,1,0), Vector3(0,0,-1)], [Vector3(0,0,-1), Vector3(0,1,0), Vector3(1,0,0)], [Vector3(0,0,1), Vector3(0,1,0), Vector3(-1,0,0)], [Vector3(1,0,0), Vector3(0,0,-1), Vector3(0,1,0)], [Vector3(1,0,0), Vector3(0,0,1), Vector3(0,-1,0)]]:
		var u: Vector3 = f[0] * h; var v: Vector3 = f[1] * h; var n: Vector3 = f[2] * h; var lu := u.length() * 2 / tam; var lv := v.length() * 2 / tam
		var U := [Vector2(0,0), Vector2(lu,0), Vector2(lu,lv), Vector2(0,lv)]
		if cheia: U = [Vector2(0,0), Vector2(1,0), Vector2(1,1), Vector2(0,1)]
		elif lv > lu * 1.5: U = [Vector2(0,0), Vector2(0,lu), Vector2(lv,lu), Vector2(lv,0)]
		quad(t, [c + B * (n - u + v), c + B * (n + u + v), c + B * (n + u - v), c + B * (n - u - v)], U, [cor, cor, cor * .85, cor * .85], B * f[2])
func tubo(t: String, a: Vector3, b: Vector3, ra: float, rb: float, N := 8, cor := 1.0, rep := 1.0) -> void:
	var d := (b - a).normalized(); var u := d.cross(Vector3.UP if absf(d.y) < .9 else Vector3.RIGHT).normalized(); var w := d.cross(u)
	for k in N:
		var x := TAU * k / N; var y := TAU * (k + 1) / N; var A := u * cos(x) + w * sin(x); var B := u * cos(y) + w * sin(y)
		quad(t, [b + A * rb, b + B * rb, a + B * ra, a + A * ra], [Vector2(float(k) / N * 2, 0), Vector2(float(k + 1) / N * 2, 0), Vector2(float(k + 1) / N * 2, rep), Vector2(float(k) / N * 2, rep)], [cor, cor, cor, cor], (A + B).normalized())
		quad(t, [b, b + A * rb, b + B * rb, b], [Vector2(.5,.5), Vector2(.5+cos(x)*.4,.5+sin(x)*.4), Vector2(.5+cos(y)*.4,.5+sin(y)*.4), Vector2(.5,.5)], [cor, cor, cor, cor], d)
func janela(o: Vector3, d: Vector3, n: Vector3, w: float, h: float, ripa := 0.0) -> void:
	var c := o + n * .05; var u := d * (w / 2 + .1); var v := Vector3.UP * (h / 2 + .12)
	quad("janela", [c - u + v, c + u + v, c + u - v, c - u - v], [Vector2(0,0), Vector2(1,0), Vector2(1,1), Vector2(0,1)], [1.0, 1.0, .9, .9], n)
	var B := Basis(d, Vector3.UP, n)
	caixa("tabua", c + Vector3.UP * (h / 2 + .17) + n * .05, Vector3(w + .42, .13, .16), 1.0, B, 1.6); caixa("tabua", c - Vector3.UP * (h / 2 + .15) + n * .07, Vector3(w + .42, .10, .22), 1.05, B, 1.6)
	if ripa != 0.0: caixa("tabua", c + n * .08, Vector3(w + .62, .20, .04), 1.25, B * Basis(Vector3(0,0,1), ripa), 1.3)
func telhado(cx: float, y0: float, y1: float, meia: float, hp: float, hc: float) -> void:
	var ab := .42; var q := (meia + ab) / meia; var zb := hc - (hc - hp) * q; var nz := int(ceil((y1 - y0 + .7) / 1.8)); var comp := Vector2(meia + ab, hc - zb).length()
	for s: float in [-1.0, 1.0]:
		var n := Vector3(s * (hc - hp), meia, 0).normalized()
		for i in nz:
			var a := lerpf(y0 - .38, y1 + .32, float(i) / nz); var b := lerpf(y0 - .38, y1 + .32, float(i + 1) / nz); var cede := [0.0, 0.0]
			for j in 3:
				var f := j / 3.0; var g := (j + 1) / 3.0; var pt := func(y, k): return p3(cx + s * (meia + ab) * k, y, lerpf(hc + .1, zb + .1, k) - .07 * sin(k * PI) * absf(sin(y * 1.1)))
				quad("telha", [pt.call(a, f), pt.call(b, f), pt.call(b, g), pt.call(a, g)], [Vector2(a, comp * f) / 2.6, Vector2(b, comp * f) / 2.6, Vector2(b, comp * g) / 2.6, Vector2(a, comp * g) / 2.6], [1.0, 1.0, .95, .95], n)
		for yy in [y0 - .38, y1 + .32]:                       # tabua da beira
			var A := p3(cx, yy, hc + .12); var B := p3(cx + s * (meia + ab), yy, zb + .12); var c := (A + B) / 2 - Vector3.UP * .10; caixa("tabua", c, Vector3((B - A).length(), .24, .07), 1.0, Basis(Vector3(0,0,1), atan2(B.y - A.y, B.x - A.x)), 1.6)
	caixa("tabua", p3(cx, (y0 + y1) / 2, hc + .15), Vector3(.22, .10, y1 - y0 + .7), .8, Basis.IDENTITY, 1.6)
func ala(x0: float, x1: float, y0: float, y1: float, hp: float, hc: float) -> void:
	var t := 3.7
	parede("parede", p3(x0, y0, 0), Vector3.RIGHT, Vector3(0,0,1), x1 - x0, .05, hp, t, 0.0, hc)
	parede("parede", p3(x1, y0, 0), Vector3(0,0,-1), Vector3.RIGHT, y1 - y0, .05, hp, t); parede("parede", p3(x0, y1, 0), Vector3(0,0,1), Vector3.LEFT, y1 - y0, .05, hp, t)
	for x in [x0, x1]: caixa("tabua", p3(x, y0, hp / 2), Vector3(.22, hp, .22), 1.05, Basis.IDENTITY, 1.5)
	telhado((x0 + x1) / 2, y0, y1, (x1 - x0) / 2, hp, hc)
func casa() -> void:
	var F := Vector3(0,0,1); var X := Vector3.RIGHT; var base := Transform3D(Basis(Vector3.UP, deg_to_rad(-14)), p3(-4.6, 25, 0)); M = base
	ala(-4.6, .6, 0, 8.5, 4.9, 7.7); ala(4.6, 9.0, -.9, 7.0, 4.7, 7.2)
	parede("parede", p3(.6, 3.0, 0), X, F, 4.0, .05, 4.7, 3.7)                       # corpo do meio
	for s: float in [0.0]:
		var n := Vector3(0, .85, .5).normalized()
		for i in 3: var a := .2 + i * 1.55; var b := a + 1.55; quad("telha", [p3(a, 5.6, 6.9), p3(b, 5.6, 6.9), p3(b, 2.6, 4.6), p3(a, 2.6, 4.6)], [Vector2(a, 0) / 2.6, Vector2(b, 0) / 2.6, Vector2(b, 3.8) / 2.6, Vector2(a, 3.8) / 2.6], [.9, .9, .8, .8], n)
	for q in [[-3.15, 4.05, .3], [-.85, 4.05, 0.0], [-3.15, 1.8, 0.0]]: janela(p3(q[0], 0, q[1]), X, F, .85, 1.45, q[2])
	janela(p3(6.8, -.9, 4.9), X, F, .95, 1.35, .28); janela(p3(6.8, -.9, 1.75), X, F, .95, 1.5, -.22)
	for q in [[2.4, 4.0], [5.3, 4.0], [5.0, 1.7]]: janela(p3(9.0, q[0] - .9, q[1]), Vector3(0,0,-1), X, .85, 1.35, 0.0)
	janela(p3(3.7, 3.0, 3.6), X, F, .8, 1.2)
	quad("porta", [p3(1.4, 2.95, 2.55), p3(2.45, 2.95, 2.55), p3(2.45, 2.95, .45), p3(1.4, 2.95, .45)], [Vector2(0,0), Vector2(1,0), Vector2(1,1), Vector2(0,1)], [.9, .9, .8, .8], F)
	quad("porta", [p3(9.06, 4.9, 2.2), p3(9.06, 5.9, 2.2), p3(9.06, 5.9, .06), p3(9.06, 4.9, .06)], [Vector2(0,0), Vector2(1,0), Vector2(1,1), Vector2(0,1)], [.9, .9, .8, .8], Vector3.RIGHT); caixa("tabua", p3(9.08, 5.4, 2.28), Vector3(.1, .14, 1.3), 1.0, Basis.IDENTITY, 1.6); caixa("tabua", p3(9.5, 5.4, .06), Vector3(.8, .12, 1.3), 1.0, Basis.IDENTITY, 1.6)
	for yy in [4.84, 5.96]: caixa("tabua", p3(9.08, yy, 1.1), Vector3(.1, 2.3, .12), 1.0, Basis.IDENTITY, 1.6)
	# varanda
	for i in 6: var a := -5.0 + i * 1.6; var b := a + 1.6; quad("telha", [p3(a, .02, 3.35), p3(b, .02, 3.35), p3(b, -2.4, 2.75), p3(a, -2.4, 2.75)], [Vector2(a, 0) / 2.6, Vector2(b, 0) / 2.6, Vector2(b, 2.5) / 2.6, Vector2(a, 2.5) / 2.6], [.85, .85, 1.05, 1.05], Vector3(0, .97, .24))
	quad("telha", [p3(.6, 3.0, 3.6), p3(4.6, 3.0, 3.6), p3(4.6, 0, 3.35), p3(.6, 0, 3.35)], [Vector2(0,0), Vector2(1.5,0), Vector2(1.5,1.1), Vector2(0,1.1)], [.8,.8,.85,.85], Vector3.UP)
	caixa("tabua", p3(-.2, -2.32, 2.68), Vector3(9.5, .18, .1), .95, Basis.IDENTITY, 1.6)
	for x in [-4.7, -2.4, -.1, 2.1, 4.35]: caixa("tabua", p3(x, -2.2, 1.5), Vector3(.17, 2.4, .17), 1.0, Basis(Vector3(0,0,1), R.randf_range(-.03, .03)), 1.5)
	for i in 6: var a := -4.8 + i * 1.55; var b := a + 1.55; quad("piso", [p3(a, 0, .45), p3(b, 0, .45), p3(b, -2.4, .45), p3(a, -2.4, .45)], [Vector2(0, a) / 1.6, Vector2(0, b) / 1.6, Vector2(1.5, b / 1.6), Vector2(1.5, a / 1.6)], [.45, .45, .95, .95], Vector3.UP)
	quad("piso", [p3(.6, 3, .45), p3(4.6, 3, .45), p3(4.6, 0, .45), p3(.6, 0, .45)], [Vector2(0,0), Vector2(0,2.5), Vector2(1.8,2.5), Vector2(1.8,0)], [.35,.35,.45,.45], Vector3.UP)
	caixa("tabua", p3(-.2, -2.42, .27), Vector3(9.4, .32, .06), .7, Basis.IDENTITY, 1.6)
	for s in 3: caixa("tabua", p3(2.6, -2.62 - s * .3, .36 - s * .14), Vector3(1.6, .07, .32), 1.1, Basis.IDENTITY, 1.6)
	caixa("tijolo", p3(.1, 5.0, 7.4), Vector3(.85, 3.4, .85), 1.0, Basis.IDENTITY, 1.7); caixa("tijolo", p3(.1, 5.0, 9.05), Vector3(1.0, .22, 1.0), .8, Basis.IDENTITY, 1.7)
	caixa("tijolo", p3(3.6, 5.4, 7.2), Vector3(.8, 2.6, .8), .95, Basis.IDENTITY, 1.7); caixa("tijolo", p3(3.6, 5.4, 8.5), Vector3(.94, .2, .94), .8, Basis.IDENTITY, 1.7)
	caixa("caixote", p3(-1.6, -1.2, .8), Vector3(.7, .7, .7), 1.0, Basis(Vector3.UP, .3), 1.0, true); caixa("caixote", p3(3.5, -1.0, .75), Vector3(.6, .6, .6), .9, Basis(Vector3.UP, -.2), 1.0, true)
	M = Transform3D.IDENTITY
func celeiro() -> void:
	M = Transform3D(Basis(Vector3.UP, deg_to_rad(24)), p3(17.5, 43, 0)); var pr := [[0.0, 8.2], [2.6, 7.0], [4.75, 4.1]]
	parede("celeiro", p3(-4.75, 0, 0), Vector3.RIGHT, Vector3(0,0,1), 9.5, 0, 4.1, 2.6); parede("celeiro", p3(-4.75, 13, 0), Vector3(0,0,1), Vector3.LEFT, 13, 0, 4.1, 2.6)
	quad("celeiro", [p3(-2.6,0,7), p3(2.6,0,7), p3(4.75,0,4.1), p3(-4.75,0,4.1)], [Vector2(-1,-2.7), Vector2(1,-2.7), Vector2(1.8,-1.6), Vector2(-1.8,-1.6)], [.9,.9,.9,.9], Vector3(0,0,1)); quad("celeiro", [p3(0,0,8.2), p3(0,0,8.2), p3(2.6,0,7), p3(-2.6,0,7)], [Vector2(0,-3.1), Vector2(0,-3.1), Vector2(1,-2.7), Vector2(-1,-2.7)], [.8,.8,.9,.9], Vector3(0,0,1))
	for s: float in [-1.0, 1.0]: caixa("celeiro", p3(s * 4.72, 6.5, 4.05), Vector3(.18, .5, 13.4), .7)
	caixa("caixote_c", p3(0, -.05, 1.65), Vector3(2.8, 3.3, .1), .62, Basis.IDENTITY, 1.0, true)
	for s: float in [-1.0, 1.0]: for k in 2: var a: Array = pr[k]; var b: Array = pr[k + 1]; quad("telha_c", [p3(s*a[0],-.4,a[1]+.1), p3(s*a[0],13.3,a[1]+.1), p3(s*(b[0]+.1),13.3,b[1]+.05), p3(s*(b[0]+.1),-.4,b[1]+.05)], [Vector2(0,k), Vector2(5,k), Vector2(5,k+1.2), Vector2(0,k+1.2)], [1,1,1,1], Vector3(s*(a[1]-b[1]), b[0]-a[0], 0).normalized())
	M = Transform3D.IDENTITY
func trator() -> void:
	# x para a frente do trator
	M = Transform3D(Basis(Vector3.UP, deg_to_rad(-150)).scaled(Vector3.ONE * .90), p3(-5.0, 11.2, 0))
	var roda := func(cx, cz, r, l):
		var N := 14; var c := Vector3(cx, r - .05, cz)
		for k in N:
			var a := TAU * k / N; var b := TAU * (k + 1) / N; var A: Vector3 = Vector3(cos(a), sin(a), 0) * r; var B: Vector3 = Vector3(cos(b), sin(b), 0) * r; var h := Vector3(0, 0, l / 2)
			quad("banda", [c + A - h, c + B - h, c + B + h, c + A + h], [Vector2(k * .5, 0), Vector2(k * .5 + .5, 0), Vector2(k * .5 + .5, 1), Vector2(k * .5, 1)], [1.0,1.0,1.0,1.0], (A + B).normalized())
		for s: float in [-1.0, 1.0]:
			var u := Vector3(r, 0, 0); var v := Vector3(0, r, 0); var z := Vector3(0, 0, s * l / 2); quad("roda", [c - u + v + z, c + u + v + z, c + u - v + z, c - u - v + z], [Vector2(0,0), Vector2(1,0), Vector2(1,1), Vector2(0,1)], [1.05,1.05,.9,.9], Vector3(-.3, .5, s).normalized())
			tubo("ferrugem", c + z * .9, c + z * 1.25, r * .17, r * .13, 6, .9)
	for s: float in [-1.0, 1.0]: roda.call(-.75, s * .78, .80, .40); roda.call(1.55, s * .52, .42, .22)
	# capo de oito lados, com a grade na frente
	var perfil := [Vector2(-.28, .86), Vector2(-.30, 1.36), Vector2(-.17, 1.58), Vector2(.17, 1.58), Vector2(.30, 1.36), Vector2(.28, .86)]
	for k in 5:
		var a: Vector2 = perfil[k]; var b: Vector2 = perfil[k + 1]; var d := b - a; quad("ferrugem", [Vector3(.05, b.y, b.x), Vector3(1.86, b.y - .04, b.x * .92), Vector3(1.86, a.y - .04, a.x * .92), Vector3(.05, a.y, a.x)], [Vector2(0, k * .3), Vector2(1.3, k * .3), Vector2(1.3, k * .3 + .3), Vector2(0, k * .3 + .3)], [1.05,1.05,1.0,1.0], Vector3(0, d.x, -d.y).normalized() if true else null)
	for x in [1.86, .05]: for k in [1]: quad("grade" if x > 1 else "ferrugem", [Vector3(x, 1.54, -.17), Vector3(x, 1.54, .17), Vector3(x, .84, .27), Vector3(x, .84, -.27)], [Vector2(.2,0), Vector2(.8,0), Vector2(1,1), Vector2(0,1)], [1,1,1,1], Vector3(1 if x > 1 else -1, 0, 0))
	caixa("ferrugem", Vector3(.9, .74, 0), Vector3(1.6, .32, .34), .6); caixa("ferrugem", Vector3(-.55, .86, 0), Vector3(1.1, .55, .55), .75); caixa("ferrugem", Vector3(1.55, .42, 0), Vector3(.14, .12, 1.0), .7)
	tubo("ferrugem", Vector3(.95, 1.5, .1), Vector3(.95, 2.2, .1), .045, .045, 6, .6); tubo("ferrugem", Vector3(.5, 1.5, -.1), Vector3(.5, 1.85, -.1), .07, .07, 6, .75)
	tubo("ferrugem", Vector3(0, 1.3, 0), Vector3(-.42, 1.72, 0), .03, .03, 5, .6)
	var vol := func(z): return Vector3(-.42 + sin(z) * .14, 1.72 + sin(z) * .14, cos(z) * .22)
	for k in 8: var a := TAU * k / 8; var b := TAU * (k + 1) / 8; tubo("banda", vol.call(a), vol.call(b), .02, .02, 4, 1.2)
	caixa("ferrugem", Vector3(-.95, 1.33, 0), Vector3(.44, .07, .46), .85); caixa("ferrugem", Vector3(-1.17, 1.52, 0), Vector3(.07, .36, .46), .85, Basis(Vector3(0,0,1), .2))
	var pl := func(z, e): return Vector3(-.75 + cos(z) * .94, .75 + sin(z) * .94, e)
	for s: float in [-1.0, 1.0]: for k in 6: var a := .15 + k * .42; var b := a + .42; quad("ferrugem", [pl.call(a, s*.78-.25), pl.call(b, s*.78-.25), pl.call(b, s*.78+.25), pl.call(a, s*.78+.25)], [Vector2(k*.3,0), Vector2(k*.3+.3,0), Vector2(k*.3+.3,.4), Vector2(k*.3,.4)], [1.05,1.05,1.05,1.05], Vector3(cos(a + .2), sin(a + .2), 0)); 
	M = Transform3D.IDENTITY
func alt(x: float, y: float) -> float: return Pronto.altura(Vector2(200 + x, -y))
func chao() -> void:
	var y := -3.0
	while y < 66.0:
		var py := 1.0 if y < 27 else 6.0; var x := -45.0
		while x < 45.0:
			var P := []; var U := []; var C := []; var lx := py if absf(x + .5) < 12 or y >= 27 else 3.0 if absf(x + .5) < 18 else 9.0
			for q in [[x, y + py], [x + lx, y + py], [x + lx, y], [x, y]]: P.append(p3(q[0], q[1], alt(q[0], q[1]) - (.30 if longe(self.C, Vector2(q[0], q[1])) < 2.0 else .13))); U.append(Vector2(q[0], -q[1]) / 3.0); C.append(.86 + .16 * sin(q[0] * 1.7 + q[1]) * sin(q[1] * 1.3))
			quad("campo", P, U, C, Vector3.UP); x += lx
		y += py
	for i in 15: for j in 12: var x := -45.0 + i * 6; var z := -3.0 + j * 6; quad("campo", [p3(x, z + 6, -.5), p3(x + 6, z + 6, -.5), p3(x + 6, z, -.5), p3(x, z, -.5)], [Vector2(x, -z - 6) / 3, Vector2(x + 6, -z - 6) / 3, Vector2(x + 6, -z) / 3, Vector2(x, -z) / 3], [.8, .8, .8, .8], Vector3.UP)      # forro: nenhuma fresta mostra o ceu
	fita(C, 1.95, 8.0, -.05); fita(T2, .62, 3.2, -.02)
# estrada: vem reta, contorna a casa pela direita e vai ate o celeiro; dela sai a trilha de pe ate a varanda
var C := []; var T2 := []
func curva(P: Array) -> Array:
	var L := []
	for i in range(1, P.size() - 2): for k in 6: L.append(P[i].cubic_interpolate(P[i + 1], P[i - 1], P[i + 2], k / 6.0))
	L.append(P[-2]); return L
func caminhos() -> void:
	var P := []; for y in range(-7, 13, 3): P.append(Vector2(Pronto.trilha(-y) - 200, y))
	C = curva(P + [Vector2(.9, 14.6), Vector2(3.4, 17.6), Vector2(7.2, 20.6), Vector2(10.6, 25.5), Vector2(13.2, 32), Vector2(15.6, 38.6), Vector2(17.4, 43), Vector2(19, 47)])
	var e := Pronto.para_mundo(Vector2(2.6, -3.4)); var d := Vector2(e.x - 200, -e.y); T2 = curva([Vector2(1.6, 13.6), Vector2(.9, 15.4), Vector2(.3, 17.2), d + Vector2(-.2, -1.6), d, d + Vector2(.3, 2)])
func longe(L: Array, p: Vector2) -> float:
	var m := INF; for q in L: m = minf(m, p.distance_to(q))
	return m
func fita(L: Array, w: float, rep: float, sobe: float) -> void:
	var s := 0.0
	for k in L.size() - 1:
		var A := []; var g: float = L[k].distance_to(L[k + 1])
		for q in [k, k + 1]: var d: Vector2 = (L[mini(q + 1, L.size() - 1)] - L[maxi(q - 1, 0)]).normalized(); A.append(Vector2(d.y, -d.x) * w)
		for i in 4:
			var P := []; var U := []
			for q in [[i, 1], [i + 1, 1], [i + 1, 0], [i, 0]]: var z: Vector2 = L[k + q[1]] + A[q[1]] * (q[0] / 2.0 - 1); P.append(p3(z.x, z.y, alt(z.x, z.y) + sobe)); U.append(Vector2(q[0] / 4.0, -(s + g * q[1]) / rep))
			quad("estrada" if w > 1 else "trilha", P, U, [1, 1, 1, 1], Vector3.UP)
		s += g
func placa(t: String, p: Vector3, d: Vector3, h: float, c: float, u := 1.0) -> void:
	var a := 0.0; var b := u; if R.randf() < .5: a = u; b = 0.0
	quad(t, [p - d + Vector3.UP * h, p + d + Vector3.UP * h, p + d, p - d], [Vector2(a, .01), Vector2(b, .01), Vector2(b, .99), Vector2(a, .99)], [c, c, c * .42, c * .42], Vector3(-.35, .6, .5))
func livre(x: float, y: float, f := 0.0) -> bool:
	var p := Vector2(200 + x, -y); var c := Pronto.da_casa(p)
	if c.x > -5.8 and c.x < 13 and c.y > -7.9 and c.y < 9.5: return false
	if longe(C, Vector2(x, y)) < 2.75 + f: return false
	if y > 13 and y < 22 and x > -8.5 and x < 4.5: return false
	if Rect2(-7.7, 9.3, 5.6, 4.0).has_point(Vector2(x, y)): return false
	return not Pronto.CAMERAS.any(func(q): var v := p - Vector2(q[0].x, q[0].z); return v.length() < 1.7 or (v.length() < 3.4 and v.normalized().dot(Vector2(q[1].x - q[0].x, q[1].z - q[0].z).normalized()) > .55))
# milharal: pe em 3D so na beirada; atras dele, folhas 2D em camadas, de frente para cada camera
const FOLHAS := [4.2, 5.6, 7.4, 9.4, 11.6, 14.0, 16.6, 19.6, 24.0, 31.0, 43.0]
func milharal(x: float, y: float, f := .35) -> bool: return y > 1.6 and y < 60 and absf(x) < 44.0 and livre(x, y, f)
func beirada(x: float, y: float) -> bool:
	if y > 27 and longe(C, Vector2(x, y)) > 5.5: return false
	for k in 8: if not livre(x + cos(k * PI / 4) * 1.15, y + sin(k * PI / 4) * 1.15, .35): return true
	return false
func folhas(n: int) -> void:
	var q: Array = Pronto.CAMERAS[n]; var o := Vector2(q[0].x - 200, -q[0].z); var m := (Vector2(q[1].x - 200, -q[1].z) - o).angle(); var pre := "c%d:" % n
	for l in FOLHAS.size():
		var r: float = FOLHAS[l]; var passo := minf(1.1, r * .11) / r; var a := -1.2; var cor := R.randf_range(.88, 1.08); var ini := R.randf() * 7.7; var alto := R.randf_range(2.15, 2.45); var tinha := false
		while a < 1.2:
			var A := o + Vector2.from_angle(m + a) * r; var B := o + Vector2.from_angle(m + a + passo) * r
			if milharal((A.x + B.x) / 2, (A.y + B.y) / 2, .5) and milharal(A.x, A.y) and milharal(B.x, B.y):
				var pa := p3(A.x, A.y, alt(A.x, A.y) - .08); var pb := p3(B.x, B.y, alt(B.x, B.y) - .08); var ua := (ini - a * r) / 7.7; var ub := (ini - (a + passo) * r) / 7.7; var up := Vector3.UP * alto; var nv := Vector3(-.35, .6, .5)
				quad(pre + "fileira", [pa + up, pb + up, pb + up * .55, pa + up * .55], [Vector2(ua, .01), Vector2(ub, .01), Vector2(ub, .45), Vector2(ua, .45)], [cor, cor, cor * .74, cor * .74], nv)
				quad(pre + "base", [pa + up * .55, pb + up * .55, pb, pa], [Vector2(ua, .45), Vector2(ub, .45), Vector2(ub, .99), Vector2(ua, .99)], [cor * .74, cor * .74, cor * .42, cor * .42], nv)
			var tem := milharal((A.x + B.x) / 2, (A.y + B.y) / 2, .5) and milharal(A.x, A.y) and milharal(B.x, B.y)
			if tem != tinha and a > -1.15 and r < 40: for z in 2: var w := A + Vector2.from_angle(m + a) * z * .5; var de := (B - A).normalized() * .72; placa(pre + "milho%d" % (R.randi() % 3), p3(w.x, w.y, alt(w.x, w.y) - .08), Vector3(de.x, 0, -de.y), alto * R.randf_range(.86, 1.04), cor)     # pe solto na ponta da fileira
			tinha = tem; a += passo
func plantas() -> void:
	for n in Pronto.CAMERAS.size(): folhas(n)
	var y := 1.6
	while y < 41.0:
		var x := -16.0
		while x < 24.0:
			var px := x + R.randf_range(-.25, .25); var py := y + R.randf_range(-.2, .2); x += 1.0
			if not livre(px, py, .35) or not beirada(px, py): continue
			var a := R.randf() * PI; var h := R.randf_range(1.9, 2.4); var c := R.randf_range(.8, 1.2); var t := "milho%d" % (R.randi() % 3); var p := p3(px, py, alt(px, py) - .08)
			for n in Pronto.CAMERAS.size():               # cada camera so leva o que ela ve
				var q: Array = Pronto.CAMERAS[n]; var v := Vector2(px, py) - Vector2(q[0].x - 200, -q[0].z); var d := Vector2(q[1].x - q[0].x, -(q[1].z - q[0].z)).normalized()
				if v.length() > 23 or v.normalized().dot(d) < .36: continue
				for k in (2 if v.length() < 11 else 1): placa("c%d:" % n + t, p, Vector3(cos(a + k * PI / 2), 0, sin(a + k * PI / 2)) * .72 if v.length() < 11 else Vector3(d.y, 0, d.x) * .72, h, c)
		y += .8
	for k in 235:
		var n := R.randi() % (C.size() - 22); var l := -1.0 if R.randf() < .5 else 1.0; var d: Vector2 = (C[n + 1] - C[n]).normalized(); var z: Vector2 = C[n] + Vector2(d.y, -d.x) * l * (2.05 + absf(R.randfn(0, .28))); var x := z.x; y = z.y
		if k > 120: x = R.randf_range(-8, -2.4); y = R.randf_range(9.2, 13.2)
		if k > 150: x = R.randf_range(-9, 2); y = R.randf_range(14.5, 22)
		if k > 215: var h := Pronto.para_mundo(Vector2(R.randf_range(4.4, 9.2), -1.15)); x = h.x - 200; y = -h.y
		if longe(C, Vector2(x, y)) < 1.8 or longe(T2, Vector2(x, y)) < .75: continue
		if k <= 215: var c := Pronto.da_casa(Vector2(200 + x, -y)); if c.y > (-2.8 if c.x < 4.6 else -1.1) and c.x > -5.2 and c.x < 9.2: continue
		var a := R.randf() * PI; var t := "capim" if R.randf() < .7 else "seca"
		for q in 2: placa(t, p3(x, y, alt(x, y) - .05), Vector3(cos(a + q * PI / 2), 0, sin(a + q * PI / 2)) * .34, R.randf_range(.35, .62), R.randf_range(.85, 1.15))
	for q in [["arvore0", 7.6, 34], ["arvore1", -13.5, 31]]: placa(q[0], p3(q[1], q[2], -.2), Vector3(5.4, 0, 0), 11.0, .95)
func sombra() -> void:                        # escuro no chao embaixo do trator e da casa
	for q in [[Vector2(-5.1, 11.2), 2.3, 1.6, -.5], [Vector2(0.5, 25.4), 9.0, 3.6, .24]]:
		for k in 12:
			var a := TAU * k / 12; var b := TAU * (k + 1) / 12; var f := func(z): var v := Vector2(cos(z) * q[1], sin(z) * q[2]).rotated(-q[3]); return p3(q[0].x + v.x, q[0].y + v.y, .05)
			var c := p3(q[0].x, q[0].y, .05); quad("sombra", [c, c, f.call(b), f.call(a)], [Vector2.ZERO, Vector2.ZERO, Vector2.ONE, Vector2.ONE], [1, 1, 0, 0], Vector3.UP)
# serra: tres folhas 2D em volta; cada uma anda um tanto diferente quando a camera desliza
var folhas_serra := []
const SERRA := [["pinhal0", 56.0, 18.3, .034], ["pinhal1", 63.0, 20.8, .020], ["pinhal2", 70.0, 25.2, .010], ["serra2", 76.0, 28.6, .004]]
func morros() -> void:
	for q in SERRA:
		var r: float = q[1]; var alto: float = q[2]; var baixo := -1.6
		for k in range(-3, 21): var a := deg_to_rad(150 + k * 180 / 14.0); var b := deg_to_rad(150 + (k + 1) * 180 / 14.0); quad(q[0], [Vector3(cos(a) * r, alto, sin(a) * r), Vector3(cos(b) * r, alto, sin(b) * r), Vector3(cos(b) * r, baixo, sin(b) * r), Vector3(cos(a) * r, baixo, sin(a) * r)], [Vector2(k / 14.0, .004), Vector2((k + 1) / 14.0, .004), Vector2((k + 1) / 14.0, .996), Vector2(k / 14.0, .996)], [1, 1, 1, 1], Vector3.UP)
func assa() -> void:
	R.seed = 11; caminhos(); chao(); casa(); celeiro(); trator(); plantas(); morros(); var grupos := {}
	for q in S: var g: String = q.get_slice(":", 0) if ":" in q else q if q.begins_with("pinhal") or q.begins_with("serra") else "base"; if not grupos.has(g): grupos[g] = []
	for q in S: grupos[q.get_slice(":", 0) if ":" in q else q if q.begins_with("pinhal") or q.begins_with("serra") else "base"].append(q)
	for g in grupos:
		var m := ArrayMesh.new()
		for q in grupos[g]: S[q].index(); S[q].commit(m); m.surface_set_name(m.get_surface_count() - 1, q.get_slice(":", 1) if ":" in q else q)
		ResourceSaver.save(m, "res://arte/fazenda_ps1/%s.res" % g, ResourceSaver.FLAG_COMPRESS)
	print("triangulos ", tris, " partes ", grupos.keys())
