extends SceneTree
# As contas da mira, do chão e de onde se anda ficaram mais leves. Aqui moram as antigas: o resultado tem que ser o mesmo, número por número.
var m: Mundo; static var relevo0 := {}
const X0 := Pronto.X0; const CLAREIRA := Pronto.CLAREIRA; const PATIO := Pronto.PATIO; const ESTRADA := Pronto.ESTRADA; const ESCADA := Casa.ESCADA; const VARANDA := Casa.VARANDA; const PISO := Casa.PISO
static func trilha(z: float) -> float: return Pronto.trilha(z)
static func da_casa(p: Vector2) -> Vector2: return Pronto.da_casa(p)
static func para_mundo(p: Vector2) -> Vector2: return Pronto.para_mundo(p)
static func prende_p(p: Vector2) -> Vector2:
	var z := clampf(p.y, -19.0, -6.4); var c := trilha(z)
	var L := [Vector2(clampf(p.x, c - 2.3, c + 2.3), z), p.clamp(CLAREIRA.position, CLAREIRA.end)]
	for r in PATIO: L.append(para_mundo(da_casa(p).clamp(r.position, r.end)))
	for k in ESTRADA.size() - 1: var c2 := Geometry2D.get_closest_point_to_segment(p, ESTRADA[k], ESTRADA[k + 1]); L.append(c2 + (p - c2).limit_length(1.7))
	L.append(para_mundo(da_casa(p).clamp(Vector2(9.7, -2.5), Vector2(14.6, 6.6))))
	var melhor := p; var d := INF
	for q in L: if p.distance_squared_to(q) < d: d = p.distance_squared_to(q); melhor = q
	return melhor
static func altura_p(p: Vector2) -> float:
	if p.y >= 0 or p.y <= -26 or absf(p.x - X0) >= 12: return 0.0
	if relevo0.is_empty(): relevo0 = JSON.parse_string(FileAccess.get_file_as_string("res://arte/pronto/fazenda_chao.json"))
	var a: float = clampf((p.x - X0 - relevo0.x0) / relevo0.passo, 0, relevo0.nx - 1.01); var b: float = clampf((-p.y - relevo0.y0) / relevo0.passo, 0, relevo0.ny - 1.01)
	var i := int(a); var j := int(b); var n := int(relevo0.nx); var H: Array = relevo0.h
	return lerpf(lerpf(H[j * n + i], H[j * n + i + 1], a - i), lerpf(H[(j + 1) * n + i], H[(j + 1) * n + i + 1], a - i), b - j)
static func altura_c(p: Vector2) -> float:
	if Dentro.dentro(p): return 0.0
	if Pronto.no_pronto(p): return altura_p(p)
	if VARANDA.has_point(p): return PISO
	if p.x >= ESCADA.position.x and p.x <= ESCADA.end.x and p.y >= VARANDA.end.y and p.y <= ESCADA.end.y: return PISO * (ESCADA.end.y - p.y) / ESCADA.size.y
	for par in [[Fazenda.VARANDA2, Fazenda.ESCADA2, Fazenda.PISO2]]:
		var v: Rect2 = par[0]; var e: Rect2 = par[1]
		if v.has_point(p): return par[2]
		if p.x >= e.position.x and p.x <= e.end.x and p.y >= v.end.y and p.y <= e.end.y: return par[2] * (e.end.y - p.y) / e.size.y
	return 0.0

func osso(z: Dictionary, k: int) -> Vector3: return z.g.esq.global_transform * z.g.esq.get_bone_global_pose(k).origin
func trecho(z: Dictionary, q: Array) -> Array:                   # as duas pontas de uma parte do corpo
	if q[1] < 0: var T: Transform3D = z.g.esq.global_transform * z.g.esq.get_bone_global_pose(q[0]); return [T * Vector3(0, .01, 0), T * Vector3(0, .15, 0)]
	if q[0] == Gente.PEITO: return [osso(z, q[0]), osso(z, q[0]).lerp(osso(z, q[1]), .45)]      # o peito acaba no ombro: antes subia até o rosto e roubava o tiro da cabeça
	return [osso(z, q[0]), osso(z, q[1])]
func bate(o: Vector3, d: Vector3, longe: float) -> float:        # até onde um raio vai antes de parede ou chão
	for c in m.caixas:
		if c.has_point(o): continue
		var hit = c.intersects_segment(o, o + d * longe)
		if hit != null: longe = minf(longe, o.distance_to(hit))
	var t := .1; var antes := 0.0
	while t < longe:
		var q := o + d * t
		if q.y < altura_c(Vector2(q.x, q.z)):
			for _i in 9: var meio := (antes + t) * .5; var w := o + d * meio; if w.y < altura_c(Vector2(w.x, w.z)): t = meio
			else: antes = meio
			return t
		antes = t; t += .12 + t * .02
	return longe
