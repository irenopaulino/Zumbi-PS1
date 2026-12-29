extends Control
## Tela, controles e painel da cena PS1.
@onready var mundo: Mundo = $Tela/Janela/Mundo
var ponto := 3; var fator := 3; var ui := 1.0; var alav := -1; var alav_v := Vector2.ZERO; var fundo_alav := false; var dedo := -1; var fim := -1; var recado := 0.0; var fonte: FontFile = load("res://arte/mortos.ttf")
func _ready() -> void:
	fonte.antialiasing = TextServer.FONT_ANTIALIASING_NONE; fonte.hinting = TextServer.HINTING_NONE; fonte.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	mundo.toque = DisplayServer.is_touchscreen_available() and OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"); mundo.morreu.connect(func(n): fim = n); get_viewport().size_changed.connect(tamanho); tamanho(); prepara_tela_web(); $Painel.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR; $Painel.draw.connect(desenha)
func tamanho() -> void: ponto = maxi(1, roundi(minf(size.y, size.x * .75) / 240)); fator = maxi(1, roundi(minf(size.y, size.x * .75)  / 240.0)) if mundo.no_pronto else ponto; $Tela.stretch_shrink = fator; ($Tela.material as ShaderMaterial).set_shader_parameter("forca", .45); ($Tela.material as ShaderMaterial).set_shader_parameter("tons", 31.0); ui = maxf(1, minf(size.x, size.y) / 400.0 if mundo.toque else size.y / 720.0); mundo.tamanho((size / fator).ceil()); sincroniza_tela_web()
func gi() -> float: return maxf(.8, minf(size.x / 440, size.y / 330))
var botoes_pressionados := {}
var toque_mira := Vector2.ZERO
var baixar := false
var firme := false
func area(n: String) -> Rect2:
	var m := 14 * ui
	# O centro do botão de ação permanece fixo nos três modos.
	var u := minf(size.y,(size.x-2*m)/.98)
	var base := size-Vector2(m,m)
	var mapa := {
		"alavanca":Vector3(.19,.19,.38),
		# Cluster de combate: mira acima, tiro grande embaixo à direita,
		# ação imediatamente ao lado esquerdo e recarga fora da área de toque.
		"mirar":Vector3(.24,.57,.19),
		"acao":Vector3(.59,.18,.23),
		"atira":Vector3(.18,.18,.34),
		"recarrega":Vector3(.415,.395,.16)}
	if mapa.has(n):
		var f: Vector3 = mapa[n]
		var centro := base-Vector2(f.x,f.y)*u
		if n == "alavanca": centro.x=m+f.x*u
		var d := Vector2.ONE*u*f.z
		return Rect2(centro-d/2,d)
	match n:
		"cheia":
			var d := (60.0 if mundo.toque else 40.0) * ui
			return Rect2(size.x - d - 4 * ui, 4 * ui, d, d)
		"som":
			var d := (60.0 if mundo.toque else 40.0) * ui
			return Rect2(size.x - 2*d - 8 * ui, 4 * ui, d, d)
		"abre_cheia": return Rect2(size / 2 + Vector2(-130, 34) * gi(), Vector2(260, 54) * gi())
		"abre_assim": return Rect2(size / 2 + Vector2(-130, 98) * gi(), Vector2(260, 44) * gi())
	return Rect2()
