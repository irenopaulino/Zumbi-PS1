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
	for i in 900:
		var d := ate - p
		if d.length() < .06: break
		p = m.anda_corpo(p, d.limit_length(.05), Mundo.RAIO_HOMEM)
	return p
func executa() -> void:
	var cena = load("res://Principal.tscn").instantiate()
	root.add_child(cena)
	await process_frame
	var mapa: Mundo = cena.mundo; mapa.no_pronto = false; mapa.monta_antigo(); mapa.nascidos = 0; cena.tamanho(); mapa.nova()      # estes testes são do mapa antigo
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
	# do fim da estrada até o fim da trilha, passando pelo portão
	for o in m.zumbis: o.p = Vector2(-9, 6)
	var q := anda(m, Vector2(14.0, 3.8), Vector2(20.0, 3.8))
	verifica(q.x < 16.9, "portão fechado barra a passagem")
	for i in 120:
		m.h.p = q
		m.fazenda_vive(1.0 / 60.0)
	q = anda(m, q, Vector2(20.0, 3.8))
	verifica(q.x > 19.5, "portão abre e dá passagem")
	for ponto in [Vector2(36.5, 3.6), Vector2(36.0, -7.0), Vector2(40.7, -10.0), Vector2(40.7, -19.0)]:
		q = anda(m, q, ponto)
		verifica(q.distance_to(ponto) < .2, "caminho livre até %s" % ponto)
	# o laço da fazenda: cadeado, facão, mato, descanso e volta depois de morrer
	for o in m.zumbis: o.p = Vector2(-9, 6)
	verifica(anda(m, q, Vector2(40.7, -25.0)).y > -21.5, "o mato fecha a trilha")
	for i in 3:
		m.h.p = anda(m, Vector2(Laco.RODAS[i].x, -17.0), Laco.RODAS[i])
		verifica(m.h.p.distance_to(Laco.RODAS[i]) < .4, "chega na roda %d" % i)
		for k in Laco.SENHA[i] - 1: m.pegar_item()
		if m.laco.rodas[i] != Laco.SENHA[i]: push_error("roda errada")
	verifica(m.laco.aberta, "a senha abre o cadeado")
	m.atual = -1; m.camera(0.0); m.laco.vive()                     # nascem no quadro seguinte, fora da vista
	verifica(m.zumbis.filter(func(z): return z.has("id") and z.id >= 4).size() == 3, "o barulho chama mortos")
	m.h.p = anda(m, m.h.p, Vector2(Laco.CAIXA.x, -19.4))
	verifica(m.pegar_item() and m.laco.facao, "pega o facão")
	for o in m.zumbis: o.p = Vector2(-9, 6)
	m.h.p = Laco.PORTA; m.h.vida = 1
	verifica(m.pegar_item() and m.h.vida == 4 and not m.laco.salvo.is_empty(), "descansa na casa e salva")
	verifica(m.dentro.vez.get("para", -9) == Dentro.SALA, "a porta da fazenda leva para dentro da casa"); m.dentro.vez = {}
	m.h.p = Vector2(40.7, -20.6)
	verifica(m.pegar_item() and m.laco.cortado, "o facão corta o mato")
	m.nova()
	verifica(m.laco.facao and not m.laco.cortado and m.h.p.distance_to(Laco.PORTA) < .6 and m.h.chave, "morrer volta ao último descanso")
	for o in m.zumbis: o.p = Vector2(-9, 6)
	m.h.p = Vector2(40.7, -20.6); m.pegar_item()
	m.laco.salvo = {}
	for i in range(1, 25):
		q = anda(m, q, Vector2(36.0 + m.faz.trilha_x(-19.0 - i), -19.0 - i))
	verifica(q.y < -42.0, "trilha leva até o fim da mata")
	q = anda(m, q, Vector2(36.0 + m.faz.ponte_x(), -48.0))
	var antes := q
	q = anda(m, q, Vector2(38.0, -51.0))
	verifica(q.y > -49.0 or absf(q.x - antes.x) < .6, "não cai na vala")
	q = anda(m, antes, Vector2(36.0 + m.faz.ponte_x(), -53.5))
	verifica(q.y < -53.0, "atravessa pela tábua")
	q = anda(m, q, Vector2(36.0 + m.faz.ponte_x() - 2.0, -66.0))
	verifica(q.y < -65.0, "segue pelo pomar")
	var rx := 36.0 + m.faz.rio_x()
	q = anda(m, q, Vector2(rx, -78.5))
	var na_ponte := anda(m, q, Vector2(rx, -86.0))
	verifica(na_ponte.y < -85.5, "entra na ponte")
	verifica(absf(anda(m, na_ponte, Vector2(rx + 5.0, -86.0)).x - rx) < 1.0, "não cai no rio")
	q = anda(m, na_ponte, Vector2(rx, -96.0))
	verifica(q.y < -95.5, "atravessa a ponte")
	q = anda(m, q, Vector2(42.75, -104.0))
	q = anda(m, q, Vector2(42.75, -110.0))
	verifica(q.y < -109.5, "entra na casa verde pela porta")
	verifica(anda(m, q, Vector2(42.75, -115.0)).y > -113.0, "parede do fundo da casa verde")
	m.h.reserva = 0; m.h.tiros = 0
	m.h.p = anda(m, q, Vector2(43.3, -111.0))
	verifica(m.pegar_item() and m.h.reserva == Mundo.PENTE, "pega munição")
	m.recarrega()
	verifica(m.h.rec > 0, "recarrega com a munição achada")
	m.h.rec = 0.0
	m.h.vida = 2
	verifica(m.pegar_item() and m.h.vida == 4, "usa o curativo")
	m.h.p = q
	m.fazenda_vive(.016)
	verifica(m.zumbis.any(func(z): return z.has("id")), "mortos esperam no milharal")
	# a cabana na mata e o porão
	for o in m.zumbis: o.p = Vector2(-9, 6)
	q = anda(m, Vector2(42.75, -108.0), Vector2(42.75, -106.0))
	for ponto in [Vector2(34.0, -106.5), Vector2(34.0, -115.0), Vector2(36.0, -119.0), Vector2(36.0, -129.0), Vector2(41.95, -133.0)]:
		q = anda(m, q, ponto)
		verifica(q.distance_to(ponto) < .25, "trilha da cabana %s" % ponto)
	q = anda(m, q, Vector2(41.95, -137.4))
	verifica(Casa.altura(q) == Fazenda.PISO2, "sobe a escada da cabana")
	m.h.p = q
	verifica(m.pegar_item() and m.h.p.x > 80.0, "a porta leva ao porão")
	q = anda(m, m.h.p, Vector2(96.0, -66.0))
	verifica(q.distance_to(Vector2(96.0, -66.0)) < .3, "anda pelo porão")
	verifica(anda(m, q, Vector2(96.0, -75.0)).y >= -70.0, "parede do porão")
	m.h.p = Vector2(90.75, -63.7)
	verifica(m.pegar_item() and m.h.p.x < 80.0, "a escada volta para fora")
	quit(erros)
