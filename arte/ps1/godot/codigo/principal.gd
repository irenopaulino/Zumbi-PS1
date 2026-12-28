extends Control
## Tela, controles e painel da cena PS1.
@onready var mundo: Mundo = $Tela/Janela/Mundo
var ponto := 3; var ui := 1.0; var alav := -1; var alav_v := Vector2.ZERO; var fundo_alav := false; var dedo := -1; var fim := -1; var recado := 0.0; var fonte: FontFile = load("res://arte/mortos.ttf")
func _ready() -> void:
	fonte.antialiasing = TextServer.FONT_ANTIALIASING_NONE; fonte.hinting = TextServer.HINTING_NONE; fonte.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	mundo.toque = DisplayServer.is_touchscreen_available() and OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"); mundo.morreu.connect(func(n): fim = n); get_viewport().size_changed.connect(tamanho); tamanho(); $Painel.draw.connect(desenha)
func tamanho() -> void: ponto = maxi(1, roundi(minf(size.y, size.x * .75) / 240)); $Tela.stretch_shrink = ponto; ui = maxf(1, minf(size.x, size.y) / 400.0 if mundo.toque else size.y / 720.0); mundo.tamanho((size / ponto).ceil())
func gi() -> float: return maxf(.8, minf(size.x / 440, size.y / 330))
var botoes_pressionados := {}
func area(n: String) -> Rect2:
	var u := clampf(minf(size.x,size.y)/7.2,44.0,82.0) if mundo.toque else 54*ui
	var m := 14 * ui
	var b := size-Vector2(m+u*.70,m+u*.70)
	var mapa := {"atira":Vector3(0,0,1.40),"mirar":Vector3(-1.34,0,1.05),"soca":Vector3(0,-1.36,1.13),"chuta":Vector3(-1.27,-1.24,1.13),"recarrega":Vector3(-2.31,-.61,.84)}
	if mapa.has(n):
		var f: Vector3 = mapa[n]
		var d := Vector2.ONE*u*f.z
		return Rect2(b+Vector2(f.x,f.y)*u-d/2,d)
	match n:
		"alavanca": return Rect2(m, size.y - m - u * 2.1, u * 2.1, u * 2.1)
		"cheia": return Rect2(size.x - 44 * ui, 4 * ui, 40 * ui, 40 * ui)
		"som": return Rect2(size.x - 88 * ui, 4 * ui, 40 * ui, 40 * ui)
		"abre_cheia": return Rect2(size / 2 + Vector2(-130, 34) * gi(), Vector2(260, 54) * gi())
		"abre_assim": return Rect2(size / 2 + Vector2(-130, 98) * gi(), Vector2(260, 44) * gi())
	return Rect2()
func inicio() -> void: mundo.comecou = true
func tela_cheia() -> void:
	if OS.has_feature("web"): var J = JavaScriptBridge.get_interface("window"); if J and not J.telaCheia(): recado = 5.0
	else: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_F: tela_cheia(); return
		if not mundo.comecou: inicio(); return
		if fim >= 0: fim = -1; mundo.nova(); return
		match e.physical_keycode:
			KEY_SPACE: mundo.atira()
			KEY_R: mundo.recarrega()
			KEY_E: mundo.soca()
			KEY_C: mundo.chuta()
			KEY_Q: mundo.troca_mira()
			KEY_M: mundo.mudo = not mundo.mudo
	elif e is InputEventMouseMotion:
		if not mundo.toque: mundo.alvo = e.position / ponto
	elif e is InputEventMouseButton and e.pressed and not (mundo.toque and e.device == -1):
		if e.button_index == MOUSE_BUTTON_RIGHT and mundo.comecou and fim < 0: mundo.troca_mira()
		elif e.button_index == MOUSE_BUTTON_LEFT: mundo.toque = false; clique(e.position, -1)
	elif e is InputEventScreenTouch:
		if e.pressed:
			if not mundo.toque: mundo.toque = true; tamanho()
			clique(e.position, e.index)
		else:
			if e.index == alav: alav = -1; alav_v = Vector2.ZERO; fundo_alav = false
			if e.index == dedo: dedo = -1
			botoes_pressionados.erase(e.index)
	elif e is InputEventScreenDrag:
		if e.index == alav: puxa(e.position)
		elif e.index == dedo: mundo.alvo = (mundo.alvo + e.relative / ponto * 1.25).clamp(Vector2.ONE * 3, size / ponto - Vector2.ONE * 3)