var tela_web_pronta := false
var retorno_web: JavaScriptObject
func prepara_tela_web() -> void:
	if not OS.has_feature("web"): return
	retorno_web = JavaScriptBridge.create_callback(func(args):
		if args[0]=="play":
			if args[1]: mundo.toque=true
			tamanho()
			inicio(true)
		else: recado=5.0)
	JavaScriptBridge.get_interface("window").retornoJogo = retorno_web
	JavaScriptBridge.eval("""
	(() => {
		const canvas=document.querySelector('canvas');
		const toggle=()=>{
			const active=document.fullscreenElement || document.webkitFullscreenElement;
			const el=active?document:document.documentElement;
			const fn=active?(document.exitFullscreen||document.webkitExitFullscreen):(el.requestFullscreen||el.webkitRequestFullscreen);
			try { Promise.resolve(fn.call(el)).catch(()=>window.retornoJogo('erro')); }
			catch(e){ window.retornoJogo('erro'); }
		};
		const buttons=['Tela cheia','Jogar em tela cheia'].map((label,i)=>{
			const b=document.createElement('button');
			b.setAttribute('aria-label',label);
			b.style.cssText='position:fixed;z-index:9999;background:transparent;border:0;padding:0;touch-action:manipulation;cursor:pointer';
			b.onclick=e=>{toggle();if(i)window.retornoJogo('play',e.pointerType==='touch'||matchMedia('(pointer:coarse)').matches);canvas.focus();};
			document.body.appendChild(b);
			return b;
		});
		window.layoutJogo=areas=>buttons.forEach((b,i)=>{
			const r=areas[i];
			b.hidden=!r;
			if(r)Object.assign(b.style,{left:r[0]*100+'%',top:r[1]*100+'%',width:r[2]*100+'%',height:r[3]*100+'%'});
		});
		window.addEventListener('keydown',e=>{if(!e.repeat && e.code==='KeyF')toggle();},true);
		return true;
	})()
	""",true)
	tela_web_pronta=true
	sincroniza_tela_web()
func sincroniza_tela_web() -> void:
	if not tela_web_pronta or size.x<=0 or size.y<=0: return
	var areas := []
	for nome in (["cheia"] if mundo.comecou else ["cheia","abre_cheia"]):
		var r:=area(nome)
		areas.append([r.position.x/size.x,r.position.y/size.y,r.size.x/size.x,r.size.y/size.y])
	JavaScriptBridge.eval("window.layoutJogo("+JSON.stringify(areas)+")",true)
func inicio(nova_fazenda := false) -> void:
	if nova_fazenda: mundo.no_pronto = true; tamanho(); mundo.nova()
	mundo.comecou = true
	sincroniza_tela_web()
func tela_cheia() -> void:
	if tela_web_pronta: return # handled by the trusted browser pointerup / keydown event
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
const SEGURAR_MS := 300
var dono_acao := -1
var inicio_acao := 0
var consumido := false
func iniciar_acao(id: int) -> void:
	if dono_acao != -1 or mundo.h.morto>0: return
	dono_acao=id
	inicio_acao=Time.get_ticks_msec()
	consumido=mundo.pegar_item()

func avaliar_acao(soltar:=false,cancelar:=false) -> void:
	if dono_acao == -1: return
	if not cancelar and not consumido and mundo.h.morto<=0:
		if Time.get_ticks_msec()-inicio_acao>=SEGURAR_MS:
			consumido=true
			mundo.chuta()
		elif soltar:
			mundo.soca()
	if soltar or cancelar: dono_acao=-1

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		dono_acao=-1
		botoes_pressionados.clear()

var rato := Vector2.INF
func mira_rato() -> void:                                        # no PC a cruz é o próprio mouse
	mundo.troca_mira()
	if mundo.h.mirar and not mundo.toque and rato != Vector2.INF: mundo.poe_cruz(rato / fator); mundo.mirado()

