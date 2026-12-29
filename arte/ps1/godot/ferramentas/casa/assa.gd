extends SceneTree
# Monta e ilumina a casa por dentro, e grava pronta em arte/dentro. O jogo so carrega.
# Uso: godot --headless --path . -s ferramentas/casa/assa.gd      (SO=cozinha faz so um comodo)
const COMBINA := ["poca", "jorro", "arrasto", "maos", "pezinho", "chama", "sombra"]; const SOMA := ["luzchao", "facho", "halo"]
const LX := 3.0                                                   # quanto chao e parede continuam para tras da camera
var S := {}; var caixas := []; var tris := 0; var id := ""; var G := "base"; var luzes := []; var sujos := []; var R := RandomNumberGenerator.new(); var T := Vector3.ZERO; var lateral := Vector3.RIGHT; var olho := Vector3.ZERO; var amb := Vector3(.33, .365, .33)
func tri(t: String, P: Array, N: Array, U: Array, c: float) -> void:
	var ch := G + "|" + t
	if not S.has(ch): S[ch] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedFloat32Array(), PackedStringArray()]
	var s: Array = S[ch]; for k in 3: s[0].append(P[k]); s[1].append(N[k]); s[2].append(U[k]); s[3].append(c); s[4].append(id)
	tris += 1
func quad(t: String, P: Array, U: Array, c := 1.0, nv = null, passo := .40) -> void:   # P: cima-esq, cima-dir, baixo-dir, baixo-esq
	var n: Vector3 = nv if nv != null else (P[2] - P[0]).cross(P[1] - P[0]).normalized(); var a := maxi(1, ceili(maxf((P[1] - P[0]).length(), (P[2] - P[3]).length()) / passo)); var b := maxi(1, ceili(maxf((P[3] - P[0]).length(), (P[2] - P[1]).length()) / passo))
	var p := func(i, j, Q): return Q[0].lerp(Q[1], float(i) / a).lerp(Q[3].lerp(Q[2], float(i) / a), float(j) / b)
	for i in a: for j in b:
		var q := [p.call(i, j, P), p.call(i + 1, j, P), p.call(i + 1, j + 1, P), p.call(i, j + 1, P)]; var u := [p.call(i, j, U), p.call(i + 1, j, U), p.call(i + 1, j + 1, U), p.call(i, j + 1, U)]
		for k in [[0, 1, 2], [0, 2, 3]]: tri(t, [q[k[0]], q[k[1]], q[k[2]]], [n, n, n], [u[k[0]], u[k[1]], u[k[2]]], c)
const UM := [Vector2(0,0), Vector2(1,0), Vector2(1,1), Vector2(0,1)]
func plano(t: String, c: Vector3, u: Vector3, v: Vector3, cor := 1.0, U := UM) -> void: quad(t, [c - u + v, c + u + v, c + u - v, c - u - v], U, cor, u.cross(v).normalized())
func caixa(t: String, c: Vector3, s: Vector3, cor := 1.0, B := Basis.IDENTITY, tam := .8, faces := {}) -> void:
	var h := s / 2; var k := 0
	for f in [[Vector3(1,0,0), Vector3(0,1,0), Vector3(0,0,1)], [Vector3(-1,0,0), Vector3(0,1,0), Vector3(0,0,-1)], [Vector3(0,0,-1), Vector3(0,1,0), Vector3(1,0,0)], [Vector3(0,0,1), Vector3(0,1,0), Vector3(-1,0,0)], [Vector3(1,0,0), Vector3(0,0,-1), Vector3(0,1,0)], [Vector3(1,0,0), Vector3(0,0,1), Vector3(0,-1,0)]]:
		var u: Vector3 = f[0] * h; var v: Vector3 = f[1] * h; var lu := u.length() * 2 / tam; var lv := v.length() * 2 / tam; var o := Vector2(R.randf(), R.randf()); var U := [o, o + Vector2(lu, 0), o + Vector2(lu, lv), o + Vector2(0, lv)]
		if lv > lu * 1.4: U = [o, o + Vector2(0, lu), o + Vector2(lv, lu), o + Vector2(lv, 0)]
		var te: String = faces.get(k, t); if faces.has(k): U = UM
		if te != "": quad(te, [c + B * (f[2] * h - u + v), c + B * (f[2] * h + u + v), c + B * (f[2] * h + u - v), c + B * (f[2] * h - u - v)], U, cor, B * f[2])
		k += 1
func tubo(t: String, a: Vector3, b: Vector3, ra: float, rb: float, N := 8, cor := 1.0, rep := 1.0) -> void:
	var d := (b - a).normalized(); var u := d.cross(Vector3.UP if absf(d.y) < .9 else Vector3.RIGHT).normalized(); var w := d.cross(u)
	for k in N:
		var x := TAU * k / N; var y := TAU * (k + 1) / N; var A := u * cos(x) + w * sin(x); var B := u * cos(y) + w * sin(y); var P := [b + A * rb, b + B * rb, a + B * ra, a + A * ra]; var U := [Vector2(float(k) / N, 0), Vector2(float(k + 1) / N, 0), Vector2(float(k + 1) / N, rep), Vector2(float(k) / N, rep)]
		tri(t, [P[0], P[1], P[2]], [A, B, B], [U[0], U[1], U[2]], cor); tri(t, [P[0], P[2], P[3]], [A, B, A], [U[0], U[2], U[3]], cor)
		if rb > .004: tri(t, [b, P[0], P[1]], [d, d, d], [Vector2(.5,.5), Vector2(.5 + cos(x) * .4, .5 + sin(x) * .4), Vector2(.5 + cos(y) * .4, .5 + sin(y) * .4)], cor)
func torno(t: String, c: Vector3, B: Basis, perfil: Array, N := 8, cor := 1.0) -> void: for k in perfil.size() - 1: tubo(t, c + B * Vector3(0, perfil[k][1], 0), c + B * Vector3(0, perfil[k + 1][1], 0), perfil[k][0], perfil[k + 1][0], N, cor)
func bolha(t: String, c: Vector3, r: Vector3, amassa := .12, cor := 1.0, sem := 1) -> void:   # volume mole: saco, travesseiro, monte
	var Q := RandomNumberGenerator.new(); Q.seed = sem; var N := 9; var M := 6; var g := []
	for j in M + 1:
		var l := []
		for i in N: var a := TAU * i / N; var b := PI * j / M; var k := 1.0 + Q.randf_range(-amassa, amassa) * (0.0 if j in [0, M] else 1.0); l.append(Vector3(cos(a) * sin(b), cos(b), sin(a) * sin(b)) * k)
		g.append(l)
	for j in M: for i in N:
		var i2 := (i + 1) % N; var q := [g[j][i], g[j][i2], g[j + 1][i2], g[j + 1][i]]; var u := [Vector2(float(i) / N, float(j) / M), Vector2(float(i + 1) / N, float(j) / M), Vector2(float(i + 1) / N, float(j + 1) / M), Vector2(float(i) / N, float(j + 1) / M)]
		for k in [[0, 1, 2], [0, 2, 3]]: tri(t, k.map(func(z): return c + q[z] * r), k.map(func(z): return (q[z] / r).normalized()), k.map(func(z): return u[z] * 2), cor)
func tripa(P: Array, r: float, t := "tripa") -> void:            # tubo macio que passa pelos pontos
	var c := Curve3D.new(); for k in P.size(): var w: Vector3 = (P[mini(k + 1, P.size() - 1)] - P[maxi(k - 1, 0)]) / 6.0; c.add_point(P[k], -w, w)
	var L := c.get_baked_length(); var n := int(L / .055); var N := 6; var a := []; var u := Vector3.ZERO
	for k in n + 1:
		var o := c.sample_baked(L * k / n, true); var d := (c.sample_baked(minf(L * k / n + .02, L), true) - c.sample_baked(maxf(L * k / n - .02, 0), true)).normalized()
		if u == Vector3.ZERO: u = d.cross(Vector3(.3, .5, .8)).normalized()
		u = (u - d * u.dot(d)).normalized(); var w := d.cross(u); var rr := r * (1.0 + .16 * sin(k * 1.9)); var anel := []
		for m in N: var q := u * cos(TAU * m / N) + w * sin(TAU * m / N); anel.append([o + q * rr, q])
		a.append(anel)
	for k in n: for m in N:
		var A: Array = a[k][m]; var B: Array = a[k][(m + 1) % N]; var C: Array = a[k + 1][(m + 1) % N]; var E: Array = a[k + 1][m]; var v := k * .35; var x := float(m) / N
		tri(t, [A[0], B[0], C[0]], [A[1], B[1], C[1]], [Vector2(v, x), Vector2(v, x + 1.0 / N), Vector2(v + .35, x + 1.0 / N)], .80); tri(t, [A[0], C[0], E[0]], [A[1], C[1], E[1]], [Vector2(v, x), Vector2(v + .35, x + 1.0 / N), Vector2(v + .35, x)], .80)
func sombra(x: float, z: float, comp: float, larg: float, de := Vector2(-.9, 2.4), f := 1.0) -> void:   # sombra jogada para longe da luz
	var d := Vector3(x - de.x, 0, z - de.y).normalized(); var l := Vector3(-d.z, 0, d.x) * larg / 2; var o := Vector3(x, .021, z) - d * comp * .16
	quad("sombra", [o - l, o + d * comp - l, o + d * comp + l, o + l], UM, f, Vector3.UP, 9.0)
func bloco(n: String, a: Vector3, s: Vector3) -> void: caixas.append([AABB(a, s), n])
func chao(t: String, x: float, z: float, lx: float, lz: float, giro := 0.0, y := .012, cor := 1.0) -> void: var B := Basis(Vector3.UP, deg_to_rad(giro)); plano(t, Vector3(x, y, z), B * Vector3(lx / 2, 0, 0), B * Vector3(0, 0, -lz / 2), cor)
func luzinha(p: Vector3, c: Vector3, queda: float) -> void: luzes.append([p, c, queda, Vector3.ZERO])
func vela(p: Vector3, h := .12, f := 1.0) -> void:                # vela de verdade: 3,5 cm de grossura
	tubo("cera", p, p + Vector3(0, h, 0), .019, .016, 6, 1.0); tubo("cera", p, p + Vector3(0, .008, 0), .042, .032, 7, .9)
	var o := p + Vector3(0, h + .03, 0); plano("chama", o, lateral * .014, Vector3(0, .033, 0)); plano("halo", o + (olho - o).normalized() * .06, lateral * .28, Vector3(0, .28, 0), .28)
	luzinha(o + Vector3(0, .05, 0), Vector3(1.0, .47, .17) * f, 1.35)

