class_name Fazenda extends Casa
## Fazenda abandonada no fim da estrada: casa de dois andares, celeiro, trator, milharal,
## o portão de ferro da entrada e a trilha na mata que sai por trás.
## Tudo em medidas locais; no mundo ela fica deslocada de ORIGEM.
const ORIGEM := Vector3(36, 0, 0)
const PORTAO := Vector2(17.0, 3.8)            # no mundo: meio do vão, na estrada
var R := RandomNumberGenerator.new()
var folhas: Array = []; var abertura := 0.0; var aberto := false

# onde dá para andar (no mundo)
const AREAS := [Rect2(-10.6, -4.6, 29.0, 11.2), Rect2(17.0, 1.4, 21.0, 5.0), Rect2(26.0, -10.2, 27.0, 19.2),
	Rect2(39.6, -20.5, 2.1, 11.0), Rect2(36.0, -48.6, 9.0, 29.6),
	Rect2(41.45, -52.8, .9, 4.6), Rect2(35.0, -79.6, 13.0, 27.2),         # a tábua sobre a vala e o pomar
	Rect2(38.83, -94.6, 1.8, 15.6), Rect2(32.0, -117.0, 20.0, 23.0),     # a ponte de ferro e a clareira da casa verde
	Rect2(34.0, -128.0, 4.0, 12.0), Rect2(30.0, -148.0, 22.0, 21.0),           # a trilha e a cabana na mata
	Rect2(41.6, -19.9, 7.5, 9.8),                                                # a frente do celeiro
	Rect2(90.0, -70.0, 9.0, 7.0)]                                               # o porão (fica à parte)
static func prende(p: Vector2) -> Vector2:
	if Dentro.dentro(p): return Dentro.prende(p)
	if Pronto.no_pronto(p): return Pronto.prende(p)
	var melhor := p; var d := INF
	for a in AREAS:
		var q: Vector2 = p.clamp(a.position, a.end)
		if p.distance_squared_to(q) < d: d = p.distance_squared_to(q); melhor = q
	return melhor
# obstáculos (no mundo)
static func barreiras() -> Array:
	return paredes_verdes() + paredes_mata() + [Rect2(26.6, -18.4, 13.2, 7.9), Rect2(41.8, -27.2, 7.5, 7.3), Rect2(28.4, -4.5, 4.2, 2.2),
		Rect2(16.8, -4.8, .4, 6.0), Rect2(16.8, 6.4, .4, 3.0)]
static func circulos() -> Array:
	return [[38.8, -20.5, .7], [25.0, -16.0, .6], [53.0, -16.0, .35]]
static func solidos() -> Array:
	return [AABB(Vector3(35.7, 0, -113.1), Vector3(9.6, 3.0, .2)), AABB(Vector3(35.7, 0, -113), Vector3(.2, 3.0, 5)), AABB(Vector3(45.1, 0, -113), Vector3(.2, 3.0, 5)),
		AABB(Vector3(27, 0, -18), Vector3(12.6, 5.5, 6.5)), AABB(Vector3(41.9, 0, -27), Vector3(7.2, 5.5, 7.0))]

func _ready() -> void:
	position = ORIGEM
## Montar esta fazenda é o mais demorado do jogo inteiro. Só acontece quando alguém escolhe o mapa antigo.
var montada := false
func prepara() -> void:
	if montada: return
	montada = true; RT.seed = 8; R.seed = 4
	monta(); fecha(self)
	for lado in [-1.0, 1.0]: folha(lado)

# transforma o que foi desenhado em malhas, uma por textura. O cenário vai partido em blocos:
# o que sai do quadro ou fica atrás da neblina não é desenhado.
const BLOCO := 16.0
const NEVOA := Vector2(9, 40)
const SOME := 52.0                       # distância do centro do bloco a partir da qual ele some (já dentro da neblina)
func fecha(pai: Node3D) -> void:
	for t in sts:
		var textura: Texture2D
		if t == "vidro":
			var im := Image.create(1, 1, false, Image.FORMAT_RGB8); im.fill(Color("121315")); textura = ImageTexture.create_from_image(im)
		else: textura = load(cam_de(t))
		var mat := Mundo.material(textura); mat.set_shader_parameter("torta", .1); mat.set_shader_parameter("alcance", NEVOA)
		var malha: ArrayMesh = sts[t].commit()
		for parte in (parte_em_blocos(malha) if pai == self else [malha]):
			var o := MeshInstance3D.new(); o.mesh = parte; o.material_override = mat
			if pai == self: o.visibility_range_end = SOME
			pai.add_child(o)
	sts = {}
func parte_em_blocos(m: ArrayMesh) -> Array:
	var a := m.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; var cor: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var blocos := {}
	for i in range(0, v.size(), 3):
		var c := (v[i] + v[i + 1] + v[i + 2]) / 3.0
		var k := Vector2i(floori(c.x / BLOCO), floori(c.z / BLOCO))
		if not blocos.has(k): blocos[k] = SurfaceTool.new(); blocos[k].begin(Mesh.PRIMITIVE_TRIANGLES)
		var s: SurfaceTool = blocos[k]
		for j in [i, i + 1, i + 2]:
			s.set_normal(n[j]); s.set_uv(uv[j]); s.set_color(cor[j]); s.add_vertex(v[j])
	return blocos.values().map(func(s): return s.commit())

# uma folha do portão, presa no pilar do lado dado (-1 ou 1)
func folha(lado: float) -> void:
	var no := Node3D.new(); add_child(no); no.position = Vector3(PORTAO.x - ORIGEM.x, 0, PORTAO.y + lado * 2.15)
	var d := -lado
	for i in 11:
		var z := d * (.08 + i * .2); var alto := 1.75 + .12 * sin(i * .31)
		caixa("ferro", Vector3(0, alto / 2 + .1, z), Vector3(.045, alto, .045), 1.1)
		tri("ferro", Vector3(0, alto + .1, z - .05), Vector3(0, alto + .24, z), Vector3(0, alto + .1, z + .05))
	for y in [.28, .5, 1.45]: caixa("ferro", Vector3(0, y, d * 1.08), Vector3(.05, .05, 2.1), 1.2)
	caixa("ferro", Vector3(0, 1.0, d * .06), Vector3(.07, 1.95, .07), 1.0)
	caixa("ferro", Vector3(0, 1.05, d * 2.0), Vector3(.1, .34, .24), .8)
	fecha(no); folhas.append([no, lado])

# o portão abre quando o herói chega perto, e fica aberto
func vigia(p: Vector2, dt: float) -> bool:
	if not aberto and p.distance_to(PORTAO) < 2.6: aberto = true
	abertura = move_toward(abertura, 1.0 if aberto else 0.0, dt * .9)
	for f in folhas: f[0].rotation.y = -f[1] * 1.35 * smoothstep(0, 1, abertura)
	return aberto

func portal() -> void:
	var x := PORTAO.x - ORIGEM.x
	for lado in [-1.0, 1.0]:
		var z: float = PORTAO.y + lado * 2.45
		caixa("muro", Vector3(x, 1.15, z), Vector3(.6, 2.3, .58))
		caixa("muro", Vector3(x, 2.36, z), Vector3(.72, .14, .7), .75)
		# muro baixo de pedra para os lados
		var fim: float = -5.0 if lado < 0 else 9.6
		var ini: float = z + lado * .29
		caixa("muro", Vector3(x, .55, (ini + fim) / 2), Vector3(.42, 1.1, absf(fim - ini)), .9)
		caixa("muro", Vector3(x, 1.14, (ini + fim) / 2), Vector3(.52, .1, absf(fim - ini)), 1.15)

# estrada que liga a casa de madeira ao caminho da fazenda
func ligacao() -> void:
	var x := 17.6
	var meio := func(v: float) -> float: return lerpf(3.5 + .5 * sin(v * .33 + 1.0), 3.6, smoothstep(18.0, 30.0, v))
	while x < 36.4:
		var x1 := minf(x + 1.0, 36.6); var a: float = meio.call(x); var b: float = meio.call(x1); var u := x - ORIGEM.x; var u1 := x1 - ORIGEM.x
		quad("terra", [Vector3(u, .06, a - 1.45), Vector3(u1, .06, b - 1.45), Vector3(u1, .06, b + 1.45), Vector3(u, .06, a + 1.45)], Vector3.UP, 1.05)
		for s in [-.6, .6]:
			quad("terra", [Vector3(u, .09, a + s - .17), Vector3(u1, .09, b + s - .17), Vector3(u1, .09, b + s + .17), Vector3(u, .09, a + s + .17)], Vector3.UP, .55)
		x = x1