func _input(e: InputEvent) -> void:
	if e is InputEventKey and not e.pressed and e.physical_keycode==KEY_E and dono_acao==-2:
		avaliar_acao(true)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_F: tela_cheia(); return
		if not mundo.comecou: inicio(); return
		if fim >= 0: fim = -1; mundo.nova(); return
		match e.physical_keycode:
			KEY_SPACE: mundo.atira()
			KEY_R: mundo.recarrega()
			KEY_E: iniciar_acao(-2)
			KEY_C: mundo.chuta()
			KEY_Q: mira_rato()
			KEY_M: mundo.mudo = not mundo.mudo
	elif e is InputEventMouseMotion:
		if not mundo.toque:
			if mundo.h.mirar:
				mundo.poe_cruz(e.position / fator)
			rato = e.position
	elif e is InputEventMouseButton and e.pressed and not (mundo.toque and e.device == -1):
		if e.button_index == MOUSE_BUTTON_RIGHT and mundo.comecou and fim < 0: mira_rato()
		elif e.button_index == MOUSE_BUTTON_LEFT: mundo.toque = false; clique(e.position, -1)
	elif e is InputEventScreenTouch:
		if e.pressed:
			if not mundo.toque: mundo.toque = true; tamanho()
			clique(e.position, e.index)
		else:
			if e.index==dono_acao: avaliar_acao(true,e.canceled)
			if e.index == alav: alav = -1; alav_v = Vector2.ZERO; fundo_alav = false
			if e.index == dedo:
				if baixar and not e.canceled and mundo.h.mirar: mundo.troca_mira()
				baixar = false; firme = false
				dedo = -1
			botoes_pressionados.erase(e.index)
	elif e is InputEventScreenDrag:
		if e.index == alav: puxa(e.position)
		elif e.index == dedo and mundo.h.mirar:
			if baixar and e.position.distance_to(toque_mira)<area("mirar").size.x*.10: return
			if firme and e.position.distance_to(toque_mira)<area("atira").size.x*.16: return
			baixar=false; firme=false
			mundo.arrasta_cruz(e.relative / fator)
func clique(p: Vector2, i: int) -> void:
	if area("cheia").has_point(p): tela_cheia(); return
	if area("som").has_point(p): mundo.mudo = not mundo.mudo; return
	if not mundo.comecou:
		if area("abre_cheia").has_point(p): tela_cheia(); inicio(true)
		elif area("abre_assim").has_point(p): inicio()
		return
	if fim >= 0: fim = -1; mundo.nova(); return
	if i < 0:
		if mundo.h.mirar: mundo.poe_cruz(p / fator)
		mundo.atira()
		return
	if dentro_botao("alavanca",p): alav = i; puxa(p); return
	var n := acao_em(p)
	if not n.is_empty():
		if n == "atira" and not mundo.h.mirar: return
		botoes_pressionados[i]=n
		match n:
			"acao": iniciar_acao(i)
			"mirar":
				dedo=i
				toque_mira=p
				baixar=mundo.h.mirar
				if not baixar: mundo.troca_mira()
			"atira":
				mundo.atira()
				if dedo<0: dedo=i; baixar=false; firme=true; toque_mira=p      # o dedo que atira só mexe a cruz se arrastar de verdade
			"recarrega": mundo.recarrega()
		return
	if mundo.h.mirar and dedo<0: dedo = i; baixar=false
# Aceita o toque um pouco além do círculo. Nas bordas compartilhadas
# vence o botão mais próximo, sem prioridade pela ordem dos comandos.
func comandos() -> Array:
	var lista := ["acao","mirar","atira"]
	if (mundo.h.tiros<Mundo.PENTE and mundo.h.reserva>0) or mundo.h.rec>0: lista.append("recarrega")
	return lista
func acao_em(p: Vector2) -> String:
	# Primeiro respeita a área visual real de cada botão. Isso impede que
	# a zona ampliada do disparo roube toques feitos na mira logo acima.
	for nome in ["mirar", "atira", "acao"]:
		if area(nome).has_point(p):
			return nome
	# Fora do desenho, aceita uma margem confortável sem deixar o tiro
	# capturar o botão menor de mira.
	var escolhido := ""
	var melhor := 1.0
	for nome in ["mirar", "acao", "atira"]:
		if not comandos().has(nome):
			continue
		var r := area(nome)
		var distancia := p.distance_to(r.get_center())/(r.size.x*.5)
		if distancia<melhor:
			melhor=distancia
			escolhido=nome
	return escolhido
func dentro_botao(n:String,p:Vector2)->bool:
	var r := area(n)
	return p.distance_to(r.get_center()) <= r.size.x*.5
