extends SceneTree
# Joga em cada cômodo como uma pessoa no celular: aperta a mira, demora um instante, arrasta o dedo até o zumbi e atira. A cruz nunca se mexe sozinha.
var falhas := 0
func verifica(ok: bool, nome: String) -> void:
	if ok: print("PASS ", nome)
	else: falhas += 1; push_error(nome)
func _initialize() -> void: executa()
func executa() -> void:
	seed(5); RenderingServer.render_loop_enabled = false           # precisa de --fixed-fps
	var P = load("res://Principal.tscn").instantiate(); root.add_child(P); P.teste = true; await process_frame
	var m: Mundo = P.mundo; m.mudo = true; P.inicio(true); m.toque = true; var D: Dentro = m.dentro; var R := RandomNumberGenerator.new(); R.seed = 3
	D.viaja(Dentro.SALA, Vector2(3.5, 3), PI); for k in 50: await physics_frame
	for i in range(-1, Dentro.SALAS.size()):
		var lutas := 0; var mortos := 0; var tiros := 0; var certos := 0; var teto := 0; var quadros := 0; var tempo := 0.0; var levou := 0; var sozinha := 0; var torta := 0
		for n in 8:
			if i >= 0: D.muda(i, Dentro.SALAS[i].anda.get_center())
			elif D.ativo(): D.sai(-1)
			for z in m.zumbis: z.g.queue_free(); z.sombra.queue_free()
			m.zumbis = []; var r: Rect2 = Dentro.SALAS[i].anda if i >= 0 else Rect2(); var o := Dentro.origem(i) if i >= 0 else Vector2.ZERO; var p := Vector2.ZERO; var q := Vector2.ZERO; var ok := false
			for t in 300:
				if i >= 0: p = o + r.position + r.size * Vector2(R.randf(), R.randf()); q = o + r.position + r.size * Vector2(R.randf(), R.randf())
				else: p = Vector2(R.randf_range(192, 214), R.randf_range(-34, -7)); q = p + Vector2.from_angle(R.randf() * TAU) * R.randf_range(1.5, 6)
				if p.distance_to(q) < 1.3 or m.anda_para(p, Vector2.ZERO, .24).distance_to(p) > .02 or m.anda_para(q, Vector2.ZERO, .24).distance_to(q) > .02: continue
				if m.livre(Vector3(p.x, 1.4, p.y), Vector3(q.x, 1.3, q.y)):
					m.h.p = p; m.atual = -1; m.camera(0.0); ok = i >= 0 or m.no_quadro(q) or p.distance_to(q) < 4.8      # fora da tela e longe, não há o que mirar
					if ok: break
			if not ok: continue
			m.h.p = p; m.h.v = Vector2.ZERO; m.h.giro = R.randf() * TAU; m.h.vida = 4; m.h.dor = 0.0; m.h.tiros = 12; m.h.reserva = 24; m.h.rec = 0.0; m.h.mirar = false; m.h.empurra = Vector2.ZERO; m.atual = -1; m.nasce(q); var z: Dictionary = m.zumbis[-1]; for k in 12: await physics_frame
			var ini: int = m.h.tiros; m.troca_mira(); lutas += 1; var parada := m.cruz; if absf(m.h.alvo3.y - 1.6) > 1.0 and Vector2(m.h.alvo3.x, m.h.alvo3.z).distance_to(m.h.p) < 2.0: torta += 1; print("  torta ", m.h.p - o, " giro ", snappedf(m.h.giro, .1), " alvo ", m.h.alvo3 - Vector3(o.x, 0, 0), " quem ", m.h.quem != null)
			for k in 420:
				if m.h.vida < 4: levou += 4 - int(m.h.vida); m.h.vida = 4
				await physics_frame
				if k < 18 or (n == 0 and k < 60): sozinha += int(m.cruz.distance_to(parada) > 1.0 and m.h.v.length() < .05 and m.h.empurra.length() < .05); continue      # ainda não pôs o dedo: a cruz tem que ficar quieta
				quadros += 1; if m.h.alvo3.y > 2.2: teto += 1
				var alvo_: Vector2 = m.cam.unproject_position(m.osso(z, Gente.PEITO)); var falta: Vector2 = alvo_ - m.cruz
				if falta.length() > m.tela.y * .012: m.arrasta_cruz((falta * .35).limit_length(m.tela.y * 1.1 / 60))      # dedo: no máximo uma altura de tela por segundo
				if k % 24 == 23 and m.h.quem != null: var v: float = z.vida; var c: int = m.h.tiros; m.atira(); if m.h.tiros < c: tiros += 1; certos += int(z.vida < v)
				if z.vida <= 0: mortos += 1; tempo += k / 60.0; break
			if m.h.mirar: m.troca_mira()
		print("%s: %d lutas, %d mortos, %d de %d tiros no zumbi, arma no teto em %d%% do tempo, %.1f s por zumbi, mordidas %d, começou torta %d, cruz andou sozinha %d" % ["fazenda" if i < 0 else Dentro.SALAS[i].n, lutas, mortos, certos, tiros, 100 * teto / maxi(1, quadros), tempo / maxi(1, mortos), levou, torta, sozinha])
		verifica(lutas >= 5 and mortos == lutas and certos >= tiros * .85 and sozinha == 0 and torta == 0, "%s: arrastando o dedo, acerta e mata; nada automático" % ("fazenda" if i < 0 else str(Dentro.SALAS[i].n)))
	print("falhas ", falhas); quit(1 if falhas else 0)