# trilha na mata atrás da fazenda, com troncos cobertos de musgo e placas
func trilha_x(z: float) -> float: return 4.7 + 1.3 * sin((z + 19.0) * .16) * smoothstep(-19.0, -25.0, z)
func tronco(p: Vector3, g: float, alto: float) -> void:
	var tom := R.randf_range(.7, 1.05)
	for k in 5:
		var a0 := TAU * k / 5.0; var a1 := TAU * (k + 1) / 5.0
		var r0 := Vector3(cos(a0), 0, sin(a0)); var r1 := Vector3(cos(a1), 0, sin(a1))
		for j in 3:
			var y0 := alto * j / 3.0; var y1 := alto * (j + 1) / 3.0; var g0 := g * (1.0 - .22 * j); var g1 := g * (1.0 - .22 * (j + 1))
			quad("tronco", [p + r0 * g1 + Vector3.UP * y1, p + r1 * g1 + Vector3.UP * y1, p + r1 * g0 + Vector3.UP * y0, p + r0 * g0 + Vector3.UP * y0], (r0 + r1).normalized(), tom)
	for i in R.randi_range(3, 7):
		var y := R.randf_range(1.6, alto * .9); var dir := Vector3(R.randf_range(-1, 1), R.randf_range(-.45, .1), R.randf_range(-1, 1)).normalized()
		viga(p + Vector3.UP * y, p + Vector3.UP * y + dir * R.randf_range(.4, 1.3), Vector2(.05, .05))
func placa(p: Vector3, giro: float, torta: float) -> void:
	var B := Basis(Vector3.UP, giro) * Basis(Vector3(0, 0, 1), torta); var h := .34
	var q := func(a: float, b: float) -> Vector3: return p + B * Vector3(a * h, b * h, 0)
	var s := st("placa"); var P := [q.call(-1, 1), q.call(1, 1), q.call(1, -1), q.call(-1, -1)]; var U := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for i in [0, 1, 2, 0, 2, 3]:
		s.set_color(Color.WHITE); s.set_normal(B * Vector3(0, .3, 1).normalized()); s.set_uv(U[i]); s.add_vertex(P[i])
func trilha() -> void:
	var z := -10.0
	while z > -48.8:
		var z1 := z - 1.0; var a := trilha_x(z); var b := trilha_x(z1)
		quad("terra", [Vector3(b - 1.0, .07, z1), Vector3(b + 1.0, .07, z1), Vector3(a + 1.0, .07, z), Vector3(a - 1.0, .07, z)], Vector3.UP, .72)
		z = z1
	# os dois troncos da entrada, com as placas
	var e := Vector3(trilha_x(-22.0) - 1.45, 0, -22.0); tronco(e, .26, 9.0)
	placa(e + Vector3(.05, 2.35, .34), .1, .16); placa(e + Vector3(.02, 1.66, .36), .05, -.03)
	var f := Vector3(trilha_x(-27.5) + 1.4, 0, -27.5); tronco(f, .22, 8.5); placa(f + Vector3(-.03, 1.75, .3), -.08, -.05)
	var n := 0
	while n < 190:
		var p := Vector3(R.randf_range(-7, 17), 0, R.randf_range(-47, -19.5))
		if absf(p.x - trilha_x(p.z)) < 1.6 or (p.x > 5.2 and p.x < 14.0 and p.z > -28.5): continue
		if p.z > -23.0 and (p.x < 1.5 or p.x > 14.5) and R.randf() < .5: continue
		tronco(p, R.randf_range(.1, .27), R.randf_range(6.5, 11.0)); n += 1
	for i in 90:                                                  # moitas e galhos caídos
		var pz := R.randf_range(-47, -20); var px := trilha_x(pz) + (1.0 if i % 2 else -1.0) * R.randf_range(1.1, 3.2)
		if px > 5.6 and pz > -28.0: continue
		viga(Vector3(px, .08, pz), Vector3(px + R.randf_range(-.7, .7), R.randf_range(.1, .6), pz + R.randf_range(-.7, .7)), Vector2(.05, .05))

func cam_de(t: String) -> String:
	return "res://arte/fazenda/%s.png" % t if ResourceLoader.exists("res://arte/fazenda/%s.png" % t) else "res://arte/casa/%s.png" % t
func tam(t: String) -> Vector2:
	if t == "vidro": return Vector2.ONE
	return Vector2(load(cam_de(t)).get_size())
func tri(t: String, a: Vector3, b: Vector3, c: Vector3, cor := 1.0) -> void:
	quad(t, [a, b, c, c], (b - a).cross(c - a).normalized(), cor)
func telha(P: Array, cor := 1.0) -> void:
	var n: Vector3 = (P[1] - P[0]).cross(P[3] - P[0]).normalized()
	if n.y < 0: n = -n
	quad("telhado", P, n, cor)
func buraco(P: Array, u: float, v: float, w: float, hh: float) -> void:
	var f := func(a: float, b: float) -> Vector3: return (P[0] as Vector3).lerp(P[1], a).lerp((P[3] as Vector3).lerp(P[2], a), b)
	var n: Vector3 = (P[1] - P[0]).cross(P[3] - P[0]).normalized()
	if n.y < 0: n = -n
	var Q := [f.call(u, v), f.call(u + w, v + hh * .25), f.call(u + w * .7, v + hh), f.call(u - w * .15, v + hh * .7)]
	quad("vidro", [Q[0] + n * .03, Q[1] + n * .03, Q[2] + n * .03, Q[3] + n * .03], n)
	for i in 3: viga(f.call(u + w * (.15 + i * .3), v) + n * .05, f.call(u + w * (.2 + i * .3), v + hh * R.randf_range(.5, 1.0)) + n * .05, Vector2(.08, .06))
# parede da frente, de lado e de tras: tabuas cinzentas sobrepostas
func parede(x0: float, x1: float, zf: float, zb: float, y0: float, y1: float, cor := 1.0) -> void:
	lisas(Vector3(x0,0,zf), Vector3(1,0,0), Vector3(0,0,1), x1-x0, y0, y1, cor)
	lisas(Vector3(x1,0,zf), Vector3(0,0,-1), Vector3(1,0,0), zf-zb, y0, y1, cor * 1.05)
	lisas(Vector3(x0,0,zb), Vector3(0,0,1), Vector3(-1,0,0), zf-zb, y0, y1, cor * .9)
	lisas(Vector3(x1,0,zb), Vector3(-1,0,0), Vector3(0,0,-1), x1-x0, y0, y1, cor * .8)
	for x in [x0, x1]:
		for z in [zf, zb]: caixa("cinza", Vector3(x,(y0+y1)/2,z), Vector3(.18,y1-y0,.18), 1.1, 0, true)
func lisas(o: Vector3, dir: Vector3, nrm: Vector3, larg: float, de: float, ate: float, cor: float, empena := false) -> void:
	var antes: SurfaceTool = sts.get("lisa"); sts["lisa"] = st("cinza")
	forra(o, dir, nrm, larg, de, ate, cor, empena)
	if antes: sts["lisa"] = antes
	else: sts.erase("lisa")
func janela(x: float, y: float, z: float, tabuas := false, w := .8, hh := 1.15) -> void:
	caixa("cinza", Vector3(x,y,z+.1), Vector3(w+.2,hh+.2,.06), 1.25, 0, true)
	caixa("vidro", Vector3(x,y,z+.14), Vector3(w,hh,.02))
	caixa("cinza", Vector3(x,y,z+.16), Vector3(.05,hh,.02), 1.0, 0, true); caixa("cinza", Vector3(x,y,z+.16), Vector3(w,.05,.02), 1.0)
	caixa("cinza", Vector3(x,y-hh/2-.12,z+.18), Vector3(w+.34,.1,.14), 1.3)
	if tabuas:
		for i in 2: caixa("lisa", Vector3(x,y-.2+i*.42,z+.2), Vector3(w+.24,.15,.03), 1.0, R.randf_range(-.3,.3))
