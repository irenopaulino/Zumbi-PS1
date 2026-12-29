extends SceneTree
# Segurar o herói contra a parede ou a porta: andando, correndo, mirando ou depois de soltar a mira. Ele não pode tremer.
var falhas := 0
func _initialize() -> void: ex()
func ex() -> void:
	var P = load("res://Principal.tscn").instantiate(); root.add_child(P); P.teste = true; await process_frame
	var m: Mundo = P.mundo; m.mudo = true; P.inicio(true); m.toque = true; P.tamanho(); m.tamanho(Vector2(780, 360)); var R := RandomNumberGenerator.new(); R.seed = 5
	m.dentro.viaja(0, Dentro.SALAS[0].anda.get_center(), PI); for k in 50: await physics_frame
	for modo in ["andando", "correndo", "mirando", "soltou a mira"]:
		var pose := 0; var tranco := 0.0; var gira := 0; var cam_ := 0.0; var quadros := 0; var ruins := 0; var onde := {}
		for i in range(-1, Dentro.SALAS.size()):
			for t in 8:
				if i >= 0: m.dentro.muda(i, Dentro.SALAS[i].anda.get_center())
				elif m.dentro.ativo(): m.dentro.sai(-1)
				for z in m.zumbis: z.g.queue_free(); z.sombra.queue_free()
				m.zumbis = []; if i < 0: m.h.p = Vector2(199.6, -18.0); m.atual = -1
				m.h.mirar = false; m.h.v = Vector2.ZERO; m.direcao = Vector2.ZERO; m.correr = false; m.camera(0.0)
				# encosta na parede daquele lado, num pulo só
				var dir := Vector2.from_angle(TAU * t / 8.0 + .2); for k in 200: m.h.p = m.anda_para(m.h.p, dir * .05, .24)
				m.h.giro = atan2(dir.x, dir.y); m.camera(0.0); m.quadro.comando = Vector2.ZERO
				for k in 5: await physics_frame
				if modo in ["mirando", "soltou a mira"]: m.troca_mira(); for k in 25: await physics_frame
				if modo == "soltou a mira": m.troca_mira()
				m.correr = modo == "correndo"; var tela := dir.rotated(m.quadro.yaw)      # o mesmo lado, no eixo da câmera
				var F := m.homem; var nome := ""; var a := []; var va := []; var g := []; var ca := m.atual; var antes_r := ruins; var parou := -1
				for k in 110:
					m.direcao = tela.rotated(R.randf_range(-.06, .06)) * R.randf_range(.9, 1.0); m.h.vida = 4; await physics_frame
					if k < 50 or m.atual != ca: ca = m.atual; nome = F.pede; a = []; va = []; g = []; continue
					if parou < 0 and m.h.ritmo < .6: parou = k
					if parou >= 0 and k < parou + 26: nome = F.pede; a = []; va = []; g = []; continue      # a freada em si, uma vez só, é natural
					quadros += 1; var ruim := false
					if F.pede != nome: pose += 1; nome = F.pede; ruim = true
					g.append(m.h.giro); if g.size() > 2: var x := angle_difference(g[-2], g[-1]); var y := angle_difference(g[-3], g[-2]); if absf(x) > .015 and absf(y) > .015 and x * y < 0: gira += 1; ruim = true
					var T := F.global_transform; var b := []; for o in 17: b.append(T * (F.gpos[o] as Vector3))
					if a.size():
						var v := []; for o in 17: v.append((b[o] - a[o]) * 60)
						if va.size(): for o in 17: var x: float = (v[o] - va[o]).length(); tranco = maxf(tranco, x); if x > .5 and m.h.ritmo < .6: ruim = true      # andando rente à parede o passo é normal
						va = v
					a = b; ruins += int(ruim)
				if ruins - antes_r > 3: var c: String = "fazenda" if i < 0 else str(Dentro.SALAS[i].n); onde[c] = onde.get(c, 0) + ruins - antes_r
		var linha := "%s contra a parede: treme em %d de %d quadros, tranco até %.1f, trocas de pose %d, giro para lá e para cá %d %s" % [modo, ruins, quadros, tranco, pose, gira, onde]
		if ruins <= quadros * .01: print("PASS ", linha)
		else: falhas += 1; push_error(linha)
	print("falhas ", falhas); quit(1 if falhas else 0)
