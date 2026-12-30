extends Control
## Tela, controles e painel da cena PS1.
@onready var mundo: Mundo = $Tela/Janela/Mundo
var ponto := 3; var fator := 3; var ui := 1.0; var alav := -1; var alav_v := Vector2.ZERO; var fundo_alav := false; var dedo := -1; var dedo_fino := .5; var hora_dedo := 0; var relogio_teste := 0; var fim := -1; var recado := 0.0; var fonte: FontFile = load("res://arte/mortos.ttf")
func _ready() -> void:
	$Tela.texture = $Tela/Janela.get_texture()
	fonte.antialiasing = TextServer.FONT_ANTIALIASING_NONE; fonte.hinting = TextServer.HINTING_NONE; fonte.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	mundo.toque = DisplayServer.is_touchscreen_available() and OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"); mundo.morreu.connect(func(n): fim = n); get_viewport().size_changed.connect(tamanho); mundo.dentro.mudou.connect(tamanho); tamanho(); prepara_tela_web(); $Painel.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR; $Painel.draw.connect(desenha); cruzeta.set_anchors_preset(PRESET_FULL_RECT); cruzeta.mouse_filter = MOUSE_FILTER_IGNORE; add_child(cruzeta); cruzeta.draw.connect(desenha_cruz); mundo.aquece()
## O jogo é só deitado. Em pé ele para, solta os dedos e pede para virar.
var em_pe := false
func tamanho() -> void:
	em_pe = size.y > size.x
	mundo.process_mode = Node.PROCESS_MODE_DISABLED if em_pe else Node.PROCESS_MODE_INHERIT
	$Tela.visible = not em_pe
	if em_pe: larga_dedos(); sincroniza_tela_web(); return
	ponto = maxi(1, roundi(size.y / 240)); fator = ponto; dentro_da_casa(); $Tela/Janela.size = Vector2i(size / fator); ui = maxf(1, size.y / 400.0 if mundo.toque else size.y / 720.0); mundo.tamanho((size / fator).ceil()); sincroniza_tela_web()
