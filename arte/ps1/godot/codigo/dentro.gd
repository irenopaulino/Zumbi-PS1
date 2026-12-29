class_name Dentro extends Node3D
## A casa da fazenda por dentro. Cada cômodo fica num lugar só dele (X0 + 30 m por cômodo) e tem as próprias câmeras.
## Medidas em metros: x para a direita, y para cima, z para a câmera; a parede do fundo fica em z = 0.
const X0 := 400.0
const PASSO := 30.0
enum {SALA, CORREDOR, COZINHA, BANHEIRO, PATAMAR, PAIS, MENINA}
## anda = onde ele pisa. cameras = [de onde, para onde, abertura, onde vale]. portas = [onde, cômodo, chega em, giro]. mortos = onde estão os zumbis.
const SALAS := [
	{n = "sala", t = Vector3(7.0, 2.75, 5.8), anda = Rect2(.32, .32, 6.4, 5.1),
		cameras = [[Vector3(7.6, 2.45, 6.7), Vector3(2.75, .85, 1.7), 43.0, Rect2(0, 0, 7.0, 4.0)], [Vector3(5.9, 2.4, .42), Vector3(2.6, .72, 3.9), 50.0, Rect2(0, 4.0, 7.0, 1.8)]],
		portas = [[Vector2(4.725, .32), 1, Vector2(4.6, 1.45), PI], [Vector2(1.55, 5.4), -1, Vector2.ZERO, 0.0]], mortos = []},
	{n = "corredor", t = Vector3(6.6, 2.75, 1.9), anda = Rect2(1.35, .32, 4.95, 1.26),
		cameras = [[Vector3(6.35, 2.3, 1.20), Vector3(1.2, .80, .85), 50.0, Rect2(0, 0, 3.7, 1.9)], [Vector3(.35, 2.4, 1.15), Vector3(5.2, .80, .92), 50.0, Rect2(3.7, 0, 2.9, 1.9)]],
		portas = [[Vector2(4.6, 1.55), 0, Vector2(4.72, .75), 0.0], [Vector2(6.28, .95), 2, Vector2(.75, 3.2), PI / 2], [Vector2(2.9, .34), 3, Vector2(.72, 2.1), PI / 2], [Vector2(1.36, .8), 4, Vector2(1.95, .8), PI / 2]], mortos = [Vector2(2.0, 1.2)]},
	{n = "cozinha", t = Vector3(5.4, 2.75, 4.6), anda = Rect2(.32, .32, 4.8, 3.95),
		cameras = [[Vector3(6.5, 2.45, 5.9), Vector3(2.35, .8, 1.75), 43.0, Rect2(0, 0, 5.4, 4.6)]],
		portas = [[Vector2(.34, 3.2), 1, Vector2(5.85, .95), -PI / 2], [Vector2(4.5, .34), -2, Vector2.ZERO, 0.0]], mortos = [Vector2(3.9, 1.3)]},
	{n = "banheiro", t = Vector3(3.0, 2.75, 3.0), anda = Rect2(.32, .32, 2.36, 2.36),
		cameras = [[Vector3(4.0, 2.45, 4.2), Vector3(1.05, .75, .95), 42.0, Rect2(0, 0, 3.0, 3.0)]],
		portas = [[Vector2(.34, 2.1), 1, Vector2(2.9, .75), 0.0]], mortos = []},
	{n = "patamar", t = Vector3(6.0, 2.6, 1.9), anda = Rect2(1.35, .32, 4.33, 1.26),
		cameras = [[Vector3(5.8, 2.25, 1.20), Vector3(1.0, .80, .85), 50.0, Rect2(0, 0, 3.5, 1.9)], [Vector3(.35, 2.25, 1.15), Vector3(5.0, .80, .92), 50.0, Rect2(3.5, 0, 2.5, 1.9)]],
		portas = [[Vector2(1.36, .8), 1, Vector2(1.95, .8), PI / 2], [Vector2(2.7, .34), 5, Vector2(.75, 3.0), PI / 2], [Vector2(4.6, .34), 6, Vector2(.75, 2.8), PI / 2]], mortos = [Vector2(5.0, 1.0)]},
	{n = "pais", t = Vector3(4.8, 2.6, 4.4), anda = Rect2(.32, .32, 4.2, 3.75),
		cameras = [[Vector3(5.9, 2.35, 5.7), Vector3(2.0, .75, 1.65), 43.0, Rect2(0, 0, 4.8, 4.4)]],
		portas = [[Vector2(.34, 3.0), 4, Vector2(2.7, .75), 0.0]], mortos = [Vector2(3.9, 1.3)]},
	{n = "menina", t = Vector3(4.4, 2.6, 4.0), anda = Rect2(.32, .32, 3.8, 3.4),
		cameras = [[Vector3(5.4, 2.35, 5.2), Vector3(1.8, .75, 1.45), 43.0, Rect2(0, 0, 4.4, 4.0)]],
		portas = [[Vector2(.34, 2.8), 4, Vector2(4.6, .75), 0.0]], mortos = []}]