# ---------- paredes, portas, janelas. lado: N fundo, W esquerda, E direita, S frente. u = distancia pela parede
func P(l: String, u: float, y: float, d := 0.0) -> Vector3:
	match l:
		"N": return Vector3(u, y, d)
		"S": return Vector3(u, y, T.z - d)
		"W": return Vector3(d, y, u)
	return Vector3(T.x - d, y, u)
func nor(l: String) -> Vector3: return {"N": Vector3.BACK, "S": Vector3.FORWARD, "W": Vector3.RIGHT, "E": Vector3.LEFT}[l]
func bx(t: String, l: String, u: float, y: float, d: float, su: float, sy: float, sd: float, cor := 1.0, faces := {}) -> void:    # caixa presa na parede
	caixa(t, P(l, u, y, d), Vector3(su, sy, sd) if l in ["N", "S"] else Vector3(sd, sy, su), cor, Basis.IDENTITY, .8, faces)
func parede(l: String, tex: String, vaos: Array, ate: float) -> void:   # vaos: [u0, u1, y0, y1]
	G = l; id = "casco"; var a := 0.0; var pedacos := []
	for v in vaos:
		pedacos.append([a, v[0], 0.0, T.y]); a = v[1]; pedacos.append([v[0], v[1], v[3], T.y])
		if v[2] > 0: pedacos.append([v[0], v[1], 0.0, v[2]])
	pedacos.append([a, ate, 0.0, T.y])
	for q in pedacos: quad(tex, [P(l, q[0], q[3]), P(l, q[1], q[3]), P(l, q[1], q[2]), P(l, q[0], q[2])], [Vector2(q[0] / 2.75, 1 - q[3] / T.y), Vector2(q[1] / 2.75, 1 - q[3] / T.y), Vector2(q[1] / 2.75, 1 - q[2] / T.y), Vector2(q[0] / 2.75, 1 - q[2] / T.y)], 1.0, nor(l), .32)
	a = 0.0
	for v in vaos: if v[2] <= 0: bx("tabua", l, (a + v[0] - .06) / 2, .07, .02, v[0] - .06 - a, .14, .04, .85); a = v[1] + .06
	bx("tabua", l, (a + ate) / 2, .07, .02, ate - a, .14, .04, .85); bx("tabua", l, ate / 2, T.y - .05, .035, ate, .10, .07, .8)
func porta(l: String, u: float, aberta := false, cor := 1.0) -> void:  # folha de 0,90 x 2,05
	G = l; id = "porta" + l
	for s in [-.51, .51]: bx("tabua", l, u + s, 1.05, .03, .12, 2.1, .11, 1.1)
	bx("tabua", l, u, 2.15, .03, 1.28, .13, .12, 1.1)
	if aberta: bx("fuligem", l, u, 1.03, -.9, 1.6, 2.4, .02); bx("piso", l, u, -.01, -.45, 1.0, .02, .9, .30); bx("papel", l, u - .47, 1.03, -.45, .02, 2.06, .9, .22); bx("papel", l, u + .47, 1.03, -.45, .02, 2.06, .9, .22); return
	bx("porta", l, u, 1.035, -.02, .94, 2.09, .05, 1.05 * cor, {2: "porta", 3: "porta"} if l in ["N", "S"] else {0: "porta", 1: "porta"}); if cor > 1: quadro("des0", l, u - .06, 1.42, .26, .19, .08, 1.5); G = l
	for y in [.52, 1.45]: for q in [[0, .33, .58, .025], [0, -.33, .58, .025], [-.29, 0, .025, .68], [.29, 0, .025, .68]]: bx("porta", l, u + q[0], y + q[1], .012, q[2], q[3], .03, 1.35 * cor)
	torno("lata", P(l, u + .38, 1.0, .02), Basis(P(l, 1, 0) - P(l, 0, 0), nor(l), Vector3.UP), [[.03, 0], [.012, .01], [.012, .035], [.028, .045], [.026, .07], [.003, .078]], 8, 2.6)
func janela(l: String, u: float, y: float, w: float, h: float, tabuas := 3, forca := 1.0, comp := 2.6, abre := false) -> void:
	G = l; id = "janela"; var n := nor(l); var d0 := P(l, 1, 0) - P(l, 0, 0)
	if abre: quad("ceu", [P(l, u - w * 1.2, y + h, -.6), P(l, u + w * 1.2, y + h, -.6), P(l, u + w * 1.2, y - h, -.6), P(l, u - w * 1.2, y - h, -.6)], UM, -2.0, n, 9.0)
	else: plano("vidro", P(l, u, y, -.04), d0 * w / 2, Vector3(0, h / 2, 0), -2.0)
	for s in [-1, 1]: bx("tabua", l, u + s * (w / 2 + .04), y, .02, .11, h + .16, .15, 1.0)
	bx("tabua", l, u, y + h / 2 + .06, .02, w + .3, .12, .17, 1.0); bx("tabua", l, u, y - h / 2 - .03, .05, w + .3, .06, .24, 1.1)
	for k in tabuas: var c := P(l, u, y - h / 2 + h * (k + .5) / tabuas, .10); var B := Basis(n, [.10, -.13, .06, .16][k % 4]); caixa("tabua", c, Vector3(w + .4, .17, .03) if l in ["N", "S"] else Vector3(.03, .17, w + .4), 1.1, B)
	# a luz que entra: mancha no chao e facho no ar
	id = "luz"; G = "base"; var a := P(l, u - w * .6, .016, comp * .42); var b := P(l, u + w * .6, .016, comp * .42); var c2 := P(l, u + w * .72, .016, comp); var e := P(l, u - w * .72, .016, comp)
	quad("luzchao", [e, c2, b, a], UM, .60 * forca, Vector3.UP, 9.0)
	for k in 3: var v := u - w * .3 + k * w * .3; quad("facho", [P(l, v, y + h * .4, .08), P(l, v, .02, comp), P(l, v, .02, comp * .45), P(l, v, y - h * .4, .08)], UM, .30 * forca, Vector3.UP, 9.0)
	for yy in [-.3, .0, .3]: for q in [-.28, .28]: luzes.append([P(l, u + q * w, y + yy * h, .10), Vector3(.66, .84, .74) * .86 * forca * h / 1.2, .16, (n * .85 + Vector3(0, -.48, 0)).normalized()])
var furo := Vector2.ZERO
func comodo(papel: String, piso: String, vaos: Dictionary, vigas := true) -> void:
	G = "base"; id = "casco"; var ex := T.x + LX; var ez := T.z + LX; var u := 1.7
	for q: Rect2 in ([Rect2(0, 0, ex, ez)] if furo == Vector2.ZERO else [Rect2(furo.x, 0, ex - furo.x, furo.y), Rect2(0, furo.y, ex, ez - furo.y)]):   # o vao da escada que desce fica sem piso
		var a := q.position; var b := q.end; quad(piso, [Vector3(a.x,0,a.y), Vector3(b.x,0,a.y), Vector3(b.x,0,b.y), Vector3(a.x,0,b.y)], [Vector2(a.y,a.x)/u, Vector2(a.y,b.x)/u, Vector2(b.y,b.x)/u, Vector2(b.y,a.x)/u], 1.0, Vector3.UP, .34)
	quad("teto", [Vector3(0,T.y,0), Vector3(ex,T.y,0), Vector3(ex,T.y,ez), Vector3(0,T.y,ez)], [Vector2(0,0), Vector2(ex/2,0), Vector2(ex/2,ez/2), Vector2(0,ez/2)], .95, Vector3.DOWN)
	if vigas:
		var z := .75
		while z < T.z - .9: caixa("tabua", Vector3(ex / 2, T.y - .07, z), Vector3(ex, .14, .15), 1.1); z += 1.4
	parede("N", papel, vaos.get("N", []), ex if olho.x > T.x else T.x); parede("W", papel, vaos.get("W", []), ez if olho.z > T.z else T.z); parede("S", papel, vaos.get("S", []), T.x); parede("E", papel, vaos.get("E", []), T.z); G = "base"
func vao(u: float) -> Array: return [u - .46, u + .46, 0.0, 2.08]
func quadro(t: String, l: String, u: float, y: float, w: float, h: float, torto := .05, cor := 1.55) -> void:
	var g := G; G = l; id = "pistas"; var d := (P(l, 1, 0) - P(l, 0, 0)) * (-1.0 if l in ["W", "S"] else 1.0); var B := Basis(nor(l), torto); plano(t, P(l, u, y, .018), B * d * w / 2, B * Vector3(0, h / 2, 0), cor); G = g
func lixo(n: int) -> void:
	id = "lixo"; for k in n: caixa("tabua", Vector3(R.randf_range(.4, T.x - .3), .02, R.randf_range(.4, T.z - .3)), Vector3(R.randf_range(.06,.24), .012, R.randf_range(.015,.04)), .9, Basis(Vector3.UP, R.randf() * 6))
func pegadas(a: Vector2, b: Vector2) -> void:                    # pes pequenos, descalcos: 19 cm
	var g := G; G = "base"; id = "sangue"; var n := int(a.distance_to(b) / .34); var d := (b - a).normalized(); var l := Vector2(-d.y, d.x) * .065
	for k in n + 1: var p := a.lerp(b, float(k) / maxi(1, n)) + (l if k % 2 else -l); chao("pezinho", p.x, p.y, .115 if k % 2 else -.115, .19, rad_to_deg(atan2(-d.x, -d.y)), .018, 2.6)
	G = g