func clique(p: Vector2, i: int) -> void:
	if area("cheia").has_point(p): tela_cheia(); return
	if area("som").has_point(p): mundo.mudo = not mundo.mudo; return
	if not mundo.comecou:
		if area("abre_cheia").has_point(p): tela_cheia(); inicio()
		elif area("abre_assim").has_point(p): inicio()
		return
	if fim >= 0: fim = -1; mundo.nova(); return
	if i < 0: mundo.alvo = p / ponto; mundo.atira(); return
	if dentro_botao("alavanca",p): alav = i; puxa(p); return
	for n in ["soca","chuta","mirar","atira","recarrega"]:
		if not dentro_botao(n,p): continue
		if n == "atira" and not mundo.h.mirar: return
		botoes_pressionados[i]=n
		match n:
			"soca": mundo.soca()
			"chuta": mundo.chuta()
			"mirar": mundo.troca_mira()
			"atira": mundo.atira()
			"recarrega": mundo.recarrega()
		return
	if mundo.h.mirar: dedo = i
func dentro_botao(n:String,p:Vector2)->bool:
	var r := area(n)
	return p.distance_to(r.get_center()) <= r.size.x*.5
func puxa(p: Vector2) -> void: var q := area("alavanca"); var v := (p - q.get_center()) / (q.size.x * .34); alav_v = v.limit_length(1); fundo_alav = v.length() > (1.05 if fundo_alav else 1.3)
var teste := false
func _process(dt: float) -> void:
	var T := func(a, b) -> float: return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0
	var quieto: bool = mundo.mudo or not mundo.comecou; var V: AudioStreamPlayer = mundo.get_node("Vento"); if V.stream_paused != quieto: V.stream_paused = quieto
	if not teste: mundo.direcao = (alav_v if alav >= 0 else Vector2(T.call(KEY_D, KEY_RIGHT) - T.call(KEY_A, KEY_LEFT), T.call(KEY_S, KEY_DOWN) - T.call(KEY_W, KEY_UP))) if mundo.comecou else Vector2.ZERO; mundo.correr = fundo_alav or Input.is_physical_key_pressed(KEY_SHIFT)
	var seta := Input.MOUSE_MODE_HIDDEN if mundo.comecou and mundo.h.mirar and fim < 0 else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode != seta: Input.mouse_mode = seta
	recado -= dt; $Painel.queue_redraw()
func escreve(t: String, y: float, tam: int, cor: String) -> void: var s := 16 * maxi(1, floori(tam * gi() / 16.0)); var w := fonte.get_string_size(t, 0, -1, s).x; $Painel.draw_string(fonte, (size / 2 + Vector2(-w / 2, y * gi() + s * .32)).round(), t, 0, -1, s, Color(cor))
func texto(t: String, c: Vector2, cor := "d3dcc0") -> void: var s := 16 * maxi(1, roundi(17 * ui / 16.0)); var w := fonte.get_string_size(t, 0, -1, s).x; $Painel.draw_string(fonte, (c + Vector2(-w / 2, s * .32)).round(), t, 0, -1, s, Color(cor))
func caixa(r: Rect2, cor: String) -> void: $Painel.draw_rect(r, Color("17141f")); $Painel.draw_rect(r.grow(-3 * ui), Color(cor))
func forma_icone(c:Vector2,k:float,pp:Array,cor:Color)->void:
	var v:=PackedVector2Array()
	for p:Vector2 in pp: v.append(c+p*k)
	$Painel.draw_colored_polygon(v,cor)
func traco_icone(c:Vector2,k:float,a:Vector2,b:Vector2,cor:Color,w:=1.8)->void:
	$Painel.draw_line(c+a*k,c+b*k,cor,maxf(1.4,w*k),true)
