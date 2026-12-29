extends SceneTree
# A casa: subir pela escada, não atravessar parede nem beirada, pegar a chave no degrau.
var erros := 0
func verifica(ok: bool, nome: String) -> void:
	if ok: print("PASS: ", nome)
	else:
		erros += 1
		push_error(nome)
func _initialize() -> void:
	call_deferred("executa")
func anda(m: Mundo, p: Vector2, ate: Vector2) -> Vector2:
	for i in 400:
		var d := ate - p
		if d.length() < .06: break
		p = m.anda_corpo(p, d.limit_length(.05), Mundo.RAIO_HOMEM)
	return p
func executa() -> void:
	var cena = load("res://Principal.tscn").instantiate()
	root.add_child(cena)
	await process_frame
	var m: Mundo = cena.mundo
	m.set_physics_process(false)
	m.mudo = true
	for z in m.zumbis: z.p = Vector2(9, 6)
	var p := anda(m, Vector2(-1.85, 3.2), Vector2(-1.85, .9))
	verifica(p.distance_to(Vector2(-1.85, .9)) < .1 and Casa.altura(p) == Casa.PISO, "sobe na varanda pela escada")
	p = anda(m, p, Vector2(-6.5, .9))
	verifica(p.x < -6.4 and Casa.altura(p) == Casa.PISO, "anda até a ponta esquerda da varanda")
	p = anda(m, p, Vector2(1.9, .9))
	verifica(p.x > 1.8 and Casa.altura(p) == Casa.PISO, "anda até a ponta direita da varanda")
	p = anda(m, Vector2(.5, .9), Vector2(.5, 3.0))
	verifica(p.y < 1.36, "não desce pela beirada")
	p = anda(m, Vector2(.5, 3.0), Vector2(.5, .9))
	verifica(p.y > 1.4 and Casa.altura(p) == 0.0, "não sobe pela beirada")
	p = anda(m, Vector2(.5, .9), Vector2(.5, -2.0))
	verifica(p.y > .1, "parede da frente é sólida")
	p = anda(m, Vector2(-3, -4.4), Vector2(-3, -1.0))
	verifica(p.y < -3.3, "parede dos fundos é sólida")
	p = anda(m, Vector2(-9.5, -1.5), Vector2(-5, -1.5))
	verifica(p.x < -7.0, "parede lateral é sólida")
	m.h.p = anda(m, Vector2(-1.85, 3.2), Vector2(-1.85, 2.2))
	verifica(m.item_perto() and m.pegar_item(), "pega a chave no degrau")
	# o zumbi contorna pela escada atrás de quem está na varanda
	m.h.p = Vector2(.9, .7)
	var z: Vector2 = Vector2(1.2, 3.5)
	for i in 500:
		if z.distance_to(m.h.p) < .9: break
		z = m.anda_corpo(z, m.rumo(z, m.h.p - z).limit_length(.03), Mundo.RAIO_ZUMBI)
	verifica(z.distance_to(m.h.p) < 1.0 and Casa.altura(z) == Casa.PISO, "zumbi sobe pela escada")
	quit(erros)