func puxa(p: Vector2) -> void: var q := area("alavanca"); var v := (p - q.get_center()) / (q.size.x * .34); alav_v = v.limit_length(1); fundo_alav = v.length() > (1.05 if fundo_alav else 1.3)
var teste := false
func _process(dt: float) -> void:
	avaliar_acao(false,mundo.h.morto>0 or fim>=0)
	var T := func(a, b) -> float: return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0
	var quieto: bool = mundo.mudo or not mundo.comecou; var V: AudioStreamPlayer = mundo.get_node("Vento"); if V.stream_paused != quieto: V.stream_paused = quieto
	if not teste: mundo.direcao = (alav_v if alav >= 0 else Vector2(T.call(KEY_D, KEY_RIGHT) - T.call(KEY_A, KEY_LEFT), T.call(KEY_S, KEY_DOWN) - T.call(KEY_W, KEY_UP))) if mundo.comecou else Vector2.ZERO; mundo.correr = fundo_alav or Input.is_physical_key_pressed(KEY_SHIFT)
	var seta := Input.MOUSE_MODE_HIDDEN if mundo.comecou and mundo.h.mirar and fim < 0 else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode != seta: Input.mouse_mode = seta
	recado -= dt; $Painel.queue_redraw()
func escreve(t: String, y: float, tam: int, cor: String) -> void: var s := 16 * maxi(1, floori(tam * gi() / 16.0)); var w := fonte.get_string_size(t, 0, -1, s).x; $Painel.draw_string(fonte, (size / 2 + Vector2(-w / 2, y * gi() + s * .32)).round(), t, 0, -1, s, Color(cor))
func texto(t: String, c: Vector2, cor := "d3dcc0") -> void: var s := 16 * maxi(1, roundi(17 * ui / 16.0)); var w := fonte.get_string_size(t, 0, -1, s).x; $Painel.draw_string(fonte, (c + Vector2(-w / 2, s * .32)).round(), t, 0, -1, s, Color(cor))
func caixa(r: Rect2, cor: String) -> void: $Painel.draw_rect(r, Color("17141f")); $Painel.draw_rect(r.grow(-3 * ui), Color(cor))
# Licensed, recognizable game icon silhouettes. Their transparent backgrounds
# are only composited here; the terrain and scene shaders are unchanged.
const ICONES := {
	"atira": preload("res://arte/controles/atira.svg"),
	"mirar": preload("res://arte/controles/mirar.svg"),
	"soca": preload("res://arte/controles/soca.svg"),
	"chuta": preload("res://arte/controles/chuta.svg"),
	"recarrega": preload("res://arte/controles/recarrega.svg")
}
func botao_acao(n:String,h:Dictionary)->void:
	var p:CanvasItem=$Painel; var q:=area(n); var c:=q.get_center(); var r:=q.size.x*.5
	var ativo:bool=botoes_pressionados.values().has(n) or (n=="mirar" and h.mirar)
	var disp:bool=(n!="atira" or h.mirar) and (n!="recarrega" or (h.tiros < Mundo.PENTE and h.reserva > 0)) and h.morto<=0
	var principal:=n=="atira"
	var base:=Color("5c2628",.55) if ativo else Color("212126",.29)
	var borda:=Color("ecc0a3",.88) if ativo else Color("a69d8c",.62 if disp else .38)
	var cor:=Color("f3ecd9",.83 if disp else .45)
	if principal: base=Color("7c3436",.48 if ativo else .36) if h.mirar else Color("482729",.27)
	# layered rim, a clear pressed state and a high-contrast glyph at real size
	p.draw_circle(c,r-1,base,true,-1,true)
	p.draw_arc(c,r-2.5,0,TAU,64,borda,2.4 if ativo else 1.8,true)
	p.draw_arc(c,r-5.5,PI*1.05,PI*1.93,30,Color("ffffff",.23 if disp else .10),1.6,true)
	p.draw_arc(c,r-5.5,PI*.10,PI*.94,30,Color("090909",.25),1.8,true)
	var d:=Vector2.ONE*r*(1.25 if principal else 1.21)
	var figura:=n
	if n=="acao":
		if dono_acao==-1 and mundo.item_perto():
			# Símbolo de coleta no lugar do punho.
			p.draw_polyline(PackedVector2Array([c+Vector2(-.45,.20)*r,c+Vector2(-.45,.46)*r,c+Vector2(.45,.46)*r,c+Vector2(.45,.20)*r]),cor,r*.10,true)
			p.draw_line(c-Vector2(0,.55)*r,c+Vector2(0,.19)*r,cor,r*.11,true)
			p.draw_polyline(PackedVector2Array([c+Vector2(-.28,-.10)*r,c+Vector2(0,.19)*r,c+Vector2(.28,-.10)*r]),cor,r*.10,true)
			return
		figura="chuta" if h.chutando and h.soco>0 else "soca"
		if dono_acao!=-1 and not consumido:
			var t:=clampf(float(Time.get_ticks_msec()-inicio_acao)/SEGURAR_MS,0,1)
			p.draw_arc(c,r-3,-PI*.5,-PI*.5+TAU*t,48,Color("e8c18d"),3*ui,true)
	var icone:Texture2D=ICONES[figura]
	p.draw_texture_rect(icone,Rect2(c-d/2+Vector2(0,1.2),d),false,Color("09090a",.30))
	p.draw_texture_rect(icone,Rect2(c-d/2,d),false,cor)
	if n=="recarrega" and h.rec>0:
		p.draw_arc(c,r-3,-PI*.5,-PI*.5+TAU*(1-h.rec/Mundo.RECARGA),48,Color("d3b48a"),3.0,true)
