class_name Marcas extends Node3D
## O que a bala acerta fica marcado. Uma busca por tiro, na malha que se vê; todas as marcas num desenho só, com teto.
enum {MADEIRA, METAL, REBOCO, TERRA, SANGUE, PANO, VIDRO, NUVEM}
const TETO := 80; const NUVENS := 48
## O que não segura marca: folha, milho, luz, sombra e o que já é pintura por cima de outra coisa. A bala passa.
const PASSA := ["fileira", "base", "milho0", "milho1", "milho2", "capim", "seca", "arvore0", "arvore1", "pinhal0", "pinhal1", "pinhal2", "serra2", "grade", "roda",
	"luzchao", "facho", "halo", "chama", "jorro", "poca", "fuligem", "sombra", "arrasto", "pezinho", "maos", "des0", "des1", "des2", "ceu"]
const FEITO := {"ferrugem": METAL, "aco": METAL, "lata": METAL, "sucata": METAL, "telha": METAL, "telha_c": METAL, "cx9": METAL, "cx12": METAL, "kit": METAL,
	"tijolo": REBOCO, "esmalte": REBOCO, "pisob": REBOCO, "papel": REBOCO, "papelb": REBOCO, "papelc": REBOCO, "papele": REBOCO, "papelr": REBOCO, "teto": REBOCO, "cera": REBOCO,
	"campo": TERRA, "estrada": TERRA, "trilha": TERRA, "carne": SANGUE, "tripa": SANGUE, "morto_homem": SANGUE, "morto_zumbi": SANGUE,
	"estofo": PANO, "lencol": PANO, "colcha": PANO, "vestido": PANO, "pano": PANO, "sacopreto": PANO, "corda": PANO, "vidro": VIDRO, "janela": VIDRO, "espelho": VIDRO, "retrato": VIDRO, "relogio": VIDRO}
var m: Mundo; var malhas := {}; var tinta := ShaderMaterial.new(); var mm := MultiMesh.new(); var ar := MultiMesh.new(); var vez := 0; var total := 0
func _init() -> void:
	tinta.shader = load("res://codigo/marcas.gdshader"); tinta.set_shader_parameter("tex", load("res://arte/marcas.png")); tinta.render_priority = 2
	var q := QuadMesh.new(); q.size = Vector2.ONE; q.material = tinta
	for x in [[mm, TETO], [ar, NUVENS]]:
		var u: MultiMesh = x[0]; u.transform_format = MultiMesh.TRANSFORM_3D; u.use_colors = true; u.use_custom_data = true; u.mesh = q; u.instance_count = x[1]; u.visible_instance_count = 0
		var o := MultiMeshInstance3D.new(); o.multimesh = u; o.custom_aabb = AABB(Vector3(-1000, -50, -1000), Vector3(3000, 100, 2000)); add_child(o)
## Fumaça e poeira: nuvens macias viradas para a câmera, que crescem e somem.
func nuvens(L: Array) -> void:
	var n := 0; var B := m.cam.global_transform.basis
	for g in L:
		if g[5] != 0 or n >= NUVENS: continue
		var f: float = g[2] / g[6]; var c: Color = (g[4] as Color).srgb_to_linear() * .5; c.a = .75 * smoothstep(0, .7, f); var t: float = g[3] * (8.0 - 4.5 * f)
		ar.set_instance_transform(n, Transform3D(B.rotated(B.z, float(n) * 2.4).scaled_local(Vector3(t, t, 1)), g[0])); ar.set_instance_color(n, c); ar.set_instance_custom_data(n, Color(NUVEM / 8.0, 0, 0, 0)); n += 1
	if ar.visible_instance_count != n: ar.visible_instance_count = n
func limpa() -> void: vez = 0; total = 0; mm.visible_instance_count = 0
func pecas() -> Array:                                            # o que está desenhado em volta dele agora
	if m.dentro and m.dentro.ativo():
		var L := []; for no: Node3D in m.dentro.nos[m.dentro.sala].grupos.values(): L.append_array(no.get_children())
		return L
	return [m.pronto.partes.base] if m.no_pronto and m.pronto.montada else []