## O que se pega ou se mexe: [nome, cômodo, onde está, altura, até que distância alcança]
const COISAS := [["bala1", SALA, Vector2(3.95, 4.93), .74, 1.0], ["vida1", SALA, Vector2(3.5, 4.95), .74, .95], ["relogio", SALA, Vector2(6.28, .22), 1.8, .95], ["armario", SALA, Vector2(3.58, .2), 1.2, .95],
	["cartaz", SALA, Vector2(.02, 1.37), 1.7, 1.25], ["desmina", SALA, Vector2(5.62, .02), 1.7, .75],
	["bala2", COZINHA, Vector2(1.55, .32), .93, .95], ["vida2", BANHEIRO, Vector2(.25, 1.35), .84, .85],
	["alicate", PAIS, Vector2(.3, 1.3), .84, .95], ["bala3", PAIS, Vector2(.32, 1.62), .84, .8],
	["desrelogio", MENINA, Vector2(2.0, .02), 1.5, .95], ["desfamilia", MENINA, Vector2(.40, 2.05), 1.45, .8], ["janela", MENINA, Vector2(3.3, .02), 1.4, .85], ["cx12", MENINA, Vector2(1.64, .85), .02, .6]]

static func dentro(p: Vector2) -> bool: return p.x > 350.0
static func qual(p: Vector2) -> int: return clampi(int((p.x - X0 + 5.0) / PASSO), 0, SALAS.size() - 1)
static func origem(i: int) -> Vector2: return Vector2(X0 + i * PASSO, 0)
static func prende(p: Vector2) -> Vector2: var i := qual(p); var r: Rect2 = SALAS[i].anda; var o := origem(i); return p.clamp(o + r.position, o + r.end)
static var _cam := []
static func cameras() -> Array:                                   # todas numa lista so, ja no lugar do mundo
	if _cam.is_empty():
		for i in SALAS.size(): var o := origem(i); for c in SALAS[i].cameras: _cam.append([c[0] + Vector3(o.x, 0, 0), c[1] + Vector3(o.x, 0, 0), c[2], Rect2(o + c[3].position, c[3].size)])
	return _cam

const COMBINA := ["poca", "jorro", "arrasto", "maos", "pezinho", "chama", "sombra"]; const SOMA := ["luzchao", "facho", "halo"]
const TEXTOS := {"cartaz": "Desaparecida, 9 anos. O cartaz está pregado dentro da casa dela.", "desmina": "Um homem alto leva a menina para um buraco no morro.",
	"desrelogio": "Era no relógio que ela se escondia. Os ponteiros estão em vermelho.", "desfamilia": "A casa. Os dois adultos riscados. Ela do lado de fora."}
