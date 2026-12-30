class_name Gente extends Node3D
## Pessoa de 1,78 m com 17 ossos numa malha só, mais as tiras de pano da roupa. O corpo vem de pessoa/modelo.py e o movimento é captura de gente de verdade (pessoa/movimento.py), 30 quadros por segundo.
enum {PELVE, BARRIGA, PEITO, PESCOCO, CABECA, BRACO_D, ANTE_D, MAO_D, BRACO_E, ANTE_E, MAO_E, COXA_D, CANELA_D, PE_D, COXA_E, CANELA_E, PE_E}
const PAI := [-1, 0, 1, 2, 3, 2, 5, 6, 2, 8, 9, 0, 11, 12, 0, 14, 15]
const EMENDA := .24                                              # segundos para passar de um movimento a outro
static var guardado := {}
var esq := Skeleton3D.new(); var corpo := MeshInstance3D.new(); var mat: ShaderMaterial; var jeito := randi() % 3
var lugar := []; var q := []; var fixo := []; var sobra := []; var alto := .95; var solto := Vector2.ZERO; var p_agora := Vector3.ZERO; var p_sobra := Vector3.ZERO; var nome := ""; var pede := ""; var mistura := 1.0
var punho: Basis; var cano: Vector3; var esquerda: Basis

static func abre(n: String) -> Dictionary:
	if not guardado.has(n):
		var f := FileAccess.open("res://gente/%s.dat" % n, FileAccess.READ)      # já montado por ferramentas/gente/prontos.gd
		guardado[n] = f.get_var() if f else JSON.parse_string(FileAccess.get_file_as_string("res://gente/%s.json" % n))
	return guardado[n]
var mov := "movimento"
var variante_zumbi := -1
var lado_manca := 1.0
var fase_peso := 0.0
var contato_soco := Vector3.INF
var braco_soco := 0
var fase_soco := -1.0
var contato_mordida := Vector3.INF
var fase_mordida := -1.0
func passada(n: String) -> float: return abre(mov)[n].passo                              # metros por ciclo (dois passos)
static func v3(a: Array, k := 0) -> Vector3: return Vector3(a[k], a[k + 1], a[k + 2])
func giros(n: String) -> Array:
	var c: Dictionary = abre("chute_cmu" if n == "chuta" else mov)[n]
	if not c.has("g"):
		var a: Array = c.q; var g := []
		for k in range(0, a.size(), 4): g.append(Quaternion(a[k], a[k + 1], a[k + 2], a[k + 3]).normalized())
		c.g = alisa(c, g) if n in ["parado", "mira"] else g
	return c.g
## Quem está parado não dá tranco: a gravação curta emenda o fim no começo sem salto. Cada quadro vira a média dos vizinhos, dando a volta.
static func alisa(c: Dictionary, g: Array) -> Array:
	var n := int(c.n); var liso := []; var y := []; var xz := []
	for a in n:
		var soma_y := 0.0; var soma_xz := Vector2.ZERO; var total := 0.0; var giro := []
		for k in 17: giro.append(Vector4.ZERO)
		for j in range(-15, 16):
			var b := posmod(a + j, n); var w := exp(-j * j / 50.0); total += w; soma_y += c.y[b] * w; soma_xz += Vector2(c.xz[b * 2], c.xz[b * 2 + 1]) * w
			for k in 17: var r: Quaternion = g[b * 17 + k]; var s := -w if r.dot(g[a * 17 + k]) < 0 else w; giro[k] += Vector4(r.x, r.y, r.z, r.w) * s
		y.append(soma_y / total); xz.append(soma_xz.x / total); xz.append(soma_xz.y / total)
		for k in 17: var v: Vector4 = giro[k].normalized(); liso.append(Quaternion(v.x, v.y, v.z, v.w))
	c.y = y; c.xz = xz; return liso
static func eixos(z: Vector3, cima: Vector3) -> Basis: z = z.normalized(); var x := cima.cross(z).normalized(); return Basis(x, z.cross(x), z)

func monta(tex: Texture2D, _magro := 1.0, com_arma := true, quem := "homem", variante := -1) -> void:
	var D := abre(quem); variante_zumbi = variante if quem == "zumbi" else -1
	lado_manca = -1.0 if variante_zumbi == 1 else 1.0
	if variante_zumbi >= 0: jeito = variante_zumbi % 3
	if variante_zumbi == 3: scale = Vector3(.95,.94,.95)
	if variante_zumbi == 4: scale = Vector3(.94,.97,.94)
	if quem not in ["homem", "zumbi"]: mov += "_" + quem
	add_child(esq); for k in 17: lugar.append(v3(D.juntas[k])); esq.add_bone(str(k)); if PAI[k] >= 0: esq.set_bone_parent(k, PAI[k])
	for k in 17: var t := Transform3D(Basis.IDENTITY, lugar[k] - (lugar[PAI[k]] if PAI[k] >= 0 else Vector3.ZERO)); esq.set_bone_rest(k, t); esq.set_bone_pose_position(k, t.origin); q.append(Quaternion.IDENTITY); fixo.append(Quaternion.IDENTITY)
	sobra = q.duplicate(); raiz = lugar[0]; for k in 17: mola.append(Vector3.ZERO); giro_v.append(Vector3.ZERO); ggiro.append(Quaternion.IDENTITY); gpos.append(lugar[k])
	for t in D.pano:
		var a := v3(t.a); var b := v3(t.p); var o := esq.get_bone_count(); esq.add_bone("pano%d" % o); esq.set_bone_parent(o, int(t.pai)); esq.set_bone_rest(o, Transform3D(Basis.IDENTITY, a - lugar[int(t.pai)])); esq.set_bone_pose_position(o, a - lugar[int(t.pai)]); pano.append({o = o, pai = int(t.pai), a = a - lugar[int(t.pai)], d = b - a, l = (b - a).length(), tipo = int(t.tipo), p = Vector3.INF, v = Vector3.ZERO})
	if com_arma: ferro = esq.get_bone_count(); esq.add_bone("ferrolho"); esq.set_bone_parent(ferro, MAO_D); esq.set_bone_rest(ferro, Transform3D.IDENTITY)
	var chave := "malha_%d" % variante_zumbi
	if not D.has(chave):
		if D.has("pronta_" + chave):
			var pronta := ArrayMesh.new()
			for a: Array in D["pronta_" + chave]: pronta.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			D[chave] = pronta
		else: D[chave] = malha(D, variante_zumbi, com_arma)
	corpo.mesh = D[chave]; mat = Mundo.material(tex, "zumbi" if variante_zumbi >= 0 else "gente"); if variante_zumbi >= 0: mat.set_shader_parameter("variante", variante_zumbi)
	if variante_zumbi > 0:
		corpo.set_surface_override_material(0, mat)
		var roupa := Mundo.material(Mundo.tex("homem"), "zumbi")
		roupa.set_shader_parameter("variante", variante_zumbi)
		roupa.set_shader_parameter("roupa_extra", true)
		corpo.set_surface_override_material(1, roupa)
	else: corpo.material_override = mat
	corpo.extra_cull_margin = 2; esq.add_child(corpo); corpo.skin = esq.create_skin_from_rest_transforms(); corpo.skeleton = NodePath("..")
	punho = eixos(v3(D.arma[1]), v3(D.arma[2])); esquerda = eixos(v3(D.esquerda[0]), v3(D.esquerda[1])); cano = v3(D.arma[0]) + punho * Vector3(0, .052, .175)
	if com_arma: pistola(v3(D.arma[0]))
# A malha original é mantida: os perfis conservam o esqueleto, as UVs e a topologia.
static func parte_zumbi(k: int) -> int:
	var t := k / 3
	if t < 560: return 1 # rosto
	if t < 919: return 2 # cabelo
	if t < 1087: return 3 # mãos
	if t < 1267: return 4 # botas
	if t < 1596: return 5 # camisa
	if t < 2015: return 6 # calça
	return 7 # braços expostos