# bloco com a empena virada para a frente
func ala(x0: float, x1: float, zf: float, zb: float, beiral: float, cume: float) -> void:
	var cx := (x0+x1)/2
	parede(x0, x1, zf, zb, .5, beiral)
	lisas(Vector3(x0,0,zf), Vector3(1,0,0), Vector3(0,0,1), x1-x0, beiral, cume, 1.0, true)
	lisas(Vector3(x1,0,zb), Vector3(-1,0,0), Vector3(0,0,-1), x1-x0, beiral, cume, .8, true)
	for s in [-1.0, 1.0]:
		var bx: float = cx + s * ((x1-x0)/2 + .35); var by := beiral - .2
		var P := [Vector3(cx,cume+.1,zf+.35), Vector3(cx,cume+.1,zb-.35), Vector3(bx,by,zb-.35), Vector3(bx,by,zf+.35)]
		telha(P, 1.0 if s < 0 else .85)
		if s > 0: buraco(P, .12, .25, .2, .35)
		viga(Vector3(cx,cume+.06,zf+.36), Vector3(bx,by-.04,zf+.36), Vector2(.14,.16))
func casa_fazenda() -> void:
	var z := -13.0
	# corpo do meio, cumeeira de lado
	parede(-5.6, .2, z, z-5.0, .5, 4.6)
	var F := [Vector3(-5.8,6.6,z-2.5), Vector3(.4,6.6,z-2.5), Vector3(.4,4.45,z+.4), Vector3(-5.8,4.45,z+.4)]
	var T := [Vector3(.4,6.6,z-2.5), Vector3(-5.8,6.6,z-2.5), Vector3(-5.8,4.45,z-5.4), Vector3(.4,4.45,z-5.4)]
	telha(F); telha(T, .75); buraco(F, .48, .15, .2, .4); buraco(F, .2, .5, .09, .2)
	ala(-9.0, -5.0, z+.7, z-4.6, 4.7, 6.9)
	ala(-.6, 3.6, z+1.4, z-4.2, 4.3, 6.7)
	for q in [[-7.9,3.6,z+.7,false],[-6.2,3.6,z+.7,true],[1.5,4.55,z+1.4,false],[-4.4,3.5,z,true],[-2.7,3.5,z,false],[-1.3,3.5,z,false]]: janela(q[0],q[1],q[2],q[3])
	for q in [[-7.9,1.7,z+.7,true],[-6.2,1.7,z+.7,false],[-4.3,1.7,z,false],[2.5,1.7,z+1.4,true],[.5,1.7,z+1.4,false]]: janela(q[0],q[1],q[2],q[3])
	# porta aberta e varanda
	caixa("vidro", Vector3(-2.2,1.62,z+.12), Vector3(1.0,2.2,.02))
	for x in [-2.75,-1.65]: caixa("cinza", Vector3(x,1.62,z+.14), Vector3(.13,2.3,.06), 1.3, 0, true)
	for i in 3: caixa("lisa", Vector3(-1.95+i*.2,1.55,z+.34+i*.07), Vector3(.2,2.1,.05), .9, .03, true)
	var V := [Vector3(-9.3,3.15,z+.7), Vector3(-.5,3.15,z+.7), Vector3(-.5,2.7,z+2.3), Vector3(-9.3,2.55,z+2.3)]
	telha(V, 1.05); buraco(V, .7, .2, .12, .6)
	caixa("cinza", Vector3(-4.9,.44,z+1.3), Vector3(8.8,.14,1.9), 1.0)
	for x in [-9.1,-7.0,-3.4,-.8]: caixa("cinza", Vector3(x,1.5,z+2.15), Vector3(.13,2.2,.13), 1.15, 0, true)
	caixa("cinza", Vector3(-5.6,1.5,z+2.15), Vector3(.13,2.3,.13), 1.15, .14, true)
	for i in 3: caixa("cinza", Vector3(-2.2,.36-i*.14,z+2.4+i*.25), Vector3(1.4,.08,.3), 1.1)
	quad("pedra", [Vector3(-9.3,.4,z+2.2), Vector3(-2.9,.4,z+2.2), Vector3(-2.9,0,z+2.2), Vector3(-9.3,0,z+2.2)], Vector3(0,0,1), .5)
	for x in [-4.4, -1.6]:
		caixa("tijolo", Vector3(x,7.0,z-2.7), Vector3(.55,1.7,.55)); caixa("tijolo", Vector3(x,7.9,z-2.7), Vector3(.7,.14,.7), .7)
func celeiro(cx: float, z: float) -> void:
	var meia := 3.6
	var topo := func(x: float) -> float:
		var d := absf(x - cx)
		return lerpf(6.6, 5.6, d / 2.1) if d < 2.1 else lerpf(5.6, 3.6, (d - 2.1) / (meia - 2.1))
	var x := cx - meia
	while x < cx + meia - .01:
		var x1 := minf(x + .222, cx + meia); var c := R.randf_range(.75, 1.05)
		var y0 := R.randf_range(.0, .12); var zz := z + R.randf_range(0, .03)
		var P := [Vector3(x,topo.call(x),zz), Vector3(x1,topo.call(x1),zz), Vector3(x1,y0,zz), Vector3(x,y0,zz)]
		var s := st("cinza"); var v0 := float(R.randi() % 8) / 8.0; var u0 := R.randf() * 3.0
		for k in [0,1,2,0,2,3]:
			s.set_color(Color(c,c,c)); s.set_normal(Vector3(0,0,1)); s.set_uv(Vector2(u0 + P[k].y * D / 160.0, v0 + (.0 if k == 0 or k == 3 else .125))); s.add_vertex(P[k])
		quad("vidro", [P[0]-Vector3(0,0,.05), P[1]-Vector3(0,0,.05), P[2]-Vector3(0,0,.05), P[3]-Vector3(0,0,.05)], Vector3(0,0,1))
		x = x1
	for s in [-1.0, 1.0]:
		var xp: float = cx + s * meia
		if s < 0: lisas(Vector3(xp,0,z-7.0), Vector3(0,0,1), Vector3(-1,0,0), 7.0, 0, 3.6, .8)
		else: lisas(Vector3(xp,0,z), Vector3(0,0,-1), Vector3(1,0,0), 7.0, 0, 3.6, .9)
		var A := [Vector3(cx,6.72,z+.3), Vector3(cx,6.72,z-7.3), Vector3(cx+s*2.15,5.68,z-7.3), Vector3(cx+s*2.15,5.68,z+.3)]
		var B := [Vector3(cx+s*2.15,5.68,z+.3), Vector3(cx+s*2.15,5.68,z-7.3), Vector3(cx+s*(meia+.25),3.5,z-7.3), Vector3(cx+s*(meia+.25),3.5,z+.3)]
		telha(A, .95); telha(B, .8 if s > 0 else 1.0)
		if s > 0: buraco(A, .05, .2, .25, .7); buraco(B, .15, .1, .18, .5)
		viga(Vector3(cx,6.7,z+.32), Vector3(cx+s*2.15,5.64,z+.32), Vector2(.14,.14)); viga(Vector3(cx+s*2.15,5.64,z+.32), Vector3(cx+s*(meia+.25),3.46,z+.32), Vector2(.14,.14))
	caixa("vidro", Vector3(cx-.6,1.5,z+.06), Vector3(1.6,3.0,.02))
	for d in [[-1.5,.0],[1.0,.1]]:
		for i in 5: caixa("cinza", Vector3(cx+d[0]-.0+i*.19,1.5,z+.12), Vector3(.18,3.0-i%2*.2,.05), .85, d[1]*.6, true)
	caixa("vidro", Vector3(cx,4.6,z+.06), Vector3(.9,.9,.02))
	for y in [4.12, 5.08]: caixa("cinza", Vector3(cx,y,z+.1), Vector3(1.1,.12,.06), 1.2)
