extends RefCounted
## O pátio é um único quadro. Nas passagens laterais ganhamos visão
## do piso junto à cabana sem cruzar o eixo horizontal de progressão.
enum Estado { EXPLORACAO, TRANSICAO, MIRA, RECUO_ESCOLTA }
const GRACA := .30
const DURACAO := .42
const ZOOM := .30
var estado := Estado.EXPLORACAO
var setor := 0
var centro := Vector2.ZERO
var yaw := 0.0
var origem := 0.0
var destino := 0.0
var tempo := DURACAO
var referencia := 0.0
var comando := Vector2.ZERO
var restante := 0.0
var zoom := 0.0
var abertura := 46.0
var folga := 0.0
var escolta: Node3D

func transicao(novo: int, angulo: float, entrada: Vector2) -> bool:
	# O vetor direita do quadro tem de continuar apontando para +X.
	if cos(angulo) <= 0 or cos(angulo-yaw) <= 0: return false
	setor = novo
	origem = yaw
	destino = angulo
	tempo = 0.0
	restante = GRACA
	if comando.is_zero_approx() and entrada.length() >= .15:
		comando = entrada.normalized()
		referencia = yaw
	return true

func movimento(entrada: Vector2, dt: float) -> Vector2:
	restante = maxf(0, restante-dt)
	if entrada.length() < .15:
		comando = Vector2.ZERO
		return Vector2.ZERO
	# A graça expira, mas o referencial não muda com o stick mantido.
	# Uma reversão voluntária sempre tem efeito, mesmo durante a graça.
	if comando.is_zero_approx() or (restante <= 0 and absf(comando.angle_to(entrada)) >= PI/4):
		referencia = yaw
		comando = entrada.normalized()
	return entrada.rotated(-referencia)

func atualizar(cam: Camera3D, h: Dictionary, entrada: Vector2, dt: float) -> void:
	var p: Vector2 = h.p
	var lado := setor
	# Histerese de 90 cm evita trocas repetidas na passagem.
	if p.y > 1.35: lado = 0
	elif p.y < .45 and absf(p.x) > 2.2: lado = 1 if p.x > 0 else -1
	if lado != setor: transicao(lado, lado * deg_to_rad(12), entrada)
	tempo = minf(DURACAO, tempo+dt)
	yaw = lerp_angle(origem, destino, smoothstep(0, DURACAO, tempo))
	zoom = move_toward(zoom, 1.0 if h.mirar else 0.0, dt/ZOOM)
	var frente := Vector2(sin(h.giro), cos(h.giro))
	var v: Vector2 = h.v + h.empurra
	var recuo: bool = h.dor > 0 or h.empurra.length() > .4 or v.dot(frente) < -.18
	var dupla := is_instance_valid(escolta) and escolta.is_inside_tree()
	estado = Estado.EXPLORACAO
	if h.mirar: estado = Estado.MIRA
	if recuo or dupla: estado = Estado.RECUO_ESCOLTA
	if tempo < DURACAO: estado = Estado.TRANSICAO
	var guia := p + v.limit_length(2.5) * (.48 if recuo else .17)
	if dupla:
		var pos := escolta.global_position
		guia += (Vector2(pos.x,pos.z)-p).limit_length(3.0)*.35
	folga = move_toward(folga, 1.0 if recuo or dupla else 0.0, dt/.25)
	abertura = 46.0 - 6.5*smoothstep(0,1,zoom) + 3.5*smoothstep(0,1,folga)
	# Zona morta em metros. A câmera nunca escreve na posição do ator.
	var margem := .55 - .45*folga
	var delta := guia-centro
	centro += (delta-delta.limit_length(margem))*(1.0-exp(-8.0*dt))
	var foco := Vector3(centro.x,.86,centro.y)
	cam.position = foco + Vector3(sin(yaw)*5.8,3.35,cos(yaw)*5.8)
	cam.look_at(foco)