const FUNDOS := Vector2(40.6, -30.0)                              # a trilha atrás da fazenda
var m: Mundo
var sala := -1; var nos := {}; var dados := {}; var guardados := {}; var fora := {}; var tirados := {}
var vez := {}                                                     # a passagem de porta que está acontecendo
var ver := {}                                                     # papel ou relógio aberto na tela
var hora := 11.0; var minuto := 38.0; var guarda := {}; var viu_corrente := false
signal mudou

static var fundo := Color(.645, .71, .645)
func ceu_escuro(sim: bool) -> void: RenderingServer.set_default_clear_color(Color(.012, .014, .012) if sim else fundo)
func _exit_tree() -> void: ceu_escuro(false)
func ativo() -> bool: return sala >= 0
func tem(n: String) -> bool: return tirados.has(n)
func carrega(i: int) -> void:
	if nos.has(i): return
	var pai := Node3D.new(); add_child(pai); pai.position = Vector3(origem(i).x, 0, 0); var g := {}; var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://arte/dentro/%s.json" % SALAS[i].n))
	for arq: String in d.malhas:
		var malha: ArrayMesh = load("res://arte/dentro/%s.res" % arq); var no := Node3D.new(); pai.add_child(no); g[arq.trim_prefix(SALAS[i].n + "_")] = no
		var o := MeshInstance3D.new(); o.mesh = malha; no.add_child(o)
		for s in malha.get_surface_count(): o.set_surface_override_material(s, tinta(malha.surface_get_name(s)))
	nos[i] = {pai = pai, grupos = g}; dados[i] = d
static var tintas := {}
static func tinta(t: String) -> ShaderMaterial:
	if tintas.has(t) and is_instance_valid(tintas[t]):
		if not tintas[t] in Mundo.lista: Mundo.lista.append(tintas[t]); tintas[t].set_shader_parameter("grade", Mundo.tela)
		return tintas[t]
	var n := "dentro_alfa" if t in COMBINA else "dentro_soma" if t in SOMA else "dentro"; var mt := ShaderMaterial.new(); mt.shader = load("res://codigo/%s.gdshader" % n)
	mt.set_shader_parameter("tex", load("res://arte/dentro/%s.png" % t)); mt.set_shader_parameter("grade", Mundo.tela); mt.render_priority = 3 if t == "sombra" else 2 if t in SOMA else 1 if t in COMBINA else 0
	Mundo.lista.append(mt); tintas[t] = mt; return mt
func mostra_paredes(cam: Vector3) -> void:                        # a parede que fica entre a câmera e o cômodo some
	if sala < 0: return
	var t: Vector3 = SALAS[sala].t; var c := cam - Vector3(origem(sala).x, 0, 0); var g: Dictionary = nos[sala].grupos
	for l in ["E", "S"]: if g.has(l): g[l].visible = not (c.x > t.x if l == "E" else c.z > t.z)
	for k: String in g: if k.begins_with("i_"): g[k].visible = not tem(k.trim_prefix("i_"))

# ---------- entrar, trocar de cômodo e sair
func viaja(para: int, chega := Vector2.ZERO, giro := 0.0) -> void:
	if not vez.is_empty(): return
	vez = {t = 0.0, para = para, chega = chega, giro = giro, foi = false}; m.h.mirar = false; m.h.pede = false; m.h.v = Vector2.ZERO; m.toca("tira", -6)
func passo(dt: float) -> bool:                                    # verdadeiro = o jogo espera (porta abrindo ou papel na tela)
	if not vez.is_empty():
		vez.t += dt
		if vez.t >= .32 and not vez.foi: vez.foi = true; muda(vez.para, vez.chega, vez.giro); m.toca("passo0", 2)
		if vez.t >= .70: vez = {}
		return true
	return not ver.is_empty()