static func forma_zumbi(p: Vector3, tipo: int, variante: int) -> Vector3:
	var q := p
	# Volume corporal diferente, com transição nas articulações e na cintura.
	var peito := smoothstep(1.12, 1.30, p.y) * (1.0 - smoothstep(1.43, 1.53, p.y))
	var tronco := 1.0 - smoothstep(.16, .32, absf(p.x))
	if tipo == 5 or tipo == 6:
		var largura := [-.055, .085, -.035, -.045, -.12][variante] as float
		q.x *= 1.0 + largura * peito * tronco
		q.z += (p.z - .025) * largura * peito * 1.4 * tronco
	if tipo == 1:
		var face := smoothstep(.055, .11, p.z)
		var bochecha := exp(-pow((absf(p.x) - .057) / .027, 2.0) - pow((p.y - 1.636) / .043, 2.0)) * face
		q.x -= signf(p.x) * bochecha * [.007, .005, .010, .004, .012][variante]
		q.z -= bochecha * [.007, .004, .012, .004, .015][variante]
		var queixo := exp(-pow((p.y - 1.566) / .026, 2.0)) * face
		q.y -= queixo * [.004, .002, .006, .003, .009][variante]
		q.x += queixo * [.003, -.005, .004, .002, -.005][variante]
	if variante == 3:
		# Silhueta e cabelo distintos sem alterar a hierarquia de ossos.
		if tipo == 1:
			var jaw := smoothstep(1.62,1.56,p.y) * smoothstep(.055,.1,p.z)
			q.x *= 1.0-.09*jaw
		if tipo == 2:
			var costas := 1.0-smoothstep(.018,.095,p.z)
			var parte_baixa := 1.0-smoothstep(1.66,1.77,p.y)
			q.y -= .22*costas*parte_baixa
			q.x *= 1.08
		if tipo in [5,6]:
			var cintura := exp(-pow((p.y-1.11)/.13,2.0))
			var quadril := exp(-pow((p.y-.94)/.145,2.0))
			q.x *= 1.0-.13*cintura*tronco+.14*quadril*tronco
			q.z += .017*peito*tronco*smoothstep(.04,.13,p.z)
	if tipo == 4 and (variante == 3 or (variante == 2 and p.x<0.0)):
		var cx := -.19 if p.x<0 else .19
		var frente := smoothstep(.08,.20,p.z)
		var lateral := absf(p.x-cx)
		q.x = cx+(p.x-cx)*lerpf(.90,.82,frente)
		q.y = maxf(.005,p.y-.010)*(1.0-.25*frente)
		q.z = p.z - .022*frente*(lateral/.065)
	if tipo == 7 and variante != 0:
		# Volume discreto das mangas; a máscara some antes do punho.
		var manga := 1.0 - smoothstep(.44 if variante == 1 else .32, .49 if variante == 1 else .38, absf(p.x))
		q.z += (p.z - .06) * .055 * manga
	return q

static func malha(D: Dictionary, variante := -1, heroi := false) -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); var n: int = D.v.size() / 3
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var C := PackedColorArray(); C.resize(n); C.fill(Color.WHITE)
	var B := PackedInt32Array(D.b); var W := PackedFloat32Array(D.w)
	for k in n:
		var pos := v3(D.v, k * 3); var normal := v3(D.n, k * 3)
		if variante >= 0:
			var tipo := parte_zumbi(k)
			# Cor codifica posição de repouso e peça para o material de tecido/pele.
			var material_tipo := 8 if tipo == 4 and (variante == 3 or (variante == 2 and pos.x < 0.0)) else tipo
			C[k] = Color((pos.x + .65) / 1.3, pos.y / 1.85, (pos.z + .2) / .65, material_tipo / 8.0)
			pos = forma_zumbi(pos, tipo, variante)
		elif heroi and absf(pos.x) < .29 and pos.y > .82 and pos.y < 1.16:
			# Cintura comum a calça, camisa e casaco: mistura contínua pelve/abdômen.
			var f := smoothstep(.82, .96, pos.y) * (1.0 - smoothstep(1.08, 1.16, pos.y)) * (1.0 - smoothstep(.22, .29, absf(pos.x)))
			var pesos := {}
			for j in 4:
				var osso := B[k * 4 + j]; pesos[osso] = pesos.get(osso, 0.0) + W[k * 4 + j] * (1.0 - f * .90) * (.45 if osso >= 17 else 1.0)
			var abdomen := smoothstep(.96, 1.13, pos.y) * .65
			pesos[PELVE] = pesos.get(PELVE, 0.0) + f * .90 * (1.0 - abdomen)
			pesos[BARRIGA] = pesos.get(BARRIGA, 0.0) + f * .90 * abdomen
			var ossos := pesos.keys(); ossos.sort_custom(func(x, y): return pesos[x] > pesos[y])
			var total := 0.0
			for j in mini(4, ossos.size()): total += pesos[ossos[j]]
			for j in 4:
				B[k * 4 + j] = ossos[j] if j < ossos.size() else 0
				W[k * 4 + j] = pesos[ossos[j]] / maxf(total, .001) if j < ossos.size() else 0.0
		V.append(pos); N.append(normal); U.append(Vector2(D.uv[k * 2], D.uv[k * 2 + 1]))
	var indices := PackedInt32Array()
	for i in range(0, D.i.size(), 3):
		var tipo := parte_zumbi(i) if variante >= 0 else 0
		# Casaco fechado substitui as mangas e camisa da malha antiga.
		if variante == 1 and tipo in [5, 7]: continue
		if tipo==4 and (variante==3 or (variante==2 and v3(D.v,i*3).x<0.0)): continue
		indices.append(D.i[i]); indices.append(D.i[i+1]); indices.append(D.i[i+2])
	# Substitui a bota por geometria de pé com cinco dedos, não pela sua cor.
	if variante in [2,3]:
		var lados := [-1] if variante==2 else [-1,1]
		for lado: int in lados:
			var pe := pe_descalco(lado,V.size(),Vector2(D.uv[919*6],D.uv[919*6+1]))
			V.append_array(pe.v); N.append_array(pe.n); U.append_array(pe.uv)
			C.append_array(pe.c); B.append_array(pe.b); W.append_array(pe.w); indices.append_array(pe.i)
	a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N; a[Mesh.ARRAY_TEX_UV] = U; a[Mesh.ARRAY_COLOR] = C; a[Mesh.ARRAY_BONES] = B; a[Mesh.ARRAY_WEIGHTS] = W; a[Mesh.ARRAY_INDEX] = indices
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	if variante in [1,2,3,4]: m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, veste_zumbi(variante))
	return m

