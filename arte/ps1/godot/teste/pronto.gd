extends SceneTree
# A fazenda nova: anda da estrada até a casa, passa pelas três câmeras, atira e mata.
var falhas := 0
func verifica(ok: bool, nome: String) -> void:
	if ok: print("PASS ", nome)
	else: falhas += 1; push_error(nome)
func _initialize() -> void: executa()
func executa() -> void:
	var P = load("res://Principal.tscn").instantiate(); root.add_child(P); root.size = Vector2i(1280, 592); P.teste = true
	await process_frame
	var m: Mundo = P.mundo; P.inicio(true)
	verifica(m.comecou and m.no_pronto and m.zumbis.size() == 4, "entra na fazenda nova com quatro mortos")
	verifica(m.pronto.tela.visible and m.atual == 0, "cenário pronto na tela")
	for z in m.zumbis: verifica(Pronto.prende(z.p).distance_to(z.p) < .01, "morto em lugar que se anda")
	var vistas := {}; var q := Pronto.COMECO; var dentro := true
	for k in 1400:
		var antes := q; var alvo := Vector2(Pronto.trilha(q.y - .5), q.y - .5) if q.y > -18.0 else Vector2(194.0, -20.0)
		q = m.anda_para(q, (alvo - q).limit_length(.03), .24); m.h.p = q; m.camera_original(); vistas[m.atual] = true
		var v: Vector3 = m.cam.global_transform.affine_inverse() * Vector3(q.x, 1.0 + Casa.altura(q), q.y); var meia := tan(deg_to_rad(Pronto.ABERTURA) / 2)      # tela 16:9
		if v.z >= 0 or absf(v.x / -v.z) > meia * 1.75 or absf(v.y / -v.z) > meia: dentro = false; print("fora do quadro ", q, " cam ", m.atual)
		if q.distance_to(Vector2(194.0, -20.0)) < .2: break
	verifica(q.distance_to(Vector2(194.0, -20.0)) < .25, "caminho livre até a casa")
	verifica(vistas.size() == 3, "três câmeras"); verifica(dentro, "herói sempre no quadro")
	for onde in [[Vector2(199.3, -6.6), Vector2(199.6, -11.0)], [Vector2(199.2, -11.5), Vector2(197.0, -13.0)], [Vector2(199.0, -18.0), Vector2(194.5, -20.5)]]:
		m.nova(); m.comecou = true
		for z in m.zumbis.slice(1): z.g.queue_free(); z.sombra.queue_free()
		m.zumbis = [m.zumbis[0]]; var z: Dictionary = m.zumbis[0]; var tiros := 0
		m.h.p = onde[0]; z.p = onde[1]; m.h.giro = atan2(onde[1].x - onde[0].x, onde[1].y - onde[0].y)
		for i in 20: await physics_frame
		m.troca_mira()
		for i in 200:
			await physics_frame
			if z.vida <= 0: break
			if i % 30 == 25: m.quadro.azimute = atan2(z.p.x - m.h.p.x, z.p.y - m.h.p.y); m.atira(); tiros += 1
		verifica(z.vida <= 0, "tiro mata em %s (%d)" % [onde[0], tiros])
	m.h.vida = 0; m.nova(); verifica(m.h.p == Pronto.COMECO and m.zumbis.size() == 4, "recomeça na fazenda nova")
	print("falhas ", falhas); quit(1 if falhas else 0)