func roda(c: Vector3, raio: float, larg: float) -> void:
	for k in 12:
		var a := TAU*k/12.0; var b := TAU*(k+1)/12.0
		var p := Vector3(cos(a),sin(a),0); var q := Vector3(cos(b),sin(b),0); var dz := Vector3(0,0,larg/2)
		quad("pneu", [c+p*raio+dz, c+q*raio+dz, c+q*raio-dz, c+p*raio-dz], (p+q).normalized(), 1.1)
		for s in [-1.0, 1.0]:
			quad("pneu", [c+p*raio+dz*s, c+q*raio+dz*s, c+q*raio*.58+dz*s, c+p*raio*.58+dz*s], Vector3(0,0,s), .9 + .25 * (k % 2))
			quad("ferrugem", [c+p*raio*.58+dz*s*.8, c+q*raio*.58+dz*s*.8, c+dz*s*.8, c+dz*s*.8], Vector3(0,0,s))
func trator(p: Vector3) -> void:
	roda(p+Vector3(-.9,.9,.75), .9, .42); roda(p+Vector3(-.9,.9,-.75), .9, .42)
	roda(p+Vector3(1.35,.48,.6), .48, .26); roda(p+Vector3(1.35,.48,-.6), .48, .26)
	caixa("ferrugem", p+Vector3(.65,1.12,0), Vector3(1.8,.55,.62)); caixa("ferrugem", p+Vector3(1.6,1.05,0), Vector3(.14,.75,.7), .7)
	caixa("ferrugem", p+Vector3(-.35,.8,0), Vector3(1.5,.35,.8), .7)
	for z in [.62,-.62]: caixa("ferrugem", p+Vector3(-.95,1.88,z), Vector3(1.3,.14,.4), 1.1)
	caixa("ferrugem", p+Vector3(-1.45,1.55,0), Vector3(.14,.55,.55), .9); caixa("ferrugem", p+Vector3(-1.2,1.28,0), Vector3(.5,.12,.45), .8)
	viga(p+Vector3(1.0,1.35,.12), p+Vector3(1.0,2.45,.12), Vector2(.11,.11)); viga(p+Vector3(-.1,1.35,0), p+Vector3(-.5,1.95,0), Vector2(.06,.06))
	caixa("pneu", p+Vector3(-.52,1.98,0), Vector3(.08,.06,.5))
func galho(a: Vector3, dir: Vector3, comp: float, g: float, nivel: int) -> void:
	var b := a + dir * comp
	var s := st("casca"); var x := dir.cross(Vector3.FORWARD).normalized(); var y := dir.cross(x).normalized()
	for k in 5:
		var a0 := TAU*k/5.0; var a1 := TAU*(k+1)/5.0
		var r0 := x*cos(a0)+y*sin(a0); var r1 := x*cos(a1)+y*sin(a1)
		quad("casca", [b+r0*g*.62, b+r1*g*.62, a+r1*g, a+r0*g], (r0+r1).normalized(), 1.0)
	if nivel <= 0: return
	for i in (3 if nivel > 2 else 2):
		var novo := (dir + Vector3(R.randf_range(-1,1), R.randf_range(-.35,.7), R.randf_range(-.6,.6))).normalized()
		galho(a.lerp(b, R.randf_range(.75,1.0)) if i else b, novo, comp * R.randf_range(.62,.8), g * .58, nivel - 1)
func milho(p: Vector3, f := 1.0) -> void:
	var w := R.randf_range(.6,.95); var alto := R.randf_range(.65,1.4) * f; var a := R.randf()*PI
	var s := st("milho")
	for k in 2:
		var d := Vector3(cos(a+k*PI/2),0,sin(a+k*PI/2))*w/2
		var P := [p-d+Vector3(0,alto,0), p+d+Vector3(0,alto,0), p+d, p-d]; var U := [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]
		var c := R.randf_range(.65,.95)
		for i in [0,1,2,0,2,3]:
			s.set_color(Color(c,c,c)); s.set_normal(Vector3(0,.8,.3).normalized()); s.set_uv(U[i]); s.add_vertex(P[i])
func caminho(z: float) -> float: return .4 + 2.0 * sin(z * .13 + .3) * smoothstep(8.0, -8.0, z) - 2.4 * smoothstep(2.0, -10.0, z)
# a vala com a tábua servindo de ponte
func ponte_x() -> float: return trilha_x(-50.5)
func vala() -> void:
	for x in range(18, 66, 4):
		var u := float(x) - ORIGEM.x
		quad("casca", [Vector3(u, 0, -52), Vector3(u + 4, 0, -52), Vector3(u + 4, -1.1, -51.4), Vector3(u, -1.1, -51.4)], Vector3(0, .4, 1).normalized(), .7)
		quad("casca", [Vector3(u + 4, 0, -49), Vector3(u, 0, -49), Vector3(u, -1.1, -49.6), Vector3(u + 4, -1.1, -49.6)], Vector3(0, .4, -1).normalized(), .6)
		quad("campo", [Vector3(u, -1.1, -51.4), Vector3(u + 4, -1.1, -51.4), Vector3(u + 4, -1.1, -49.6), Vector3(u, -1.1, -49.6)], Vector3.UP, .35)
	var p := ponte_x()
	for i in 2: caixa("lisa", Vector3(p - .24 + i * .48, .03, -50.5 + i * .07), Vector3(.46, .09, 3.9), 1.15 - i * .2)
	caixa("lisa", Vector3(p, .1, -48.9), Vector3(1.0, .06, .12), .8)
	for i in 120:                                                # capim seco nas beiradas
		var x := R.randf_range(-6, 16); var z := -52.1 if i % 2 else -48.9
		if absf(x - p) < .9: continue
		milho(Vector3(x, -.12, z + R.randf_range(-.25, .25)), .28)
# cerca de paus: mourões tortos e travessas irregulares
func cerca(a: Vector3, b: Vector3) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 1.7)); var antes := a
	for i in n + 1:
		var p := a.lerp(b, float(i) / n); var alto := R.randf_range(1.05, 1.45)
		viga(p, p + Vector3(R.randf_range(-.08, .08), alto, R.randf_range(-.08, .08)), Vector2(.17, .17))
		if i > 0:
			for y in [.34, .64, .94]:
				if R.randf() < .1: continue
				viga(antes + Vector3.UP * (y + R.randf_range(-.1, .1)), p + Vector3.UP * (y + R.randf_range(-.1, .1)), Vector2(.07, .1))
		antes = p
func ripado(a: Vector3, b: Vector3) -> void:                     # cerca de ripas, meio caída
	var n := roundi(a.distance_to(b) / .24)
	for i in n:
		if R.randf() < .16: continue
		var p := a.lerp(b, float(i) / n)
		viga(p, p + Vector3(R.randf_range(-.22, .22), R.randf_range(.7, 1.2), 0), Vector2(.08, .05))
	for y in [.35, .75]: viga(a + Vector3.UP * y, b + Vector3.UP * (y + .08), Vector2(.05, .08))
func pomar() -> void:
	var p := ponte_x()
	var z := -52.0
	while z > -79.6:
		var z1 := z - 1.0; var a := p - 2.2 * smoothstep(-54.0, -66.0, z); var b := p - 2.2 * smoothstep(-54.0, -66.0, z1)
		quad("terra", [Vector3(b - .9, .06, z1), Vector3(b + .9, .06, z1), Vector3(a + .9, .06, z), Vector3(a - .9, .06, z)], Vector3.UP, .95)
		z = z1
	cerca(Vector3(p - 1.1, 0, -48.4), Vector3(p - 4.6, 0, -46.0)); cerca(Vector3(p - 1.1, 0, -52.6), Vector3(p - 1.6, 0, -58.0))
	cerca(Vector3(p - 1.6, 0, -58.0), Vector3(p - 4.2, 0, -63.0))
	ripado(Vector3(p + .7, 0, -57.5), Vector3(p + 6.0, 0, -55.0))
	galho(Vector3(p + 1.6, -.3, -48.2), Vector3(.12, 1, -.05).normalized(), 2.6, .24, 4)
	galho(Vector3(p + 2.3, -.2, -47.6), Vector3(-.2, 1, .1).normalized(), 2.2, .15, 4)
	galho(Vector3(p - 3.6, 0, -47.5), Vector3(.1, 1, 0).normalized(), 2.0, .13, 4)
	var n := 0
	while n < 46:                                                # pés secos do pomar
		var q := Vector3(R.randf_range(-9, 18), 0, R.randf_range(-74, -54))
		if absf(q.x - (p - 2.2 * smoothstep(-54.0, -66.0, q.z))) < 1.8: continue
		galho(q, Vector3(R.randf_range(-.2, .2), 1, R.randf_range(-.2, .2)).normalized(), R.randf_range(.5, .9), .09, 3); n += 1
	for i in 8: galho(Vector3((-1.0 if i % 2 else 1.0) * R.randf_range(4, 12) + 4.0, 0, R.randf_range(-79, -72)), Vector3(0, 1, 0), R.randf_range(2.6, 4.2), .16, 3)
	for i in 420:
		var q := Vector3(R.randf_range(-9, 18), 0, R.randf_range(-75, -52.3))
		if absf(q.x - (p - 2.2 * smoothstep(-54.0, -66.0, q.z))) > 1.1: milho(q, .25)