# Pé humano low-poly: calcanhar estreito, peito do pé e cinco dedos arredondados.
static func pe_descalco(l: int, inicio: int, uv: Vector2) -> Dictionary:
	var V:=PackedVector3Array(); var N:=PackedVector3Array(); var U:=PackedVector2Array()
	var C:=PackedColorArray(); var B:=PackedInt32Array(); var W:=PackedFloat32Array(); var I:=PackedInt32Array()
	var c := float(l)*.19
	var formas := [[[-.052,.055,.025,.035],[-.026,.058,.041,.046],[.046,.052,.044,.040],[.115,.039,.048,.029],[.174,.028,.045,.022],[.195,.026,.036,.017]]]
	# Cada dedo é um volume unido à frente do pé; o hálux é maior.
	for dedo in 5:
		var dx := float(l)*(-.036+dedo*.018)
		var largura := .012 if dedo==0 else .0085
		var z := .235-dedo*.009
		formas.append([[.165,.027,largura,.018,dx],[.184,.026,largura,.017,dx],[z-.009,.023,largura*.78,.013,dx],[z,.023,.002,.003,dx]])
	for forma in formas:
		var base := V.size()+inicio
		for r in forma.size():
			var f: Array=forma[r]
			for k in 8:
				var ang:=TAU*k/8.0
				var p:=Vector3(c+(float(f[4]) if f.size()>4 else 0.0)+cos(ang)*float(f[2]),maxf(.004,float(f[1])+sin(ang)*float(f[3])),float(f[0]))
				V.append(p); N.append(Vector3(cos(ang),sin(ang),0).normalized()); U.append(uv)
				C.append(Color((p.x+.65)/1.3,p.y/1.85,(p.z+.2)/.65,1))
				B.append_array(PackedInt32Array([PE_D if l<0 else PE_E,CANELA_D if l<0 else CANELA_E,0,0]))
				var w:=smoothstep(.065,.14,p.y); W.append_array(PackedFloat32Array([1.0-w,w,0,0]))
		for r in forma.size()-1:
			for k in 8:
				var aa: int=base+r*8+k; var bb: int=base+r*8+(k+1)%8; var cc: int=aa+8; var dd: int=bb+8
				I.append_array(PackedInt32Array([aa,bb,cc,bb,dd,cc]))
		for k in range(1,7): I.append_array(PackedInt32Array([base,base+k,base+k+1,base+(forma.size()-1)*8,base+(forma.size()-1)*8+k+1,base+(forma.size()-1)*8+k]))
	return {v=V,n=N,uv=U,c=C,b=B,w=W,i=I}

# Roupa de verdade de outro corte, extraída da malha CC0 já presente no projeto.
# Casaco comprido (mangas fechadas) e colete (torso sem as mangas do casaco).
static func veste_zumbi(variante: int) -> Array:
	var D := abre("homem")
	var a := []; a.resize(Mesh.ARRAY_MAX)
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array()
	var C := PackedColorArray(); var B := PackedInt32Array(); var W := PackedFloat32Array(); var I := PackedInt32Array()
	var fim := 2152 if variante == 1 else 2022
	for tri in range(1263, fim):
		var pos0 := v3(D.v, tri * 9); var pos1 := v3(D.v, tri * 9 + 3); var pos2 := v3(D.v, tri * 9 + 6)
		var centro := (pos0 + pos1 + pos2) / 3.0
		if variante in [2,3,4] and (absf(centro.x) > .209 or (absf(centro.x) > .18 and centro.y < 1.36)): continue
		for j in 3:
			var k := tri * 3 + j
			var pos := v3(D.v, k*3); var normal := v3(D.n, k*3); var original := pos
			# Diferencia as silhuetas e as barras: não troca só cor.
			if tri < 2022:
				var barra := 1.0 - smoothstep(.92, 1.13, pos.y)
				if variante == 1:
					pos.y -= barra * (.045 + .025 * sin(pos.x * 25.0 + pos.z * 11.0))
					pos.x *= 1.035
					pos.z *= 1.04
				else:
					pos.y += barra * (.065 + .034 * sin(pos.x * 38.0 + pos.z * 20.0))
					pos.x *= 1.065; pos.z *= 1.075
					if variante == 3: pos.x *= 1.0-.09*exp(-pow((pos.y-1.1)/.13,2.0)); pos.y += barra*.04
					if variante == 4: pos.x *= .94; pos.y += barra*.025
			I.append(V.size()); V.append(pos); N.append(normal); U.append(Vector2(D.uv[k*2],D.uv[k*2+1]))
			C.append(Color((original.x + .65)/1.3, original.y/1.85, (original.z+.2)/.65, .625))
			# O zumbi não tem os ossos de tecido do herói; prenda a barra na pelve.
			var pesos := {}
			for b in 4:
				var osso: int = D.b[k*4+b]
				if osso >= 17: osso = PELVE
				pesos[osso] = pesos.get(osso,0.0) + D.w[k*4+b]
			var ossos := pesos.keys(); ossos.sort_custom(func(x,y): return pesos[x] > pesos[y])
			var total := 0.0
			for b in ossos: total += pesos[b]
			for b in 4:
				B.append(ossos[b] if b < ossos.size() else 0)
				W.append(pesos[ossos[b]] / maxf(total,.001) if b < ossos.size() else 0.0)
	if variante==3:
		# Saia curta de tecido gasto, sobre a roupa original, com barra irregular.
		var inicio := V.size()
		var tex_uv := Vector2(D.uv[1400*6],D.uv[1400*6+1])
		for r in 3:
			for j in 14:
				var ang := TAU*j/14.0
				var rx := [.215,.25,.29][r] as float
				var rz := [.12,.15,.18][r] as float
				var pos := Vector3(cos(ang)*rx,[1.01,.86,.69][r]+(sin(ang*5.0)*.027 if r==2 else 0.0),.025+sin(ang)*rz)
				V.append(pos); N.append(Vector3(cos(ang),.10,sin(ang)).normalized()); U.append(tex_uv)
				C.append(Color((pos.x+.65)/1.3,pos.y/1.85,(pos.z+.2)/.65,.625))
				B.append_array(PackedInt32Array([PELVE,COXA_D if pos.x<0 else COXA_E,0,0]))
				var w := float(r)*.17
				W.append_array(PackedFloat32Array([1.0-w,w,0,0]))
		for r in 2:
			for j in 14:
				var aa:=inicio+r*14+j; var bb:=inicio+r*14+(j+1)%14
				I.append_array(PackedInt32Array([aa,bb,aa+14,bb,bb+14,aa+14]))
	a[Mesh.ARRAY_VERTEX]=V; a[Mesh.ARRAY_NORMAL]=N; a[Mesh.ARRAY_TEX_UV]=U; a[Mesh.ARRAY_COLOR]=C
	a[Mesh.ARRAY_BONES]=B; a[Mesh.ARRAY_WEIGHTS]=W; a[Mesh.ARRAY_INDEX]=I
	return a

## Pistola presa na mão. z = para onde o cano olha, y = para cima, origem no meio do punho fechado. Medidas de uma pistola 9 mm.
func pistola(o: Vector3) -> void:
	var m := Malha.new(); var aco := Color("4b4e59"); var escuro := Color("26262e"); var claro := Color("7d828c"); var R := Rect2(0, 0, 1, 1)
	m.caixa(Vector3(-.013, .036, -.030), Vector3(.013, .068, .160), R, aco); m.caixa(Vector3(-.003, .068, .145), Vector3(.003, .076, .153), R, claro); m.caixa(Vector3(-.008, .068, -.028), Vector3(.008, .075, -.020), R, claro); var c1 := m.v.size(); m.caixa(Vector3(-.0115, .020, -.018), Vector3(.0115, .036, .140), R, escuro); m.caixa(Vector3(-.006, .046, .160), Vector3(.006, .058, .175), R, escuro)
	m.caixa(Vector3(-.005, -.006, .078), Vector3(.005, -.001, .040), R, escuro); m.caixa(Vector3(-.005, -.006, .074), Vector3(.005, .022, .080), R, escuro)
	var c0 := m.v.size(); m.caixa(Vector3(-.0135, -.072, -.024), Vector3(.0135, .026, .022), R, escuro)
	for k in m.v.size():
		var p := m.v[k]; m.c[k] = (claro if m.n[k].y > .5 else aco) if k < c0 and p.y > .035 else escuro
		if k >= c0: p.z -= (.026 - p.y) * .28
		m.v[k] = o + punho * p; m.n[k] = punho * m.n[k]; m.b[k * 4] = ferro if k < c1 else MAO_D
	punho_o = o; var i := Image.create(1, 1, false, Image.FORMAT_RGB8); i.fill(Color.WHITE); var a := MeshInstance3D.new(); revolver = a; a.mesh = m.pronta(true); a.material_override = Mundo.material(ImageTexture.create_from_image(i), "gente"); a.extra_cull_margin = 2; esq.add_child(a); a.skin = corpo.skin; a.skeleton = NodePath("..")