func escuro() -> float: return 0.0 if vez.is_empty() else smoothstep(0, .28, vez.t) * (1.0 - smoothstep(.40, .70, vez.t))
func muda(para: int, chega := Vector2.ZERO, giro := 0.0) -> void:
	if para < 0: sai(para); return
	if sala < 0:
		fora = {barreira = m.barreira, caixas = m.caixas, redondos = m.redondos, zumbis = m.zumbis, p = m.h.p, pronto = m.no_pronto}; anota()
		for z in m.zumbis: z.g.visible = false; z.sombra.visible = false
		if m.no_pronto: m.pronto.mostra(-1)
	else: recolhe_mortos(); nos[sala].pai.visible = false
	sala = para; ceu_escuro(true); carrega(sala); nos[sala].pai.visible = true; var o := origem(sala); m.redondos = []; m.caixas = []; m.barreira = []
	for c in dados[sala].caixas:
		m.caixas.append(AABB(Vector3(c[0] + o.x, c[1], c[2]), Vector3(c[3], c[4], c[5])))
		if c[1] < 1.0 and c[1] + c[4] > .2: m.barreira.append(Rect2(c[0] + o.x, c[2], c[3], c[5]))
	m.caixas.append_array(paredes(sala))
	m.marcas.prepara()
	m.h.p = o + chega; m.h.giro = giro; m.h.v = Vector2.ZERO; m.h.empurra = Vector2.ZERO; m.h.mirar = false; m.atual = -1; m.zumbis = []
	if guardados.has(sala):
		for z in guardados[sala]:
			z.g.visible = true; z.sombra.visible = true
			if z.vida > 0: z.pausa = 1.0                             # quem ficou vivo colado na porta da um passo para tras
			if z.vida > 0 and z.p.distance_to(m.h.p) < 1.6: z.p = m.anda_para(m.h.p, (o + SALAS[sala].anda.get_center() - m.h.p).normalized() * 1.7, .24)
		m.zumbis = guardados[sala]; guardados.erase(sala)
	else: for p in SALAS[sala].mortos: m.nasce(o + p); var z: Dictionary = m.zumbis.back(); z.giro = atan2(m.h.p.x - z.p.x, m.h.p.y - z.p.y); z.pausa = 1.0
	mudou.emit(); m.camera(0.0); veste(m.homem); for z in m.zumbis: veste(z.g)
	luz_na_gente()
func paredes(i: int) -> Array:                                    # as quatro paredes seguram bala
	var t: Vector3 = SALAS[i].t; var x := origem(i).x; const F := 4.0; return [AABB(Vector3(x - F, 0, -F - .02), Vector3(t.x + F * 2, t.y, F)), AABB(Vector3(x - F - .02, 0, -F), Vector3(F, t.y, t.z + F * 2)), AABB(Vector3(x + t.x + .02, 0, -F), Vector3(F, t.y, t.z + F * 2)), AABB(Vector3(x - F, 0, t.z + .02), Vector3(t.x + F * 2, t.y, F))]   # grossas: a câmera fica dentro delas, e a mira sai limpa
func recolhe_mortos() -> void:
	for z in m.zumbis: z.g.visible = false; z.sombra.visible = false
	guardados[sala] = m.zumbis; m.zumbis = []
func sai(por: int) -> void:
	recolhe_mortos(); nos[sala].pai.visible = false; sala = -1; devolve()
	m.h.p = fora.p if por != -2 else Pronto.FUNDOS if m.no_pronto else FUNDOS; m.h.giro = (PI / 2 if m.no_pronto else PI) if por == -2 else 0.0; m.h.v = Vector2.ZERO; m.h.empurra = Vector2.ZERO; m.atual = -1
	for z in m.zumbis: z.g.visible = true; z.sombra.visible = true
	despe(m.homem); mudou.emit(); m.camera(0.0)