func botao_acao(n:String,h:Dictionary)->void:
	var p:CanvasItem=$Painel; var q:=area(n); var c:=q.get_center(); var r:=q.size.x*.5
	var ativo:bool=botoes_pressionados.values().has(n) or (n=="mirar" and h.mirar)
	var disp:bool=(n!="atira" or h.mirar) and (n!="recarrega" or h.tiros < Mundo.PENTE) and h.morto<=0
	var base:=Color("5c2628",.88) if ativo else Color("1b1d1e",.66)
	var borda:=Color("d08d76",.94) if ativo else Color("c4bfaa",.70 if disp else .22)
	var cor:=Color("eee5cb",.97 if disp else .30)
	if n=="atira" and h.mirar and not ativo: base=Color("653234",.82)
	p.draw_circle(c,r,Color("101113",.55),true,-1,true)
	p.draw_circle(c,r-3,base,true,-1,true)
	p.draw_arc(c,r-2,0,TAU,48,borda,2.0 if ativo else 1.6,true)
	p.draw_arc(c,r-6,PI*.12,PI*.88,24,Color("ddd4bd",.14 if disp else .05),1,true)
	var k:=r/16.0
	match n:
		"mirar":
			p.draw_arc(c,7.0*k,0,TAU,36,cor,1.6*k,true)
			for d in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
				p.draw_line(c+d*5*k,c+d*10*k,cor,1.6*k,true)
			p.draw_circle(c,1.1*k,cor,true,-1,true)
		"atira":
			forma_icone(c,k,[Vector2(-10,-6),Vector2(10,-6),Vector2(10,-1),Vector2(1,-1),Vector2(-1,3),Vector2(-4,3),Vector2(-6,10),Vector2(-10,10),Vector2(-8,0),Vector2(-10,0)],cor)
			p.draw_arc(c+Vector2(-1,1)*k,3*k,0,PI,12,cor,1.3*k,true)
		"recarrega":
			p.draw_rect(Rect2(c+Vector2(-3,-6)*k,Vector2(6,12)*k),cor,true)
			p.draw_rect(Rect2(c+Vector2(-4,5)*k,Vector2(8,2)*k),cor,true)
			p.draw_arc(c,9.3*k,-PI*.77,PI*.76,32,cor,1.5*k,true)
			forma_icone(c,k,[Vector2(-9,-4),Vector2(-10,2),Vector2(-4,0)],cor)
		"soca":
			forma_icone(c,k,[Vector2(-9,-4),Vector2(-7,-8),Vector2(3,-8),Vector2(8,-5),Vector2(8,1),Vector2(3,5),Vector2(3,9),Vector2(-5,9),Vector2(-6,4),Vector2(-9,1)],cor)
			for x in [-4,0,4]: traco_icone(c,k,Vector2(x,-7),Vector2(x,-3),base,1.0)
			traco_icone(c,k,Vector2(-7,1),Vector2(1,1),base,1.0)
		"chuta":
			# Stylized boot extended diagonally, not a text label.
			forma_icone(c,k,[Vector2(-9,-8),Vector2(-3,-10),Vector2(3,0),Vector2(9,-1),Vector2(11,2),Vector2(9,5),Vector2(0,8),Vector2(-4,6)],cor)
			traco_icone(c,k,Vector2(0,5),Vector2(9,2),base,1.2)
	if n=="recarrega" and h.rec>0:
		p.draw_arc(c,r-5,-PI*.5,-PI*.5+TAU*(1-h.rec/Mundo.RECARGA),32,Color("d3b48a"),2.4,true)