func prepara() -> void:                                           # lê as malhas na carga do lugar, não no meio do tiro
	if not tinta in Mundo.lista: Mundo.lista.append(tinta); tinta.set_shader_parameter("grade", Mundo.tela)
	var la: bool = m.dentro and m.dentro.ativo(); tinta.set_shader_parameter("neblina", Color(.10, .12, .105) if la else Mundo.NEBLINA); tinta.set_shader_parameter("alcance", Vector2(4, 32) if la else Vector2(9, 58))
	for o in pecas(): if o is MeshInstance3D: le(o.mesh)
func le(malha: ArrayMesh) -> Array:
	if malhas.has(malha): return malhas[malha]
	var L := []
	for k in malha.get_surface_count():
		var n := malha.surface_get_name(k); if n in PASSA: continue
		var a := malha.surface_get_arrays(k); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var c: PackedColorArray = a[Mesh.ARRAY_COLOR]; var t := PackedVector3Array(); var luz := PackedColorArray()
		if a[Mesh.ARRAY_INDEX]:
			var n3: PackedInt32Array = a[Mesh.ARRAY_INDEX]; t.resize(n3.size()); luz.resize(n3.size() / 3)
			for i in n3.size(): t[i] = v[n3[i]]
			for i in luz.size(): luz[i] = c[n3[i * 3]]
		else:
			t = v; luz.resize(v.size() / 3)
			for i in luz.size(): luz[i] = c[i * 3]
		var tm := TriangleMesh.new(); if tm.create_from_faces(t): L.append([tm, n, luz])
	malhas[malha] = L; return L
## O primeiro desenho sólido na linha da bala: {p, n, tipo, luz, visivel} ou vazio.
func acha(b: Vector3, d: Vector3, longe := 40.0, so_visivel := false) -> Dictionary:
	var melhor := {}
	for o: MeshInstance3D in pecas():
		if so_visivel and not o.is_visible_in_tree(): continue
		var T := o.global_transform.affine_inverse(); var lb := T * b; var ld := (T.basis * d).normalized()
		for s in le(o.mesh):
			var r: Dictionary = (s[0] as TriangleMesh).intersect_ray(lb, ld); if r.is_empty(): continue
			var p: Vector3 = o.global_transform * (r.position as Vector3); var t := b.distance_to(p); if t >= longe or t < .05: continue
			longe = t; var n: Vector3 = (o.global_transform.basis * (r.normal as Vector3)).normalized(); if n.dot(d) > 0: n = -n
			var c: Color = s[2][r.face_index]; melhor = {p = p, n = n, tipo = FEITO.get(s[1], MADEIRA), nome = s[1], luz = c, visivel = o.is_visible_in_tree()}
	if melhor and not (m.dentro and m.dentro.ativo()):
		var f := clampf(melhor.n.dot(Vector3(-.55, .62, .55).normalized()) * .62 + .38, 0, 1); var u := Vector3(.50, .54, .58).lerp(Vector3(1.28, 1.22, 1.08), f); melhor.luz = Color(melhor.luz.r * u.x, melhor.luz.g * u.y, melhor.luz.b * u.z)
	elif melhor: var c: Color = melhor.luz; melhor.luz = Color(c.r * c.r * 4, c.g * c.g * 4, c.b * c.b * 4)
	elif not m.no_pronto and not (m.dentro and m.dentro.ativo()): melhor = caixa(b, d, longe)
	return melhor
func caixa(b: Vector3, d: Vector3, longe: float) -> Dictionary:   # mapa antigo: usa as caixas da parede e o chão
	var t := m.bate(b, d, longe); if t >= longe - .01: return {}
	var p := b + d * t; var n := Vector3.UP; var tipo := TERRA
	for c: AABB in m.caixas:
		if not c.grow(.02).has_point(p): continue
		var e := (p - c.get_center()) / (c.size * .5); tipo = MADEIRA; n = Vector3(signf(e.x), 0, 0) if absf(e.x) > maxf(absf(e.y), absf(e.z)) else Vector3(0, 0, signf(e.z)) if absf(e.z) > absf(e.y) else Vector3(0, signf(e.y), 0)
	return {p = p, n = n, tipo = tipo, nome = "", luz = Color(.85, .85, .8), visivel = true}