# ---------- gente morta: o mesmo corpo dos personagens, dobrado osso por osso (graus)
func cadaver(quem: String, giros: Dictionary, onde: Transform3D, sem := [], so := [], cor := 1.0) -> Array:
	var D: Dictionary = Gente.abre(quem); var m: ArrayMesh = Gente.malha(D, -1 if quem == "homem" else 0, false); var J := []; var Q := []; var O := []
	for k in 17:
		J.append(Gente.v3(D.juntas[k])); var q := Quaternion.from_euler((giros.get(k, Vector3.ZERO) as Vector3) * PI / 180); var pa: int = Gente.PAI[k]
		if pa < 0: Q.append(q); O.append(Vector3.ZERO)
		else: Q.append(Q[pa] * q); O.append(O[pa] + Q[pa] * (J[k] - J[pa]))
	var a := m.surface_get_arrays(0); var V: PackedVector3Array = a[0]; var N: PackedVector3Array = a[1]; var U: PackedVector2Array = a[4]; var B: PackedInt32Array = a[10]; var W: PackedFloat32Array = a[11]; var nv := V.size(); var PV := []; var PN := []; var dono := []
	for v in nv:
		var p := Vector3.ZERO; var n := Vector3.ZERO; var maior := 0.0; var de := 0; var tot := 0.0
		for j in 4:
			var w: float = W[v * 4 + j]; if w <= 0: continue
			var b: int = B[v * 4 + j]; if b >= 17: b = int(D.pano[b - 17].pai)
			p += w * (O[b] + Q[b] * (V[v] - J[b])); n += w * (Q[b] * N[v]); tot += w
			if w > maior: maior = w; de = b
		PV.append(onde * (p / maxf(tot, .001))); PN.append((onde.basis * n).normalized()); dono.append(de)
	var I = a[12]; var c: int = I.size() if I else nv
	for k in range(0, c, 3):
		var x: Array = [I[k], I[k + 1], I[k + 2]] if I else [k, k + 1, k + 2]; var fora := 0
		for v in x: if dono[v] in sem or (not so.is_empty() and not dono[v] in so): fora += 1
		if fora < 2: tri("morto_" + quem, x.map(func(v): return PV[v]), x.map(func(v): return PN[v]), x.map(func(v): return U[v]), cor)
	return range(17).map(func(k): return onde * (O[k] as Vector3))
func pedaco(quem: String, so: Array, o: int, alvo: Vector3, g: Vector3, giros := {}) -> void:   # parte solta: o osso "o" fica no ponto alvo
	cadaver(quem, giros, T3(alvo, g).translated_local(Gente.v3(Gente.abre(quem).juntas[0]) - Gente.v3(Gente.abre(quem).juntas[o])), [], so)
func toco(p: Vector3, d: Vector3, r: float) -> void:              # onde foi cortado: carne e osso
	d = d.normalized(); tubo("carne", p - d * .05, p, r * 1.02, r * .9, 9, 1.0); tubo("cera", p - d * .01, p + d * .022, r * .28, r * .22, 6, 1.2)
func T3(p: Vector3, g := Vector3.ZERO) -> Transform3D: return Transform3D(Basis.from_euler(g * PI / 180), p)

# ---------- moveis
func cadeira(c: Vector3, g: float, caida := false) -> Basis:
	id = "cadeira"; var B := Basis(Vector3.UP, deg_to_rad(g)); if caida: B = B * Basis(Vector3.RIGHT, -PI / 2); c += Vector3(0, .21, 0)
	caixa("tabua", c + B * Vector3(0, .43, 0), Vector3(.40, .035, .40), 1.1, B)
	for q in [[-.17, -.17], [.17, -.17], [.17, .17], [-.17, .17]]: caixa("tabua", c + B * Vector3(q[0], .21, q[1]), Vector3(.036, .42, .036), 1.0, B)
	for x in [-.17, .17]: caixa("tabua", c + B * Vector3(x, .68, -.18), Vector3(.036, .52, .032), 1.0, B)
	for y in [.62, .76, .90]: caixa("tabua", c + B * Vector3(0, y, -.18), Vector3(.32, .06, .018), 1.1, B)
	return B
func mesa(c: Vector3, g: float, w := 1.2, d := .74) -> Basis:
	id = "mesa"; var B := Basis(Vector3.UP, g); for k in 4: caixa("tabua", c + B * Vector3(0, .72, (k - 1.5) * d / 4), Vector3(w, .04, d / 4 - .008), 1.1, B)
	caixa("tabua", c + Vector3(0, .65, 0), Vector3(w - .16, .09, d - .14), .8, B); for x in [-1, 1]: for z in [-1, 1]: caixa("tabua", c + B * Vector3(x * (w / 2 - .07), .32, z * (d / 2 - .07)), Vector3(.06, .64, .06), .9, B)
	bloco("mesa", c + Vector3(-w / 2, .64, -d / 2), Vector3(w, .10, d)); return B
func comoda(l: String, u: float, w: float, alt: float, d := .42, gav := 3) -> void:
	id = "comoda"; bx("tabua", l, u, alt / 2, d / 2, w, alt, d, .95); bx("tabua", l, u, alt + .015, d / 2 + .01, w + .05, .03, d + .05, 1.15); var a := P(l, u - w / 2, 0); var b := P(l, u + w / 2, alt, d); bloco("comoda", a.min(b), (b - a).abs())
	for k in gav: var y := .10 + (alt - .14) * (k + .5) / gav; bx("tabua", l, u, y, d + .008, w - .08, (alt - .14) / gav - .03, .02, 1.15); for s in [-.2, .2]: bx("lata", l, u + s * w, y, d + .028, .07, .015, .02, 2.4)
func cama(c: Vector3, w: float, comp: float) -> void:              # cabeceira na parede do fundo
	id = "cama"; bloco("cama", c + Vector3(-w / 2, 0, 0), Vector3(w, .5, comp)); caixa("tabua", c + Vector3(0, .24, comp / 2), Vector3(w, .16, comp), .9)
	for x in [-1, 1]: for z in [.04, comp - .04]: caixa("tabua", c + Vector3(x * (w / 2 - .03), .30 if z > 1 else .55, z), Vector3(.07, .60 if z > 1 else 1.10, .07), 1.0)
	caixa("tabua", c + Vector3(0, .80, .04), Vector3(w - .08, .42, .035), 1.05); caixa("tabua", c + Vector3(0, .42, comp - .04), Vector3(w - .08, .20, .035), 1.05)
	caixa("lencol", c + Vector3(0, .41, comp / 2), Vector3(w - .06, .18, comp - .12), 1.0)
func espingarda(B: Basis, o: Vector3, cor := 1.0) -> void:         # calibre 12 de bombear, 1,05 m. z = cano
	var p := func(x, y, z) -> Vector3: return o + B * Vector3(x, y, z)
	tubo("aco", p.call(0, .045, .12), p.call(0, .045, .74), .0115, .0115, 7, .75 * cor); tubo("aco", p.call(0, .018, .12), p.call(0, .018, .66), .0125, .0125, 7, .65 * cor)
	caixa("aco", p.call(0, .030, .02), Vector3(.036, .066, .22), .6 * cor, B); caixa("lata", p.call(.0185, .036, .03), Vector3(.002, .022, .07), 2.4 * cor, B)
	tubo("tabua", p.call(0, .016, .22), p.call(0, .016, .39), .023, .021, 8, 1.35 * cor); for k in 5: tubo("tabua", p.call(0, .016, .235 + k * .033), p.call(0, .016, .242 + k * .033), .0255, .0255, 8, .7 * cor)
	caixa("lata", p.call(0, -.022, .03), Vector3(.008, .006, .07), 2.0 * cor, B); caixa("lata", p.call(0, -.012, .062), Vector3(.008, .024, .006), 2.0 * cor, B); caixa("lata", p.call(0, -.008, .03), Vector3(.005, .02, .006), 2.0 * cor, B)
	var a := [[-.09, .030, .036, .056], [-.16, .012, .034, .050], [-.25, -.012, .036, .072], [-.36, -.034, .038, .110], [-.375, -.036, .036, .108]]
	for k in a.size() - 1:
		var q: Array = a[k]; var r: Array = a[k + 1]; var C := []; for s in [q, r]: for e in [[-1, 1], [1, 1], [1, -1], [-1, -1]]: C.append(p.call(e[0] * s[2] / 2, s[1] + e[1] * s[3] / 2, s[0]))
		for e in 4: var f := (e + 1) % 4; quad("tabua", [C[e], C[f], C[4 + f], C[4 + e]], [Vector2(0,0), Vector2(.12,0), Vector2(.12,.25), Vector2(0,.25)], 1.45 * cor, ((C[e] + C[f] + C[4 + e] + C[4 + f]) / 4 - p.call(0, (q[1] + r[1]) / 2, (q[0] + r[0]) / 2)).normalized(), .5)
		if k == a.size() - 2: quad("fuligem", [C[4], C[5], C[6], C[7]], UM, 3.0, -B.z)
func item(n: String, f: Callable) -> void: var g := G; G = "i:" + n; id = "itens"; f.call(); G = g
# tamanhos de verdade: caixa de 50 balas 9 mm = 12 x 6,5 x 3,5 cm; de 5 cartuchos = 12 x 6 x 2,6; maleta de socorros = 24 x 16 x 8
func cx9(p: Vector3, g := .3, duas := false) -> void: for k in (2 if duas else 1): caixa("cx9", p + Vector3(.01 * k, .0175 + k * .035, 0), Vector3(.12, .035, .065), 1.25, Basis(Vector3.UP, g - k * .35), .8, {4: "cx9"})
func cx12(p: Vector3, g := .3) -> void: caixa("cx12", p + Vector3(0, .013, 0), Vector3(.12, .026, .062), 1.5, Basis(Vector3.UP, g), .8, {4: "cx12"})
func maleta(p: Vector3, g := .3) -> void: var B := Basis(Vector3.UP, g); caixa("esmalte", p + Vector3(0, .04, 0), Vector3(.24, .08, .16), 1.0, B, .5, {4: "kit"}); caixa("lata", p + B * Vector3(0, .05, .085), Vector3(.07, .015, .012), 2.4, B); caixa("lata", p + B * Vector3(0, .04, .0805), Vector3(.24, .004, .002), .8, B)