func desenha() -> void:
	var P := $Painel; var k := float(ponto); var h: Dictionary = mundo.h; var z := 2.2 * ui; var c := area("som").get_center()
	P.draw_colored_polygon(PackedVector2Array([c + Vector2(-5, -2) * z, c + Vector2(-2, -2) * z, c + Vector2(1, -5) * z, c + Vector2(1, 5) * z, c + Vector2(-2, 2) * z, c + Vector2(-5, 2) * z]), Color("17141f"))
	if not mundo.mudo: P.draw_rect(Rect2(c + Vector2(2.5, -1.5) * z, Vector2(1, 3) * z), Color("17141f")); P.draw_rect(Rect2(c + Vector2(4.5, -3.5) * z, Vector2(1, 7) * z), Color("17141f"))
	c = area("cheia").get_center(); for a in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]: var o: Vector2 = c + a * 4.5 * z; P.draw_rect(Rect2(o - Vector2(.5 + maxf(0, a.x) * 2, .5) * z, Vector2(3, 1) * z), Color("17141f")); P.draw_rect(Rect2(o - Vector2(.5, .5 + maxf(0, a.y) * 2) * z, Vector2(1, 3) * z), Color("17141f"))
	if not mundo.comecou:
		P.draw_rect(Rect2(Vector2.ZERO, size), Color("17141f", .72)); escreve("A Cabana na Mata", -118, 32, "d3dcc0"); escreve("Teste em PS1", -84, 16, "d3b48a")
		var L := ["Alavanca: andar    Até o fim: correr", "Mirar: anda devagar    Soltar: corre"] if mundo.toque else ["WASD: andar    Shift: correr    E: socar    C: chutar", "Botão direito: mirar e soltar    Clique: atirar"]
		for i in L.size(): escreve(L[i], -52 + i * 26, 16, "d3dcc0")
		for b in [["abre_cheia", "4a1a1c", "Jogar em tela cheia", 61], ["abre_assim", "333a3c", "Jogar sem tela cheia", 120]]: P.draw_rect(area(b[0]), Color("17141f")); P.draw_rect(area(b[0]).grow(-3 * gi()), Color(b[1])); escreve(b[2], b[3], 16, "d3dcc0")
		return
	for i in 4: P.draw_rect(Rect2((8 + i * 11) * k, 8 * k, 10 * k, 7 * k), Color("17141f")); P.draw_rect(Rect2((9 + i * 11) * k, 9 * k, 8 * k, 5 * k), Color("934a4c" if i < h.vida else "333a3c"))
	var cheio := int((1 - h.rec / Mundo.RECARGA) * 12) if h.rec > 0 else int(h.tiros)
	for i in 12: P.draw_rect(Rect2((8 + i * 4) * k, 18 * k, 4 * k, 9 * k), Color("17141f")); P.draw_rect(Rect2((9 + i * 4) * k, 19 * k, 2 * k, 7 * k), Color("d3b48a" if i < cheio else "333a3c"))
	if mundo.toque and fim < 0:
		var q := area("alavanca"); var centro := q.get_center(); var raio := q.size.x*.5
		P.draw_circle(centro,raio,Color("17141f",.52),true,-1,true)
		P.draw_arc(centro,raio-2,0,TAU,56,Color("b0ada0",.60),1.5,true)
		P.draw_arc(centro,raio*.69,0,TAU,40,Color("b0ada0",.23),1.0,true)
		for v in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			P.draw_line(centro+v*raio*.82,centro+v*raio*.95,Color("cec8b5",.60),2.0,true)
		var manopla := centro+alav_v*raio*.59
		P.draw_circle(manopla,raio*.32,Color("17141f",.87),true,-1,true)
		P.draw_circle(manopla,raio*.28,Color("934a4c" if fundo_alav else "9b9a8b",.90),true,-1,true)
		for n in ["chuta","soca","mirar","recarrega","atira"]:
			botao_acao(n,h)

	if h.dor > .55 and fim < 0:                                  # levou mordida: a borda da tela fecha em vermelho
		var b := roundf((h.dor - .55) / .35 * 9) * k
		for r in [Rect2(0, 0, size.x, b), Rect2(0, size.y - b, size.x, b), Rect2(0, 0, b, size.y), Rect2(size.x - b, 0, b, size.y)]: P.draw_rect(r, Color("6a1a1c", .85))
	if fim < 0 and h.morto <= 0 and h.mirar:
		var p: Vector2 = mundo.alvo.floor() * k; var a := 2 if h.quem else 4
		for g in [[Color("17141f"), 1], [Color("fcccc5"), 0]]: for q in [-a - 4, a + 1]: P.draw_rect(Rect2(p + Vector2(q - g[1], -g[1]) * k, Vector2(4 + 2 * g[1], 1 + 2 * g[1]) * k), g[0]); P.draw_rect(Rect2(p + Vector2(-g[1], q - g[1]) * k, Vector2(1 + 2 * g[1], 4 + 2 * g[1]) * k), g[0])
	if h.get("acertou", 0.0) > 0 and h.mirar:                    # marca de acerto em volta da mira
		var p: Vector2 = mundo.alvo.floor() * k
		for a in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			for j in 3: P.draw_rect(Rect2(p + a * (4 + j) * k, Vector2(k, k)), Color("e0474c"))
	if recado > 0: texto("Este aparelho não deixa abrir em tela cheia.", Vector2(size.x / 2, 60 * ui))
	if fim >= 0: P.draw_rect(Rect2(Vector2.ZERO, size), Color("17141f", .8)); texto("Você morreu", size / 2 - Vector2(0, 46 * ui)); texto("%d zumbi%s" % [fim, " derrubado" if fim == 1 else "s derrubados"], size / 2); texto("Toque para jogar de novo", size / 2 + Vector2(0, 50 * ui), "d3b48a")
