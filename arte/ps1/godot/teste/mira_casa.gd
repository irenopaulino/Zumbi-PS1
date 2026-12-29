extends SceneTree
# Joga de verdade em cada cômodo: zumbi vindo, de qualquer lado; aperta a mira e só atira, sem arrastar. Como no celular.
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
		var lutas := 0; var mortos := 0; var tiros := 0; var certos := 0; var teto := 0; var quadros := 0; var tempo := 0.0; var levou := 0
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
			var ini: int = m.h.tiros; m.troca_mira(); lutas += 1
			for k in 420:
				if m.h.vida < 4: levou += 4 - int(m.h.vida); m.h.vida = 4
				await physics_frame
				if k > 25: quadros += 1; if absf(m.h.alvo3.y - 1.45) / maxf(.6, Vector2(m.h.alvo3.x, m.h.alvo3.z).distance_to(m.h.p)) > .75 and z.vida > 0: teto += 1
				if k % 24 == 23: var v: float = z.vida; var c: int = m.h.tiros; m.atira(); if m.h.tiros < c: tiros += 1; certos += int(z.vida < v); if z.vida >= v: print("  errou k ", k, " barrado ", m.h.barrado, " quem ", m.h.quem != null, " na tela ", m.no_quadro(z.p), " dist ", snappedf(z.p.distance_to(m.h.p), .1), " preso ", m.preso != null, " em ", m.h.p, z.p)
				if z.vida <= 0: mortos += 1; tempo += k / 60.0; break
			if m.h.mirar: m.troca_mira()
		print("%s: %d lutas, %d mortos, %d de %d tiros no zumbi, arma torta em %d%% do tempo, %.1f s por zumbi, mordidas %d" % ["fazenda" if i < 0 else Dentro.SALAS[i].n, lutas, mortos, certos, tiros, 100 * teto / maxi(1, quadros), tempo / maxi(1, mortos), levou])
		verifica(lutas >= 5 and mortos == lutas and certos >= tiros * .85, "%s: mira e mata sem arrastar" % ("fazenda" if i < 0 else str(Dentro.SALAS[i].n)))
	print("falhas ", falhas); quit(1 if falhas else 0)