# ---------- os comodos
func sala() -> void:
	comodo("papel", "piso", {"N": [vao(4.725)], "W": [[2.1, 3.3, .95, 2.15]], "S": [vao(1.55)]}); porta("N", 4.725, true); porta("S", 1.55); janela("W", 2.7, 1.55, 1.2, 1.2, 3, 1.0, 3.0)
	G = "W"; id = "pano"; for k in 5: quad("pano", [Vector3(.13 + .03 * (k % 2), 2.16, 3.36 - k * .07), Vector3(.13 + .03 * ((k + 1) % 2), 2.16, 3.29 - k * .07), Vector3(.13 + .04 * ((k + 1) % 2), .55 + .16 * ((k * 3 + 3) % 4), 3.31 - k * .06), Vector3(.13 + .04 * (k % 2), .55 + .16 * ((k * 3) % 4), 3.37 - k * .06)], [Vector2(k*.2,0), Vector2(k*.2+.2,0), Vector2(k*.2+.2,1), Vector2(k*.2,1)], .9)
	G = "base"; id = "lareira"; bloco("lareira", Vector3(.85, 0, 0), Vector3(1.75, 1.22, .46))
	caixa("tijolo", Vector3(1.05, .55, .22), Vector3(.40, 1.10, .44), 1.0, Basis.IDENTITY, 1.0); caixa("tijolo", Vector3(2.40, .55, .22), Vector3(.40, 1.10, .44), 1.0, Basis.IDENTITY, 1.0); caixa("tijolo", Vector3(1.725, .97, .22), Vector3(.96, .27, .44), 1.0, Basis.IDENTITY, 1.0)
	caixa("fuligem", Vector3(1.725, .42, .06), Vector3(.96, .84, .04)); caixa("tijolo", Vector3(1.725, .03, .58), Vector3(1.75, .06, .36), .9, Basis.IDENTITY, 1.0); caixa("tabua", Vector3(1.725, 1.15, .25), Vector3(1.95, .10, .54), 1.15); caixa("tijolo", Vector3(1.725, 1.97, .10), Vector3(1.30, 1.56, .20), .9, Basis.IDENTITY, 1.0)
	for k in 5: tubo("tabua", Vector3(1.4 + k * .12, .06, .15 + .05 * (k % 2)), Vector3(1.62 + k * .1, .13 + .07 * (k % 3), .46), .035, .03, 5, .35)
	id = "consolo"; plano("retrato", Vector3(1.725, 1.78, .215), Vector3(.21, .014, 0), Vector3(-.014, .28, 0), 1.0); caixa("tabua", Vector3(1.725, 1.78, .204), Vector3(.48, .62, .02), .9, Basis(Vector3(0,0,1), .066))
	# a cabeca dele, em cima da lareira
	pedaco("homem", [4], 4, Vector3(1.50, 1.275, .37), Vector3(-6, 30, 6)); chao("poca", 1.52, .38, .42, .28, 0, 1.206); for k in 4: plano("jorro", Vector3(1.42 + k * .07, 1.06 - k * .015, .526), Vector3(.03, 0, 0), Vector3(0, -.12 - .03 * (k % 2), 0))
	vela(Vector3(1.0, 1.20, .36), .15, 1.0); vela(Vector3(1.09, 1.20, .30), .08, .5); vela(Vector3(2.36, 1.20, .34), .12, 1.0)
	# sofa
	id = "sofa"; bloco("sofa", Vector3(.10, 0, 1.95), Vector3(.86, .5, 1.75)); var z := 2.82
	caixa("estofo", Vector3(.52, .22, z), Vector3(.80, .24, 1.70), .8); caixa("estofo", Vector3(.21, .58, z), Vector3(.20, .62, 1.66), .95, Basis(Vector3(0,0,1), .12)); tubo("estofo", Vector3(.17, .88, z - .83), Vector3(.17, .88, z + .83), .085, .085, 8, 1.0, 2.0)
	for s in [-1, 1]: caixa("estofo", Vector3(.52, .32, z + s * .80), Vector3(.80, .44, .16), .95); tubo("estofo", Vector3(.10, .56, z + s * .80), Vector3(.93, .56, z + s * .80), .10, .10, 8, 1.05)
	for s in [-1, 1]: caixa("estofo", Vector3(.60, .39, z + s * .36), Vector3(.66, .13, .70), 1.1, Basis(Vector3(0,0,1), .04))
	for x in [.18, .86]: for s in [-1, 1]: caixa("tabua", Vector3(x, .05, z + s * .74), Vector3(.06, .10, .06), .8)
	# o homem do sofa: sentado, sem cabeca, barriga aberta
	id = "corpo"; var o := cadaver("homem", {0: Vector3(-14, 0, 0), 1: Vector3(-6, 0, 3), 2: Vector3(8, 6, 4), 11: Vector3(-74, -8, -4), 12: Vector3(78, 0, 0), 14: Vector3(-70, 14, 6), 15: Vector3(70, 0, 0), 5: Vector3(-12, 0, 30), 6: Vector3(-18, 0, 4), 8: Vector3(-6, 0, -34), 9: Vector3(-14, 0, -6)}, T3(Vector3(.46, .60, 2.66), Vector3(0, 90, 0)), [4, 3]); toco(o[3] + Vector3(0, .02, 0), Vector3(-.2, 1, .05), .066)
	var b: Vector3 = o[1] + Vector3(.14, .05, 0); for k in 3: bolha("carne", b + Vector3(-.03 + .02 * k, .10 - k * .07, .03 * (k - 1)), Vector3(.045, .075, .085), .25, .9, k + 3)
	var ch := .036; tripa([b, b + Vector3(.08, .0, .02), b + Vector3(.14, -.10, .04), Vector3(.86, .60, 2.72), Vector3(.98, .52, 2.66), Vector3(1.08, .34, 2.68), Vector3(1.10, .14, 2.70), Vector3(1.15, ch, 2.76), Vector3(1.32, ch, 2.86), Vector3(1.48, ch, 2.78), Vector3(1.50, ch, 2.62), Vector3(1.34, ch, 2.54), Vector3(1.20, ch, 2.62)], .021)
	tripa([b + Vector3(0, -.05, -.05), b + Vector3(.10, -.10, -.08), Vector3(.90, .58, 2.56), Vector3(1.0, .50, 2.54), Vector3(1.05, .36, 2.52), Vector3(1.04, .28, 2.49), Vector3(1.02, .38, 2.45), Vector3(.95, .54, 2.46), Vector3(.82, .60, 2.52)], .018)
	id = "sangue"; chao("poca", 1.55, 2.80, 1.6, 1.5, 20, .010); chao("poca", 1.2, 3.35, .8, .7, 130, .013); G = "W"; quad("jorro", [Vector3(.012,2.1,3.15), Vector3(.012,2.1,1.75), Vector3(.012,.6,1.75), Vector3(.012,.6,3.15)], UM, 1.0, Vector3(1,0,0), 9.0); G = "base"
	quad("arrasto", [Vector3(2.0,.014,2.0), Vector3(4.6,.014,-.4), Vector3(5.0,.014,.0), Vector3(2.35,.014,2.6)], UM, 1.0, Vector3.UP, .5); G = "N"; quad("maos", [Vector3(5.44,1.30,.012), Vector3(5.64,1.29,.012), Vector3(5.64,.88,.012), Vector3(5.44,.88,.012)], UM, 1.0, Vector3(0,0,1)); G = "W"; quad("maos", [Vector3(.013,1.30,4.90), Vector3(.013,1.30,4.70), Vector3(.013,.86,4.70), Vector3(.013,.86,4.90)], UM, 1.0, Vector3(1,0,0)); G = "base"
	pegadas(Vector2(2.75, 2.95), Vector2(4.8, .35)); sujos = [[Vector3(.72,.6,2.72), .55], [Vector3(1.0,.3,2.7), .4]]
	# o segundo, pendurado pelos pes na viga
	id = "saco"; var x := 2.95; var zz := 2.15; o = cadaver("zumbi", {0: Vector3(4, 0, 0), 1: Vector3(5, 0, 3), 2: Vector3(4, 0, -2), 4: Vector3(-22, 8, 0), 5: Vector3(8, 0, -118), 6: Vector3(-20, 0, 10), 8: Vector3(-6, 0, 124), 9: Vector3(-26, 0, -4), 11: Vector3(0, 0, 9), 14: Vector3(0, 0, -9), 13: Vector3(50, 0, 0), 16: Vector3(50, 0, 0)}, T3(Vector3(x, 1.52, zz), Vector3(0, 38, 180)))
	for q in [13, 16]: tubo("corda", o[q] + Vector3(0, -.07, 0), o[q] + Vector3(0, -.01, 0), .062, .058, 8, 1.0); tubo("corda", o[q], Vector3(x, T.y - .1, zz), .010, .010, 5, 1.0)
	var bb: Vector3 = o[1].lerp(o[2], .5) + Basis(Vector3.UP, deg_to_rad(38)) * Vector3(0, 0, .13); bolha("carne", bb, Vector3(.075, .14, .035), .2, 1.0, 9); tripa([bb + Vector3(0, .03, 0), bb + Vector3(.05, -.06, .05), bb + Vector3(.05, -.24, .06), bb + Vector3(.03, -.42, .04), bb + Vector3(.04, -.55, .05), bb + Vector3(.02, -.48, .08)], .017); tripa([bb + Vector3(.03, .02, 0), bb + Vector3(.08, -.10, .02), bb + Vector3(.07, -.30, .03)], .013)
	sujos.append([o[4], .42]); bloco("saco", Vector3(x - .2, .3, zz - .2), Vector3(.4, 1.9, .4)); chao("poca", x, zz, .85, .72, 75, .011); torno("lata", Vector3(x, .0, zz), Basis.IDENTITY, [[.105, 0], [.14, .24]], 9, 1.4); chao("poca", x, zz, .27, .27, 10, .225)
	armario(); relogio(); boneca()
	var m := Vector3(3.62, 0, 5.02); var B := mesa(m, .12); item("vida1", func(): maleta(m + B * Vector3(-.10, .742, -.06), 1.25)); item("bala1", func(): cx9(m + B * Vector3(.33, .742, -.05), 1.4, true)); id = "itens"
	for k in 6: var p := m + B * Vector3(.18 + R.randf() * .3, .748, .14 + R.randf() * .14); var d := Vector3(R.randf_range(-1, 1), 0, R.randf_range(-1, 1)).normalized() * .0145; tubo("cera", p - d, p + d, .0048, .0042, 5, 1.0)
	id = "corpo"; chao("poca", m.x - .40, m.z + .06, .36, .3, 30, .745); pedaco("homem", [6, 7], 6, m + Vector3(-.46, .79, -.08), Vector3(-32, 70, 12)); vela(m + B * Vector3(.10, .742, .27), .12, .42)
	quadro("cartaz", "W", 1.37, 1.68, .29, .38, .06); quadro("des0", "N", 5.62, 1.68, .31, .22, -.05, 1.7)
	id = "lixo"; for q in [[Vector3(.5,.17,.62), .20, 2], [Vector3(.42,.15,1.12), .17, 3], [Vector3(6.55,.16,.85), .19, 4]]: bolha("sacopreto", q[0], Vector3(q[1], q[1] * .95, q[1]), .14, 1.3, q[2]); tubo("sacopreto", q[0] + Vector3(0, q[1] * .8, 0), q[0] + Vector3(.02, q[1] * 1.25, 0), .03, .05, 6, 1.2)
	# estante tombada: fecha o canto que a camera nao mostra
	id = "estante"; bloco("estante", Vector3(5.75, 0, 4.35), Vector3(1.25, .9, 1.45)); var E := Basis(Vector3.UP, .25) * Basis(Vector3.RIGHT, -1.2); var e := Vector3(6.35, .45, 5.0); for s in [-.45, .45]: caixa("tabua", e + E * Vector3(s, 0, 0), Vector3(.03, 1.8, .28), 1.0, E)
	for y in [-.88, -.45, 0, .45, .88]: caixa("tabua", e + E * Vector3(0, y, 0), Vector3(.9, .03, .28), 1.05, E)
	caixa("tabua", e + E * Vector3(0, 0, -.13), Vector3(.9, 1.8, .015), .7, E); lixo(20); sombra(2.55, 3.35, 1.4, .5); sombra(x, zz, 1.2, .5); sombra(m.x, m.z, 1.7, 1.1)