# ponte de ferro em treliça sobre o rio
func rio_x() -> float: return ponte_x() - 2.2
func ponte_ferro() -> void:
	for x in range(18, 66, 4):
		var u := float(x) - ORIGEM.x
		quad("folhas", [Vector3(u, 0, -80), Vector3(u + 4, 0, -80), Vector3(u + 4, -1.9, -81.4), Vector3(u, -1.9, -81.4)], Vector3(0, .6, -1).normalized(), .7)
		quad("folhas", [Vector3(u + 4, 0, -92), Vector3(u, 0, -92), Vector3(u, -1.9, -90.6), Vector3(u + 4, -1.9, -90.6)], Vector3(0, .6, 1).normalized(), .85)
		quad("agua", [Vector3(u, -1.45, -90.9), Vector3(u + 4, -1.45, -90.9), Vector3(u + 4, -1.45, -81.1), Vector3(u, -1.45, -81.1)], Vector3.UP, .95)
	var c := rio_x()
	var z := -79.2
	while z > -94.6:                                              # tábuas do piso
		caixa("lisa", Vector3(c + R.randf_range(-.04, .04), .02, z - .16), Vector3(2.5, .09, .3), R.randf_range(.7, 1.0))
		z -= .33
	for lado in [-1.0, 1.0]:
		var x: float = c + lado * 1.32
		var baixo := func(v: float) -> Vector3: return Vector3(x, .1, v)
		var alto := func(v: float) -> Vector3: return Vector3(x, 3.7, v)
		viga(baixo.call(-79.0), baixo.call(-95.0), Vector2(.18, .3), "ferrugem")
		viga(Vector3(x, -.55, -80.0), Vector3(x, -.55, -92.6), Vector2(.14, .22), "ferrugem")
		viga(alto.call(-82.0), alto.call(-92.0), Vector2(.18, .2), "ferrugem")
		viga(baixo.call(-79.0), alto.call(-82.0), Vector2(.22, .2), "ferrugem"); viga(baixo.call(-95.0), alto.call(-92.0), Vector2(.22, .2), "ferrugem")
		for i in 5:
			var v := -82.0 - i * 2.5
			viga(baixo.call(v), alto.call(v), Vector2(.13, .13), "ferrugem")
			if i < 4:
				viga(baixo.call(v), alto.call(v - 2.5), Vector2(.06, .1), "ferrugem"); viga(alto.call(v), baixo.call(v - 2.5), Vector2(.06, .1), "ferrugem")
		for v in [-79.6, -94.2]: caixa("muro", Vector3(x, -.9, v), Vector3(.7, 1.8, .9), .9)
	for i in 5:                                                   # travamento de cima
		var v := -82.0 - i * 2.5
		viga(Vector3(c - 1.32, 3.7, v), Vector3(c + 1.32, 3.7, v), Vector2(.1, .14), "ferrugem")
		if i < 4: viga(Vector3(c - 1.32, 3.72, v), Vector3(c + 1.32, 3.72, v - 2.5), Vector2(.05, .06), "ferrugem")
	for i in 16:                                                  # mata na outra margem e nas beiradas
		var px := c + (1.0 if i % 2 else -1.0) * R.randf_range(2.6, 13.0)
		galho(Vector3(px, -.1, -79.6 if i % 4 < 2 else -93.0 - R.randf() * 2.0), Vector3(R.randf_range(-.25, .25), 1, 0).normalized(), R.randf_range(2.0, 3.6), .13, 3)

# a casa verde de telhado de zinco, com porta aberta; dá para entrar
const VERDE_Z := Vector2(-113.0, -108.0)      # fundo, frente (local)
const VERDE_X := Vector3(-.3, 4.2, 9.2)       # ponta esquerda, divisa das alas, ponta direita (local)
const VAOS := [[1.4, 1.1], [6.2, 1.1]]        # portas: começo e largura (local)
static func paredes_verdes() -> Array:
	var x0 := VERDE_X.x + 36.0; var x1 := VERDE_X.z + 36.0; var zb := VERDE_Z.x; var zf := VERDE_Z.y
	return [Rect2(x0, zf - .1, VAOS[0][0] + 36.0 - x0, .2), Rect2(36.0 + VAOS[0][0] + VAOS[0][1], zf - .1, VAOS[1][0] - VAOS[0][0] - VAOS[0][1], .2),
		Rect2(36.0 + VAOS[1][0] + VAOS[1][1], zf - .1, x1 - 36.0 - VAOS[1][0] - VAOS[1][1], .2),
		Rect2(x0, zb - .1, x1 - x0, .2), Rect2(x0 - .1, zb, .2, zf - zb), Rect2(x1 - .1, zb, .2, zf - zb)]
func tabuado(o: Vector3, dir: Vector3, nrm: Vector3, larg: float, de: float, ate: float, cor: float, empena := false) -> void:
	var antes: SurfaceTool = sts.get("lisa"); sts["lisa"] = st("verde")
	forra(o, dir, nrm, larg, de, ate, cor, empena)
	if antes: sts["lisa"] = antes
	else: sts.erase("lisa")
func moldura(x: float, z: float, w: float, y0: float, y1: float) -> void:
	for px in [x, x + w]: caixa("lisa", Vector3(px, (y0 + y1) / 2, z + .1), Vector3(.13, y1 - y0, .09), 1.3, 0, true)
	caixa("lisa", Vector3(x + w / 2, y1 + .05, z + .1), Vector3(w + .26, .13, .09), 1.3)
