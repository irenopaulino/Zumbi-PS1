extends RefCounted
enum Estado { EXPLORACAO, TRANSICAO, MIRA, RECUO_ESCOLTA }
# Pátio, passagem do carro, poço e fundos. Tripés imóveis.
const PLANOS := [
	[Vector3(-3.8,5.6,11.9),Vector3(.2,.85,3.1),51.0],
	[Vector3(3.25,5.4,11.4),Vector3(6.8,.70,1.6),55.0],
	[Vector3(-3.15,5.3,11.3),Vector3(-5,.7,1.6),54.0],
	[Vector3(3.6,4.5,-10.3),Vector3(0,.7,-4.1),52.0]]
var estado := Estado.EXPLORACAO
var setor := 0
var yaw := 0.0
var referencia := 0.0
var comando := Vector2.ZERO
var restante := 0.0
var preparo := 0.0
var abertura := 51.0
var escolta: Node3D
var inclinacao := 0.0
var azimute := 0.0
var impulso := 0.0
var velocidade := 0.0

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

func atualizar(cam: Camera3D,h: Dictionary,dt: float) -> void:
	var p: Vector2 = h.p
	var novo := escolher(p)
	if setor!=novo:
		restante=.30
		setor=novo
	var plano: Array = PLANOS[setor]
	var pos: Vector3 = plano[0]
	var foco: Vector3 = plano[1]
	var v: Vector2 = h.v+h.empurra
	var recuo: bool = h.dor>0 or h.empurra.length()>.4 or v.dot(Vector2(sin(h.giro),cos(h.giro)))<-.18
	var dupla := is_instance_valid(escolta) and escolta.is_inside_tree()
	# O tempo para firmar a arma permanece independente da lente.
	preparo=move_toward(preparo,1.0 if h.mirar else 0.0,dt/.30)
	estado=Estado.MIRA if h.mirar else Estado.EXPLORACAO
	if recuo or dupla: estado=Estado.RECUO_ESCOLTA
	if restante>0: estado=Estado.TRANSICAO
	# Retorno criticamente amortecido, estável mesmo com frames longos.
	var a := velocidade+24*impulso
	var decai := exp(-24*dt)
	impulso=(impulso+a*dt)*decai
	velocidade=(velocidade-24*a*dt)*decai
	# Somente a área física determina o tripé, a rotação e o campo de visão.
	abertura=plano[2]
	cam.position=pos
	cam.look_at(foco)
	yaw=atan2(cam.basis.z.x,cam.basis.z.z)