func devolve() -> void: ceu_escuro(false); m.barreira = fora.barreira; m.caixas = fora.caixas; m.redondos = fora.redondos; m.zumbis = fora.zumbis; m.marcas.prepara()
# Morreu lá dentro: volta para a porta da sala com o que já tinha achado; os zumbis daquele cômodo voltam.
func anota() -> void: guarda = {tiros = m.h.tiros, reserva = m.h.reserva, arma = m.h.get("arma", 0), outra = m.h.get("outra", []).duplicate(), chave = m.h.get("chave", false)}
func antes_de_renascer() -> bool:
	vez = {}; ver = {}
	if sala < 0: return false
	for z in m.zumbis: z.g.queue_free(); z.sombra.queue_free()
	m.zumbis = []; nos[sala].pai.visible = false; sala = -1; devolve(); return true
func renasce() -> void:
	m.h.tiros = maxi(guarda.tiros, 1); m.h.reserva = maxi(guarda.reserva, Mundo.PENTE); m.h.arma = guarda.arma; m.h.outra = guarda.outra.duplicate(); m.h.chave = guarda.chave
	if tem("doze") and m.h.outra.is_empty(): m.h.outra = [5, 0]
	m.homem.segura(m.h.arma); var p: Vector2 = fora.p; muda(SALA, Vector2(1.55, 4.9), PI); fora.p = p
func recomeca() -> void:                                           # jogo novo: a casa volta ao que era
	antes_de_renascer(); for i in guardados: for z in guardados[i]: z.g.queue_free(); z.sombra.queue_free()
	guardados = {}; tirados = {}; hora = 11.0; minuto = 38.0; viu_corrente = false; guarda = {}

# ---------- pele e luz de quem anda lá dentro
static func pinturas(g: Gente) -> Array:
	var L := []
	for o in g.esq.find_children("*", "MeshInstance3D", true, false):
		if o.material_override is ShaderMaterial: L.append(o.material_override)
		elif o.mesh: for s in o.mesh.get_surface_count(): var mt = o.get_surface_override_material(s); if mt is ShaderMaterial: L.append(mt)
	return L
func veste(g: Gente) -> void:
	for mt: ShaderMaterial in pinturas(g):
		if mt.has_meta("fora"): continue
		var t: Texture2D = mt.get_shader_parameter("tex"); mt.set_meta("fora", [mt.shader, t, mt.get_shader_parameter("alcance"), mt.get_shader_parameter("neblina")]); mt.shader = load("res://codigo/%s_dentro.gdshader" % ("zumbi" if "corpo_local" in mt.shader.code else "gente"))
		for n in ["homem", "zumbi"]: if t.resource_path.ends_with("arte/%s.png" % n): mt.set_shader_parameter("tex", load("res://arte/dentro/pele_%s.png" % n))
		mt.set_shader_parameter("alcance", Vector2(40, 90)); mt.set_shader_parameter("neblina", Color(.10, .12, .105))
func despe(g: Gente) -> void:
	for mt: ShaderMaterial in pinturas(g):
		if not mt.has_meta("fora"): continue
		var a: Array = mt.get_meta("fora"); mt.shader = a[0]; mt.set_shader_parameter("tex", a[1]); mt.set_shader_parameter("alcance", a[2]); mt.set_shader_parameter("neblina", a[3]); mt.remove_meta("fora")
func luz_na_gente() -> void:                                       # as três luzes mais fortes de onde ele está
	var o := origem(sala).x; var quem := [m.homem]; for z in m.zumbis: quem.append(z.g)
	for g: Gente in quem:
		var p := g.position + Vector3(-o, 1.15, 0); var L := []
		for l in dados[sala].luzes:
			var d := Vector3(l[0], l[1], l[2]) - p; var q: Vector3 = Vector3(l[3], l[4], l[5]) / (1 + d.length_squared() * l[6]); var junta := false
			for k in L: if k[0].dot(d.normalized()) > .93: k[1] += q; junta = true; break
			if not junta: L.append([d.normalized(), q])
		L.sort_custom(func(a, b): return a[1].length_squared() > b[1].length_squared()); while L.size() < 3: L.append([Vector3.UP, Vector3.ZERO])
		for mt: ShaderMaterial in pinturas(g): mt.set_shader_parameter("s_dir", [L[0][0], L[1][0], L[2][0]]); mt.set_shader_parameter("s_cor", [L[0][1] * .95, L[1][1] * .95, L[2][1] * .95]); mt.set_shader_parameter("s_amb", Vector3(.27, .30, .27))