func casa_verde() -> void:
	var x0 := VERDE_X.x; var xm := VERDE_X.y; var x1 := VERDE_X.z; var zb := VERDE_Z.x; var zf := VERDE_Z.y
	# frente, com os dois vãos das portas
	var ini := x0
	for v in VAOS:
		tabuado(Vector3(ini, 0, zf), Vector3(1, 0, 0), Vector3(0, 0, 1), v[0] - ini, .12, 2.6, .95)
		tabuado(Vector3(v[0], 0, zf), Vector3(1, 0, 0), Vector3(0, 0, 1), v[1], 2.15, 2.6, .95)
		moldura(v[0], zf, v[1], .1, 2.15); ini = v[0] + v[1]
	tabuado(Vector3(ini, 0, zf), Vector3(1, 0, 0), Vector3(0, 0, 1), x1 - ini, .12, 2.6, .95)
	tabuado(Vector3(x1, 0, zf), Vector3(0, 0, -1), Vector3(1, 0, 0), zf - zb, .12, 2.6, 1.0)
	tabuado(Vector3(x0, 0, zb), Vector3(0, 0, 1), Vector3(-1, 0, 0), zf - zb, .12, 2.6, .9)
	tabuado(Vector3(x1, 0, zb), Vector3(-1, 0, 0), Vector3(0, 0, -1), x1 - x0, .12, 2.6, .8)
	for x in [x0, x1, xm]:
		for z in [zf, zb]: caixa("lisa", Vector3(x, 1.3, z), Vector3(.14, 2.6, .14), 1.0, 0, true)
	# ala direita: empena virada para a frente
	tabuado(Vector3(xm, 0, zf), Vector3(1, 0, 0), Vector3(0, 0, 1), x1 - xm, 2.6, 4.5, .95, true)
	tabuado(Vector3(x1, 0, zb), Vector3(-1, 0, 0), Vector3(0, 0, -1), x1 - xm, 2.6, 4.5, .8, true)
	var cx := (xm + x1) / 2
	for s in [-1.0, 1.0]:
		var bx: float = cx + s * ((x1 - xm) / 2 + .3)
		var P := [Vector3(cx, 4.62, zf + .35), Vector3(cx, 4.62, zb - .35), Vector3(bx, 2.5, zb - .35), Vector3(bx, 2.5, zf + .35)]
		quad("zinco", P, Vector3(s, 1.2, 0).normalized(), 1.0 if s < 0 else .85)
		viga(Vector3(cx, 4.58, zf + .36), Vector3(bx, 2.46, zf + .36), Vector2(.1, .14))
	caixa("vidro", Vector3(cx, 3.55, zf + .11), Vector3(.6, .75, .02)); moldura(cx - .3, zf, .6, 3.15, 3.93)
	# ala esquerda: cumeeira de lado
	var zc := (zf + zb) / 2
	for s in [-1.0, 1.0]:
		var bz: float = zc + s * ((zf - zb) / 2 + .35)
		quad("zinco", [Vector3(x0 - .3, 3.9, zc), Vector3(cx - .4, 3.9, zc), Vector3(cx - .4, 2.55, bz), Vector3(x0 - .3, 2.55, bz)], Vector3(0, 1.6, s).normalized(), 1.0 if s > 0 else .8)
	tri("verde", Vector3(x0, 2.6, zf), Vector3(x0, 3.88, zc), Vector3(x0, 2.6, zb), .9)
	caixa("tijolo", Vector3(xm - .5, 4.0, zc), Vector3(.45, 1.1, .45))
	# remendos e tabuado solto
	for q in [[1.0, 1.7, 1.5], [7.9, 1.5, 1.2], [5.0, 2.3, 1.1], [8.4, .7, .8], [3.3, .9, .9]]: caixa("ferrugem", Vector3(q[0], q[1], zf + .11), Vector3(q[2], .18, .02), .6)
	for i in 5: caixa("lisa", Vector3(3.1 + i * .22, 1.15, zf + .12 + i * .01), Vector3(.19, 1.9, .04), .85, R.randf_range(-.06, .06), true)
	# dentro: assoalho, mesa, estante e colchão
	quad("lisa", [Vector3(x0, .05, zb), Vector3(x1, .05, zb), Vector3(x1, .05, zf), Vector3(x0, .05, zf)], Vector3.UP, .75)
	caixa("lisa", Vector3(7.6, .72, -111.6), Vector3(1.4, .08, .8), .9)
	for px in [7.0, 8.2]:
		for pz in [-111.9, -111.3]: caixa("escura", Vector3(px, .36, pz), Vector3(.09, .72, .09), 1.0, 0, true)
	for y in [.5, 1.05, 1.6]: caixa("lisa", Vector3(.3, y, -111.4), Vector3(.45, .06, 1.8), .8)
	for pz in [-112.3, -110.5]: caixa("escura", Vector3(.3, .85, pz), Vector3(.45, 1.7, .08), 1.0, 0, true)
	caixa("cinza", Vector3(3.2, .14, -112.2), Vector3(1.9, .18, .9), .7); caixa("pneu", Vector3(2.5, .25, -112.2), Vector3(.45, .12, .7), 1.6)
	# árvore na frente e mata em volta
	galho(Vector3(5.0, 0, -106.3), Vector3(.02, 1, 0).normalized(), 4.6, .22, 4)
	var n := 0
	while n < 44:
		var q := Vector3(R.randf_range(-12, 22), 0, R.randf_range(-128, -94))
		if q.x > -2.0 and q.x < 11.0 and q.z > -114.5: continue
		if absf(q.x - rio_x()) < 2.0 and q.z > -101.0: continue
		galho(q, Vector3(R.randf_range(-.12, .12), 1, R.randf_range(-.1, .1)).normalized(), R.randf_range(2.6, 4.4), R.randf_range(.1, .2), 3); n += 1
	for i in 260:
		var q := Vector3(R.randf_range(-8, 18), 0, R.randf_range(-118, -93))
		if not (q.x > -.6 and q.x < 9.5 and q.z > -113.3 and q.z < -106.8) and absf(q.x - rio_x()) > 1.3: milho(q, .22)

# ---------- a cabana na mata (local: centro em x 4, frente em z -138)
const CAB := Vector2(4.0, -138.0)
const VARANDA2 := Rect2(39.0, -138.0, 6.6, 1.7)        # no mundo
const ESCADA2 := Rect2(41.2, -136.3, 1.5, 1.7)
const PISO2 := .8
static func paredes_mata() -> Array:
	return [Rect2(34.6, -142.6, 11.2, 4.75),                                   # corpo
		Rect2(38.8, -136.42, 2.45, .1), Rect2(42.65, -136.42, 3.15, .1),        # guarda-corpo da frente
		Rect2(38.82, -137.85, .1, 1.45), Rect2(45.66, -137.85, .1, 1.45),       # e dos lados
		Rect2(37.7, -137.4, 1.0, 1.0)]                                          # o tronco
func esverdeado(o: Vector3, dir: Vector3, nrm: Vector3, larg: float, de: float, ate: float, cor: float, empena := false) -> void:
	var antes: SurfaceTool = sts.get("lisa"); sts["lisa"] = st("musgo")
	forra(o, dir, nrm, larg, de, ate, cor, empena)
	if antes: sts["lisa"] = antes
	else: sts.erase("lisa")
func copa(p: Vector3, raio: float) -> void:
	var s := st("folhagem"); var a := R.randf() * PI; var tom := R.randf_range(.7, 1.05)
	for k in 2:
		var d := Vector3(cos(a + k * PI / 2), 0, sin(a + k * PI / 2)) * raio
		var P := [p - d + Vector3.UP * raio * .8, p + d + Vector3.UP * raio * .8, p + d - Vector3.UP * raio * .8, p - d - Vector3.UP * raio * .8]
		var U := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
		for i in [0, 1, 2, 0, 2, 3]:
			s.set_color(Color(tom, tom, tom)); s.set_normal(Vector3(0, .8, .3).normalized()); s.set_uv(U[i]); s.add_vertex(P[i])
