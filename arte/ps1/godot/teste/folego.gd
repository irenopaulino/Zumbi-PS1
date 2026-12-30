extends SceneTree
# Correu e parou, com muito tempo de jogo nas costas: a respiração é funda, não tremida.
func _initialize() -> void: ex()
func ex() -> void:
	var P = load("res://Principal.tscn").instantiate(); root.add_child(P); P.teste = true; await process_frame
	var m: Mundo = P.mundo; m.mudo = true; P.inicio(true); m.toque = true; P.tamanho(); m.dentro.viaja(0, Dentro.SALAS[0].anda.get_center(), PI); for k in 60: await physics_frame
	for z in m.zumbis: z.g.queue_free(); z.sombra.queue_free()
	m.zumbis = []; var falhas := 0
	for tempo in [10.0, 600.0, 3600.0]:
		var F := m.homem; F.tempo = tempo; F.folego = 1.0; var voltas := 0; var antes := 0.0; var y0 := 0.0; var pior := 0.0; var v0 := Vector3.ZERO; var a := Vector3.ZERO
		m.direcao = Vector2.ZERO; m.h.v = Vector2.ZERO
		for k in 420:
			await physics_frame; var c: Vector3 = F.global_transform * (F.gpos[Gente.CABECA] as Vector3)
			if k > 60:
				var v := (c - a) * 60; pior = maxf(pior, (v - v0).length() if k > 62 else 0.0); v0 = v
				var s := signf(v.dot(F.global_basis.z)); if s != 0 and s != antes: voltas += 1; antes = s
			a = c
		var linha := "depois de %d s de jogo, parado e ofegante: %.1f balanços por segundo, tranco até %.2f" % [tempo, voltas / 12.0, pior]
		if voltas / 12.0 <= 1.5 and pior < .3: print("PASS ", linha)
		else: falhas += 1; push_error(linha)
	print("falhas ", falhas); quit(1 if falhas else 0)