# ---------- o que há para fazer onde ele está
func perto() -> Array:
	if sala < 0 or not vez.is_empty() or not ver.is_empty(): return []
	var p: Vector2 = m.h.p - origem(sala); var melhor := []; var nota := 1.0
	for q in COISAS:
		if q[1] != sala or tem(q[0]) or (q[0] == "armario" and tem("doze")) or (q[0] == "relogio" and tem("chave12")): continue
		var d := p.distance_to(q[2]) / (q[4] as float); if d < nota: nota = d; melhor = ["coisa", q[0]]
	for i in SALAS[sala].portas.size(): var d: float = p.distance_to(SALAS[sala].portas[i][0]) / .85; if d < nota: nota = d; melhor = ["porta", i]
	return melhor
func usa() -> bool:
	var q := perto(); if q.is_empty(): return false
	if q[0] == "porta":
		var a: Array = SALAS[sala].portas[q[1]]
		if a[1] == -2 and not tem("corrente"):
			if tem("alicate"): tira("corrente"); m.toca("tira", 4); m.toca("capsula", 2); m.laco.avisa("Corrente cortada")
			else: viu_corrente = true; m.toca("seco"); m.laco.avisa("Corrente grossa. Falta algo para cortar")
		else: viaja(a[1], a[2], a[3])
		return true
	var n: String = q[1]
	match n:
		"vida1", "vida2":
			if m.h.vida >= 4: m.laco.avisa("Vida cheia")
			else: tira(n); m.h.vida = mini(4, m.h.vida + 2); m.toca("poe"); m.laco.avisa("Curativo usado")
		"bala1", "bala2", "bala3": tira(n); m.ganha(0, 24 if n == "bala1" else 12); m.toca("poe"); m.laco.avisa("Balas 9 mm +%d" % (24 if n == "bala1" else 12))
		"cx12": tira(n); m.ganha(1, 5); m.toca("poe"); m.laco.avisa("Cartuchos +5")
		"alicate": tira(n); m.toca("tira"); m.laco.avisa("Corta-corrente")
		"armario":
			if tem("chave12"): tira("doze"); m.h.outra = [5, 5]; m.troca_arma(); m.laco.avisa("Espingarda calibre 12")
			else: m.toca("seco"); m.laco.avisa("Armário trancado. Falta a chave")
		"relogio": ver = {tipo = "relogio"}
		"janela": m.laco.avisa("Lençóis amarrados. Ela desceu por aqui, viva")
		_: ver = {tipo = "papel", tex = {"cartaz": "cartaz", "desmina": "des0", "desrelogio": "des1", "desfamilia": "des2"}[n], texto = TEXTOS[n]}
	return true
func tira(n: String) -> void: tirados[n] = true; mostra_paredes(m.cam.position)
func fecha() -> void: ver = {}
# relógio: o dedo leva o ponteiro mais perto; ao soltar, confere
func ponteiro(angulo: float, qual_: int) -> void:                 # angulo em volta do mostrador, 0 = doze horas
	var u := fposmod(angulo / TAU, 1.0)
	if qual_ == 0: hora = fposmod(roundf(u * 12.0), 12.0)
	else: minuto = fposmod(roundf(u * 12.0) * 5.0, 60.0)
func confere() -> bool:
	if hora != 4.0 or minuto != 10.0: return false
	ver = {}; tirados["chave12"] = true; m.toca("tira", 3); m.laco.avisa("O relógio abriu. Chave do armário"); return true
func objetivo() -> String:
	if tem("corrente"): return "Saia pela porta dos fundos"
	if tem("alicate"): return "Corte a corrente da porta da cozinha"
	if viu_corrente: return "Ache algo para cortar a corrente"
	return "Procure pistas da menina"