func armario() -> void:                            # a 12 trancada atras do vidro
	G = "base"; id = "armario"; bloco("armario", Vector3(3.24, 0, 0), Vector3(.68, 1.75, .30)); var x := 3.58
	caixa("tabua", Vector3(x, .87, .02), Vector3(.66, 1.74, .03), .55); for s in [-.315, .315]: caixa("tabua", Vector3(x + s, .87, .15), Vector3(.04, 1.74, .29), 1.0)
	caixa("tabua", Vector3(x, 1.755, .16), Vector3(.74, .05, .36), 1.15); caixa("tabua", Vector3(x, .20, .155), Vector3(.64, .40, .28), 1.0); caixa("tabua", Vector3(x, .42, .16), Vector3(.69, .03, .32), 1.2)
	for s in [-.275, .275]: caixa("tabua", Vector3(x + s, 1.09, .30), Vector3(.05, 1.28, .025), 1.2)
	for y in [.47, 1.71]: caixa("tabua", Vector3(x, y, .30), Vector3(.58, .05, .025), 1.2)
	caixa("lata", Vector3(x + .27, 1.1, .322), Vector3(.035, .06, .02), 2.4)
	item("doze", func(): espingarda(Basis(Vector3(0,0,1), .10) * Basis(Vector3(1,0,0), -PI / 2), Vector3(x + .05, .86, .15), 1.9); cx12(Vector3(x - .16, .437, .17), .1)); luzinha(Vector3(x, 1.6, .26), Vector3(.70, .80, .72) * 1.2, 1.5)
func relogio() -> void:                            # relogio de pe parado: o puzzle
	id = "relogio"; var c := Vector3(6.28, 0, .20); bloco("relogio", Vector3(6.06, 0, 0), Vector3(.44, 2.05, .36))
	caixa("tabua", c + Vector3(0, .20, 0), Vector3(.44, .40, .32), 1.0); caixa("tabua", c + Vector3(0, .98, -.02), Vector3(.32, 1.18, .24), .95); caixa("tabua", c + Vector3(0, 1.75, 0), Vector3(.40, .40, .30), 1.0, Basis.IDENTITY, .8, {0: "relogio"}); caixa("tabua", c + Vector3(0, 1.975, 0), Vector3(.48, .055, .36), 1.2)
	caixa("fuligem", c + Vector3(0, .98, .105), Vector3(.21, .95, .012)); tubo("lata", c + Vector3(0, 1.40, .117), c + Vector3(.03, .82, .117), .005, .005, 4, 3.0); tubo("cera", c + Vector3(.03, .77, .113), c + Vector3(.03, .77, .125), .055, .05, 10, .9)
func boneca() -> void:                             # a boneca dela, sentada de frente para quem entra: 48 cm
	var g := 52.0; var c := Vector3(2.35, 0, 3.55); cadeira(c, g); bloco("cadeira", c + Vector3(-.2, .0, -.2), Vector3(.4, .42, .4)); var a := c + Vector3(0, .45, 0); var B := Basis(Vector3.UP, deg_to_rad(g)) * .74
	id = "boneca"; torno("vestido", a, B, [[.11, .0], [.096, .06], [.052, .20], [.04, .245]], 9); var f := B * Basis(Vector3(0,0,1), .22); torno("cera", a + B * Vector3(0, .24, 0), f, [[.022, 0], [.056, .035], [.072, .10], [.063, .165], [.022, .205], [.002, .21]], 9, .9)
	var o := a + B * Vector3(0, .24, 0); plano("cara", o + f * Vector3(0, .105, .1), f * Vector3(.068, 0, 0), f * Vector3(0, .070, 0), 1.9)
	for k in 11: var t := -.35 + k * .385; var v := f * Vector3(cos(t) * .092, 0, -sin(t) * .092); tubo("fuligem", o + f * Vector3(0, .19, 0) + v * .45, o + v * 1.12 + f * Vector3(0, -.04 - .03 * (k % 3), 0), .025, .009, 4, 3.0)
	for s: float in [-1.0, 1.0]: tubo("cera", a + B * Vector3(s * .055, .04, .08), a + B * Vector3(s * .07, .02, .25), .024, .02, 6, .85); tubo("cera", a + B * Vector3(s * .07, .02, .25), a + B * Vector3(s * .075, -.17, .27), .02, .016, 6, .85); caixa("fuligem", a + B * Vector3(s * .075, -.19, .295), Vector3(.037, .033, .074), 3.0, B.orthonormalized()); tubo("vestido", a + B * Vector3(s * .06, .21, 0), a + B * Vector3(s * .16, .06, .07), .022, .019, 6); tubo("cera", a + B * Vector3(s * .16, .06, .07), a + B * Vector3(s * .13, .02, .17), .016, .012, 6, .85)
func escada(sobe: bool) -> void:                   # no lado esquerdo: 1,3 m de vao; sobe para o fundo escuro ou desce para o escuro
	G = "base"; id = "escada"; var l := 1.02
	if sobe:
		for k in 15: caixa("tabua", Vector3(1.22 - k * .24, (k + 1) * .095, l / 2 + .06), Vector3(.27, (k + 1) * .19, l), 1.0 - k * .03); caixa("tabua", Vector3(1.235 - k * .24, (k + 1) * .19 + .012, l / 2 + .06), Vector3(.30, .025, l + .03), 1.25 - k * .035)
		# a escada passa pela parede e segue para o andar de cima
		quad("papel", [Vector3(-2.7, 5.4, .02), Vector3(.02, 5.4, .02), Vector3(.02, 0, .02), Vector3(-2.7, 0, .02)], [Vector2(-1,-1), Vector2(0,-1), Vector2(0,1), Vector2(-1,1)], .9, Vector3.BACK, .32)
		quad("papel", [Vector3(.02, 5.4, 1.12), Vector3(-2.7, 5.4, 1.12), Vector3(-2.7, 0, 1.12), Vector3(.02, 0, 1.12)], [Vector2(0,-1), Vector2(-1,-1), Vector2(-1,1), Vector2(0,1)], .9, Vector3.FORWARD, .32)
		quad("papel", [Vector3(-2.6, 5.4, 1.12), Vector3(-2.6, 5.4, .02), Vector3(-2.6, 2.7, .02), Vector3(-2.6, 2.7, 1.12)], [Vector2(0,0), Vector2(.4,0), Vector2(.4,1), Vector2(0,1)], .8, Vector3.RIGHT, .32)
		for z in [.03, 1.13]: caixa("tabua", Vector3(.03, 1.37, z), Vector3(.12, 2.74, .10), 1.1)
		caixa("tabua", Vector3(.03, 2.70, .58), Vector3(.12, .12, 1.2), 1.1)
		tubo("tabua", Vector3(-.06, 1.86, .10), Vector3(-2.3, 3.62, .10), .025, .025, 6, 1.1); luzinha(Vector3(-1.5, 4.3, .55), Vector3(.42, .54, .47) * 1.1, .5)
		tubo("tabua", Vector3(1.25, 0, l + .12), Vector3(1.25, 1.08, l + .12), .045, .045, 6, 1.1); bolha("tabua", Vector3(1.25, 1.13, l + .12), Vector3(.06, .06, .06), .0, 1.2)
		for k in 5: tubo("tabua", Vector3(1.10 - k * .24, .19 + k * .19, l + .12), Vector3(1.10 - k * .24, 1.05 + k * .19, l + .12), .016, .016, 5, 1.0)
		caixa("tabua", Vector3(.64, 1.56, l + .12), Vector3(1.55, .05, .07), 1.15, Basis(Vector3(0,0,1), -.67))
	else:
		for k in 9: caixa("tabua", Vector3(1.13 - k * .24, -(k + 1) * .19 - .0125, l / 2 + .06), Vector3(.29, .025, l), 1.15 - k * .11); caixa("tabua", Vector3(1.255 - k * .24, -(k + .5) * .19, l / 2 + .06), Vector3(.02, .19, l), .9 - k * .1)
		quad("papelr", [Vector3(-1.4, .02, .01), Vector3(1.26, .02, .01), Vector3(1.26, -1.9, .01), Vector3(-1.4, -1.9, .01)], [Vector2(0,0), Vector2(1,0), Vector2(1,.7), Vector2(0,.7)], .7, Vector3.BACK)
		quad("papelr", [Vector3(1.26, .0, 1.11), Vector3(-1.4, .0, 1.11), Vector3(-1.4, -1.9, 1.11), Vector3(1.26, -1.9, 1.11)], [Vector2(0,0), Vector2(1,0), Vector2(1,.7), Vector2(0,.7)], .7, Vector3.FORWARD)
		caixa("fuligem", Vector3(-1.4, -1, .56), Vector3(.02, 2.2, 1.2)); caixa("tabua", Vector3(.63, -.04, 1.13), Vector3(1.28, .12, .05), 1.1); caixa("tabua", Vector3(1.28, -.0, .56), Vector3(.07, .03, 1.1), 1.2); luzinha(Vector3(.4, -.9, .55), Vector3(.34, .27, .18) * .5, .9)
		for q in [Vector3(1.25, 0, l + .14), Vector3(.05, 0, l + .14)]: tubo("tabua", q, q + Vector3(0, 1.0, 0), .042, .042, 6, 1.1)
		caixa("tabua", Vector3(.65, .95, l + .14), Vector3(1.3, .05, .07), 1.15); for k in 6: tubo("tabua", Vector3(.2 + k * .17, 0, l + .14), Vector3(.2 + k * .17, .93, l + .14), .016, .016, 5, 1.0)
	bloco("escada", Vector3(0, 0, 0), Vector3(.9, 1.2, l + .2))
