extends SceneTree
# Cabeça, corpo ou joelho: um dedo impreciso (enxerga com atraso, erra a força, anda em pontos inteiros) escolhe a parte num zumbi andando e atira.
var falhas := 0
func _initialize() -> void: executa()
func grupo(k: int) -> int: return 0 if k == Gente.CABECA else 2 if k >= Gente.COXA_D else 1
func executa() -> void:
	seed(7); RenderingServer.render_loop_enabled = false           # precisa de --fixed-fps
	var P = load("res://Principal.tscn").instantiate(); root.add_child(P); P.teste = true; await process_frame
	var m: Mundo = P.mundo; m.mudo = true; P.inicio(true); m.toque = true; P.tamanho(); var D: Dentro = m.dentro; var R := RandomNumberGenerator.new(); R.seed = 11
	D.viaja(Dentro.SALA, Vector2(3.5, 3), PI); for k in 50: await physics_frame
	if OS.has_environment("FINO"): P.dedo_fino = float(OS.get_environment("FINO"))
	if OS.has_environment("TREMOR"): var tr := OS.get_environment("TREMOR").split_floats(","); m.tremor = Vector2(tr[0], tr[1])
	var css := minf(P.size.x, P.size.y) / 390.0; var soma := [[0, 0, 0.0, 0], [0, 0, 0.0, 0], [0, 0, 0.0, 0]]; var pulo := 0.0; var relogio := 1000
	for i in range(-1, Dentro.SALAS.size()):
		var sala := [[0, 0], [0, 0], [0, 0]]
		for n in 18:
			var quer := n % 3
			if i >= 0: D.muda(i, Dentro.SALAS[i].anda.get_center())
			elif D.ativo(): D.sai(-1)
			for z in m.zumbis: z.g.queue_free(); z.sombra.queue_free()
			m.zumbis = []; var r: Rect2 = Dentro.SALAS[i].anda if i >= 0 else Rect2(); var o := Dentro.origem(i) if i >= 0 else Vector2.ZERO; var p := Vector2.ZERO; var q := Vector2.ZERO; var ok := false
			for t in 300:
				if i >= 0: p = o + r.position + r.size * Vector2(R.randf(), R.randf()); q = o + r.position + r.size * Vector2(R.randf(), R.randf())
				else: p = Vector2(R.randf_range(192, 214), R.randf_range(-34, -7)); q = p + Vector2.from_angle(R.randf() * TAU) * R.randf_range(2, 6)
				if p.distance_to(q) < 1.8 or m.anda_para(p, Vector2.ZERO, .24).distance_to(p) > .02 or m.anda_para(q, Vector2.ZERO, .24).distance_to(q) > .02: continue
				if not m.livre(Vector3(p.x, 1.4, p.y), Vector3(q.x, 1.3, q.y)): continue
				m.h.p = p; m.atual = -1; m.camera(0.0); if not m.no_quadro(q): continue
				# a parte pedida tem que estar à vista, sem mesa nem parede na frente
				var alto := Vector3(q.x, Casa.altura(q) + [1.6, 1.2, .5][quer], q.y); var c := m.cam.global_position; if m.bate(c, (alto - c).normalized(), 40.0) < c.distance_to(alto) - .3 or not m.livre(Vector3(p.x, 1.4, p.y), alto): continue
				ok = true; break
			if not ok: continue
			m.h.p = p; m.h.v = Vector2.ZERO; m.h.giro = atan2(q.x - p.x, q.y - p.y) + R.randf_range(-.9, .9); m.h.vida = 4; m.h.dor = 0.0; m.h.tiros = 12; m.h.rec = 0.0; m.h.mirar = false; m.h.empurra = Vector2.ZERO; m.h.espera = 0.0; m.h.pede = false; m.atual = -1; m.nasce(q); var z: Dictionary = m.zumbis[-1]; for k in 12: await physics_frame
			m.troca_mira(); var viu := []; var e := InputEventScreenTouch.new(); e.index = 3; e.pressed = true; e.position = Vector2(root.size) * Vector2(.55, .4); P._input(e); var atirou := false; var dentro_ := 0; var segue := Vector2.ZERO; var foi_erro := Vector2.ZERO
			for k in 240:
				m.h.vida = 4; await physics_frame; relogio += 17; P.relogio_teste = relogio
				var alvo_: Vector3 = m.trecho(z, Mundo.PARTES[0])[0].lerp(m.trecho(z, Mundo.PARTES[0])[1], .5) if quer == 0 else m.osso(z, Gente.PEITO).lerp(m.osso(z, Gente.PELVE), .3) if quer == 1 else m.osso(z, Gente.CANELA_D)
				var raio: float = [.11, .16, .085][quer] / maxf(.1, m.cam.global_position.distance_to(alvo_)) / (2 * tan(deg_to_rad(m.cam.fov) / 2)) * (m.tela.x if m.cam.keep_aspect == Camera3D.KEEP_WIDTH else m.tela.y)
				viu.append([m.cam.unproject_position(alvo_) - m.alvo, raio, m.cam.unproject_position(alvo_)]); if viu.size() < 8: continue
				var vi: Array = viu[-7]; var falta: Vector2 = vi[0] * float(P.fator) / css      # em pontos do celular, com 0,1 s de atraso
				# a gente acompanha o passo do zumbi com o dedo, vendo para onde ele vai
				segue = segue.lerp((viu[-7][2] - viu[-8][2]) * float(P.fator) / css, .12); foi_erro = viu[-1][0]
				# só aperta quando vê a cruz parada na parte por um décimo de segundo
				var em_cima: bool = (vi[0] as Vector2).length() < vi[1] * .8; dentro_ = dentro_ + 1 if em_cima else 0
				if dentro_ >= 6 and k > 14:
					var c: int = m.h.tiros; var antes: Dictionary = {"p": m.h.parte, "q": m.h.quem}; m.atira()
					for espera in 6: if m.h.tiros == c: await physics_frame; antes = {"p": m.h.parte, "q": m.h.quem}
					if m.h.tiros < c:
						atirou = true; var foi: bool = z.vida < 4 and grupo(z.membro) == quer; soma[quer][0] += 1; sala[quer][0] += 1; soma[quer][2] += k / 60.0
						if not foi and OS.has_environment("DETALHE"): print("  D ", ["cabeça", "corpo", "joelho"][quer], " foi ", [z.vida, z.get("membro", -1), m.h.quem != null, m.h.barrado, m.h.desvio, grupo(m.h.parte)], " cruz antes ", grupo(antes.p) if antes.q else -1, " k ", k, " dist ", snappedf(m.h.p.distance_to(z.p), .1), " raio ", snappedf(raio, .1), " erro ", foi_erro.snappedf(.1), " alvo3 ", (m.h.alvo3 as Vector3).snappedf(.01), " z ", alvo_.snappedf(.01))
						if foi: soma[quer][1] += 1; sala[quer][1] += 1
						break
				elif falta.length() > .5 or segue.length() > .2:
					var v := segue + (Vector2.ZERO if em_cima else (falta * 5.0).limit_length(900) / 60.0); v = (v * R.randf_range(.75, 1.25)).rotated(R.randf_range(-.2, .2)); var passo := Vector2(roundf(v.x * 2) / 2, roundf(v.y * 2) / 2)
					if passo != Vector2.ZERO: var d := InputEventScreenDrag.new(); d.index = 3; d.relative = passo * css; d.position = e.position; P._input(d)
			if not atirou:
				soma[quer][3] += 1; if OS.has_environment("DETALHE"): print("  N ", ["cabeça", "corpo", "joelho"][quer], " dist ", snappedf(m.h.p.distance_to(z.p), .1), " erro ", viu[-1][0], " raio ", viu[-1][1], " cruz ", m.cruz, " alvo na tela ", viu[-1][2], " de ", m.tela, " vida ", z.vida, " bote ", z.bote, " pede ", m.h.pede, " prep ", m.quadro.preparo, " giro ", angle_difference(m.h.giro, m.quadro.azimute), " rec ", m.h.rec)
			var f := InputEventScreenTouch.new(); f.index = 3; f.position = e.position; P._input(f); if m.h.mirar: m.troca_mira()
		print("%s: cabeça %d de %d, corpo %d de %d, joelho %d de %d" % ["fazenda" if i < 0 else str(Dentro.SALAS[i].n), sala[0][1], sala[0][0], sala[1][1], sala[1][0], sala[2][1], sala[2][0]])
	for q in 3:
		var s: Array = soma[q]; var nome: String = ["cabeça", "corpo", "joelho"][q]; var linha := "%s: pegou onde quis %d de %d, %.1f s até o tiro, sem conseguir atirar %d" % [nome, s[1], s[0], s[2] / maxi(1, s[0]), s[3]]
		if s[0] >= 25 and s[1] >= s[0] * .88 and s[3] <= 5: print("PASS ", linha)
		else: falhas += 1; push_error(linha)
	print("falhas ", falhas); quit(1 if falhas else 0)