var punho_o := Vector3.ZERO; var revolver: MeshInstance3D; var doze: BoneAttachment3D; var arma := 0
## 0 = pistola, 1 = calibre 12. A 12 é uma peça dura presa na mão direita.
func segura(k: int) -> void:
	arma = k
	if k == 1 and doze == null:
		doze = BoneAttachment3D.new(); esq.add_child(doze); doze.bone_idx = MAO_D; var o := MeshInstance3D.new(); o.mesh = load("res://arte/dentro/doze_mao.res"); doze.add_child(o); o.transform = Transform3D(punho, punho_o - lugar[MAO_D]) * Transform3D(Basis.IDENTITY, Vector3(0, -.015, .11)); o.extra_cull_margin = 2
		for s in o.mesh.get_surface_count(): var mt := Mundo.material(load("res://arte/dentro/%s.png" % o.mesh.surface_get_name(s)), "gente"); mt.set_shader_parameter("tom", Vector3(2.1, 2.1, 2.1)); o.set_surface_override_material(s, mt)
	if doze: doze.visible = k == 1
	revolver.visible = k == 0

# ---------- pose
func toca(n: String, f: float, laco := true) -> void:                       # f = de 0 a 1 no movimento
	pede = n
	var c: Dictionary = abre("chute_cmu" if n == "chuta" else mov)[n]; var g := giros(n); var t: int = c.n; var x := fposmod(f, 1) * t if laco else clampf(f, 0, 1) * (t - 1); var a := int(x) % t; var b := (a + 1) % t if laco else mini(a + 1, t - 1); var u := x - int(x)
	for k in 17: fixo[k] = (g[a * 17 + k] as Quaternion).slerp(g[b * 17 + k], u)
	alto = lerpf(c.y[a], c.y[b], u); solto = Vector2(lerpf(c.xz[a * 2], c.xz[b * 2], u), lerpf(c.xz[a * 2 + 1], c.xz[b * 2 + 1], u))
	if mov != "movimento" and n != "cai": soma(CABECA, -13)                       # o outro homem tem o pescoço caído para a frente
func soma(o: int, x: float, y := 0.0, z := 0.0) -> void: fixo[o] = fixo[o] * Quaternion.from_euler(Vector3(deg_to_rad(x), deg_to_rad(y), deg_to_rad(z)))
func gira_de(o: int) -> Quaternion:
	var r := Quaternion.IDENTITY
	while o >= 0: r = fixo[o] * r; o = PAI[o]
	return r
func onde(o: int) -> Vector3: return raiz if o == 0 else onde(PAI[o]) + gira_de(PAI[o]) * (lugar[o] - lugar[PAI[o]])
func poe(o: int, r: Quaternion, k: float) -> void: fixo[o] = (fixo[o] as Quaternion).slerp((gira_de(PAI[o]).inverse() * r).normalized(), k)      # r = giro no espaço do corpo
## Braço (l = -1 direito, 1 esquerdo): punho no ponto t do espaço do corpo, cotovelo para o lado de polo, mao = giro da mão.
func braco(l: int, t: Vector3, polo: Vector3, mao: Quaternion, k := 1.0) -> void:
	var o: int = BRACO_D if l < 0 else BRACO_E; var s := onde(o); var a: Vector3 = lugar[o + 1] - lugar[o]; var b: Vector3 = lugar[o + 2] - lugar[o + 1]; var A := a.length(); var B := b.length(); var d := t - s; var D := clampf(d.length(), .08, A + B - .004); d = d.normalized()
	var p := (polo - d * polo.dot(d)).normalized(); var w := acos(clampf((A * A + D * D - B * B) / (2 * A * D), -1, 1)); var e := d * cos(w) * A + p * sin(w) * A; var f := d * D - e; var n0 := a.cross(b).normalized(); var n := e.cross(f).normalized()
	var F := func(v: Vector3, m: Vector3) -> Basis: v = v.normalized(); return Basis(v, m, v.cross(m))
	poe(o, Quaternion((F.call(e, n) * F.call(a, n0).inverse()).orthonormalized()), k); poe(o + 1, Quaternion((F.call(f, n) * F.call(b, n0).inverse()).orthonormalized()), k); poe(o + 2, mao, k)

func parado(t: float) -> void: toca("parado", t * 30 / abre(mov).parado.n * .4); soma(PESCOCO, -10); soma(CABECA, -14)
func anda(f: float) -> void: toca("anda", f); soma(CABECA, -8)
func corre(f: float) -> void: toca("corre", f); soma(CABECA, -7)
## Parado com a arma na mão: perna aberta, joelho dobrado, peso na frente.
func firma(t: float) -> void: toca("mira", t * 30 / abre(mov).mira.n * .6)
## Anda mirando: as pernas vão para o lado do passo e o tronco fica no alvo.
func ronda(f: float, lado: float) -> void: toca("devagar", f); vira = lerp_angle(vira, lado, .15); fixo[PELVE] = Quaternion(Vector3.UP, vira) * fixo[PELVE];
var vira := 0.0
## O tiro chuta a mão: a arma sobe, volta e passa um pouco do ponto antes de parar. O ferrolho corre junto.
var coice := 0.0; var coice_v := 0.0; var torto := 0.0; var ferro := -1; var ferrolho := 0.0; var vazia := false
func tiro() -> void: coice += .30; coice_v += 30; torto = randf_range(-.07, .05); ferrolho = 1.0; tranco(PEITO, -global_transform.basis.z, 4.2); tranco(CABECA, -global_transform.basis.z, 2.2); assenta(.25)
## Pistola nas duas mãos; ponto = alvo no espaço do mundo; k = quanto a arma já subiu; carga = de 0 a 1 na troca do pente
func aponta(ponto: Vector3, carga: float, k := 1.0) -> void: mira = [ponto, carga, k]
func levanta(ponto: Vector3, carga: float, k: float) -> void:
	var recuo := coice
	k = smoothstep(0, 1, k); var a := esq.global_transform.affine_inverse() * ponto; var d0: Vector3 = a - onde(PESCOCO); var plano := atan2(-d0.y, Vector2(d0.x, d0.z).length()); var rumo := atan2(d0.x, d0.z)
	poe(BARRIGA, Quaternion.from_euler(Vector3(.05 + plano * .15, rumo - .12, 0)), k * .85); poe(PEITO, Quaternion.from_euler(Vector3(.09 + plano * .35 - recuo * .10, rumo - (.62 if arma == 1 else .22), 0)), k); poe(PESCOCO, Quaternion.from_euler(Vector3(.10 + plano * .5, rumo, 0)), k); poe(CABECA, Quaternion.from_euler(Vector3(.06 + plano * .8, rumo, -.05)), k)
	var piv := onde(PESCOCO) + Vector3(0, .055 - (.075 if arma == 1 else 0.0), 0); var d := (a - piv).normalized(); var x := Vector3.UP.cross(d).normalized(); var m := piv + d * ((.34 if arma == 1 else .50) - .09 * recuo) - x * (.10 if arma == 1 else .03) + Vector3(0, .035 * recuo, 0)
	var B := eixos(a - (m + eixos(a - m, Vector3.UP) * Vector3(0, .052, 0)), Vector3.UP); var ar := .0022 + .007 * folego + .0025 * minf(1, vel.length())
	B = Basis(B.x, -recuo * .30 + ar * (sin(tempo * 1.7) + .6 * sin(tempo * 4.1))) * Basis(Vector3.UP, recuo * torto + ar * (sin(tempo * 1.13 + 1) + .5 * sin(tempo * 3.3))) * B      # respiração e cansaço balançam a mão
	var tr := sin(clampf(carga / .9, 0, 1) * PI) if carga > 0 else 0.0; if tr > 0: m += Vector3(0, -.10, 0) * tr - d * .12 * tr; B = Basis(B.x, -.35 * tr) * Basis(B.z, -.55 * tr) * B
	var mao := B * punho.inverse(); braco(-1, m - mao * (cano - punho * Vector3(0, .052, .175) - lugar[MAO_D]), Vector3(-.55, -1, -.1), Quaternion(mao.orthonormalized()), k)
	var E := eixos(B * Vector3(-.45, .12, 1), B * Vector3(.25, 1, 0)); var me := m + (B * Vector3(.03, -.075, .33) if arma == 1 else B * Vector3(.055, -.022, -.050)); if carga > 0: me = me.lerp(onde(PELVE) + gira_de(PELVE) * Vector3(.20, .06, .06), smoothstep(.08, .34, carga) * (1 - smoothstep(.46, .66, carga)))      # a mão busca o pente no cinto e volta
	braco(1, me, Vector3(.75, -1, -.1), Quaternion((E * esquerda.inverse()).orthonormalized()), k)
