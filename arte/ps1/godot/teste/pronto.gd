extends SceneTree
# A fazenda nova: anda da estrada até a casa, passa pelas três câmeras, atira e mata.
var falhas := 0
func verifica(ok: bool, nome: String) -> void:
	if ok: print("PASS ", nome)
	else: falhas += 1; push_error(nome)
func na_tela(m: Mundo, w: Vector3) -> bool:                      # conta feita com a proporção da tela, não com a janela do teste
	var v: Vector3 = m.cam.global_transform.affine_inverse() * w; var t := tan(deg_to_rad(m.cam.fov) / 2)
	return v.z < -.1 and absf(v.y / v.z) < t and absf(v.x / v.z) < t * m.razao
func _initialize() -> void: executa()
func executa() -> void:
	var P = load("res://Principal.tscn").instantiate(); root.add_child(P); root.size = Vector2i(1280, 592); P.teste = true
	await process_frame
	var m: Mundo = P.mundo; P.inicio(true); await process_frame
	verifica(m.comecou and m.no_pronto and m.zumbis.size() == 5, "entra na fazenda nova com cinco mortos")
	verifica(m.pronto.tela.visible and m.atual == 0, "cenário pronto na tela")
	for z in m.zumbis: verifica(Pronto.prende(z.p).distance_to(z.p) < .01, "morto em lugar que se anda")
	var vistas := {}; var q := Pronto.COMECO; var dentro := true
	for k in 1400:
		var antes := q; var alvo := Vector2(Pronto.trilha(q.y - .5), q.y - .5) if q.y > -18.0 else Vector2(194.0, -20.0)
		q = m.anda_para(q, (alvo - q).limit_length(.03), .24); m.h.p = q; m.camera_original(); vistas[m.atual] = true
		m.pronto.segue(m.cam, m.atual, q, 1.0 / 60, false, m.razao)
		if not na_tela(m, Vector3(q.x, 1.0 + Casa.altura(q), q.y)): dentro = false; print("fora do quadro ", q, " cam ", m.atual)
		if q.distance_to(Vector2(194.0, -20.0)) < .2: break
	verifica(q.distance_to(Vector2(194.0, -20.0)) < .25, "caminho livre até a casa")
	verifica(vistas.size() == 3, "três câmeras"); verifica(dentro, "herói sempre no quadro")
	# estrada até o celeiro e porta dos fundos, com o celular deitado e em tablet
	for lado in [Vector2i(1280, 592), Vector2i(1024, 768)]:
		m.tamanho(Vector2(lado)); var rota := [Vector2(199.0, -8.0), Vector2(200.4, -13.6), Vector2(203.4, -17.6), Vector2(207.2, -20.6), Pronto.FUNDOS, Vector2(207.2, -20.6), Vector2(210.6, -25.5), Vector2(213.2, -32.0), Vector2(215.2, -37.4)]
		q = rota[0]; var chegou := true; var cortes := 0; var passos := 0; m.atual = -1; m.pronto.qual = -1; vistas = {}
		for a: Vector2 in rota.slice(1):
			for k in 500:
				q = m.anda_para(q, (a - q).limit_length(.04), .24); m.h.p = q; m.camera_original(); m.pronto.segue(m.cam, m.atual, q, 1.0 / 60, false, m.razao); vistas[m.atual] = true; passos += 1; var ok := true
				for y in [.05, .95, 1.75]: var w := Vector3(q.x, y + Casa.altura(q), q.y); if not na_tela(m, w): ok = false
				if not ok: cortes += 1; if cortes % 25 == 1: print("cortado ", q, " câmera ", m.atual, " alvo ", a)
				if q.distance_to(a) < .15: break
			if q.distance_to(a) > .3: chegou = false; print("parou em ", q, " indo para ", a)
		verifica(chegou, "anda até a porta dos fundos e o celeiro em %s" % lado); verifica(cortes < passos * .02, "herói inteiro na tela em %s (%d de %d passos cortados, câmeras %s)" % [lado, cortes, passos, vistas.keys()])
	P.tamanho(); m.h.p = Pronto.PORTA; verifica(Pronto.prende(Pronto.PORTA).distance_to(Pronto.PORTA) < .01 and m.porta_da_fazenda(), "a porta da frente é onde se anda")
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
			if i % 30 == 25: m.cruz_em(m.osso(z, Gente.PEITO)); m.atira(); tiros += 1
		verifica(z.vida <= 0, "tiro mata em %s (%d)" % [onde[0], tiros])
	m.h.vida = 0; m.nova(); verifica(m.h.p == Pronto.COMECO and m.zumbis.size() == 5, "recomeça na fazenda nova")
	print("falhas ", falhas); quit(1 if falhas else 0)