var la := false; var filtro_fora: Material; var filtro_dentro: ShaderMaterial
func dentro_da_casa() -> void:                                   # la dentro: quadro mais fino e saida de video de console
	la = mundo.no_pronto or (mundo.dentro != null and mundo.dentro.ativo())   # a fazenda nova e a casa
	if filtro_fora == null: filtro_fora = $Tela.material
	if la:
		if filtro_dentro == null: filtro_dentro = ShaderMaterial.new(); filtro_dentro.shader = load("res://codigo/video.gdshader")
		fator = maxi(1, roundi(size.y / 430.0)) if degrau == 0 else 2
	$Tela.material = filtro_dentro if la else filtro_fora; $Tela.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if la else CanvasItem.TEXTURE_FILTER_PARENT_NODE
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
		"recarrega":Vector3(.415,.395,.16),
		"troca":Vector3(.43,.60,.15)}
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
		const deita=()=>{try{const p=screen.orientation&&screen.orientation.lock&&screen.orientation.lock('landscape');if(p)p.catch(()=>{});}catch(e){}};
		const vira=()=>{const d=document.documentElement;if(document.fullscreenElement||!d.requestFullscreen)deita();else d.requestFullscreen().then(deita).catch(()=>{});};
		const toggle=()=>{
			const active=document.fullscreenElement || document.webkitFullscreenElement;
			const el=active?document:document.documentElement;
			const fn=active?(document.exitFullscreen||document.webkitExitFullscreen):(el.requestFullscreen||el.webkitRequestFullscreen);
			try { Promise.resolve(fn.call(el)).then(()=>{if(!active)deita();}).catch(()=>window.retornoJogo('erro')); }
			catch(e){ window.retornoJogo('erro'); }
		};
		const buttons=['Tela cheia','Jogar em tela cheia','Virar para deitado'].map((label,i)=>{
			const b=document.createElement('button');
			b.setAttribute('aria-label',label);
			b.style.cssText='position:fixed;z-index:9999;background:transparent;border:0;padding:0;touch-action:manipulation;cursor:pointer';
			b.onclick=e=>{if(i===2){vira();return;}toggle();if(i)window.retornoJogo('play',e.pointerType==='touch'||matchMedia('(pointer:coarse)').matches);canvas.focus();};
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
	if em_pe: JavaScriptBridge.eval("window.layoutJogo([null,null,%s])" % ("[0,0,1,1]" if mundo.toque else "null"),true); return
	var areas := []
	for nome in (["cheia"] if mundo.comecou else ["cheia","abre_cheia"]):
		var r:=area(nome)
		areas.append([r.position.x/size.x,r.position.y/size.y,r.size.x/size.x,r.size.y/size.y])
	JavaScriptBridge.eval("window.layoutJogo("+JSON.stringify(areas)+")",true)
var carregando := false
func abre_antigo() -> void:                                      # o mapa antigo demora: avisa antes de montar
	if carregando: return
	carregando = true; for k in 3: await get_tree().process_frame
	if not mundo.comecou: inicio()                               # se tocou em Jogar nesse meio tempo, vale o Jogar
	carregando = false
func inicio(nova_fazenda := false) -> void:
	mundo.dentro.recomeca()
	var pronta := nova_fazenda and mundo.no_pronto and mundo.fresca      # o menu já está com a fazenda montada atrás dele: é só começar
	mundo.no_pronto = nova_fazenda; if not nova_fazenda: mundo.monta_antigo(); mundo.pronto.mostra(-1)
	if not pronta: tamanho(); mundo.nova()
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

func larga_dedos() -> void:
	dono_acao=-1; alav=-1; alav_v=Vector2.ZERO; fundo_alav=false; dedo=-1; baixar=false; firme=false
	botoes_pressionados.clear()
func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		larga_dedos()

var rato := Vector2.INF
func mira_rato() -> void:                                        # no PC a cruz é o próprio mouse
	mundo.troca_mira()
	if mundo.h.mirar and not mundo.toque and rato != Vector2.INF: mundo.poe_cruz(rato / fator); mundo.mirado()

# ---------- papel ou relogio aberto na tela
var pega := -1
func mostrador() -> Rect2: var d := minf(size.y * .74, size.x * .80); return Rect2(size / 2 - Vector2(d, d) / 2 - Vector2(0, size.y * .03), Vector2(d, d))
func le_quadro(e: InputEvent) -> void:
	var D := mundo.dentro; var p := Vector2.INF; var apertou := false; var soltou := false
	if e is InputEventScreenTouch: p = e.position; apertou = e.pressed; soltou = not e.pressed
	elif e is InputEventMouseButton and not (mundo.toque and e.device == -1): p = e.position; apertou = e.pressed; soltou = not e.pressed
	elif e is InputEventScreenDrag or (e is InputEventMouseMotion and pega >= 0): p = e.position
	elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_E, KEY_ESCAPE, KEY_SPACE, KEY_ENTER]: D.fecha(); return
	if p == Vector2.INF: return
	if D.ver.tipo == "papel":
		if apertou: D.fecha()
		return
	var r := mostrador(); var c := r.get_center(); var v := p - c; var a := atan2(v.x, -v.y)
	if apertou:
		if v.length() > r.size.x * .56: D.fecha(); return
		var ah := (D.hora + D.minuto / 60.0) / 12.0 * TAU; var am := D.minuto / 60.0 * TAU; var ph := Vector2(sin(ah), -cos(ah)) * r.size.x * .20; var pm := Vector2(sin(am), -cos(am)) * r.size.x * .31
		pega = 0 if v.distance_to(ph) < v.distance_to(pm) else 1
	elif soltou: pega = -1; D.confere(); return
	if pega >= 0 and v.length() > r.size.x * .05: D.ponteiro(a - (D.minuto / 60.0 / 12.0 * TAU if pega == 0 else 0.0), pega)
var figura_aberta: Texture2D                                       # segura a imagem enquanto ela esta na tela
func desenha_quadro() -> void:
	var P := $Painel; var D := mundo.dentro; P.draw_rect(Rect2(Vector2.ZERO, size), Color(.03, .03, .035, .88))
	if D.ver.tipo == "papel":
		figura_aberta = load("res://arte/dentro/%s.png" % D.ver.tex); var t := figura_aberta; var q := t.get_size(); var e := minf(size.x * .8 / q.x, size.y * .70 / q.y); P.draw_texture_rect(t, Rect2(size / 2 - q * e / 2 - Vector2(0, size.y * .06), q * e), false, Color(.95, .93, .88)); linha(D.ver.texto, size.y * .90); return
	var r := mostrador(); var c := r.get_center(); figura_aberta = load("res://arte/dentro/mostrador.png"); P.draw_texture_rect(figura_aberta, r, false)
	for q in [[(D.hora + D.minuto / 60.0) / 12.0, .22, .030], [D.minuto / 60.0, .34, .018]]:
		var u := Vector2(sin(q[0] * TAU), -cos(q[0] * TAU)); var l: Vector2 = u.orthogonal() * r.size.x * q[2]; var f: Vector2 = c + u * r.size.x * q[1]; P.draw_colored_polygon(PackedVector2Array([c - u * r.size.x * .05 + l * .6, c + u * r.size.x * q[1] * .7 + l, f, c + u * r.size.x * q[1] * .7 - l, c - u * r.size.x * .05 - l * .6]), Color("1a1512"))
	P.draw_circle(c, r.size.x * .028, Color("1a1512")); linha("Arraste os ponteiros. Toque fora para sair", size.y * .94)
func linha(t: String, y: float) -> void:                          # texto que quebra se a tela for estreita
	var s := 16 * maxi(1, roundi(17 * ui / 16.0)); var L := [""]
	for w in t.split(" "):
		if fonte.get_string_size(L[-1] + " " + w, 0, -1, s).x > size.x * .92: L.append(w)
		else: L[-1] = (L[-1] + " " + w).strip_edges()
	for i in L.size(): texto(L[i], Vector2(size.x / 2, y - (L.size() - 1 - i) * s * 1.2), "f0dcae")

func solta_dedo(e: InputEventScreenTouch) -> void:                # vale sempre, mesmo com papel ou relógio aberto: senão ele anda sozinho depois
	if e.index==dono_acao: avaliar_acao(true,e.canceled or not mundo.dentro.ver.is_empty())
	if e.index == alav: alav = -1; alav_v = Vector2.ZERO; fundo_alav = false
	if e.index == dedo:
		if baixar and not e.canceled and mundo.h.mirar: mundo.troca_mira()
		baixar = false; firme = false
		dedo = -1
	botoes_pressionados.erase(e.index)
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and not e.pressed: solta_dedo(e)
	if em_pe: return
	if mundo.comecou and fim < 0 and not mundo.dentro.ver.is_empty(): le_quadro(e); return
	if e is InputEventKey and not e.pressed and e.physical_keycode==KEY_E and dono_acao==-2:
		avaliar_acao(true)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_F: tela_cheia(); return
		if not mundo.comecou: inicio(true); return
		if fim >= 0: fim = -1; mundo.nova(); return
		match e.physical_keycode:
			KEY_SPACE: mundo.atira()
			KEY_R: mundo.recarrega()
			KEY_E: iniciar_acao(-2)
			KEY_C: mundo.chuta()
			KEY_Q: mira_rato()
			KEY_X, KEY_1, KEY_2: mundo.troca_arma()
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
	elif e is InputEventScreenDrag:
		if e.index == alav: puxa(e.position)
		elif e.index == dedo and mundo.h.mirar:
			if baixar and e.position.distance_to(toque_mira)<area("mirar").size.x*.10: return
			if firme and e.position.distance_to(toque_mira)<area("atira").size.x*.16: return
			baixar=false; firme=false
			# dedo devagar escolhe a parte do corpo; dedo rápido vira para o outro lado
			var agora: int = relogio_teste if teste and relogio_teste > 0 else Time.get_ticks_msec(); var passo := maxf(4, agora - hora_dedo); hora_dedo = agora; var pontos: float = e.relative.length() / (size.y / 390.0)
			mundo.arrasta_cruz(e.relative / fator * (dedo_fino + minf(2.1 - dedo_fino, pontos / passo * 1.5)))
func clique(p: Vector2, i: int) -> void:
	if area("cheia").has_point(p): tela_cheia(); return
	if area("som").has_point(p): mundo.mudo = not mundo.mudo; return
	if not mundo.comecou:
		if area("abre_cheia").has_point(p): tela_cheia(); inicio(true)
		elif area("abre_assim").has_point(p): abre_antigo()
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
			"troca": mundo.troca_arma()
		return
	if mundo.h.mirar and dedo<0: dedo = i; baixar=false
# Aceita o toque um pouco além do círculo. Nas bordas compartilhadas
# vence o botão mais próximo, sem prioridade pela ordem dos comandos.
func comandos() -> Array:
	var lista := ["acao","mirar","atira"]
	if mundo.tem_doze(): lista.append("troca")
	if (mundo.h.tiros<mundo.pente() and mundo.h.reserva>0) or mundo.h.rec>0: lista.append("recarrega")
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
	for nome in ["mirar", "acao", "atira", "troca"]:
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
	recado -= dt; var agora := Time.get_ticks_usec(); mede_ritmo((agora - quadro_antes) / 1000000.0); quadro_antes = agora      # relógio de verdade: o dt do motor para em 0,13 s
	var a := retrato()
	if a != visto: visto = a; $Painel.queue_redraw()
	var mexe := cruz_viva()
	if mexe or mexia: cruzeta.queue_redraw()
	mexia = mexe
## Botão, vida e bala só são desenhados de novo quando algo neles muda. A cruz, que não para, tem a folha dela.
var cruzeta := Control.new(); var visto := []; var mexia := false
func retrato() -> Array:
	var h: Dictionary = mundo.h
	if em_pe or not mundo.comecou: return [em_pe, size, mundo.toque, mundo.mudo, mundo.comecou, carregando]
	var agora := Time.get_ticks_msec() if (dono_acao != -1 and not consumido) or not mundo.dentro.ver.is_empty() else 0      # o arco de segurar e o quadro aberto andam com o relógio
	return [size, ui, ponto, mundo.toque, mundo.mudo, fim, recado > 0, agora, h.vida, h.tiros, h.reserva, h.rec, h.get("arma", 0), h.mirar, h.morto > 0, h.chutando and h.soco > 0, h.get("aviso_item", 0.0) > 0, h.get("aviso_texto", ""), mundo.laco.objetivo(), mundo.dentro.escuro(), alav_v, fundo_alav, botoes_pressionados.values(), dono_acao, mundo.toque and mundo.item_perto(), mundo.toque and mundo.perto_de_porta(), mundo.tem_doze()]
func cruz_viva() -> bool: return mundo.comecou and not em_pe and fim < 0 and mundo.dentro.ver.is_empty() and ((mundo.h.mirar and mundo.h.morto <= 0) or mundo.h.dor > .55)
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
	var disp:bool=(n!="atira" or h.mirar) and (n!="recarrega" or (h.tiros < mundo.pente() and h.reserva > 0)) and h.morto<=0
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
			if mundo.perto_de_porta():                             # porta entreaberta
				p.draw_rect(Rect2(c+Vector2(-.34,-.52)*r,Vector2(.68,1.04)*r),cor,false,r*.09,true)
				p.draw_colored_polygon(PackedVector2Array([c+Vector2(-.34,-.52)*r,c+Vector2(.12,-.36)*r,c+Vector2(.12,.68)*r,c+Vector2(-.34,.52)*r]),cor); p.draw_circle(c+Vector2(.02,.14)*r,r*.055,Color("17141f"))
				return
			# Símbolo de coleta no lugar do punho.
			p.draw_polyline(PackedVector2Array([c+Vector2(-.45,.20)*r,c+Vector2(-.45,.46)*r,c+Vector2(.45,.46)*r,c+Vector2(.45,.20)*r]),cor,r*.10,true)
			p.draw_line(c-Vector2(0,.55)*r,c+Vector2(0,.19)*r,cor,r*.11,true)
			p.draw_polyline(PackedVector2Array([c+Vector2(-.28,-.10)*r,c+Vector2(0,.19)*r,c+Vector2(.28,-.10)*r]),cor,r*.10,true)
			return
		figura="chuta" if h.chutando and h.soco>0 else "soca"
		if dono_acao!=-1 and not consumido:
			var t:=clampf(float(Time.get_ticks_msec()-inicio_acao)/SEGURAR_MS,0,1)
			p.draw_arc(c,r-3,-PI*.5,-PI*.5+TAU*t,48,Color("e8c18d"),3*ui,true)
	if n=="troca":                                                 # a bala da outra arma
		var w := r*(.17 if h.arma==1 else .24); var a := r*.55; var latao := Color("d3a85a",.9); var ponta := Color("c98a5a",.95) if h.arma==1 else Color("9a3a30",.95)
		p.draw_rect(Rect2(c+Vector2(-w,a*.15),Vector2(w*2,a*.85)),latao)
		if h.arma==1: p.draw_rect(Rect2(c+Vector2(-w,-a*.35),Vector2(w*2,a*.5)),latao); p.draw_circle(c+Vector2(0,-a*.4),w,ponta)
		else: p.draw_rect(Rect2(c+Vector2(-w,-a),Vector2(w*2,a*1.15)),ponta)
		return
	var icone:Texture2D=ICONES[figura]
	p.draw_texture_rect(icone,Rect2(c-d/2+Vector2(0,1.2),d),false,Color("09090a",.30))
	p.draw_texture_rect(icone,Rect2(c-d/2,d),false,cor)
	if n=="recarrega" and h.rec>0:
		p.draw_arc(c,r-3,-PI*.5,-PI*.5+TAU*(1-h.rec/mundo.demora()),48,Color("d3b48a"),3.0,true)
func pede_virar() -> void:
	var P := $Painel; var c := size / 2; var t := size.x * .13; P.draw_rect(Rect2(Vector2.ZERO, size), Color("17141f"))
	for q in [[Vector2(t, t * 1.9), Vector2(-t * 1.5, 0), "6f6a62"], [Vector2(t * 1.9, t), Vector2(t * 1.1, 0), "d3dcc0"]]:      # em pé, apagado; deitado, aceso
		var r := Rect2(c + q[1] - q[0] / 2 - Vector2(0, t * 1.9), q[0]); P.draw_rect(r, Color(q[2]), false, t * .09); P.draw_circle(r.get_center() + (Vector2(0, t * .72) if q[0].y > q[0].x else Vector2(t * .72, 0)), t * .07, Color(q[2]))
	var s := 16 * maxi(1, roundi(size.x / 260.0)); var L := ["Vire o celular", "O jogo é só deitado"] if mundo.toque else ["Alargue a janela", "O jogo é só deitado"]
	for i in 2: var w := fonte.get_string_size(L[i], 0, -1, s).x; P.draw_string(fonte, (c + Vector2(-w / 2, s * (1.2 + i * 1.6))).round(), L[i], 0, -1, s, Color("d3dcc0" if i == 0 else "d3b48a"))
func desenha() -> void:
	if em_pe: pede_virar(); return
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
		if carregando: escreve("Carregando o mapa antigo...", 61, 16, "d3b48a"); return
		for b in [["abre_cheia", "4a1a1c", "Jogar", 61], ["abre_assim", "333a3c", "Mapa antigo (cabana)", 120]]: P.draw_rect(area(b[0]), Color("17141f")); P.draw_rect(area(b[0]).grow(-3 * gi()), Color(b[1])); escreve(b[2], b[3], 16, "d3dcc0")
		return
	for i in 4: P.draw_rect(Rect2((8 + i * 11) * k, 8 * k, 10 * k, 7 * k), Color("17141f")); P.draw_rect(Rect2((9 + i * 11) * k, 9 * k, 8 * k, 5 * k), Color("934a4c" if i < h.vida else "333a3c"))
	var cheio := int((1 - h.rec / mundo.demora()) * mundo.pente()) if h.rec > 0 else int(h.tiros)
	if h.get("arma", 0) == 1: for i in 5: P.draw_rect(Rect2((8 + i * 8) * k, 18 * k, 7 * k, 9 * k), Color("17141f")); P.draw_rect(Rect2((9 + i * 8) * k, 19 * k, 5 * k, 5 * k), Color("9a3a30" if i < cheio else "333a3c")); P.draw_rect(Rect2((9 + i * 8) * k, 24 * k, 5 * k, 2 * k), Color("d3a85a" if i < cheio else "333a3c"))
	else: for i in 12: P.draw_rect(Rect2((8 + i * 4) * k, 18 * k, 4 * k, 9 * k), Color("17141f")); P.draw_rect(Rect2((9 + i * 4) * k, 19 * k, 2 * k, 7 * k), Color("d3b48a" if i < cheio else "333a3c"))
	texto(str(h.reserva), Vector2(70 * k, 27 * k))
	if mundo.comecou and fim < 0: var meta := mundo.laco.objetivo(); if meta != "": var tam := 16 * maxi(1, roundi(17 * ui / 16.0)); var larg := fonte.get_string_size(meta, 0, -1, tam).x; var yy := 20 * ui; P.draw_rect(Rect2((size.x - larg) * .5 - 8 * ui, yy - tam * .6, larg + 16 * ui, tam * 1.2), Color(.09, .08, .12, .75)); texto(meta, Vector2(size.x * .5, yy), "f0dcae")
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

	if mundo.dentro.escuro() > 0: P.draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, mundo.dentro.escuro()))
	if not mundo.dentro.ver.is_empty() and fim < 0: desenha_quadro(); return
	if recado > 0: texto("Este aparelho não deixa abrir em tela cheia.", Vector2(size.x / 2, 60 * ui))
	if fim >= 0: P.draw_rect(Rect2(Vector2.ZERO, size), Color("17141f", .8)); texto("Você morreu", size / 2 - Vector2(0, 46 * ui)); texto("%d zumbi%s" % [fim, " derrubado" if fim == 1 else "s derrubados"], size / 2); texto("Toque para jogar de novo", size / 2 + Vector2(0, 50 * ui), "d3b48a")