func boca() -> Vector3: return esq.global_transform * esq.get_bone_global_pose(MAO_D) * ((cano if arma == 0 else punho_o + punho * Vector3(0, .030, .85)) - lugar[MAO_D])
## u de 0 a 1. qual 0: direto de esquerda; 1: coronhada de direita
func soco(u: float, qual: int) -> void:
	var f := lerpf(0.0,.25,smoothstep(0.0,.24,u)) if u < .24 else lerpf(.25,.59,smoothstep(.24,.43,u)) if u < .43 else lerpf(.59,1.0,smoothstep(.43,1.0,u))
	toca("soco%d" % qual, f, false); solto = Vector2.ZERO
	braco_soco = 1 if qual == 0 else -1; fase_soco = u
	var anticipa := sin(PI * clampf(u / .27,0,1))
	var estende := smoothstep(.22,.40,u) * (1.0-smoothstep(.48,.80,u))
	soma(PELVE, 1, -braco_soco * (anticipa * 7 - estende * 8), 0)
	soma(BARRIGA, 4 * estende, -braco_soco * (anticipa * 12 - estende * 13))
	soma(PEITO, 6 * estende, -braco_soco * (anticipa * 15 - estende * 18))
	soma(CABECA, -6 * estende); alto -= .025 * (anticipa + estende)

# Alvo do punho na superfície, e extensão rápida mesmo sem alvo.
func limita_soco() -> void:
	if fase_soco < 0: return
	var u := fase_soco; fase_soco = -1
	var o := BRACO_E if braco_soco > 0 else BRACO_D
	var mao := onde(o+2); var cotovelo := onde(o+1); var ombro := onde(o)
	var estende := smoothstep(.22,.41,u) * (1.0-smoothstep(.46,.74,u))
	var alvo := Vector3(braco_soco*.085, 1.34 if braco_soco > 0 else 1.48, .63)
	if contato_soco != Vector3.INF:
		var centro := global_transform.affine_inverse() * contato_soco
		var d := Vector2(centro.x,centro.z).normalized()
		if d.length_squared() < .01: d = Vector2(0,1)
		alvo = Vector3(centro.x-d.x*.37, alvo.y, centro.z-d.y*.37)
		var v := Vector2(mao.x-centro.x,mao.z-centro.z)
		if mao.y > .88 and mao.y < 1.85 and v.dot(-d) < .37 and absf(v.cross(d)) < .36:
			estende = maxf(estende, .90)
	contato_soco = Vector3.INF
	if estende > .01:
		var polo := cotovelo - ombro
		if polo.length_squared() < .02: polo = Vector3(braco_soco*.8,-.6,0)
		braco(braco_soco, mao.lerp(alvo,estende), polo, gira_de(o+2), 1.0)

# Chute frontal de empurrão: pernas em poses anatômicas explícitas (joelho recolhido, extensão, pé diagonal).
# O movimento de braços deriva da captura CMU 135_04.
# O movimento horizontal é tratado pelo controlador com colisão.
var apoio := Vector3.ZERO
func chuta(u: float) -> Vector2:
	# Guarda da captura, pernas resolvidas separadamente no espaço da pelve.
	toca("chuta",u,false)
	if nome!="chuta":
		apoio = Vector3(.18,.078,.03)
	var carga := smoothstep(0,.20,u)*(1.0-smoothstep(.70,.98,u))
	var recolhe := smoothstep(.06,.31,u)*(1.0-smoothstep(.68,.94,u))
	var golpe := smoothstep(.31,.465,u)*(1.0-smoothstep(.50,.68,u))
	var avanco := .14*golpe
	alto = lerpf(alto,.965-.012*golpe,carga)
	solto = Vector2(.103*carga,0)
	raiz = Vector3(solto.x,alto,lugar[0].z)
	poe(PEITO,Quaternion(Vector3.RIGHT,deg_to_rad(-17.0)),golpe)
	poe(CABECA,Quaternion.IDENTITY,golpe)
	var pe_base := apoio-Vector3(0,0,avanco)
	perna(1,pe_base,Vector3(.16,0,1),Quaternion(Vector3.UP,.46*golpe),carga)
	var quadril := onde(COXA_D)
	var camara := quadril+Vector3(-.025,-.365,.39)
	var esticado := quadril+Vector3(-.015,.085,.90)
	var alvo := camara.lerp(esticado,golpe)
	var pe := Quaternion(Vector3.RIGHT,deg_to_rad(12.0-74.0*golpe))
	perna(-1,alvo,Vector3(0,1,.40),pe,recolhe)
	return Vector2(0,avanco)
func ponta_chute() -> Vector3:
	return onde(PE_D)-raiz+Vector3(lugar[0].x,alto,lugar[0].z)+gira_de(PE_D)*Vector3(0,-.035,.14)

func perna(l: int, t: Vector3, polo: Vector3, pe: Quaternion, k := 1.0) -> void:
	var o := COXA_D if l < 0 else COXA_E
	var s := onde(o); var a: Vector3 = lugar[o+1]-lugar[o]; var b: Vector3 = lugar[o+2]-lugar[o+1]
	var A := a.length(); var B := b.length(); var d := t-s; var D := clampf(d.length(),.10,A+B-.0025)
	if d.length_squared() < .0001: return
	d = d.normalized(); var p := polo-d*polo.dot(d)
	if p.length_squared()<.001: p = Vector3.RIGHT
	p = p.normalized()
	var w := acos(clampf((A*A+D*D-B*B)/(2*A*D),-1,1))
	var e := d*cos(w)*A + p*sin(w)*A; var f := d*D-e
	# Arcos mínimos preservam a orientação lateral e evitam torção da canela.
	poe(o,Quaternion(a.normalized(),e.normalized()),k)
	poe(o+1,Quaternion(b.normalized(),f.normalized()),k)
	poe(o+2,pe,k)

# Mordida: antecipa a cabeça, projeta o tronco e recolhe. Nenhum avanço por dentro.
func morde(u: float, t: float, contato: Vector3) -> void:
	toca("parado", t*.18); pede = "morde"
	fase_mordida = u; contato_mordida = contato
	var a := smoothstep(.0,.24,u)*(1.0-smoothstep(.28,.42,u))
	var b := smoothstep(.24,.46,u)*(1.0-smoothstep(.57,.83,u))
	alto -= .035*a+.025*b; solto = Vector2.ZERO
	soma(BARRIGA,-8*a+24*b,0,4*lado_manca)
	soma(PEITO,-9*a+24*b,0,-4*lado_manca)
	soma(PESCOCO,-18*a+8*b); soma(CABECA,-20*a-4*b)
	soma(COXA_D,-8*a); soma(COXA_E,-5*a)