func corredor() -> void:
	comodo("papel", "piso", {"S": [vao(4.6)], "E": [vao(.95)], "N": [vao(2.9)], "W": [[.03, 1.13, 0.0, T.y - .04]]}, false); porta("S", 4.6, true); porta("E", .95); porta("N", 2.9); escada(true)
	id = "sangue"; quad("arrasto", [Vector3(4.2,.014,1.9), Vector3(6.4,.014,.75), Vector3(6.5,.014,1.2), Vector3(4.6,.014,2.0)], UM, 1.0, Vector3.UP, .5); chao("poca", 5.9, .95, .9, .7, 40); pegadas(Vector2(4.4, 1.6), Vector2(1.55, .75)); G = "S"; quad("maos", [Vector3(3.75,1.25,1.888), Vector3(3.55,1.25,1.888), Vector3(3.55,.80,1.888), Vector3(3.75,.80,1.888)], UM, 1.0, Vector3(0,0,-1)); G = "E"; quad("maos", [Vector3(6.555,1.45,.80), Vector3(6.555,1.45,1.05), Vector3(6.555,.95,1.05), Vector3(6.555,.95,.80)], UM, 1.0, Vector3(-1,0,0)); G = "base"
	comoda("N", 4.75, .8, .78, .30, 2); vela(Vector3(4.55, .81, .15), .14, 1.1); quadro("retrato", "N", 4.95, 1.62, .34, .44, .12, 1.0); quadro("retrato", "S", 2.6, 1.6, .30, .40, -.2, .9)
	id = "lixo"; caixa("vestido", Vector3(3.4, .006, .95), Vector3(3.2, .012, .80), .55); luzinha(Vector3(1.9, 2.4, .9), Vector3(.40, .50, .44) * 1.1, .5); luzinha(Vector3(5.9, 2.2, .9), Vector3(.45, .30, .18) * .8, .7); lixo(14); sombra(4.75, .2, .1, .1)
func cozinha() -> void:
	comodo("papelc", "pisoc", {"W": [vao(3.2)], "N": [[1.55, 2.65, 1.25, 2.15], vao(4.5)]}); porta("W", 3.2); porta("N", 4.5); janela("N", 2.1, 1.70, 1.1, .9, 2, 1.0, 2.5)
	# corrente na porta dos fundos
	item("corrente", func():
		for s in [0, 1]: for k in 11: var a := Vector3(3.98 + k * .104, 1.28 - .10 * sin(PI * k / 10.0) - s * .28 + (.12 if s == 0 else 0.0) * (k / 10.0), .085); tubo("lata", a, a + Vector3(.10, -.03 * cos(PI * k / 10.0), .012 * (1 if k % 2 else -1)), .013, .013, 5, 2.6)
		caixa("aco", Vector3(4.5, 1.05, .11), Vector3(.075, .085, .035), 1.2); tripa([Vector3(4.475, 1.09, .11), Vector3(4.475, 1.14, .11), Vector3(4.5, 1.16, .11), Vector3(4.525, 1.14, .11), Vector3(4.525, 1.09, .11)], .007, "aco"))
	# pia e armarios no fundo
	id = "pia"; bloco("pia", Vector3(.75, 0, 0), Vector3(2.95, .92, .60)); caixa("tabua", Vector3(2.22, .43, .29), Vector3(2.95, .86, .56), .9); caixa("esmalte", Vector3(1.50, .895, .31), Vector3(1.5, .04, .62), .95); caixa("esmalte", Vector3(3.30, .895, .31), Vector3(.80, .04, .62), .95); caixa("esmalte", Vector3(2.58, .895, .05), Vector3(.66, .04, .10), .9); caixa("esmalte", Vector3(2.58, .895, .585), Vector3(.66, .04, .07), .95)
	caixa("lata", Vector3(2.58, .74, .32), Vector3(.62, .02, .44), .9); for s in [-.31, .31]: caixa("esmalte", Vector3(2.58 + s, .82, .32), Vector3(.02, .16, .44), .6); caixa("esmalte", Vector3(2.58, .82, .545), Vector3(.62, .16, .02), .6); caixa("carne", Vector3(2.58, .835, .32), Vector3(.60, .012, .42), .55)
	tripa([Vector3(2.58, .91, .07), Vector3(2.58, 1.12, .07), Vector3(2.58, 1.17, .14), Vector3(2.58, 1.12, .22)], .011, "aco")
	for k in 5: caixa("tabua", Vector3(1.05 + k * .585, .42, .575), Vector3(.54, .68, .02), 1.12, Basis(Vector3.UP, .5 if k == 1 else 0.0)); caixa("lata", Vector3(1.05 + k * .585 + .20, .66, .592), Vector3(.02, .08, .02), 2.4)
	caixa("tabua", Vector3(.98, 1.85, .16), Vector3(.80, .72, .32), .95); caixa("tabua", Vector3(3.25, 1.85, .16), Vector3(.80, .72, .32), .95); for x in [.79, 1.17, 3.06, 3.44]: caixa("tabua", Vector3(x, 1.85, .328), Vector3(.35, .66, .02), 1.15)
	item("bala2", func(): cx9(Vector3(1.55, .917, .32), .4)); vela(Vector3(1.16, .915, .28), .11, .9)
	# geladeira escancarada
	id = "geladeira"; bloco("geladeira", Vector3(0, 0, .75), Vector3(.68, 1.65, .70)); var gx := .34; for q in [[Vector3(gx, .06, 1.10), Vector3(.62, .12, .66)], [Vector3(gx, 1.60, 1.10), Vector3(.62, .06, .66)], [Vector3(gx, .83, .79), Vector3(.62, 1.52, .05)], [Vector3(gx, .83, 1.41), Vector3(.62, 1.52, .05)], [Vector3(.05, .83, 1.10), Vector3(.05, 1.52, .6)]]: caixa("esmalte", q[0], q[1], .95)
	for y in [.45, .85, 1.22]: caixa("lata", Vector3(gx, y, 1.10), Vector3(.52, .012, .58), 2.0)
	caixa("esmalte", Vector3(.98, .86, 1.52), Vector3(.62, 1.44, .06), .95, Basis(Vector3.UP, -.30)); id = "corpo"; bolha("carne", Vector3(.42, .53, 1.08), Vector3(.15, .08, .18), .2, 1.0, 21); bolha("carne", Vector3(.38, .92, 1.02), Vector3(.12, .07, .10), .2, .9, 22); pedaco("homem", [4], 4, Vector3(.44, 1.30, 1.12), Vector3(0, 60, 14)); luzinha(Vector3(.60, 1.45, 1.1), Vector3(.62, .72, .66) * .8, 1.6); chao("poca", .85, 1.15, .9, .7, 30)
	# a mesa onde ele corta
	var m := Vector3(2.55, 0, 2.55); mesa(m, 0.0, 1.75, .85); id = "corpo"; var o := cadaver("zumbi", {0: Vector3(0, 0, 0), 1: Vector3(-8, 0, 0), 2: Vector3(-6, 0, 6), 5: Vector3(-10, 0, -20), 6: Vector3(-30, 0, 0), 8: Vector3(20, 0, -30), 9: Vector3(30, 0, 0)}, T3(m + Vector3(.10, .86, 0), Vector3(-90, -90, 0)), [4, 3, 11, 12, 13, 14, 15, 16]); toco(o[3], o[3] - o[2], .064); for q in [11, 14]: toco(o[q] + Vector3(.05, 0, 0), Vector3(1, 0, 0), .082)
	bolha("carne", o[1].lerp(o[2], .4) + Vector3(0, .12, 0), Vector3(.16, .05, .085), .25, 1.0, 5); tripa([o[1] + Vector3(-.05, .15, 0), o[1] + Vector3(0, .17, .10), o[1] + Vector3(.02, .06, .24), m + Vector3(.0, .76, .36), m + Vector3(.02, .74, .45), m + Vector3(.03, .55, .47), m + Vector3(.02, .34, .47), m + Vector3(.05, .22, .48), m + Vector3(.03, .30, .50)], .019)
	chao("poca", m.x, m.z, 1.5, .75, 0, .746); chao("poca", m.x + .1, m.z + .5, 1.6, 1.2, 60); chao("poca", 3.8, 2.6, .9, .7, 100); pedaco("zumbi", [12, 13], 12, m + Vector3(.80, .82, .27), Vector3(-90, -92, 0))
	id = "cutelo"; caixa("aco", m + Vector3(.52, .84, -.22), Vector3(.24, .12, .006), 1.4, Basis(Vector3(0,0,1), -.5)); tubo("tabua", m + Vector3(.62, .80, -.22), m + Vector3(.74, .87, -.22), .014, .014, 6, 1.2)
	quad("arrasto", [Vector3(.3,.014,2.95), Vector3(2.4,.014,2.75), Vector3(2.4,.014,3.35), Vector3(.3,.014,3.45)], UM, 1.0, Vector3.UP, .5); G = "N"; quad("jorro", [Vector3(3.0,1.9,.012), Vector3(4.0,1.9,.012), Vector3(4.0,.92,.012), Vector3(3.0,.92,.012)], UM, 1.0, Vector3(0,0,1)); G = "base"
	cadeira(Vector3(3.75, 0, 3.35), 40, true); cadeira(Vector3(1.35, 0, 2.2), 100); bloco("cadeira", Vector3(1.15, 0, 2.0), Vector3(.4, .42, .4)); id = "gancho"; for k in 4: tubo("aco", Vector3(1.9 + k * .42, T.y - .14, 2.15), Vector3(1.9 + k * .42, 1.95, 2.15), .007, .007, 4, 1.2)
	id = "corpo"; pedaco("homem", [12, 13], 13, Vector3(2.32, 1.92, 2.15), Vector3(0, 40, 180), {13: Vector3(40, 0, 0)}); pedaco("zumbi", [5, 6, 7], 7, Vector3(3.16, 1.93, 2.15), Vector3(0, 100, 200)); lixo(14); sombra(m.x, m.z, 1.9, 1.5, Vector2(2.1, -.6)); luzinha(Vector3(3.9, 2.3, 3.4), Vector3(.40, .46, .42) * .8, .5)