func desenha_cruz() -> void:
	if not cruz_viva(): return
	var P := cruzeta; var k := float(ponto); var h: Dictionary = mundo.h
	if h.dor > .55:                                  # levou mordida: a borda da tela fecha em vermelho
		var b := roundf((h.dor - .55) / .35 * 9) * k
		for r in [Rect2(0, 0, size.x, b), Rect2(0, size.y - b, size.x, b), Rect2(0, 0, b, size.y), Rect2(size.x - b, 0, b, size.y)]: P.draw_rect(r, Color("6a1a1c", .85))
	if h.morto <= 0 and h.mirar:
		var p: Vector2 = (mundo.alvo * float(fator)).round(); var a := (2 if h.quem else 4) + roundi(h.coice*4.0)
		var cor := Color("ff5a4c") if h.quem else Color("8b8f8a") if h.barrado else Color("fcccc5")      # vermelha: vai acertar. cinza: tem parede no meio
		for g in [[Color("17141f"), 1], [cor, 0]]: for q in [-a - 4, a + 1]: P.draw_rect(Rect2(p + Vector2(q - g[1], -g[1]) * k, Vector2(4 + 2 * g[1], 1 + 2 * g[1]) * k), g[0]); P.draw_rect(Rect2(p + Vector2(-g[1], q - g[1]) * k, Vector2(1 + 2 * g[1], 4 + 2 * g[1]) * k), g[0])
		var meio := p + Vector2(k, k) * .5; P.draw_circle(meio, k * 2.0, Color(1, .10, .06, .30), true, -1, true); P.draw_circle(meio, k * 1.0, Color("ff2a1c") if not h.barrado else cor, true, -1, true)      # o ponto do laser, no meio da cruz: a bala pega aqui
	if h.get("acertou", 0.0) > 0 and h.mirar:                    # marca de acerto em volta da mira
		var p: Vector2 = (mundo.alvo * float(fator)).round()
		for a in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			for j in 3: P.draw_rect(Rect2(p + a * (4 + j) * k, Vector2(k, k)), Color("e0474c"))