func limita_mordida() -> void:
	if fase_mordida < 0 or contato_mordida == Vector3.INF: return
	var u := fase_mordida; fase_mordida = -1
	var c := global_transform.affine_inverse()*contato_mordida; contato_mordida = Vector3.INF
	var alvo := Vector2(c.x,c.z)
	var contato := smoothstep(.30,.45,u)*(1.0-smoothstep(.56,.69,u))
	# Leva a boca ao plano próximo do peito, não apenas os braços.
	if contato>.1:
		for i in 5:
			var boca0 := onde(CABECA)+gira_de(CABECA)*Vector3(0,-.048,.104)
			var cab0 := onde(CABECA); var peito0 := onde(PEITO)
			if Vector2(boca0.x,boca0.z).distance_to(alvo)<=.28 or Vector2(cab0.x,cab0.z).distance_to(alvo)<.33 or Vector2(peito0.x,peito0.z).distance_to(alvo)<.50: break
			soma(BARRIGA,4.0*contato); soma(PEITO,3.0*contato)
	# A caixa dos pés sozinha não impede que o peito e a cabeça atravessem.
	for i in 7:
		var p := onde(PEITO); var cab := onde(CABECA)
		if Vector2(p.x,p.z).distance_to(alvo)>=.48 and Vector2(cab.x,cab.z).distance_to(alvo)>=.31: break
		for o in [PELVE,BARRIGA,PEITO,PESCOCO,CABECA]:
			fixo[o] = (fixo[o] as Quaternion).slerp(Quaternion.IDENTITY,.28)
	if contato>.01:
		var cab := onde(CABECA)
		var d0 := (c-cab).normalized()
		if absf(d0.y)<.94: poe(CABECA,Quaternion(eixos(d0,Vector3.UP).orthonormalized()),contato)
	var pega := smoothstep(.12,.39,u)*(1.0-smoothstep(.55,.86,u))
	var d := alvo.normalized(); var lateral := Vector2(-d.y,d.x)
	for l in [-1,1]:
		var p: Vector2 = alvo-d*.32+lateral*float(l)*.18
		braco(l,Vector3(p.x,1.35+float(l)*.055,p.y),Vector3(float(l)*.7,-.7,0),Quaternion.from_euler(Vector3(-.35,-float(l)*.45,0)),pega)

func arrasta(f: float, t: float, bote: float, perto := 0.0, quieto := false) -> void:         # zumbi: cada um tem o seu jeito de andar; perto da presa os braços sobem, cada um no seu tempo
	if quieto: toca("parado", t * .22); soma(BARRIGA, 13, 0, 5 * sin(t * .5)); soma(PEITO, 9, 6 * sin(t * .37)); soma(COXA_D, -5); soma(COXA_E, -9)
	else:
		# Reutiliza o ciclo capturado, dilatando um apoio sem alterar sua distância total.
		var f2 := f + lado_manca * .044 * sin(f * TAU) + .013 * sin(f * TAU * 2.0)
		toca("zumbi%d" % jeito, f2)
		if variante_zumbi >= 0:
			var passo := sin(f2 * TAU)
			var apoio := cos(f2 * TAU)
			alto -= .016 + .017 * pow(absf(apoio), 3.0)
			solto.x += lado_manca * .025 * apoio
			soma(PELVE, 2.0 * passo, 2.0 * apoio, lado_manca * 3.0 * apoio)
			soma(COXA_D if lado_manca > 0 else COXA_E, 5.0 * maxf(0.0, passo))
			fase_peso = f2
	if variante_zumbi >= 0:
		soma(BARRIGA, 5.0 + (11.0 if variante_zumbi==4 else variante_zumbi*1.5), 0.0, lado_manca * 4.0)
		soma(PEITO, 11.0 if variante_zumbi==4 else 4.0, lado_manca * 5.0, -lado_manca * 7.0)
		soma(CABECA, -4.0, lado_manca * 7.0, lado_manca * (9.0 + minf(3.0,variante_zumbi) * 2.0))
		soma(BRACO_D, 7.0, 0.0, -lado_manca * 6.0)
		soma(BRACO_E, -4.0, 0.0, -lado_manca * 4.0)
	var k := sin(clampf(bote, 0, 1) * PI); soma(PESCOCO, -10 - 12 * perto); soma(CABECA, -14 - 12 * perto + 5 * sin(t * 1.3), 9 * sin(t * .7 + 1), 12 * sin(t * .43))
	soma(BARRIGA, 20 * k); soma(PEITO, 12 * k); soma(CABECA, -26 * k); var o := onde(PESCOCO)
	for l: int in [-1, 1]:
		var b := maxf(k, perto * (.55 + .30 * sin(t * 1.9 + l * 1.4))); if b < .02: continue
		braco(l, o + Vector3((.15 + .05 * sin(t * 2.3 + l)) * l, -.14 + .10 * sin(t * 1.6 + l * 2) + .12 * k, .44 + .08 * k), Vector3(.7 * l, -.8, 0), Quaternion.from_euler(Vector3(-.5, .75 * -l, 0)), b)

# ---------- física do corpo
var raiz := Vector3(0, .95, 0); var mira := []; var mola := []; var giro_v := []; var ggiro := []; var gpos := []; var pano := []; var tempo := randf() * 50; var folego := 0.0; var sopro := randf() * TAU; var firme := 1.0
var onde_estava := Vector3.INF; var vel := Vector3.ZERO; var acel := Vector3.ZERO; var tomba := Vector3.ZERO; var baque := 0.0; var baque_v := 0.0
const DOBRA := [.12, .24, .28, .30, .45, .42, .50, .50, .42, .50, .50, .1, .1, .1, .1, .1, .1]      # até onde a pancada entorta cada junta
const DURO := [260., 150., 130., 120., 110., 80., 70., 90., 80., 70., 90., 300., 300., 300., 300., 300., 300.]
## Pancada num osso: d = para onde o golpe empurra (no mundo), f = força. O giro passa para os vizinhos e volta sozinho.
func tranco(o: int, d: Vector3, f: float) -> void:
	var l := global_transform.basis.inverse() * d; var e := Vector3.UP.cross(l) * f; var lado := {BRACO_D: 1.0, ANTE_D: 1.0, BRACO_E: -1.0, ANTE_E: -1.0}.get(o, 0.0) as float
	e.y += lado * f * absf(l.z) * signf(-l.z) * -1.0
	for k in COXA_D:
		var j := longe_de(k, o); if j < 0: j = longe_de(o, k)
		if j >= 0: giro_v[k] += (ggiro[k] as Quaternion).inverse() * e * pow(.58, j) * (.4 if k == PELVE else 1.0)
func longe_de(k: int, o: int) -> int:                                        # quantas juntas de k até o, subindo; -1 se não passa
	var j := 0
	while k != o and k >= 0: k = PAI[k]; j += 1
	return j if k == o else -1