func desenha() -> void:
	var P := $Painel; var k := float(ponto); var h: Dictionary = mundo.h; var z := (3.1 if mundo.toque else 2.2) * ui; var c := area("som").get_center()
	for nome in ["som","cheia"]:
		var r := area(nome)
		P.draw_circle(r.get_center(),r.size.x*.48,Color("17141f",.29),true,-1,true)
	P.draw_colored_polygon(PackedVector2Array([c + Vector2(-5, -2) * z, c + Vector2(-2, -2) * z, c + Vector2(1, -5) * z, c + Vector2(1, 5) * z, c + Vector2(-2, 2) * z, c + Vector2(-5, 2) * z]), Color("f3ecd9",.83))
	if not mundo.mudo: P.draw_rect(Rect2(c + Vector2(2.5, -1.5) * z, Vector2(1, 3) * z), Color("f3ecd9",.83)); P.draw_rect(Rect2(c + Vector2(4.5, -3.5) * z, Vector2(1, 7) * z), Color("f3ecd9",.83))
	c = area("cheia").get_center(); for a in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]: var o: Vector2 = c + a * 4.5 * z; P.draw_rect(Rect2(o - Vector2(.5 + maxf(0, a.x) * 2, .5) * z, Vector2(3, 1) * z), Color("f3ecd9",.83)); P.draw_rect(Rect2(o - Vector2(.5, .5 + maxf(0, a.y) * 2) * z, Vector2(1, 3) * z), Color("f3ecd9",.83))
	if not mundo.comecou:
		P.draw_rect(Rect2(Vector2.ZERO, size), Color("17141f", .72)); escreve("A Cabana na Mata", -118, 32, "d3dcc0"); escreve("Teste em PS1", -84, 16, "d3b48a")
		var L := ["Alavanca: andar    Até o fim: correr", "Toque: soco    Segure: chute"] if mundo.toque else ["WASD: andar    Shift: correr    E: soco / segure: chute", "Botão direito: mirar e soltar    Clique: atirar"]
		for i in L.size(): escreve(L[i], -52 + i * 26, 16, "d3dcc0")
		for b in [["abre_cheia", "4a1a1c", "Ver a fazenda nova", 61], ["abre_assim", "333a3c", "Jogar o resto do jogo", 120]]: P.draw_rect(area(b[0]), Color("17141f")); P.draw_rect(area(b[0]).grow(-3 * gi()), Color(b[1])); escreve(b[2], b[3], 16, "d3dcc0")
		return
	for i in 4: P.draw_rect(Rect2((8 + i * 11) * k, 8 * k, 10 * k, 7 * k), Color("17141f")); P.draw_rect(Rect2((9 + i * 11) * k, 9 * k, 8 * k, 5 * k), Color("934a4c" if i < h.vida else "333a3c"))
	var cheio := int((1 - h.rec / Mundo.RECARGA) * 12) if h.rec > 0 else int(h.tiros)
	for i in 12: P.draw_rect(Rect2((8 + i * 4) * k, 18 * k, 4 * k, 9 * k), Color("17141f")); P.draw_rect(Rect2((9 + i * 4) * k, 19 * k, 2 * k, 7 * k), Color("d3b48a" if i < cheio else "333a3c"))
	texto(str(h.reserva), Vector2(70 * k, 27 * k))
	if mundo.comecou and fim < 0: var meta := mundo.laco.objetivo(); if meta != "": var tam := 16 * maxi(1, roundi(17 * ui / 16.0)); var larg := fonte.get_string_size(meta, 0, -1, tam).x; P.draw_rect(Rect2((size.x - larg) * .5 - 8 * ui, 20 * ui - tam * .6, larg + 16 * ui, tam * 1.2), Color(.09, .08, .12, .75)); texto(meta, Vector2(size.x * .5, 20 * ui), "f0dcae")
	if mundo.h.get("aviso_item",0.0)>0: texto(h.get("aviso_texto",""),Vector2(size.x*.5,45*ui))
	if mundo.toque and fim < 0:
		var q := area("alavanca"); var centro := q.get_center(); var raio := q.size.x*.5
		P.draw_circle(centro,raio,Color("17141f",.29),true,-1,true)
		P.draw_arc(centro,raio-2,0,TAU,56,Color("b0ada0",.60),1.5,true)
		P.draw_arc(centro,raio*.69,0,TAU,40,Color("b0ada0",.23),1.0,true)
		for v in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			P.draw_line(centro+v*raio*.82,centro+v*raio*.95,Color("cec8b5",.60),2.0,true)
		var manopla := centro+alav_v*raio*.59
		P.draw_circle(manopla,raio*.32,Color("17141f",.38),true,-1,true)
		P.draw_circle(manopla,raio*.28,Color("934a4c" if fundo_alav else "9b9a8b",.58),true,-1,true)
		for n in comandos():
			botao_acao(n,h)

	if h.dor > .55 and fim < 0:                                  # levou mordida: a borda da tela fecha em vermelho
		var b := roundf((h.dor - .55) / .35 * 9) * k
		for r in [Rect2(0, 0, size.x, b), Rect2(0, size.y - b, size.x, b), Rect2(0, 0, b, size.y), Rect2(size.x - b, 0, b, size.y)]: P.draw_rect(r, Color("6a1a1c", .85))
	if fim < 0 and h.morto <= 0 and h.mirar:
		var p: Vector2 = (mundo.alvo * float(fator)).round(); var a := (2 if h.quem else 4) + roundi(h.coice*4.0)
		var cor := Color("ff5a4c") if h.quem else Color("8b8f8a") if h.barrado else Color("fcccc5")      # vermelha: vai acertar. cinza: tem parede no meio
		for g in [[Color("17141f"), 1], [cor, 0]]: for q in [-a - 4, a + 1]: P.draw_rect(Rect2(p + Vector2(q - g[1], -g[1]) * k, Vector2(4 + 2 * g[1], 1 + 2 * g[1]) * k), g[0]); P.draw_rect(Rect2(p + Vector2(-g[1], q - g[1]) * k, Vector2(1 + 2 * g[1], 4 + 2 * g[1]) * k), g[0])
		P.draw_rect(Rect2(p, Vector2(k, k)), cor)
	if h.get("acertou", 0.0) > 0 and h.mirar:                    # marca de acerto em volta da mira
		var p: Vector2 = (mundo.alvo * float(fator)).round()
		for a in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			for j in 3: P.draw_rect(Rect2(p + a * (4 + j) * k, Vector2(k, k)), Color("e0474c"))
	if recado > 0: texto("Este aparelho não deixa abrir em tela cheia.", Vector2(size.x / 2, 60 * ui))
	if fim >= 0: P.draw_rect(Rect2(Vector2.ZERO, size), Color("17141f", .8)); texto("Você morreu", size / 2 - Vector2(0, 46 * ui)); texto("%d zumbi%s" % [fim, " derrubado" if fim == 1 else "s derrubados"], size / 2); texto("Toque para jogar de novo", size / 2 + Vector2(0, 50 * ui), "d3b48a")