func mirado() -> void:
	m.h.quem = null; m.h.barrado = false; m.h.desvio = false
	if not m.h.mirar: m.h.alvo3 = Vector3(m.h.p.x + sin(m.h.giro) * 3, 1.2 + altura_c(m.h.p), m.h.p.y + cos(m.h.giro) * 3); return
	m.alvo = (m.cruz + m.balanco - Vector2(0, m.recuo)).clamp(Vector2.ZERO, m.tela)
	var o := m.cam.project_ray_origin(m.alvo); var d := m.cam.project_ray_normal(m.alvo)
	var fundo := bate(o, d, 60.0); var folga := 2 * tan(deg_to_rad(m.cam.fov) / 2) * .012; var melhor := INF; var rente := INF      # rente: a m.cruz passou do lado do zumbi, sem estar nele
	for z in m.zumbis:
		if z.vida <= 0 or (z.g.global_position - o).dot(d) < -1.0: continue
		var nota := INF; var onde_t := 0.0; var parte := 0
		for q in m.PARTES:
			var ab := trecho(z, q); var par := Geometry3D.get_closest_points_between_segments(o, o + d * 60.0, ab[0], ab[1])
			var t := (par[0] - o).dot(d); var r: float = par[0].distance_to(par[1]) / (q[2] + folga * t)
			if t > .2 and r < nota: nota = r; onde_t = t; parte = q[0]
		var pe := Vector3(z.p.x, altura_c(z.p), z.p.y); var eixo := Geometry3D.get_closest_points_between_segments(o, o + d * 60.0, pe, pe + Vector3(0, 1.75, 0)); var te := (eixo[0] - o).dot(d)
		if eixo[0].distance_to(eixo[1]) < .45 and te < fundo + .05 and te < rente: rente = te
		if nota < 1.0 and onde_t < fundo + .05 and onde_t < melhor: melhor = onde_t; m.h.quem = z; m.h.parte = parte
	var cano: Vector3 = m.homem.boca(); var pronta: bool = m.h.sobe > .85; var peito := Vector3(m.h.p.x, m.plano_mira(), m.h.p.y)
	if m.h.quem:
		m.h.alvo3 = o + d * melhor; m.ponto_mira = m.h.alvo3; var para: Vector2 = Vector2(m.h.alvo3.x, m.h.alvo3.z) - m.h.p
		if para.length() > .33: m.quadro.azimute = atan2(para.x, para.y)
	elif rente < INF and Vector2(o.x + d.x * rente - m.h.p.x, o.z + d.z * rente - m.h.p.y).length() > .45:      # do lado do zumbi a arma fica na altura da m.cruz: escapar do joelho não joga a mira para o peito. Não puxa para ele: passa raspando
		m.ponto_mira = o + d * rente; var para := Vector2(m.ponto_mira.x - m.h.p.x, m.ponto_mira.z - m.h.p.y); m.quadro.azimute = atan2(para.x, para.y)
		var de := cano if pronta and m.ponto_mira.distance_to(cano) > .25 else peito; var r := (m.ponto_mira - de).normalized(); m.h.alvo3 = de + r * bate(de, r, 18.0)
	else:                                                        # onde o olhar cruza o plano da arma; olhando acima dele, é só o rumo, bem longe
		var t := (peito.y - o.y) / d.y if absf(d.y) > .001 else -1.0; var plano := Vector3(d.x, 0, d.z).normalized()
		m.ponto_mira = o + d * t if t > 0 and t < 60 else Vector3(o.x, peito.y, o.z) + plano * 60
		var para := Vector2(m.ponto_mira.x - peito.x, m.ponto_mira.z - peito.z)
		if para.length() > .33: m.quadro.azimute = atan2(para.x, para.y)
		var reto := Vector3(sin(m.quadro.azimute), 0, cos(m.quadro.azimute)); var ate := bate(peito, reto, 18.0); m.h.alvo3 = peito + reto * ate
		if pronta and para.length() > .33:                       # o laser sai do cano e passa bem no meio da m.cruz
			var r := (m.ponto_mira - cano).normalized()
			if m.ponto_mira.distance_to(cano) > .25 and r.dot(reto) > .9 and absf(r.y) < .6: m.h.alvo3 = cano + r * bate(cano, r, 18.0)
		var visto := o + d * fundo; visto.y = clampf(visto.y, peito.y - .45, peito.y + .45)
		if fundo < 60 and ate < para.length() - .02 and (t < 0 or fundo < t):      # a m.cruz está em cima de uma parede: a bala bate nela ali, sem subir para o teto
			var v: Vector2 = Vector2(visto.x, visto.z) - m.h.p; m.ponto_mira = visto; m.h.alvo3 = visto
			if v.length() > .33: m.quadro.azimute = atan2(v.x, v.y)
	# Zumbi no caminho da bala: é ele que leva, mesmo com a m.cruz no de trás.
	if m.h.sobe > .8:
		var b := m.homem.boca(); var r: Vector3 = m.h.alvo3 - b; var cheio := r.length(); var chega := cheio - .30
		if cheio > .5:
			for z in m.zumbis:
				if z.vida <= 0 or z == m.h.quem: continue
				for q in m.PARTES:
					var ab := trecho(z, q); var par := Geometry3D.get_closest_points_between_segments(b, m.h.alvo3, ab[0], ab[1]); var t := b.distance_to(par[0])
					if t < chega and par[0].distance_to(par[1]) < q[2]: chega = t; m.h.quem = z; m.h.parte = q[0]
			if chega < cheio - .30: m.h.alvo3 = b + r / cheio * chega; m.h.desvio = true
	# Parede entre a arma e o ponto: a bala para nela, e a m.cruz avisa.
	if m.h.sobe > .8:
		var boca := m.homem.boca(); var meio := Vector3(m.h.p.x, boca.y, m.h.p.y)
		for c in m.caixas:
			var hit = c.intersects_segment(meio, m.h.alvo3)
			if hit != null and not c.has_point(meio) and hit.distance_to(m.h.alvo3) > .12: m.h.alvo3 = hit; m.h.quem = null; m.h.barrado = true

