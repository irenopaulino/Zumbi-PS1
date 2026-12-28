extends SceneTree
var falhas := 0
func verificar(ok: bool, nome: String) -> void:
	if not ok:
		falhas += 1
		push_error(nome)
	else: print("PASS ",nome)
func _initialize() -> void:
	call_deferred("testar")
func testar() -> void:
	var cena = load("res://Principal.tscn").instantiate()
	root.add_child(cena)
	await process_frame
	var m: Mundo = cena.mundo
	m.set_physics_process(false)
	var q = m.quadro
	var dt := 1.0/60
	verificar(not q.transicao(1,PI,Vector2.RIGHT),"rejeita inversão")
	m.h.p = Vector2(3.1,.2)
	m.direcao = Vector2.UP
	var seguro := true
	for i in 60:
		var a: float = q.yaw
		seguro = seguro and q.movimento(m.direcao,dt).distance_to(Vector2.UP)<.001
		m.camera(dt)
		seguro = seguro and absf(q.yaw-a)<.02
		if i==10: verificar(q.restante>0,"graça ativa")
	verificar(seguro and q.setor==1 and q.restante==0,"mantém rumo após 300 ms e limita giro")
	verificar(q.movimento(Vector2.ZERO,dt)==Vector2.ZERO,"soltar interrompe")
	verificar(q.movimento(Vector2.UP,dt).distance_to(Vector2.UP.rotated(-q.yaw))<.001,"novo eixo")
	for i in 30:
		m.h.p.y = .7 if i%2 else 1.0
		m.camera(dt)
	verificar(q.setor==1,"sem oscilação no vão")
	m.h.mirar = true
	m.alvo = m.cam.unproject_position(Vector3(3.2,0,-.4))
	m.mirado()
	var ponto: Vector3 = m.ancora
	m.h.p.y = 1.5
	for i in 30:
		m.camera(dt)
		m.mirado()
		if i==17: verificar(is_equal_approx(q.abertura,39.5),"zoom em 300 ms")
	verificar(q.setor==0 and ponto.distance_to(m.ancora)<.001 and m.cam.unproject_position(ponto).distance_to(m.alvo)<.1,"reprojeta mira na transição")
	m.h.mirar = false
	for i in 18: m.camera(dt)
	verificar(is_equal_approx(q.abertura,46.0),"retorno em 300 ms")
	m.h.empurra = Vector2(0,-2)
	for i in 20: m.camera(dt)
	verificar(q.centro.y<m.h.p.y and q.abertura>46,"recuo")
	m.h.empurra = Vector2.ZERO
	q.escolta = Node3D.new()
	m.add_child(q.escolta)
	q.escolta.position = Vector3(5.1,0,1.5)
	for i in 60: m.camera(dt)
	verificar(q.centro.x>m.h.p.x and q.estado==q.Estado.RECUO_ESCOLTA,"escolta simulada")
	cena.queue_free()
	await process_frame
	quit(falhas)