func torce(f: float) -> void: giro_v[PEITO].y += f; giro_v[BARRIGA].y += f * .6; giro_v[BRACO_D].x += absf(f) * randf_range(-.8, .2); giro_v[BRACO_E].x += absf(f) * randf_range(-.8, .2)
func ritmo() -> float: var c: Dictionary = abre(mov)["zumbi%d" % jeito]; return minf(1.0, c.passo * 30 / c.n)       # metros por segundo da gravação
func para_onde() -> Vector3: return (esq.global_transform.basis * (esq.get_bone_global_pose(MAO_D).basis * punho.z)).normalized()
func assenta(f: float) -> void: baque_v -= f                                 # peso caindo no chão
func corpo_mole(dt: float) -> void:
	coice_v += (-coice * 620 - coice_v * 27) * dt; coice += coice_v * dt; ferrolho = maxf(0, ferrolho - dt / .085)
	if ferro >= 0: esq.set_bone_pose_position(ferro, -punho.z * .034 * (1.0 if vazia else smoothstep(0, .55, ferrolho)))
	tempo += dt; var g := global_position
	if onde_estava == Vector3.INF: onde_estava = g
	if dt > .004:
		var v := (g - onde_estava) / dt; onde_estava = g; if v.length() > 9: v = vel
		var a := (v - vel) / dt; vel = v; acel = acel.lerp(a.limit_length(26), 1 - exp(-16 * dt))
	var l := global_transform.basis.inverse() * acel; tomba = tomba.lerp(l, 1 - exp(-9 * dt))                      # inclina para onde acelera, como quem se equilibra
	var i := Vector3.UP.cross(tomba) * (.010 if variante_zumbi < 0 else .020) * firme; var R := Quaternion.from_euler(i.limit_length(.12 if variante_zumbi < 0 else .23)); fixo[PELVE] = R * fixo[PELVE]
	for k in [BARRIGA, PEITO, CABECA, BRACO_D, BRACO_E]: giro_v[k] += (ggiro[k] as Quaternion).inverse() * Vector3.UP.cross(-l) * dt * (.7 if k < BRACO_D else 1.6) * firme      # inércia: o que está solto fica para trás
	for k in 11:
		giro_v[k] += (-(mola[k] as Vector3) * DURO[k] - giro_v[k] * 2 * .38 * sqrt(DURO[k])) * dt; mola[k] = (mola[k] + giro_v[k] * dt).limit_length(DOBRA[k]); if (mola[k] as Vector3).length() >= DOBRA[k] * .99: giro_v[k] *= .6
		var m: Vector3 = mola[k]
		if m.length() > .0005: fixo[k] = fixo[k] * Quaternion(m.normalized(), m.length())
	baque_v += (-baque * 220 - baque_v * 13) * dt; baque = clampf(baque + baque_v * dt, -.10, .05); raiz.y += baque
	sopro = fmod(sopro + dt * lerpf(1.7, 5.2, folego), TAU)      # soma aos poucos: multiplicar pelo tempo de jogo fazia ele tremer cada vez mais depressa
	var r := sin(sopro) * lerpf(.012, .055, folego) * firme; fixo[PEITO] = fixo[PEITO] * Quaternion(Vector3.RIGHT, -r); fixo[CABECA] = fixo[CABECA] * Quaternion.from_euler(Vector3(r * .8 + .025 * sin(tempo * .83), .05 * sin(tempo * .57 + 2) * firme, .02 * sin(tempo * .71)))
	fixo[BRACO_D] = fixo[BRACO_D] * Quaternion(Vector3.BACK, r * .5); fixo[BRACO_E] = fixo[BRACO_E] * Quaternion(Vector3.BACK, -r * .5)
func soma_ossos() -> void:
	for o in 17:
		var a: int = PAI[o]; if a < 0: ggiro[o] = q[o]; gpos[o] = raiz
		else: ggiro[o] = ggiro[a] * q[o]; gpos[o] = gpos[a] + ggiro[a] * (lugar[o] - lugar[a])
## Pano: cada tira é um peso na ponta de um fio, com vento, que bate na coxa e no chão.
func balanca(dt: float) -> void:
	if pano.is_empty() or dt < .002: return
	var T := global_transform; var B := T.basis; var I := B.inverse(); var vento := Vector3(.9, 0, .25) * (1 + sin(tempo * 1.9) + .6 * sin(tempo * 4.3)) * .5
	for t in pano:
		var G: Quaternion = ggiro[t.pai]; var a: Vector3 = T * (gpos[t.pai] + G * t.a); var reto: Vector3 = B * (G * t.d); var alvo := a + reto
		if t.p == Vector3.INF or t.p.distance_to(alvo) > .6: t.p = alvo; t.v = Vector3.ZERO
		var duro := 255.0 if t.tipo == 0 else 480.0
		var antes: Vector3 = t.p
		var sub := maxi(1, ceili(dt / .008))
		var h := dt / sub
		for _i in sub:
			t.v += ((alvo - t.p) * duro + Vector3(0, -2.7, 0) + vento * .6 - t.v * (28.0 if t.tipo == 0 else 36.0)) * h
			t.p += t.v * h
		if t.tipo == 0:
			for c in [COXA_D, COXA_E]:                                  # coxa empurra a barra
				var x: Vector3 = T * gpos[c]; var y: Vector3 = T * gpos[c + 1]; var u := clampf((t.p - x).dot(y - x) / (y - x).length_squared(), 0, 1); var e: Vector3 = t.p - x.lerp(y, u); if e.length() < .118: t.p += e.normalized() * (.118 - e.length())
		var z: Vector3 = t.p - a; var lim := .24 if t.tipo == 0 else .12; var ang := z.angle_to(reto); if ang > lim: z = z.slerp(reto.normalized() * z.length(), 1 - lim / ang) if z.length() > .01 else reto
		t.p = a + z.normalized() * t.l; t.p.y = maxf(t.p.y, .02); t.v = (t.v + (t.p - antes) / dt) * .5; t.v = t.v.limit_length(2.0)
		var d: Vector3 = (G.inverse() * (I * (t.p - a))).normalized(); esq.set_bone_pose_rotation(t.o, Quaternion(t.d.normalized(), d))

# ---------- furo de bala: fica preso no corpo, no lugar certo, até o fim
var furo_p := []; var furo_d := []
func fura(p: Vector3, d: Vector3, o: int) -> void:
	var I := global_transform.affine_inverse(); var G: Quaternion = (ggiro[o] as Quaternion).inverse()
	furo_p.append(lugar[o] + G * (I * p - (gpos[o] as Vector3))); furo_d.append((G * (I.basis * d)).normalized())
	if furo_p.size() > 6: furo_p.pop_front(); furo_d.pop_front()
	var P := furo_p.duplicate(); var D := furo_d.duplicate(); while P.size() < 6: P.append(Vector3.ZERO); D.append(Vector3.ZERO)
	for mt: ShaderMaterial in Dentro.pinturas(self): mt.set_shader_parameter("furo_p", P); mt.set_shader_parameter("furo_d", D); mt.set_shader_parameter("furos", furo_p.size())

# ---------- morte articulada: uma única cadeia de ossos, sem juntas soltas.
var morto := false; var solta := 0.0; var caiu := false
var morte_origem := Vector3.ZERO; var morte_pose := []; var morte_dir := Vector3.BACK; var morte_forca := 0.0; var morte_tempo := 1.0; var morte_lado := 1.0; var morte_jeito := 0
const PONTA := {MAO_D: 17, MAO_E: 18, PE_D: 19, PE_E: 20, CABECA: 21}
const GROSSO := [.12,.12,.14,.08,.105,.065,.06,.05,.065,.06,.05,.10,.065,.065,.10,.065,.065]
func descanso(k: int) -> Vector3: return lugar[k] if k < 17 else {17:lugar[MAO_D]+(lugar[MAO_D]-lugar[ANTE_D]).normalized()*.14,18:lugar[MAO_E]+(lugar[MAO_E]-lugar[ANTE_E]).normalized()*.14,19:lugar[PE_D]+Vector3(-.02,-.05,.15),20:lugar[PE_E]+Vector3(.02,-.05,.15),21:lugar[CABECA]+Vector3(0,.14,.01)}[k]
func morre(d: Vector3, f: float, osso := PEITO) -> void:
	if morto: return
	morto = true; solta = 0.0; caiu = false
	morte_origem = raiz; morte_pose = q.duplicate()
	var l := global_transform.basis.inverse()*d; l.y = 0
	morte_dir = l.normalized() if l.length_squared()>.001 else Vector3.BACK
	morte_forca = clampf(f,0.9,3.4)
	# o lugar do tiro manda na queda: cabeça apaga e desaba; perna vai de joelhos e de cara; tronco é jogado para trás
	morte_jeito = 1 if osso==CABECA else 2 if osso>=COXA_D else 0
	if morte_jeito==2: morte_dir=Vector3.BACK
	morte_tempo = [.98,1.12,1.25][morte_jeito] if variante_zumbi>=0 else 1.28
	morte_lado = -1.0 if morte_dir.x<0 else 1.0
	fase_soco=-1; fase_mordida=-1; contato_soco=Vector3.INF; contato_mordida=Vector3.INF