## Aparelho fraco: se o jogo não segura 42 quadros por segundo, a folha desce um degrau (720, 640, 540, 480 linhas; o último é a definição do PlayStation).
## Se descer não ajudar, o peso não está na tela: volta o degrau e para de mexer.
const LINHAS := [720, 640, 540, 480]
const LENTO := 1.0 / 42.0
var quadro_antes := 0; var degrau := 0; var conta_quadros := 0; var soma_tempo := 0.0; var media_antes := 0.0; var parou := false
func mede_ritmo(dt: float) -> void:
	if parou or em_pe or not mundo.comecou or dt > .5 or not OS.has_feature("web") and not teste_ritmo: return      # tranco de carregar sala não conta
	conta_quadros += 1
	if conta_quadros <= 45: return                                 # espera assentar
	soma_tempo += dt
	if conta_quadros < 150: return
	var media := soma_tempo / (conta_quadros - 45); conta_quadros = 0; soma_tempo = 0.0; mundo.fraco = mundo.fraco or media > .020
	if media_antes > 0.0 and media > media_antes * .93: degrau -= 1; parou = true; muda_linhas(); return
	if media <= LENTO: media_antes = 0.0; return
	if degrau == LINHAS.size() - 1: parou = true; return
	media_antes = media; degrau += 1; muda_linhas()
var teste_ritmo := false
func muda_linhas() -> void:
	if OS.has_feature("web"): JavaScriptBridge.eval("window.linhasJogo=%d" % LINHAS[degrau], true)
	tamanho()