func banheiro() -> void:
	comodo("papelb", "pisob", {"W": [vao(2.1)], "N": [[1.95, 2.55, 1.45, 2.05]]}, false); porta("W", 2.1); janela("N", 2.25, 1.75, .6, .6, 1, 1.1, 2.2)
	id = "banheira"; bloco("banheira", Vector3(.95, 0, 0), Vector3(1.72, .60, .78)); var c := Vector3(1.81, 0, .40); for q in [[Vector3(0, .33, -.35), Vector3(1.70, .46, .06)], [Vector3(0, .33, .35), Vector3(1.70, .46, .06)], [Vector3(-.82, .33, 0), Vector3(.06, .46, .70)], [Vector3(.82, .33, 0), Vector3(.06, .46, .70)]]: caixa("esmalte", c + q[0], q[1], 1.0)
	for q in [[Vector3(0, .57, -.35), Vector3(1.0, 0, 0)], [Vector3(0, .57, .35), Vector3(1.0, 0, 0)]]: tubo("esmalte", c + q[0] - q[1] * .85, c + q[0] + q[1] * .85, .04, .04, 8, 1.1)
	for x in [-.82, .82]: tubo("esmalte", c + Vector3(x, .57, -.35), c + Vector3(x, .57, .35), .04, .04, 8, 1.1)
	for x in [-.7, .7]: for z in [-.28, .28]: caixa("aco", c + Vector3(x, .05, z), Vector3(.07, .10, .07), .8)
	caixa("carne", c + Vector3(0, .46, 0), Vector3(1.62, .01, .66), .42); id = "corpo"; var o := cadaver("homem", {0: Vector3(-40, 0, 0), 1: Vector3(4, 0, 0), 2: Vector3(12, 0, 0), 4: Vector3(-34, 14, 10), 11: Vector3(-62, -10, 0), 12: Vector3(62, 0, 0), 14: Vector3(-60, 10, 0), 15: Vector3(74, 0, 0), 5: Vector3(-40, 0, -34), 6: Vector3(20, 0, 24), 8: Vector3(-10, 0, -20)}, T3(c + Vector3(-.22, .34, 0), Vector3(0, 90, 0)))
	for k in 5: G = "base"; plano("jorro", c + Vector3(-.5 + k * .09, .40 - .02 * (k % 2), .383), Vector3(.05, 0, 0), Vector3(0, -.16, 0)); chao("poca", 1.6, 1.05, 1.1, .8, 15); chao("poca", 1.2, 1.7, .6, .5, 80)
	id = "pia"; bloco("pia", Vector3(0, 0, 1.08), Vector3(.46, .85, .54)); torno("esmalte", Vector3(.24, 0, 1.35), Basis.IDENTITY, [[.12, 0], [.07, .1], [.06, .6], [.16, .70]], 8, .95); caixa("esmalte", Vector3(.23, .77, 1.35), Vector3(.44, .13, .54), 1.0); caixa("carne", Vector3(.25, .836, 1.42), Vector3(.28, .004, .30), .4); tubo("aco", Vector3(.06, .84, 1.42), Vector3(.17, .93, 1.42), .012, .010, 6, 1.4)
	item("vida2", func(): maleta(Vector3(.23, .838, 1.20), 1.5)); G = "W"; id = "pistas"; caixa("tabua", Vector3(.02, 1.55, 1.35), Vector3(.03, .70, .50), .9, Basis.IDENTITY, .8, {2: "espelho"}); quad("maos", [Vector3(.04,1.62,1.46), Vector3(.04,1.62,1.26), Vector3(.04,1.18,1.26), Vector3(.04,1.18,1.46)], UM, 1.0, Vector3(1,0,0)); G = "base"
	id = "vaso"; bloco("vaso", Vector3(.12, 0, .12), Vector3(.62, .75, .42)); var v := Vector3(.52, 0, .34); torno("esmalte", v, Basis.IDENTITY, [[.13, 0], [.10, .12], [.18, .36], [.20, .40], [.15, .41]], 9, 1.0); chao("fuligem", v.x, v.z, .24, .24, 0, .412); caixa("esmalte", Vector3(.18, .60, .34), Vector3(.18, .38, .42), 1.0); caixa("esmalte", Vector3(.18, .80, .34), Vector3(.21, .03, .45), 1.1)
	vela(Vector3(2.6, .61, .40), .10, 1.0); lixo(6); sombra(.5, 1.4, .8, .5, Vector2(2.4, -.4)); luzinha(Vector3(1.9, 2.3, 2.4), Vector3(.36, .42, .38) * .8, .5)
func patamar() -> void:
	furo = Vector2(1.26, 1.12); comodo("papelr", "piso", {"N": [vao(2.7), vao(4.6)], "E": [[.50, 1.40, .95, 2.05]]}, false); furo = Vector2.ZERO; porta("N", 2.7); porta("N", 4.6, false, 1.35); janela("E", .95, 1.50, .9, 1.1, 2, 1.0, 2.6); escada(false)
	pegadas(Vector2(1.5, .8), Vector2(4.5, .45)); id = "sangue"; G = "N"; quad("maos", [Vector3(3.20,1.25,.012), Vector3(3.40,1.25,.012), Vector3(3.40,.80,.012), Vector3(3.20,.80,.012)], UM, 1.0, Vector3(0,0,1)); quad("jorro", [Vector3(3.3,2.0,.012), Vector3(4.05,2.0,.012), Vector3(4.05,1.0,.012), Vector3(3.3,1.0,.012)], UM, 1.0, Vector3(0,0,1)); G = "base"
	# alguem que nao chegou na escada
	id = "corpo"; bloco("corpo", Vector3(1.6, 0, 1.42), Vector3(1.6, .25, .4)); var o := cadaver("homem", {2: Vector3(0, 20, 0), 4: Vector3(10, 40, 0), 5: Vector3(0, 0, -60), 6: Vector3(-30, 0, 0), 8: Vector3(0, 0, -20), 11: Vector3(0, 0, -6), 12: Vector3(20, 0, 0), 14: Vector3(0, 0, 10)}, T3(Vector3(2.5, .13, 1.62), Vector3(90, -90, 0)), [15, 16]); toco(o[15], o[15] - o[14], .055); chao("poca", 2.6, 1.40, 1.3, .8, 5); chao("poca", 3.2, 1.35, .5, .4, 5, .013)
	comoda("S", 4.4, .9, .80, .30, 3); vela(Vector3(4.65, .83, 1.75), .13, 1.1); quadro("retrato", "S", 4.35, 1.6, .32, .42, .16, 1.0); luzinha(Vector3(1.8, 2.3, 1.0), Vector3(.40, .46, .42), .5); id = "lixo"; caixa("vestido", Vector3(3.6, .006, .85), Vector3(3.4, .012, .7), .5); lixo(12)
func pais() -> void:
	comodo("papelr", "piso", {"W": [vao(3.0)], "N": [[3.35, 4.25, 1.0, 2.05]]}); porta("W", 3.0); janela("N", 3.8, 1.52, .9, 1.05, 3, 1.0, 2.8); cama(Vector3(2.0, 0, 0), 1.55, 2.05)
	id = "cama"; bolha("lencol", Vector3(1.65, .55, .34), Vector3(.30, .09, .19), .08, 1.2, 31); bolha("lencol", Vector3(2.37, .55, .34), Vector3(.30, .09, .19), .08, 1.2, 32); caixa("colcha", Vector3(2.0, .52, 1.62), Vector3(1.60, .05, .84), 1.2); quad("colcha", [Vector3(2.8,.54,1.2), Vector3(2.8,.54,2.04), Vector3(2.84,.16,2.04), Vector3(2.83,.24,1.2)], [Vector2(0,0), Vector2(1,0), Vector2(1,.5), Vector2(0,.5)], 1.1); quad("colcha", [Vector3(1.2,.54,2.05), Vector3(2.8,.54,2.05), Vector3(2.8,.18,2.08), Vector3(1.2,.26,2.08)], [Vector2(0,0), Vector2(2,0), Vector2(2,.5), Vector2(0,.5)], 1.1)
	# ela: aberta do peito a barriga, com o braco para fora da cama
	id = "corpo"; var o := cadaver("zumbi", {1: Vector3(0, 0, 4), 2: Vector3(-4, 0, 3), 4: Vector3(8, -40, 0), 5: Vector3(0, 0, -50), 6: Vector3(-60, 0, 0), 8: Vector3(16, 0, 42), 9: Vector3(60, 0, 0), 11: Vector3(0, 0, -5), 14: Vector3(0, 0, 8)}, T3(Vector3(2.32, .62, 1.12), Vector3(-90, 0, 0)))
	var pe: Vector3 = o[1].lerp(o[2], .7) + Vector3(0, .115, 0); bolha("carne", pe, Vector3(.10, .045, .19), .25, 1.0, 33); for k in 5: for s in [-1, 1]: tripa([pe + Vector3(s * .03, .02, -.14 + k * .055), pe + Vector3(s * .10, .09, -.14 + k * .055), pe + Vector3(s * .15, .13, -.13 + k * .055)], .008, "cera")
	tripa([pe + Vector3(.02, .03, .10), pe + Vector3(.14, .04, .16), pe + Vector3(.30, -.04, .14), Vector3(2.80, .56, 1.05), Vector3(2.86, .42, 1.06), Vector3(2.87, .20, 1.05), Vector3(2.90, .03, 1.08), Vector3(3.04, .025, 1.18), Vector3(3.12, .025, 1.06)], .019); sujos = [[Vector3(2.3, .5, .9), .60]]; chao("poca", 3.0, 1.1, .9, .9, 10); chao("poca", 1.55, 2.6, .8, .7, 60)
	G = "N"; id = "sangue"; quad("jorro", [Vector3(1.5,2.2,.012), Vector3(2.9,2.2,.012), Vector3(2.9,1.0,.012), Vector3(1.5,1.0,.012)], UM, 1.0, Vector3(0,0,1)); G = "base"
	comoda("W", 1.45, .95, .82, .42, 4); item("alicate", func(): alicate(Vector3(.30, .855, 1.28), .9)); item("bala3", func(): cx9(Vector3(.30, .852, 1.68), 1.3)); vela(Vector3(.16, .85, 1.06), .13, 1.0); G = "W"; id = "pistas"; caixa("tabua", Vector3(.03, 1.45, 1.45), Vector3(.03, .75, .56), .95, Basis.IDENTITY, .8, {2: "espelho"}); G = "base"
	id = "guarda"; bloco("guarda", Vector3(.05, 0, .02), Vector3(.95, 1.95, .56)); caixa("tabua", Vector3(.53, .98, .28), Vector3(.95, 1.95, .52), .9); caixa("tabua", Vector3(.53, 1.97, .29), Vector3(1.03, .05, .60), 1.15); for s in [-.235, .235]: caixa("tabua", Vector3(.53 + s, 1.0, .555), Vector3(.45, 1.78, .025), 1.12); caixa("lata", Vector3(.53 + s * .15, 1.0, .575), Vector3(.018, .10, .02), 2.4)
	cadeira(Vector3(3.75, 0, 2.9), -130, true); lixo(12); sombra(2.0, 1.2, 1.6, 1.8, Vector2(3.8, -.8)); luzinha(Vector3(2.4, 2.3, 3.4), Vector3(.38, .43, .39) * .8, .5)
