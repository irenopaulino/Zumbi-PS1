extends RefCounted
enum Estado { EXPLORACAO, TRANSICAO, MIRA, RECUO_ESCOLTA }
var estado := Estado.EXPLORACAO
var setor := 0
var yaw := 0.0
var referencia := 0.0
var comando := Vector2.ZERO
var restante := 0.0
var preparo := 0.0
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

func arrastar(delta: Vector2) -> void:
	azimute -= delta.x*2.55
	inclinacao = clampf(inclinacao-delta.y*1.3,-.65,.50)

func linha() -> Vector3:
	var a := inclinacao+impulso
	return Vector3(sin(azimute)*cos(a),sin(a),cos(azimute)*cos(a))

func disparo() -> void:
	velocidade = 2.5

func atualizar(h: Dictionary,dt: float) -> void:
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