func cabana_mata() -> void:
	var cx := CAB.x; var zf := CAB.y; var zb := zf - 4.5
	var xa := cx - 5.3; var xm := cx - 1.6; var x1 := cx + 5.3
	# ala da esquerda, alta e estreita, com a empena para a frente
	esverdeado(Vector3(xa, 0, zf), Vector3(1, 0, 0), Vector3(0, 0, 1), xm - xa, .15, 3.0, 1.0)
	esverdeado(Vector3(xa, 0, zf), Vector3(1, 0, 0), Vector3(0, 0, 1), xm - xa, 3.0, 4.3, 1.0, true)
	esverdeado(Vector3(xa, 0, zb), Vector3(0, 0, 1), Vector3(-1, 0, 0), zf - zb, .15, 3.0, .85)
	esverdeado(Vector3(xm, 0, zb), Vector3(-1, 0, 0), Vector3(0, 0, -1), xm - xa, .15, 3.0, .75)
	var mx := (xa + xm) / 2
	for lado in [-1.0, 1.0]:
		var bx: float = mx + lado * ((xm - xa) / 2 + .25)
		quad("telhado", [Vector3(mx, 4.4, zf + .3), Vector3(mx, 4.4, zb - .3), Vector3(bx, 2.95, zb - .3), Vector3(bx, 2.95, zf + .3)], Vector3(lado, 1.2, 0).normalized(), .85)
		viga(Vector3(mx, 4.36, zf + .32), Vector3(bx, 2.9, zf + .32), Vector2(.1, .14))
	caixa("vidro", Vector3(xa + 1.0, 2.25, zf + .11), Vector3(.6, .6, .02)); moldura(xa + .7, zf, .6, 1.95, 2.55)
	for i in 3: caixa("escura", Vector3(xa + .82 + i * .18, 2.25, zf + .16), Vector3(.05, .6, .02), 1.2, 0, true)
	# corpo com a varanda: tábuas em pé ao fundo, telhado caindo para a frente
	var z := xm
	while z < x1 - .01:
		var w := minf(.24, x1 - z); caixa("musgo", Vector3(z + w / 2, 1.9, zf - .02 + R.randf() * .03), Vector3(w - .02, 2.3, .05), R.randf_range(.5, .75), 0, true); z += .24
	caixa("vidro", Vector3((xm + x1) / 2, 1.9, zf - .08), Vector3(x1 - xm, 2.3, .02))
	esverdeado(Vector3(x1, 0, zf), Vector3(0, 0, -1), Vector3(1, 0, 0), zf - zb, .15, 3.0, .9)
	esverdeado(Vector3(x1, 0, zb), Vector3(-1, 0, 0), Vector3(0, 0, -1), x1 - xm, .15, 3.0, .75)
	quad("telhado", [Vector3(xm - .2, 3.9, zf - 2.2), Vector3(x1 + .25, 3.9, zf - 2.2), Vector3(x1 + .25, 2.95, zf + 1.85), Vector3(xm - .2, 2.95, zf + 1.85)], Vector3(0, 1, .3).normalized(), .8)
	quad("telhado", [Vector3(x1 + .25, 3.9, zf - 2.2), Vector3(xm - .2, 3.9, zf - 2.2), Vector3(xm - .2, 2.9, zb - .3), Vector3(x1 + .25, 2.9, zb - .3)], Vector3(0, 1, -.4).normalized(), .65)
	for i in 34: copa(Vector3(R.randf_range(xm + 1.0, x1), R.randf_range(3.05, 3.35), zf + R.randf_range(.2, 1.6)), .3)
	# porta, assoalho alto, postes, escada e guarda-corpo (medidas da varanda em VARANDA2/ESCADA2)
	var px0 := VARANDA2.position.x - ORIGEM.x; var px1 := VARANDA2.end.x - ORIGEM.x; var pz := VARANDA2.end.y
	var ex0 := ESCADA2.position.x - ORIGEM.x; var ex1 := ESCADA2.end.x - ORIGEM.x
	var meio := (ex0 + ex1) / 2
	caixa("vidro", Vector3(meio, 1.85, zf + .05), Vector3(1.0, 2.1, .02)); moldura(meio - .5, zf - .04, 1.0, PISO2, 2.9)
	for i in 3: caixa("escura", Vector3(meio - .25 + i * .2, 1.82, zf + .09), Vector3(.19, 2.02, .04), .9, 0, true)
	for i in range(int((px1 - px0) / .26) + 1): caixa("musgo", Vector3(px0 + .13 + i * .26, PISO2 - .05, (zf + pz) / 2), Vector3(.24, .09, pz - zf), R.randf_range(.75, 1.0))
	caixa("escura", Vector3((px0 + px1) / 2, PISO2 - .18, pz - .06), Vector3(px1 - px0, .18, .1), .8)
	for x in [px0 + .06, meio - 1.0, meio + 1.0, px1 - .06]:
		caixa("musgo", Vector3(x, 1.95, pz - .07), Vector3(.13, 2.35, .13), .95, 0, true)
		caixa("escura", Vector3(x, .36, pz - .1), Vector3(.2, .72, .2), .7, 0, true)
	for par in [[px0, ex0], [ex1, px1]]:
		caixa("musgo", Vector3((par[0] + par[1]) / 2, PISO2 + .9, pz - .05), Vector3(par[1] - par[0], .09, .09), 1.1)
		var x: float = par[0] + .12
		while x < par[1]: caixa("musgo", Vector3(x, PISO2 + .45, pz - .05), Vector3(.05, .9, .05), .9, 0, true); x += .22
	for i in 5:
		var y := PISO2 - (i + 1) * PISO2 / 5.0; var zz := pz + (i + .5) * ESCADA2.size.y / 5.0
		caixa("musgo", Vector3(meio, y + .03, zz), Vector3(ex1 - ex0 + .1, .09, .36), 1.05)
		caixa("escura", Vector3(meio, y - .07, zz - .1), Vector3(ex1 - ex0, .14, .05), .5)
	for x in [ex0 - .04, ex1 + .04]:
		viga(Vector3(x, PISO2 + .9, pz), Vector3(x, .9, pz + ESCADA2.size.y), Vector2(.08, .09))
		for i in 4:
			var f := (i + .5) / 4.0
			caixa("musgo", Vector3(x, PISO2 * (1 - f) + .45, pz + f * ESCADA2.size.y), Vector3(.06, .95, .06), .9, 0, true)
	quad("pedra", [Vector3(xa, .2, zf + .1), Vector3(xm, .2, zf + .1), Vector3(xm, 0, zf + .1), Vector3(xa, 0, zf + .1)], Vector3(0, 0, 1), .5)
	# o tronco grosso na frente, um galho torto, e a mata verde em volta
	tronco(Vector3(cx - 1.8, 0, zf + 1.1), .5, 11.0)
	viga(Vector3(cx - 3.4, 0, zf + 1.3), Vector3(cx - 3.0, 2.2, zf + .8), Vector2(.09, .09), "casca"); viga(Vector3(cx - 3.0, 2.2, zf + .8), Vector3(cx - 3.3, 4.0, zf + .6), Vector2(.06, .06), "casca")
	var n := 0
	while n < 170:
		var p := Vector3(R.randf_range(-16, 24), 0, R.randf_range(-166, -119))
		if p.x > cx - 7.0 and p.x < cx + 7.0 and p.z > zb - 1.0 and p.z < zf + 7.0: continue     # clareira
		if absf(p.x) < 2.6 and p.z > zf: continue                                                 # trilha
		if p.z > -117.5: continue
		var alto := R.randf_range(6.0, 10.0); tronco(p, R.randf_range(.09, .24), alto); n += 1
		for k in 3: copa(p + Vector3(R.randf_range(-1.2, 1.2), alto * R.randf_range(.55, 1.0), R.randf_range(-1, 1)), R.randf_range(.9, 1.7))
	var t := -116.0
	while t > zf + 6.0:                                             # a trilha até ela
		quad("terra", [Vector3(-1.0, .06, t - 1.0), Vector3(1.0, .06, t - 1.0), Vector3(1.0, .06, t), Vector3(-1.0, .06, t)], Vector3.UP, .65); t -= 1.0
	for i in 420:
		var p := Vector3(R.randf_range(-8, 16), 0, R.randf_range(-150, -118))
		if not (p.x > xa - .4 and p.x < x1 + .4 and p.z > zb - .4 and p.z < zf + 3.6) and absf(p.x) > 1.1: milho(p, R.randf_range(.2, .4))