func alicate(p: Vector3, g: float) -> void:        # corta-corrente de 60 cm
	var B := Basis(Vector3.UP, g); for s in [-1, 1]: tubo("vestido", p + B * Vector3(s * .05, .012, -.26), p + B * Vector3(s * .018, .012, .08), .012, .010, 6, 1.6); tubo("aco", p + B * Vector3(s * .018, .012, .08), p + B * Vector3(s * -.006, .012, .16), .013, .012, 6, 1.2); caixa("aco", p + B * Vector3(s * .012, .012, .195), Vector3(.020, .018, .08), 1.3, B * Basis(Vector3.UP, s * .16))
	tubo("aco", p + B * Vector3(0, .0, .15), p + B * Vector3(0, .028, .15), .014, .014, 7, 1.5)
func menina() -> void:                             # o quarto dela: ninguem morto aqui. ela fugiu pela janela
	comodo("papele", "piso", {"W": [vao(2.8)], "N": [[2.85, 3.75, .95, 2.05]]}); porta("W", 2.8); janela("N", 3.3, 1.50, .9, 1.1, 0, 1.15, 2.7, true); cama(Vector3(1.05, 0, 0), .95, 1.75)
	id = "cama"; bolha("lencol", Vector3(1.05, .55, .30), Vector3(.28, .08, .17), .08, 1.2, 41); quad("colcha", [Vector3(.62,.525,.62), Vector3(1.50,.525,.80), Vector3(1.50,.525,1.72), Vector3(.62,.525,1.72)], [Vector2(0,0), Vector2(1.2,0), Vector2(1.2,1.2), Vector2(0,1.2)], 1.25, Vector3.UP)
	# corda de lencol amarrada no pe da cama, saindo pela janela
	id = "corda"; tripa([Vector3(1.50, .44, 1.70), Vector3(1.62, .30, 1.62), Vector3(1.95, .06, 1.45), Vector3(2.45, .045, 1.10), Vector3(2.90, .10, .66), Vector3(3.15, .55, .30), Vector3(3.26, .93, .16), Vector3(3.30, 1.00, .02), Vector3(3.30, .90, -.14), Vector3(3.30, .3, -.20)], .034, "lencol"); for p in [Vector3(1.52, .43, 1.70), Vector3(2.2, .06, 1.28), Vector3(3.02, .30, .46)]: bolha("lencol", p, Vector3(.065, .055, .065), .15, 1.1, 42)
	pegadas(Vector2(.7, 2.75), Vector2(3.15, .55)); id = "sangue"; G = "N"; quad("maos", [Vector3(3.62,1.02,.13), Vector3(3.74,1.02,.13), Vector3(3.74,.78,.13), Vector3(3.62,.78,.13)], UM, 1.0, Vector3(0,0,1)); G = "base"
	quadro("des1", "N", 2.0, 1.50, .34, .255, .05, 1.8); quadro("des2", "W", 1.95, 1.45, .31, .23, -.06, 1.6); quadro("des0", "W", 1.5, 1.62, .28, .21, .1, 1.4); quadro("des0", "N", 2.42, 1.30, .26, .19, -.12, 1.3)
	comoda("W", 1.72, .62, .55, .34, 2); vela(Vector3(.16, .58, 1.62), .10, 1.0)
	# mesinha, banquinho e brinquedos
	id = "brinquedo"; caixa("tabua", Vector3(2.35, .46, .34), Vector3(.70, .03, .44), 1.15); for x in [2.05, 2.65]: for z in [.17, .51]: caixa("tabua", Vector3(x, .225, z), Vector3(.04, .45, .04), 1.0)
	bloco("brinquedo", Vector3(2.0, 0, .12), Vector3(.70, .47, .44)); for k in 4: tubo(["vestido", "cera", "colcha", "vestido"][k], Vector3(2.2 + k * .08, .482, .30 + .04 * (k % 2)), Vector3(2.27 + k * .08, .482, .36), .005, .004, 5, 1.6); caixa("cera", Vector3(2.42, .478, .40), Vector3(.21, .004, .15), 1.3, Basis(Vector3.UP, .3))
	for k in 5: caixa(["vestido", "cera", "colcha"][k % 3], Vector3(3.55 + .09 * (k % 3), .035 + (.07 if k == 4 else 0.0), 2.2 + .10 * (k / 2)), Vector3(.07, .07, .07), 1.5, Basis(Vector3.UP, k * .7)); bolha("cera", Vector3(2.9, .09, 2.5), Vector3(.09, .09, .09), .0, .8, 3)
	item("cx12", func(): cx12(Vector3(1.64, .0, .85), .5)); lixo(8); sombra(1.05, 1.0, 1.0, 1.2, Vector2(3.4, -.8)); sombra(2.35, .34, .9, .6, Vector2(3.6, -.6)); luzinha(Vector3(2.4, 2.3, 3.0), Vector3(.40, .44, .38) * .8, .5)

# ---------- luz assada em cada canto dos poligonos
func luz(p: Vector3, n: Vector3, meu := "") -> Vector3:
	var c := amb * (.86 + .14 * n.y); var o := p + n * .03
	for L in luzes:
		var d: Vector3 = L[0] - o; var q := d.length(); d /= q; var k: float = maxf(n.dot(d) * .78 + .22, 0) / (1 + q * q * L[2]); if L[3] != Vector3.ZERO: k *= .22 + .78 * smoothstep(.55, .98, -d.dot(L[3]))
		if k < .003: continue
		for b in caixas: if b[1] != meu and b[0].intersects_segment(o, L[0] - d * .05) != null: k *= .22; break
		c += L[1] * k
	if n.y > .9 and p.y < .05: for b in caixas: if b[0].position.y < .7: var a: AABB = b[0]; c *= .45 + .55 * smoothstep(0, .45, Vector2(maxf(maxf(a.position.x - p.x, p.x - a.end.x), 0), maxf(maxf(a.position.z - p.z, p.z - a.end.z), 0)).length())
	if meu == "casco": var e := minf(minf(p.y if n.y < .5 else 9.0, T.y - p.y if n.y > -.5 else 9.0), minf(p.x if n.x < .5 else 9.0, p.z if n.z < .5 else 9.0)); c *= .50 + .50 * smoothstep(0, .55, e)
	return c
func grava(n: String) -> Dictionary:
	var grupos := {}
	for ch in S:
		var q: PackedStringArray = ch.split("|")
		if not grupos.has(q[0]): grupos[q[0]] = []
		grupos[q[0]].append(q[1])
	var memo := {}; var lista := []
	for g in grupos:
		var m := ArrayMesh.new()
		for t in grupos[g]:
			var s: Array = S[g + "|" + t]; var livre: bool = t in SOMA or t in ["chama", "sombra"]; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for k in s[0].size():
				var c: Vector3 = Vector3.ONE * s[3][k]
				if not livre and s[3][k] > 0:
					var ch := [s[0][k].snappedf(.01), s[1][k].snappedf(.1), s[4][k]]; if not memo.has(ch): memo[ch] = luz(s[0][k], s[1][k], s[4][k])
					c *= memo[ch]; if s[4][k] in ["sofa", "saco", "cama", "corpo"] and not t in COMBINA: for q in sujos: c *= Vector3(.75, .16, .13).lerp(Vector3.ONE, smoothstep(q[1] * .45, q[1], s[0][k].distance_to(q[0])))
				elif s[3][k] < 0: c = Vector3.ONE * 1.25
				st.set_color(Color(sqrt(clampf(c.x / 4, 0, 1)), sqrt(clampf(c.y / 4, 0, 1)), sqrt(clampf(c.z / 4, 0, 1)))); st.set_uv(s[2][k]); st.add_vertex(s[0][k])
			st.index(); st.commit(m); m.surface_set_name(m.get_surface_count() - 1, t)
		var arq: String = n + "_" + g.replace("i:", "i_"); ResourceSaver.save(m, "res://arte/dentro/%s.res" % arq, ResourceSaver.FLAG_COMPRESS); lista.append(arq)
	return {malhas = lista, luzes = luzes.map(func(l): return [l[0].x, l[0].y, l[0].z, l[1].x, l[1].y, l[1].z, l[2]]), caixas = caixas.map(func(b): var a: AABB = b[0]; return [a.position.x, a.position.y, a.position.z, a.size.x, a.size.y, a.size.z])}
func _initialize() -> void:
	var so := OS.get_environment("SO")
	for i in Dentro.SALAS.size():
		var q: Dictionary = Dentro.SALAS[i]; if so != "" and so != q.n: continue
		S = {}; caixas = []; luzes = []; sujos = []; tris = 0; G = "base"; R.seed = 4; T = q.t; olho = q.cameras[0][0]; lateral = (olho - (q.cameras[0][1] as Vector3)).cross(Vector3.UP).normalized() * -1; var t0 := Time.get_ticks_msec(); call(q.n)
		var f := FileAccess.open("res://arte/dentro/%s.json" % q.n, FileAccess.WRITE); f.store_string(JSON.stringify(grava(q.n))); f.close(); print(q.n, " triangulos ", tris, " em ms ", Time.get_ticks_msec() - t0)
	if so == "" or so == "doze":                     # a 12 que vai na mao dele
		S = {}; caixas = []; luzes = []; sujos = []; amb = Vector3.ONE; G = "mao"; id = "arma"; espingarda(Basis.IDENTITY, Vector3.ZERO, 1.0); grava("doze")
	quit()