func cede(dt: float) -> void:
	if solta>=morte_tempo: return
	solta = minf(morte_tempo,solta+dt)
	var t := solta/morte_tempo
	var c := smoothstep(0.0,.30,t)
	var bate: float=[.60,.70,.72][morte_jeito]                       # quando o tronco chega no chão
	var cai: float=clampf((t-[0.0,.14,.26][morte_jeito])/(bate-[0.0,.14,.26][morte_jeito]),0,1)
	var tombo: float=lerpf(cai*cai,cai,.30 if morte_jeito==0 else .08)      # tomba como um mastro: começa devagar e acelera
	var relaxa := smoothstep(bate,1.0,t)
	var dobra: float=[.35,1.0,1.25][morte_jeito]*smoothstep(0.0,[.25,.30,.24][morte_jeito],t)*(1.0-relaxa)
	var baque_: float=sin(clampf((t-bate)/.16,0,1)*PI)                 # quica de leve ao bater
	var chicote := sin(minf(1,solta/.07)*PI/2)*exp(-solta*4.5)         # o tranco da bala, na hora
	var eixo := Vector3.UP.cross(morte_dir).normalized()
	var queda := Quaternion(eixo,deg_to_rad(87.0)*tombo)
	var voo := sin(clampf(t/bate,0,1)*PI)
	for o in 17:
		var fim := Quaternion.IDENTITY
		match o:
			BARRIGA: fim=Quaternion(eixo,(.30 if morte_jeito==0 else .05)*chicote)*Quaternion.from_euler(Vector3(.10+.30*dobra*(1-tombo),0,.08*morte_lado))
			PEITO: fim=Quaternion(eixo,(.45 if morte_jeito==0 else .10)*chicote)*Quaternion.from_euler(Vector3(.08+.22*dobra*(1-tombo),0,-.06*morte_lado))
			PESCOCO: fim=Quaternion.from_euler(Vector3(.10,.06*morte_lado,0))
			CABECA: fim=Quaternion(eixo,(.75 if morte_jeito==1 else -.35)*chicote)*Quaternion.from_euler(Vector3(.12+.25*voo-.22*baque_,.14*morte_lado,.10*morte_lado))
			COXA_D,COXA_E:
				fim=Quaternion.from_euler(Vector3((-.80 if morte_jeito!=2 else -.10)*dobra*(1.0 if (o==COXA_D)==(morte_lado<0) else .72)+(-.09 if o==COXA_D else -.16),0,.055 if o==COXA_D else -.055))
			CANELA_D,CANELA_E:
				fim=Quaternion.from_euler(Vector3(1.45*dobra*(1.0 if (o==CANELA_D)==(morte_lado<0) else .80)+(.15 if o==CANELA_D else .24),0,0))
			BRACO_D,BRACO_E:
				fim=Quaternion.from_euler(Vector3(-.18-(.95 if morte_jeito==0 else .35)*voo,0,(-.22 if o==BRACO_D else .22)*(1+voo)))
			ANTE_D,ANTE_E:
				fim=Quaternion.from_euler(Vector3(-.22-.35*voo-.25*baque_,0,0))
		if o==PELVE: fim=queda
		q[o]=(morte_pose[o] as Quaternion).slerp(fim,c if o!=PELVE else smoothstep(.0,.35,t)).normalized()
	# o pé fica apoiado e o corpo gira em volta dele; o tiro no tronco ainda arrasta um pouco
	raiz=morte_origem+morte_dir*(([.62,.30,.55][morte_jeito] as float)*sin(deg_to_rad(87.0)*tombo)+(.07*morte_forca*smoothstep(0,bate,t) if morte_jeito==0 else 0.0))
	soma_ossos()
	# Primeiro deixe o tronco assentar. Depois acomode braços e pernas
	# ao chão com IK (em vez de elevar todo o cadáver sobre uma mão).
	if t>bate-.06:
		var torso := 10.0
		for o in [PELVE,BARRIGA,PEITO,PESCOCO,CABECA,BRACO_D,BRACO_E,COXA_D,COXA_E]:
			torso=minf(torso,gpos[o].y-GROSSO[o])
		raiz.y-=torso*smoothstep(bate-.06,bate+.12,t) if torso>0 else torso
		fixo=q.duplicate()
		var lateral := Vector3(morte_dir.z,0,-morte_dir.x)
		var k := smoothstep(bate-.06,bate+.24,t)
		for l: int in [-1,1]:
			var osso := BRACO_D if l<0 else BRACO_E
			var ombro := onde(osso)
			var mao := ombro-morte_dir*.31+lateral*float(l)*.23
			mao.y=.15
			braco(l,mao,lateral*float(l)+Vector3.UP*.35,Quaternion.IDENTITY,k)
			var quadril := onde(COXA_D if l<0 else COXA_E)
			var pe := quadril-morte_dir*(.72 if morte_jeito!=2 else .84)+lateral*float(l)*.10
			var frente: Vector3=ggiro[PELVE]*Vector3.BACK      # o joelho só dobra para a frente do corpo
			if frente.y<.2: frente=lateral*float(l)+Vector3.UP*.1
			pe.y=.075
			perna(l,pe,frente,Quaternion.IDENTITY,k)
		q=fixo.duplicate(); soma_ossos()
	var menor := 10.0; var tronco := 10.0
	for o in 17:
		menor=minf(menor,gpos[o].y-GROSSO[o])
		if o not in [BRACO_D,ANTE_D,MAO_D,BRACO_E,ANTE_E,MAO_E]: tronco=minf(tronco,gpos[o].y-GROSSO[o])
	for o in PONTA:
		var ponta: Vector3=gpos[o]+ggiro[o]*(descanso(PONTA[o])-lugar[o])
		menor=minf(menor,ponta.y-.055)
		if o not in [MAO_D,MAO_E]: tronco=minf(tronco,ponta.y-.055)
	menor=lerpf(tronco,menor,smoothstep(bate,bate+.2,t))              # enquanto cai, mão no chão não segura o corpo no ar
	if menor<0: raiz.y-=menor
	else: raiz.y-=menor*smoothstep(0.0,.10,t)      # nunca flutua: sempre tem alguma parte no chão
	raiz.y+=.035*baque_
	if t>=bate: caiu=true

## Leva os ossos para a pose pedida: emenda com o movimento anterior sem parar, soma a física e só então firma a arma.
var versao := 0; var alvos := PackedVector3Array(); var alvos_v := -1; var alvos_T := Transform3D()      # as pontas de cada parte do corpo, guardadas até ele se mexer
func aplica(dt: float) -> void:
	if morto: cede(dt)
	else:
		raiz = Vector3(lugar[0].x + solto.x, alto, lugar[0].z + solto.y)
		if pede != nome:
			for o in 17: sobra[o] = (fixo[o] as Quaternion).inverse() * (pose_velha[o] if pose_velha.size() else q[o])
			p_sobra = p_agora - raiz; mistura = 0.0 if nome != "" else 1.0; nome = pede
		mistura = minf(1, mistura + dt / (.075 if nome.begins_with("soco") or nome=="chuta" or nome=="morde" else EMENDA)); var k := 1 - smoothstep(0, 1, mistura)
		if k > 0:
			for o in 17: fixo[o] = (fixo[o] * Quaternion.IDENTITY.slerp(sobra[o], k)).normalized()
		raiz += p_sobra * k; firme = lerpf(firme, .25 if mira.size() and mira[2] > .5 else 1.0, 1 - exp(-10 * dt)); p_agora = raiz
		var limpo := fixo.duplicate()
		if nome != "chuta":
			corpo_mole(dt); if mira.size(): levanta(mira[0], mira[1], mira[2])
			limita_soco(); limita_mordida()
		else:
			tempo += dt
			onde_estava = global_position; vel = Vector3.ZERO; acel = Vector3.ZERO; tomba = Vector3.ZERO
			for o in 11: mola[o] *= exp(-12.0*dt); giro_v[o] *= exp(-12.0*dt)
		mira = []; for o in 17: q[o] = fixo[o]
		pose_velha = limpo
	versao += 1; for o in 17: esq.set_bone_pose_rotation(o, q[o])
	esq.set_bone_pose_position(PELVE, raiz); soma_ossos(); balanca(dt)
var pose_velha := []
