extends RefCounted
enum Estado { EXPLORACAO, TRANSICAO, MIRA, RECUO_ESCOLTA }
# Pátio, passagem do carro, poço e fundos. Tripés imóveis.
const PLANOS := [
	[Vector3(-3.8,5.6,11.9),Vector3(.2,.85,3.1),51.0],
	[Vector3(3.05,5.7,10.1),Vector3(6,.75,.9),55.0],
	[Vector3(-3.15,5.5,10.0),Vector3(-5,.8,1.0),54.0],
	[Vector3(3.6,4.5,-10.3),Vector3(0,.7,-4.1),52.0]]
var estado := Estado.EXPLORACAO
var setor := 0
var yaw := 0.0
var referencia := 0.0
var comando := Vector2.ZERO
var restante := 0.0
var zoom := 0.0
var abertura := 51.0
var folga := 0.0
var escolta: Node3D
var inclinacao := 0.0
var azimute := 0.0
var mirando := false
var pan := Vector2.ZERO
var impulso := 0.0
var velocidade := 0.0
var obstaculos := []

func movimento(entrada: Vector2, dt: float) -> Vector2:
	restante = maxf(0, restante-dt)
	if entrada.length() < .15:
		comando = Vector2.ZERO
		return Vector2.ZERO
	# Cortes consecutivos nunca sobrescrevem o eixo de um gesto contínuo.
	# Mesmo na janela de graça, o jogador pode inverter o próprio comando.
	if comando.is_zero_approx() or (restante <= 0 and absf(comando.angle_to(entrada)) >= PI/4):
		referencia = yaw
		comando = entrada.normalized()
	return entrada.rotated(-referencia)

func escolher(p: Vector2) -> int:
	# Gatilhos com histerese nas quinas da fachada e nos fundos.
	if setor == 3 and p.y < -3.7 and absf(p.x)<3.75: return 3
	if p.y < -3.88 and absf(p.x)<3.05: return 3
	if p.x > 3.55 or (p.x>2.2 and p.y<.85): return 1
	if p.x < -3.55 or (p.x < -2.2 and p.y<.85): return 2
	if setor==1 and p.x>2.75: return 1
	if setor==2 and p.x< -2.75: return 2
	return 0

func arrastar(delta: Vector2) -> void:
	azimute -= delta.x*2.55
	inclinacao = clampf(inclinacao-delta.y*1.3,-.65,.50)

func linha() -> Vector3:
	var a := inclinacao+impulso
	return Vector3(sin(azimute)*cos(a),sin(a),cos(azimute)*cos(a))

func disparo() -> void:
	velocidade = 2.5

func livre(pivo: Vector3, fim: Vector3) -> Vector3:
	for caixa in obstaculos:
		var hit = caixa.grow(.13).intersects_segment(pivo,fim)
		if hit != null:
			fim = pivo.move_toward(hit,maxf(.04,pivo.distance_to(hit)-.04))
	return fim

func atualizar(cam: Camera3D,h: Dictionary,dt: float) -> void:
	var p: Vector2 = h.p
	var novo := escolher(p)
	if setor!=novo or mirando!=h.mirar:
		restante=.30
		if setor!=novo: pan=Vector2.ZERO
		setor=novo
		mirando=h.mirar
	var plano: Array = PLANOS[setor]
	var pos: Vector3 = plano[0]
	var foco: Vector3 = plano[1]
	var v: Vector2 = h.v+h.empurra
	var recuo: bool = h.dor>0 or h.empurra.length()>.4 or v.dot(Vector2(sin(h.giro),cos(h.giro)))<-.18
	var dupla := is_instance_valid(escolta) and escolta.is_inside_tree()
	var guia := p
	if recuo: guia+=v.limit_length(2)*.35
	if dupla: guia+=(Vector2(escolta.global_position.x,escolta.global_position.z)-p).limit_length(3)*.33
	var desvio := guia-Vector2(foco.x,foco.z)
	var ajuste := (desvio-desvio.limit_length(1.3))*.55
	pan=pan.lerp(ajuste.limit_length(2.9),1-exp(-7*dt))
	foco+=Vector3(pan.x,0,pan.y)
	folga=move_toward(folga,1.0 if recuo or dupla else 0.0,dt/.25)
	zoom=move_toward(zoom,1.0 if mirando else 0.0,dt/.30)
	var k := smoothstep(0,1,zoom)
	estado=Estado.MIRA if mirando else Estado.EXPLORACAO
	if recuo or dupla: estado=Estado.RECUO_ESCOLTA
	if restante>0: estado=Estado.TRANSICAO
	# Retorno criticamente amortecido, estável mesmo com frames longos.
	var a := velocidade+24*impulso
	var decai := exp(-24*dt)
	impulso=(impulso+a*dt)*decai
	velocidade=(velocidade-24*a*dt)*decai
	abertura=lerpf(plano[2]+3*folga,46.0+2*folga,k)
	if k>0:
		var pivo := Vector3(p.x,1.42,p.y)
		var frente := Vector3(sin(azimute),0,cos(azimute))
		var ombro := -frente*1.65+frente.cross(Vector3.UP)*.44+Vector3.UP*.16
		# Arco em torno do peito evita atravessar o corpo na aproximação.
		var offset := (pos-pivo).slerp(ombro,k)
		pos=livre(pivo,pivo+offset)
		foco=foco.lerp(pivo,k)+linha()*(k*k*4.5)
	cam.position=pos
	cam.look_at(foco)
	yaw=atan2(cam.basis.z.x,cam.basis.z.z)