func poe(r: Dictionary, tam: float, tipo := -1) -> void:
	if r.is_empty() or not r.visivel: return
	if tipo < 0: tipo = r.tipo
	tam *= clampf(m.cam.global_position.distance_to(r.p) / 4.0, 1.0, 2.3)      # de longe a marca ainda se vê na tela do celular
	var n: Vector3 = r.n; var cima := Vector3.UP if absf(n.y) < .8 else Vector3.FORWARD; var x := cima.cross(n).normalized(); var y := n.cross(x)
	var a := 0.0 if tipo == SANGUE and absf(n.y) < .8 else randf_range(-.2, .2) if tipo == MADEIRA else randf() * TAU
	var B := Basis(x * cos(a) + y * sin(a), y * cos(a) - x * sin(a), n).scaled_local(Vector3(tam, tam, 1)); var c: Color = r.luz
	mm.set_instance_transform(vez, Transform3D(B, r.p + n * .004)); mm.set_instance_color(vez, Color(maxf(c.r, .20) * .6, maxf(c.g, .20) * .6, maxf(c.b, .18) * .6)); mm.set_instance_custom_data(vez, Color(tipo / 8.0, 0, 0, 0))
	vez = (vez + 1) % TETO; total += 1; mm.visible_instance_count = mini(total, TETO)
## Bala no cenário: marca, lasca do material e poeira.
func impacto(r: Dictionary, d: Vector3, forte := 1.0) -> void:
	if r.is_empty(): return
	var tipo: int = r.tipo; poe(r, [.15, .13, .17, .24, .26, .12, .26][tipo] * lerpf(.8, 1.0, forte) * randf_range(.85, 1.15))
	if d.dot(r.n) > -.1: d = -r.n
	var sai: Vector3 = (d.bounce(r.n) * .45 + r.n).normalized(); var p: Vector3 = r.p + r.n * .03
	var cores: Array = [[Color("a98a66"), Color("6e5236"), Color("c4a57c")], [Color("ffe2a0"), Color("ffb84a"), Color("fff4d8")], [Color("b8ae9c"), Color("8c8272"), Color("d2c8b4")], [Color("6e5236"), Color("4e3a28"), Color("8f7355")],
		[Color("7b3c3c"), Color("4a1a1c"), Color("5e2426")], [Color("8a8272"), Color("6a6458"), Color("a59c88")], [Color("cfe0da"), Color("a8bcb6"), Color("eef6f2")]][tipo]
	for k in roundi([11, 13, 11, 13, 12, 6, 12][tipo] * forte):
		if m.gotas.size() > 170: break
		var v := sai * randf_range(.6, 5.5 if tipo == METAL else 3.2) + Vector3(randf_range(-1, 1), randf_range(-.4, 1.5), randf_range(-1, 1)) * (1.5 if tipo == METAL else .9)
		m.gotas.append([p, v, randf_range(.12, .32) if tipo == METAL else randf_range(.4, .9), cores[k % 3], randf_range(.004, .010) * (1.5 if tipo in [MADEIRA, REBOCO] else 1.0)])
	for k in roundi([4, 2, 6, 6, 3, 4, 1][tipo] * forte):         # a poeira abre e some
		m.fagulha(p, sai * randf_range(.25, 1.0) + Vector3(randf_range(-.3, .3), randf_range(.05, .5), randf_range(-.3, .3)), randf_range(.25, .6), randf_range(.02, .045), cores[k % 3] if tipo != METAL else Color("8f8c84"))
	if forte >= 1.0: m.toca("capsula" if tipo in [METAL, VIDRO] else "acerta" if tipo == SANGUE else "passo%d" % (randi() % 3), 12 if tipo in [METAL, VIDRO] else 3, r.p)