func foto() -> Array: return [m.h.alvo3, m.h.quem.g if m.h.quem else null, m.h.get("parte", -1) if m.h.quem else -1, m.h.barrado, m.h.desvio, m.ponto_mira, m.quadro.azimute, m.alvo]
func _initialize() -> void: ex()
func ex() -> void:
	var P = load("res://Principal.tscn").instantiate(); root.add_child(P); P.teste = true; await process_frame
	m = P.mundo; m.mudo = true; var R := RandomNumberGenerator.new(); R.seed = 11; var falhas := 0; var erro := 0; var casos := 0
	for k in 60000:
		var p := Vector2(R.randf_range(180, 225), R.randf_range(-48, 2)) if k % 3 else Vector2(R.randf_range(-10, 55), R.randf_range(-145, 10)) if k % 2 else Vector2(400 + R.randf_range(-6, 150), R.randf_range(-1, 8))
		if absf(altura_c(p) - Casa.altura(p)) > 0.00001: erro += 1
		if p.x > 150 and p.x < 350 and prende_p(p).distance_to(Pronto.prende(p)) > .0001: erro += 1
	if erro == 0: print("PASS chão e beirada iguais em 60000 pontos")
	else: falhas += 1; push_error("chão ou beirada diferente em %d pontos" % erro)
	for modo in 2:
		if modo == 1: m.no_pronto = false; m.dentro.recomeca(); m.atual = -1; m.nova()
		P.inicio(modo == 0); m.toque = true; P.tamanho(); m.tamanho(Vector2(780, 360)); m.h.vida = 9999; for k in 3: await physics_frame
		for lugar in (range(-1, Dentro.SALAS.size()) if modo == 0 else [-1, -2, -3]):
			if lugar >= 0:
				if m.dentro.ativo(): m.dentro.muda(lugar, Dentro.SALAS[lugar].anda.get_center())
				else: m.dentro.muda(lugar, Dentro.SALAS[lugar].anda.get_center(), PI)
			for v in 14:
				while m.zumbis.size() > 0: m.zumbis[0].g.queue_free(); m.zumbis[0].sombra.queue_free(); m.zumbis.remove_at(0)
				var c: Vector2 = m.h.p; if lugar < 0: c = Vector2(X0 - 1, -8 - v * .8) if modo == 0 else [Vector2(.2 + v * .4, 3.2), Vector2(30 + v, 3.5), Vector2(42, -134 - v * .4)][-1 - lugar]
				m.h.p = Fazenda.prende(c + Vector2(R.randf_range(-2, 2), R.randf_range(-2, 2))); m.camera(0.0)
				for k in 4: m.nasce(Fazenda.prende(m.h.p + Vector2.from_angle(R.randf() * TAU) * R.randf_range(1.0, 6.0)))
				m.h.mirar = v % 7 != 0; for k in 14: await physics_frame
				m.h.vida = 9999; m.h.morto = 0.0
				for k in 60:
					var z: Dictionary = m.zumbis[R.randi() % m.zumbis.size()] if m.zumbis.size() else {}
					m.cruz = Vector2(R.randf(), R.randf()) * m.tela; if k % 2 and z: var q: Vector3 = z.g.global_position + Vector3(R.randf_range(-.4, .4), R.randf_range(0, 1.8), 0); if not m.cam.is_position_behind(q): m.cruz = m.cam.unproject_position(q)
					m.h.sobe = [1.0, .82, .3][k % 3]; var az: float = m.quadro.azimute; mirado(); var a := foto(); m.quadro.azimute = az; m.mirado(); var b := foto(); casos += 1
					var igual := true
					for i in a.size():
						if a[i] is Vector3 or a[i] is Vector2: igual = igual and a[i].distance_to(b[i]) < .0005
						elif a[i] is float: igual = igual and absf(a[i] - b[i]) < .0005
						else: igual = igual and is_same(a[i], b[i])
					if not igual: erro += 1; if erro < 6: print("  diferente em ", lugar, " ", a, " ", b)
	if erro == 0: print("PASS a mira leve dá o mesmo resultado em %d casos" % casos)
	else: falhas += 1; push_error("mira diferente em %d de %d casos" % [erro, casos])
	print("falhas ", falhas); quit(1 if falhas else 0)