# ---------- o porão: concreto, vigas no teto e a escada (no mundo x 90..99, z -70..-63)
func porao() -> void:
	var x0 := 90.0 - ORIGEM.x; var x1 := 99.0 - ORIGEM.x; var zf := -63.0; var zb := -70.0; var H := 2.8
	quad("piso", [Vector3(x0, .02, zb), Vector3(x1, .02, zb), Vector3(x1, .02, zf), Vector3(x0, .02, zf)], Vector3.UP, .72)
	quad("concreto", [Vector3(x0, H, zb), Vector3(x1, H, zb), Vector3(x1, 0, zb), Vector3(x0, 0, zb)], Vector3(0, 0, 1), .75)
	quad("concreto", [Vector3(x0, H, zf), Vector3(x0, H, zb), Vector3(x0, 0, zb), Vector3(x0, 0, zf)], Vector3(1, 0, 0), .6)
	quad("concreto", [Vector3(x1, H, zb), Vector3(x1, H, zf), Vector3(x1, 0, zf), Vector3(x1, 0, zb)], Vector3(-1, 0, 0), .65)
	quad("escura", [Vector3(x0, H + .25, zb), Vector3(x1, H + .25, zb), Vector3(x1, H + .25, zf + 2.0), Vector3(x0, H + .25, zf + 2.0)], Vector3.DOWN, .5)
	var x := x0 + .25
	while x < x1: caixa("escura", Vector3(x, H + .1, (zf + zb) / 2 + 1.0), Vector3(.14, .26, zf - zb + 2.0), 1.15); x += .62
	viga(Vector3(x0, H - .12, zb + 2.6), Vector3(x1, H - .12, zb + 2.6), Vector2(.1, .1), "ferro")
	viga(Vector3(x1 - .25, H - .35, zb), Vector3(x1 - .25, H - .35, zf), Vector2(.22, .22), "ferrugem")
	viga(Vector3(x1 - .25, H - .35, zb + 1.4), Vector3(x1 - .25, 0, zb + 1.4), Vector2(.1, .1), "ferrugem")
	# escada de concreto junto à parede esquerda, subindo para o fundo
	for i in 9:
		caixa("concreto", Vector3(x0 + .75, .14 + i * .28, -64.6 - i * .42), Vector3(1.45, .28, .44), 1.0 - (i % 2) * .12)
		caixa("concreto", Vector3(x0 + .75, (.14 + i * .28) / 2, -64.6 - i * .42), Vector3(1.4, .14 + i * .28, .4), .55)
	viga(Vector3(x0 + 1.52, 1.0, -64.4), Vector3(x0 + 1.52, 3.3, -68.1), Vector2(.09, .12), "cinza")
	for i in 5: caixa("cinza", Vector3(x0 + 1.52, .6 + i * .56, -64.6 - i * .84), Vector3(.08, .85, .08), .8, 0, true)
	# estante de ferro, lavadora, aquecedor, tambor, caixa e colchão
	var ex := x0 + 3.3
	for dx in [0.0, 1.9]:
		for dz in [0.0, .45]: caixa("ferro", Vector3(ex + dx, .95, zb + .15 + dz), Vector3(.07, 1.9, .07), 2.0)
	for y in [.35, .95, 1.55]: caixa("cinza", Vector3(ex + .95, y, zb + .38), Vector3(1.95, .06, .5), .8)
	for q in [[.35, 1.14, "ferrugem"], [.8, 1.09, "curativo"], [1.5, .53, "pneu"], [1.2, 1.72, "ferrugem"]]: caixa(q[2], Vector3(ex + q[0], q[1], zb + .4), Vector3(.24, .32, .24), 1.0)
	caixa("cinza", Vector3(x0 + 5.9, .55, zb + .45), Vector3(.8, 1.1, .7), 1.15); caixa("ferro", Vector3(x0 + 5.9, 1.16, zb + .2), Vector3(.8, .16, .2), 1.8)
	for k in 10:
		var a := TAU * k / 10.0; var b := TAU * (k + 1) / 10.0
		for c in [[x1 - 1.5, zb + .7, .36, 1.7, "cinza", 1.25], [x0 + 2.3, zb + .6, .34, .95, "ferrugem", 1.0]]:
			var p := Vector3(c[0], 0, c[1]); var r0: Vector3 = Vector3(cos(a), 0, sin(a)) * c[2]; var r1: Vector3 = Vector3(cos(b), 0, sin(b)) * c[2]
			quad(c[4], [p + r0 + Vector3.UP * c[3], p + r1 + Vector3.UP * c[3], p + r1 + Vector3.UP * .05, p + r0 + Vector3.UP * .05], (r0 + r1).normalized(), c[5])
			tri(c[4], p + Vector3.UP * c[3], p + r0 + Vector3.UP * c[3], p + r1 + Vector3.UP * c[3], c[5] * .7)
	viga(Vector3(x1 - 1.5, 1.7, zb + .7), Vector3(x1 - 1.5, H, zb + .7), Vector2(.16, .16), "ferro")
	caixa("lisa", Vector3(x0 + 2.3, .3, -67.9), Vector3(.7, .6, .6), 1.25)
	caixa("cinza", Vector3(x1 - .75, .17, -65.3), Vector3(1.1, .3, 2.0), 1.0); caixa("concreto", Vector3(x1 - .75, .34, -65.3), Vector3(1.0, .06, 1.9), 1.3)
	for p in [Vector3(x0 + 3.6, H - .12, -67.2), Vector3(x1 - 2.2, H - .12, -66.0)]: caixa("curativo", p, Vector3(.12, .06, 1.0), 1.6)

func chao_faz() -> void:
	for x in range(18, 66, 4):
		var u := float(x) - ORIGEM.x
		var cortes: Array = [-92.0, -80.0]                          # entre -92 e -80 corre o rio
		var j := -172.0
		while j < 24.0:
			var j1 := j + 4.0
			var partes: Array = [[j, j1]]
			if j == -52.0: partes = [[-49.0, -48.0]]                    # a vala fica de -52 a -49
			if j1 <= cortes[0] or j >= cortes[1]:
				for q in partes:
					var tex_chao := "folhas" if (j1 <= -92.0 and j >= -116.0) or (j >= -84.0 and j1 <= -72.0) else "campo"
					quad(tex_chao, [Vector3(u, 0, q[0]), Vector3(u + 4, 0, q[0]), Vector3(u + 4, 0, q[1]), Vector3(u, 0, q[1])], Vector3.UP, .8 if tex_chao == "campo" else .9)
			j = j1
	var z := 3.6
	while z > -12.0:
		var z1 := z - 1.0; var a := caminho(z); var b := caminho(z1)
		quad("terra", [Vector3(b - 1.5, .065, z1), Vector3(b + 1.5, .065, z1), Vector3(a + 1.5, .065, z), Vector3(a - 1.5, .065, z)], Vector3.UP, 1.05)
		for s in [-.6, .6]:
			quad("terra", [Vector3(b + s - .17, .095, z1), Vector3(b + s + .17, .095, z1), Vector3(a + s + .17, .095, z), Vector3(a + s - .17, .095, z)], Vector3.UP, .55)
		z = z1
func monta() -> void:
	chao_faz(); ligacao(); portal(); trilha(); vala(); pomar(); ponte_ferro(); casa_verde(); cabana_mata(); porao(); casa_fazenda(); celeiro(9.5, -20.0); trator(Vector3(-5.6,0,-3.4))
	galho(Vector3(2.8,0,-20.5), Vector3(.06,1,0).normalized(), 5.2, .75, 5)
	galho(Vector3(-11.0,0,-16), Vector3(-.05,1,.05).normalized(), 4.4, .58, 5)
	galho(Vector3(17,0,-16), Vector3(.1,1,0).normalized(), 2.2, .22, 4)
	var fila := -17.0
	while fila < 24.0:
		var zz := -19.0
		while zz < 10.0:
			var p := Vector3(fila + R.randf_range(-.14, .14), 0, zz + R.randf_range(-.2, .2)); zz += .62
			if R.randf() < .2: continue
			if absf(p.x - caminho(p.z)) < 2.0 or absf(p.x - trilha_x(p.z)) < 1.4 and p.z < -9.0: continue
			if p.z > 1.5 and p.z < 5.8 and p.x < 1.5: continue                        # a estrada
			if p.x > -10.2 and p.x < 4.6 and p.z < -9.0: continue
			if p.x > 5.0 and p.x < 14.0 and p.z < -15.5: continue
			if p.x > -8.2 and p.x < -2.8 and p.z > -5.0 and p.z < -1.2: continue
			if p.x > -3.2 and p.x < -1.2 and p.z < -6.5: continue
			var baixo := Vector2(p.x - 8.2, (p.z + 12.0) * 1.3).length() < 5.0
			if baixo and R.randf() < .7: continue
			if p.x > -9.5 and p.x < -1.5 and p.z > -1.5 and p.z < 4.0: baixo = true
			milho(p, .55 if baixo else 1.0)
		fila += .95
	for i in 11:
		var zz := -1.0 - i * .8; var x := caminho(zz) + 2.0
		caixa("casca", Vector3(x,.55,zz), Vector3(.14,1.1,.14), 1.2, R.randf_range(-.2,.2))
	for i in 26:
		var c := Vector3(R.randf_range(4,17), R.randf_range(8,13), R.randf_range(-30,-22)); var w := R.randf_range(.18,.36)
		tri("vidro", c, c+Vector3(-w,w*.5,0), c+Vector3(-w*.4,-.05,0)); tri("vidro", c, c+Vector3(w,w*.55,0), c+Vector3(w*.4,-.05,0))
