import bpy, math, random, sys, numpy as np, time
from mathutils import Vector as V, Matrix, noise
T0=time.time()
W,H,AM=[int(a) for a in sys.argv[1:4]]; SAI=sys.argv[4]; QUAL=[int(q) for q in sys.argv[5].split(',')]
R=random.Random(5)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
class Malha:
    def __init__(s): s.v=[];s.f=[];s.c=[]
    def face(s,ps,c):
        n=len(s.v); s.v+=[tuple(p) for p in ps]; s.f.append(tuple(range(n,n+len(ps)))); s.c+=[c]*len(ps)
    def caixa(s,c,t,cor,m=None):
        x,y,z=t[0]/2,t[1]/2,t[2]/2; P=[V((a,b,d)) for a in(-x,x) for b in(-y,y) for d in(-z,z)]
        if m: P=[m@p for p in P]
        P=[p+V(c) for p in P]
        for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)): s.face([P[i] for i in q],cor)
    def tubo(s,a,b,ra,rb,cor,n=6):
        a,b=V(a),V(b); d=(b-a).normalized(); u=d.cross(V((0,0,1)) if abs(d.z)<.9 else V((1,0,0))).normalized(); w=d.cross(u)
        A=[a+(u*math.cos(k*math.tau/n)+w*math.sin(k*math.tau/n))*ra for k in range(n)]; B=[b+(u*math.cos(k*math.tau/n)+w*math.sin(k*math.tau/n))*rb for k in range(n)]
        for k in range(n): s.face([A[k],A[(k+1)%n],B[(k+1)%n],B[k]],cor)
        s.face(B,cor); s.face(A[::-1],cor)
    def obj(s,nome,mat,m=None,liso=False,junta=False):
        me=bpy.data.meshes.new(nome); me.from_pydata(s.v,[],s.f); at=me.color_attributes.new('cor','FLOAT_COLOR','POINT')
        at.data.foreach_set('color',[x for c in s.c for x in (c,c,c,1)]); me.materials.append(mat)
        if liso: me.shade_smooth()
        o=bpy.data.objects.new(nome,me); sc.collection.objects.link(o)
        if m: o.matrix_world=m
        return o
def lin(h): return [((int(h[i:i+2],16)/255)**2.2) for i in(0,2,4)]+[1]
def mat(nome,cores,esc=(3,3,3),veio=.72,rug=.95,passo=None,em=None):
    m=em or bpy.data.materials.new(nome); m.use_nodes=True; N=m.node_tree.nodes; L=m.node_tree.links; b=N.new('ShaderNodeBsdfPrincipled') if em else N['Principled BSDF']; b.inputs['Roughness'].default_value=rug; b.inputs['Specular IOR Level'].default_value=.08
    at=N.new('ShaderNodeAttribute'); at.attribute_name='cor'; tc=N.new('ShaderNodeTexCoord'); mp=N.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value=esc; n=N.new('ShaderNodeTexNoise'); n.inputs['Detail'].default_value=2; n.inputs['Scale'].default_value=1; L.new(tc.outputs['Object'],mp.inputs[0]); L.new(mp.outputs[0],n.inputs['Vector'])
    f=N.new('ShaderNodeMath'); f.operation='MULTIPLY'; f.inputs[1].default_value=23.7; g=N.new('ShaderNodeMath'); g.operation='FRACT'
    if passo:
        n2=N.new('ShaderNodeTexNoise'); n2.inputs['Detail'].default_value=1.5; mp2=N.new('ShaderNodeMapping'); mp2.inputs['Scale'].default_value=passo; L.new(tc.outputs['Object'],mp2.inputs[0]); L.new(mp2.outputs[0],n2.inputs['Vector']); n2.inputs['Scale'].default_value=1; mr=N.new('ShaderNodeMapRange'); mr.inputs[1].default_value=.3; mr.inputs[2].default_value=.7; L.new(n2.outputs[0],mr.inputs[0]); sel=mr.outputs[0]
    else: L.new(at.outputs[2],f.inputs[0]); L.new(f.outputs[0],g.inputs[0]); sel=g.outputs[0]
    r=N.new('ShaderNodeValToRGB'); r.color_ramp.interpolation='CONSTANT'; e=r.color_ramp.elements; e[0].position=0; e[0].color=lin(cores[0]); e[1].position=(len(cores)-1)/len(cores); e[1].color=lin(cores[-1])
    for k,c in enumerate(cores[1:-1]): x=e.new((k+1)/len(cores)); x.color=lin(c)
    L.new(sel,r.inputs[0]); r2=N.new('ShaderNodeValToRGB'); r2.color_ramp.interpolation='CONSTANT'; e=r2.color_ramp.elements; e[0].position=0; e[0].color=(veio**2,)*3+(1,); e[1].position=.60; e[1].color=(1.25,1.22,1.15,1); x=e.new(.42); x.color=(1,1,1,1); x=e.new(.36); x.color=(veio,)*3+(1,)
    L.new(n.outputs[0],r2.inputs[0]); mx=N.new('ShaderNodeMix'); mx.data_type='RGBA'; mx.blend_type='MULTIPLY'; mx.inputs[0].default_value=1; L.new(r.outputs[0],mx.inputs[6]); L.new(r2.outputs[0],mx.inputs[7]); L.new(mx.outputs[2],b.inputs['Base Color']); return b.outputs[0] if em else m
PAREDE=['7a6248','94774f','5f5040','a5855c','826a50','92664a','54483a','8b7454']
MAD=mat('madeira',PAREDE,(.8,.8,8),.70); MADV=mat('madeirav',['5f5240','6e5f49','7d6b50','574a3a','86705a'],(5,5,.6),.72)
TEL=mat('telha',['5f5c46','6e6a4f','4f4d3e','7d7455','5a5140','68664f'],(3,3,3),.82)
ESC=mat('escuro',['16262b','1a2c30'],veio=.95); TIJ=mat('tijolo',['8a5444','7a4638','9a6450','6a3c34'],(9,9,9),.85)
CAS=mat('casca',['5a5348','665d4f','4d473e'],(9,9,2.5),.75); FER=mat('ferrugem',['74483a','825444','5f3c32'],(5,5,7),.78,passo=(1.6,1.6,1.6))
PNE=mat('pneu',['26272d','2e3036'],(6,6,6),.85); MIL=mat('milho',['a08455','bb9d68','80683f','665034','b3935f','6d5638'],(2,2,1),.9)
FOL=mat('folha',['a9764f','c9a86e','8f6a4a'],(9,9,9),.9); CAP=mat('capim',['56706c','647d76','728b82','82998e'],(9,9,9),.95)
# ---------- casa
def ala(M,x0,x1,y0,y1,hp,hc,janelas,frente=True):
    """empena em y0 (frente) e y1; cumeeira ao longo de y. janelas: (face,u,z,w,h)"""
    m,ct,te,es=M; cx=(x0+x1)/2; meia=(x1-x0)/2
    def tabuas(o,d,nrm,larg,emp,jan):
        z=.03; o=V(o);d=V(d);nrm=V(nrm)
        while z<(hc if emp else hp):
            dz=.30; a,b=0,larg
            if z>hp: q=(z+dz-hp)/(hc-hp)*larg/2; a,b=q,larg-q
            if b-a<.1: break
            segs=[(a,b)]
            for (u,zz,w,h) in jan:
                if zz-h/2<z+dz*.6 and z+dz*.4<zz+h/2:
                    ns=[]
                    for (p,q) in segs:
                        if u-w/2>p: ns.append((p,min(q,u-w/2)))
                        if u+w/2<q: ns.append((max(p,u+w/2),q))
                    segs=[k for k in ns if k[1]-k[0]>.02]
            for (p,q) in segs:
                while p<q-.01:
                    e=min(q,p+R.uniform(2.4,5.5)); 
                    if q-e<.3: e=q
                    if R.random()>.035:
                        c=R.uniform(.62,1.05); g=R.uniform(-.012,.012) if R.random()<.8 else R.uniform(-.06,.06)
                        A=o+d*p+V((0,0,z)); B=o+d*e+V((0,0,z+g)); n1=nrm*.10; n0=nrm*.012; up=V((0,0,dz+.02)); es.face([A+n1*1.04,B+n1*1.04,B+n1*1.04+V((0,0,.055)),A+n1*1.04+V((0,0,.055))],.5)
                        m.face([A+n1,B+n1,B+up+n0,A+up+n0],c); m.face([A,B,B+n1,A+n1],c*.5); m.face([B,B+up,B+up+n0,B+n1],c*.6)
                    p=e+.004
            z+=dz
        for (u,zz,w,h) in jan:
            C=o+d*u+V((0,0,zz)); an=math.atan2(d.y,d.x); ro=Matrix.Rotation(an,3,'Z')
            es.caixa(C-nrm*.35,(w+.3,.02,h+.3),1,ro)
            for s in(-1,1):
                ct.caixa(C+d*s*(w/2+.06)+nrm*.05,(.14,.1,h+.24),R.uniform(.75,1),ro); ct.caixa(C+V((0,0,s*(h/2+.06)))+nrm*(.07 if s<0 else .05),(w+.36,.14 if s<0 else .1,.13),R.uniform(.75,1),ro)
                es.caixa(C+d*s*(w/2+.0)-nrm*.15,(.02,.3,h),1,ro)
            if h<1.9:
                ct.caixa(C-nrm*.05,(w,.05,.05),.6,ro)
                if R.random()<.7: ct.caixa(C-nrm*.05+V((0,0,h/4)),(.035,.04,h/2),.6,ro)
                if R.random()<.35: ct.caixa(C+nrm*.1,(w+.7,.03,.17),.9,ro@Matrix.Rotation(R.uniform(-.35,.35),3,'Y'))
    J=lambda f:[k[1:] for k in janelas if k[0]==f]
    tabuas((x0,y0,0),(1,0,0),(0,-1,0),x1-x0,True,J('f')); tabuas((x1,y0,0),(0,1,0),(1,0,0),y1-y0,False,J('d')); tabuas((x0,y0,0),(0,1,0),(-1,0,0),y1-y0,False,J('e'))
    es.caixa((cx,(y0+y1)/2,hp/2+.1),(x1-x0-.75,y1-y0-.75,hp-.2),1)
    ei=.36; es.face([(x0+ei,y0+ei,hp-.1),(x1-ei,y0+ei,hp-.1),(cx,y0+ei,hc-.5)],1)
    for a in(x0,x1): ct.caixa((a,y0,hp/2+.2),(.16,.16,hp-.3),.9); ct.caixa((a,y1,hp/2+.2),(.16,.16,hp-.3),.8)
    # telhado em telhas de madeira
    for s in(-1,1):
        L=math.hypot(meia+.35,hc-hp); inc=math.atan2(hc-hp,meia); q=0; L=(meia+.4)/math.cos(inc)
        ro=Matrix.Rotation(s*inc,3,'Y'); fur=[(R.uniform(y0,y1),R.uniform(.8,L-.6),R.uniform(.25,.75)) for _ in range(3)]
        te_c=[]
        while q<L:
            y=y0-.35
            while y<y1+.35:
                w=R.uniform(.34,.62); 
                if not any(math.hypot((y-a),(q-b)*1.4)<r*R.uniform(.75,1.15) for a,b,r in fur) and R.random()>.012:
                    te.caixa((cx+s*q*math.cos(inc),y+w/2,hc+.1-q*math.sin(inc)+R.uniform(0,.05)),(.52,w-.05,.05),R.uniform(.55,1.1),ro@Matrix.Rotation(s*-.13+R.uniform(-.03,.03),3,'Y'))
                y+=w
            q+=.42
        y=y0
        for k in range(int((y1-y0)/.6)+1): ct.caixa((cx+s*L/2*math.cos(inc),y0+k*.6,hc-.02-L/2*math.sin(inc)),(L,.07,.12),.5,ro)
        for yy in(y0-.36,y1+.36): ct.caixa((cx+s*L/2*math.cos(inc),yy,hc+.02-L/2*math.sin(inc)),(L,.05,.2),.9,ro)
    te.caixa((cx,(y0+y1)/2,hc+.13),(.3,y1-y0+.7,.05),.8)
CASA=[Malha() for _ in range(4)]; m,ct,te,es=CASA
ala(CASA,-4.6,.6,0,8.5,4.9,7.7,[('f',1.45,4.05,.85,1.45),('f',3.75,4.05,.85,1.45),('f',1.45,1.75,.9,1.5),('d',2.2,4.0,.8,1.3),('d',5.0,4.0,.8,1.3)])
# corpo do meio, recuado, cumeeira de lado
M2=[Malha() for _ in range(4)]; ala(M2,-7.4,-3.0,0,5.2,4.7,6.9,[('d',1.5,4.0,.8,1.3),('d',3.5,4.0,.8,1.3),('d',1.4,1.75,.9,1.5),('d',3.2,1.55,1.0,2.1)])
ala(CASA,4.6,9.0,-.9,7.0,4.7,7.2,[('f',2.2,4.9,.95,1.35),('f',2.2,1.75,.95,1.5),('d',1.6,4.0,.8,1.2),('d',5.0,1.7,.85,1.4)])
# varanda
for k in range(24):
    te.caixa((-4.9+k*.42+.2,-1.1,3.06),(.4,2.5,.04),R.uniform(.6,1),Matrix.Rotation(.24,3,'X')) if k*.42<9.1 else None
for x in(-4.6,-2.2,.2,2.4,4.3): ct.caixa((x,-2.1,1.6),(.14,.14,2.5),R.uniform(.7,1),Matrix.Rotation(R.uniform(-.03,.03),3,'Y'))
ct.caixa((-.2,-2.1,2.78),(9.2,.12,.2),.8); 
for k in range(60): ct.caixa((-4.8+k*.155,-1.0,.42),(.145,2.5,.05),R.uniform(.55,.95))
ct.caixa((-.2,-2.2,.3),(9.3,.06,.25),.6); es.caixa((-.2,-1.2,.2),(9,1.8,.3),1)
for s in range(3): ct.caixa((2.6,-2.5-s*.3,.36-s*.14),(1.5,.3,.05),.8)
CASAM=Matrix.Translation((-4.6,25,0))@Matrix.Rotation(math.radians(-14),4,'Z')
for a,mt,n in((m,MAD,'tab'),(ct,MADV,'canto'),(te,TEL,'telha'),(es,ESC,'esc')): a.obj(n,mt,CASAM)
MM=CASAM@Matrix.Translation((0,0,0))@Matrix.Rotation(-math.pi/2,4,'Z')
for a,mt,n in zip(M2,(MAD,MADV,TEL,ESC),'abcd'): a.obj('m'+n,mt,MM)
tj=Malha()
for (cx,cy,z0,z1) in((.1,5.0,5.6,8.9),(3.6,5.4,5.8,8.4)):
    z=z0;k=0
    while z<z1:
        for a in(.5,2.5):
            for s in(-1,1):
                if z>z1-.2 and R.random()<.35: continue
                tj.caixa((cx+(a-1.5)*.2+(k%2)*.05,cy+s*.33,z),(.36,.13,.15),R.uniform(.6,1.1)); tj.caixa((cx+s*.36,cy+(a-1.5)*.19,z),(.13,.36,.15),R.uniform(.6,1.1))
        z+=.19;k+=1
esc_=Malha(); [esc_.caixa((a,b,(c+d)/2-.1),(.72,.70,d-c-.1),1) for a,b,c,d in((.1,5.0,5.6,8.9),(3.6,5.4,5.8,8.4))]; esc_.obj('fuligem',mat('ful',['3a2c28','44332d'],(2,2,2),.9),CASAM); tj.obj('chamine',TIJ,CASAM)
# ---------- celeiro
ce=Malha();ct2=Malha();te2=Malha();es2=Malha(); lw=9.5; pr=[(0,8.2),(2.6,7.0),(4.75,4.1)]
def topo(x):
    x=abs(x)
    for (a,b),(c,d) in zip(pr,pr[1:]):
        if x<=c: return b+(d-b)*(x-a)/(c-a)
    return 4.1
x=-lw/2
while x<lw/2-.05:
    w=R.uniform(.42,.60); c=R.uniform(.55,1.0); porta=abs(x+w/2)<1.3; z0=3.3 if porta else R.uniform(0,.15)
    if abs(x+w/2)<.5: 
        ce.face([(x,0,5.9),(x+w-.02,0,5.9),(x+w-.02,0,topo(x+w)),(x,0,topo(x))],c); t=5.0
    else: t=None
    if R.random()>.04: ce.face([(x,0,z0),(x+w-.02,0,z0),(x+w-.02,0,t or topo(x+w)),(x,0,t or topo(x))],c)
    x+=w
y=0
while y<13:
    w=R.uniform(.42,.60); 
    for s in(-1,1): ce.face([(s*lw/2,y,.05),(s*lw/2,y+w-.02,.05),(s*lw/2,y+w-.02,4.1),(s*lw/2,y,4.1)],R.uniform(.5,.95))
    y+=w
for s in(-1,1):
    for (a,b),(c,d) in zip(pr,pr[1:]):
        L=math.hypot(c-a,d-b)+.12; n=int(L/.5); 
        for k in range(n):
            y=-.4
            while y<13.3:
                w=R.uniform(.6,1.1); f=(k+.5)/n
                if R.random()>.05 and not(5<y<7.5 and s>0 and a==0): te2.caixa((s*(a+(c-a)*f),y+w/2,b+(d-b)*f+.06),(.6,w-.06,.05),R.uniform(.5,1.05),Matrix.Rotation(s*math.atan2(b-d,c-a),3,'Y'))
                y+=w
es2.caixa((0,6.6,2),(9,12.6,4),1)
CEM=Matrix.Translation((17.5,43,0))@Matrix.Rotation(math.radians(24),4,'Z')
for a,mt,n in((ce,MADV,'ce'),(te2,TEL,'cet'),(es2,ESC,'cee')): a.obj(n,mt,CEM)
# ---------- arvores
def arvore(p,h0,r,sem):
    r_=random.Random(sem); a=Malha()
    def ramo(p,d,L,r,n):
        q=V(p); k=max(3,int(L/.45)); 
        for i in range(k):
            d=(d+V((r_.uniform(-.2,.2),r_.uniform(-.2,.2),r_.uniform(-.09,.15)))).normalized(); e=q+d*(L/k); r2=r*(1-.55*(i+1)/k); r1=r*(1-.55*i/k)
            r1=max(r1,.035); r2=max(r2,.03); a.tubo(q,e+d*r2*.3,r1,r2,r_.uniform(.8,1),8 if r>.1 else 5 if r>.03 else 3)
            if n<4 and r2>.03 and i>=k*(.45 if n==0 else .2) and r_.random()<(.85 if n<4 else .7):
                u=d.cross(V((r_.uniform(-1,1),r_.uniform(-1,1),r_.uniform(-1,1)))).normalized(); an=r_.uniform(.45,1.05)
                ramo(e,(d*math.cos(an)+u*math.sin(an)+V((0,0,.12))).normalized(),L*r_.uniform(.5,.75),r2*r_.uniform(.5,.72),n+1)
            q=e
        if n<4 and r>.05:
            for s in(-1,1):
                u=d.cross(V((r_.uniform(-1,1),r_.uniform(-1,1),.2))).normalized(); ramo(q,(d+u*s*.55).normalized(),L*.68,r*.45,n+1)
    ramo(V(p),V((r_.uniform(-.1,.1),0,1)).normalized(),h0,r,0); return a.obj('arv',CAS)
arvore((7.6,33,-.2),4.6,.55,3); arvore((-13.5,31,-.2),4.4,.42,8); arvore((-19,44,-.2),4.2,.4,12); arvore((27,60,0),4,.4,21); arvore((-30,60,0),4,.4,22)
# ---------- chao
def cam_x(y): return -1.2+1.5*math.sin((y-3)*.115)-.0
def alt(x,y):
    d=x-cam_x(y); z=.10*noise.noise(V((x*.5,y*.5,0)))+.045*noise.noise(V((x*2.3,y*2.3,3)))+.02*noise.noise(V((x*7,y*7,5)))
    if abs(d)<2.2 and y<24:
        for s in(-.78,.78): z-=.15*math.exp(-((d-s)/.2)**2)
        z+=.05*math.exp(-(d/.35)**2)
    return z
g=Malha(); xs=[-60+ i*1.2 for i in range(43)]+[-8+i*.075 for i in range(int(17.1/.075))]+[9.2+i*1.2 for i in range(50)]; ys=[-1+i*.075 for i in range(int(26/.075))]+[25+i*.8 for i in range(90)]
idx={}
for j,yy in enumerate(ys):
    for i,xx in enumerate(xs):
        idx[i,j]=len(g.v); d=abs(xx-cam_x(yy)); g.v.append((xx,yy,alt(xx,yy))); g.c.append(1.0 if d<1.9 else .8)
g.f=[(idx[i,j],idx[i+1,j],idx[i+1,j+1],idx[i,j+1]) for j in range(len(ys)-1) for i in range(len(xs)-1)]
g.c=[1.0]*len(g.v); o=g.obj('chao',mat('grama',['5c7a73','66857c','72918a','66857c','7b998e'],(1.1,2.2,1),.88,passo=(.5,1.1,1)),liso=True)
GM=o.data.materials[0]; N=GM.node_tree.nodes; K=GM.node_tree.links; cam_=N['Principled BSDF'].outputs[0]
AR=mat('',['b88f62','cba97a','d6b98c','cba97a','c09a6c','a97650'],(1.2,2.6,1),.92,passo=(1.4,.4,1),em=GM); BE=mat('',['6a5038','5a4836'],(5,5,5),passo=(3,3,3),em=GM); SU=mat('',['a97650','96683f'],(6,1.5,3),.85,passo=(2,.6,1),em=GM)
mk=o.data.color_attributes.new('mk','FLOAT_COLOR','POINT'); V_=[]
for (x,y,_) in g.v:
    d=x-cam_x(y); w=1.75+.30*noise.noise(V((y*.9,3,1)))+.22*noise.noise(V((y*3.1,x*.4,7)))
    if y>17: w+=(y-17)*.35
    e=abs(d)-w if y<24.2 else 1; V_+=[e,min(abs(d-.78),abs(d+.78))-.17-.09*noise.noise(V((y*2.2,d,2))),0,1]
mk.data.foreach_set('color',V_); at=N.new('ShaderNodeAttribute'); at.attribute_name='mk'; sp=N.new('ShaderNodeSeparateXYZ'); K.new(at.outputs[1],sp.inputs[0])
def corta(eixo,lim,a,b):
    c_=N.new('ShaderNodeMath'); c_.operation='LESS_THAN'; c_.inputs[1].default_value=lim; K.new(sp.outputs[eixo],c_.inputs[0]); h=N.new('ShaderNodeMixShader'); K.new(c_.outputs[0],h.inputs[0]); K.new(a,h.inputs[1]); K.new(b,h.inputs[2]); return h.outputs[0]
K.new(corta(0,0,cam_,corta(0,-.09,BE,corta(1,0,AR,SU))),N['Material Output'].inputs[0])
ag=bpy.data.materials.new('agua'); ag.use_nodes=True; b=ag.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(.012,.010,.008,1); b.inputs['Roughness'].default_value=.06
w=Malha()
for yy in np.arange(1.5,15,.25):
    for s in(-.78,.78):
        c=cam_x(yy)+s; w.face([(c-.17,yy,-.125),(c+.17,yy,-.125),(cam_x(yy+.25)+s+.17,yy+.25,-.125),(cam_x(yy+.25)+s-.17,yy+.25,-.125)],1)

# ---------- milho seco
def pe(sem):
    r_=random.Random(sem); a=Malha(); h=r_.uniform(1.45,2.05); q=V((0,0,-.05)); d=V((r_.uniform(-.08,.08),r_.uniform(-.08,.08),1)).normalized(); k=7; P=[q]
    for i in range(k):
        d=(d+V((r_.uniform(-.05,.05),r_.uniform(-.05,.05),0))).normalized(); e=q+d*h/k; a.tubo(q,e,.030*(1-.5*i/k),.030*(1-.5*(i+1)/k),r_.uniform(.7,.95),5); q=e; P.append(q)
    for i in range(1,k+1):
        for _ in range(1):
            an=i*math.pi+r_.uniform(-.7,.7); o=V((math.cos(an),math.sin(an),0)); L=r_.uniform(.55,.95); n=4; p=V(P[i]); sub=r_.uniform(.5,1.25); lg=r_.uniform(.062,.095); c=r_.uniform(.6,1.15); lat=V((-o.y,o.x,0)); tor=r_.uniform(-1.2,1.2); ant=None
            for t in range(n+1):
                f=t/n; ang=sub-f*r_.uniform(2.3,2.9); 
                if t: p=p+(o*math.cos(ang)+V((0,0,math.sin(ang))))*(L/n)
                la=lg*math.sin(math.pi*min(1,f*.85+.13))*1.1; l=(lat*math.cos(tor*f)+V((0,0,math.sin(tor*f)))); nm=V((0,0,la*.5)); A,B,C=p-l*la+nm,p,p+l*la+nm
                if ant: a.face([ant[0],ant[1],B,A],c*(1-.25*f)); a.face([ant[1],ant[2],C,B],c*(.9-.25*f))
                ant=(A,B,C)
    if r_.random()<.6:
        z=P[4]; o=V((r_.uniform(-1,1),r_.uniform(-1,1),.6)).normalized(); a.tubo(z,z+o*.24,.034,.012,.9,6)
    for s in range(5): o=V((r_.uniform(-.5,.5),r_.uniform(-.5,.5),1)).normalized(); a.tubo(q,q+o*r_.uniform(.18,.3),.022,.012,.8,3)
    ob=a.obj('pe%d'%sem,MIL); sc.collection.objects.unlink(ob); return ob.data
PES=[pe(100+i) for i in range(14)]
def dentro_casa(x,y): p=CASAM.inverted()@V((x,y,0)); return -5.8<p.x<13 and -7.9<p.y<9.5
CAMS=[((-.3,-1.2,2.5),(-.2,24,3.3)),((3.0,6.6,2.9),(-3.2,14.6,1.0)),((6.4,15.2,2.8),(-4.6,21.4,1.35))]
def perto_cam(x,y):
    for c,a in CAMS[1:]:
        d=V((x-c[0],y-c[1])); f=V((a[0]-c[0],a[1]-c[1])).normalized()
        if d.length<1.1 or (d.length<3.4 and d.normalized().dot(f)>.55): return True
    return False
TR=V((-7.6,14.2)) 
n=0
y=1.9
while y<62:
    passo=.55 if y<16 else .75 if y<30 else 1.2
    x=-34 if y>16 else -16
    while x<(36 if y>16 else 17):
        x+=(.80 if y<30 else 1.15)*R.uniform(.85,1.15); d=abs(x-cam_x(y)); yy=y+R.uniform(-.13,.13)
        if d<2.35+.35*noise.noise(V((y*.4,1,1))) and y<24: continue
        if x*1.0>abs(yy)*1.05+2.5 or -x>yy*1.05+2.5: continue
        if dentro_casa(x,yy) or (abs(x+5.0)<2.7 and 9.4<yy<13.2) or (-6.4<x<0 and 5.4<yy<9.5 and x>-yy*.62): continue
        if y<4.2 and d<3.1: continue
        if R.random()<.10 or perto_cam(x,yy): continue
        o=bpy.data.objects.new('p',R.choice(PES)); sc.collection.objects.link(o); s=R.uniform(.82,1.12); de=R.uniform(0,.16) if R.random()<.88 else R.uniform(.4,1.1)
        o.matrix_world=Matrix.Translation((x,yy,alt(x,yy)))@Matrix.Rotation(R.uniform(0,6.28),4,'Z')@Matrix.Rotation(de,4,'X')@Matrix.Scale(s,4); n+=1
    y+=passo
# folhas e palha no chao
f=Malha()
for _ in range(90):
    y=1+R.random()**1.5*22; x=cam_x(y)+R.gauss(0,1.9); d=x-cam_x(y)
    if min(abs(d-.78),abs(d+.78))<.2 and R.random()<.8: continue
    an=R.uniform(0,6.28); L=R.uniform(.09,.18); w_=R.uniform(.035,.06); z=alt(x,y)+.012; u=V((math.cos(an),math.sin(an),R.uniform(-.1,.25)))*L; v=V((-math.sin(an),math.cos(an),R.uniform(-.3,.3)))*w_; c=V((x,y,z)); f.face([c-u,c-v,c+u,c+v],R.uniform(.5,1.4))
f.obj('palha',FOL)
cp=Malha()
def tufo(x,y,k,al):
    z=alt(x,y)-.02
    for _ in range(k):
        a=R.uniform(0,6.28); h=al*R.uniform(.55,1.1); d=V((math.cos(a),math.sin(a),0)); l=V((-d.y,d.x,0))*R.uniform(.030,.048); p=V((x,y,z))+d*R.uniform(0,.09); m_=p+d*h*.22+V((0,0,h*.65)); f_=p+d*h*.62+V((0,0,h)); c=R.uniform(.8,1.1)
        cp.face([p-l,p+l,m_+l*.8,m_-l*.8],c*.9); cp.face([m_-l*.8,m_+l*.8,f_],c)
for _ in range(330):
    y=R.uniform(1.2,24); s_=R.choice((-1,1)); x=cam_x(y)+s_*(2.0+abs(R.gauss(0,.28)))
    if y>17.5: x=cam_x(y)+R.uniform(-9,4)
    if abs(x-cam_x(y))>1.85+max(0,y-17)*.35 : tufo(x,y,R.randint(4,7),R.uniform(.28,.5))
for _ in range(60):
    x,y=R.uniform(-8.4,-2.4),R.uniform(9,13.4); tufo(x,y,R.randint(4,7),R.uniform(.28,.5))
cp.obj('capim',CAP)
# ---------- trator
t=Malha();pn=Malha();tr=Malha()
def roda(cx,cy,r,l):
    N=28; 
    for k in range(N):
        a,b=k*math.tau/N,(k+1)*math.tau/N; pa=lambda q,rr,yy:V((cx+math.cos(q)*rr,cy+yy,r+math.sin(q)*rr-.06))
        pf=[(r*.62,-l*.42),(r*.86,-l/2),(r*.97,-l*.36),(r*.97,l*.36),(r*.86,l/2),(r*.62,l*.42)]
        for (r1,y1),(r2,y2) in zip(pf,pf[1:]): pn.face([pa(a,r1,y1),pa(b,r1,y1),pa(b,r2,y2),pa(a,r2,y2)],.9)
        t.face([pa(a,r*.62,-l*.3),pa(b,r*.62,-l*.3),pa(b,r*.2,-l*.12),pa(a,r*.2,-l*.12)],.75); t.face([pa(a,r*.62,l*.3),pa(b,r*.62,l*.3),pa(b,r*.2,l*.12),pa(a,r*.2,l*.12)],.75)
        if k%1==0 and r>.5:
            for s in(-1,1): c=pa(a+(.05 if s>0 else 0),r*1.0,s*l*.22); pn.caixa(c,(.09,l*.5,.05),1,Matrix.Rotation(-a+math.pi/2,3,'Y')@Matrix.Rotation(s*.6,3,'Z'))
    t.tubo((cx,cy-l*.34,r-.06),(cx,cy+l*.34,r-.06),r*.22,r*.22,.9,12)
for s in(-1,1): roda(-.75,s*.78,.78,.4); roda(1.55,s*.5,.42,.2)
t.caixa((.95,0,1.12),(1.75,.52,.5),1); t.tubo((.08,0,1.36),(1.82,0,1.33),.27,.25,1,12); t.caixa((1.85,0,1.08),(.08,.56,.72),.8); 
for k in range(7): t.caixa((1.9,-.22+k*.073,1.08),(.03,.02,.6),.5)
t.caixa((.9,0,.78),(1.5,.36,.36),.6); t.caixa((-.55,0,.85),(1.1,.5,.55),.75); t.caixa((1.5,0,.45),(.12,1.0,.1),.7); t.tubo((1.5,0,.45),(1.5,0,.8),.05,.05,.7)
t.tubo((.9,.16,1.5),(.9,.16,2.15),.035,.035,.6,8); t.tubo((.45,-.15,1.5),(.45,-.15,1.82),.05,.05,.8,8)
t.tubo((.0,0,1.25),(-.42,0,1.68),.02,.02,.7)
for k in range(16): a,b=k*math.tau/16,(k+1)*math.tau/16; q=lambda z:V((-.42+math.sin(z)*.13,math.cos(z)*.21,1.68+math.sin(z)*.13)); t.tubo(q(a),q(b),.014,.014,.6,5)
t.caixa((-.95,0,1.32),(.42,.46,.05),.8); t.caixa((-1.15,0,1.5),(.05,.46,.36),.8,Matrix.Rotation(-.2,3,'Y'))
for s in(-1,1):
    for k in range(8): a=.35+k*.28; t.caixa((-.75+math.cos(a)*.9,s*.78,.72+math.sin(a)*.9),(.03,.44,.27),.85,Matrix.Rotation(-a,3,'Y'))
TM=Matrix.Translation((-5.0,11.2,0))@Matrix.Rotation(math.radians(-150),4,'Z')@Matrix.Rotation(.05,4,'X')@Matrix.Scale(1.18,4)
t.obj('trator',FER,TM); pn.obj('pneus',PNE,TM)
wd=bpy.data.worlds.new('w'); sc.world=wd; wd.use_nodes=True; N=wd.node_tree.nodes; N['Background'].inputs[0].default_value=(.80,.92,.86,1); N['Background'].inputs[1].default_value=.42
K=wd.node_tree.links; b2=N.new('ShaderNodeBackground'); b2.inputs[0].default_value=[(v/31)**2.2 for v in(20,22,20)]+[1]; lp=N.new('ShaderNodeLightPath'); ms=N.new('ShaderNodeMixShader'); K.new(lp.outputs['Is Camera Ray'],ms.inputs[0]); K.new(N['Background'].outputs[0],ms.inputs[1]); K.new(b2.outputs[0],ms.inputs[2]); K.new(ms.outputs[0],N['World Output'].inputs[0])
su=bpy.data.lights.new('sol','SUN'); su.energy=3.3; su.angle=.12; su.color=(1,.93,.80); o=bpy.data.objects.new('sol',su); sc.collection.objects.link(o); o.rotation_euler=V((.80,.42,-.62)).to_track_quat('-Z','Y').to_euler()
cd=bpy.data.cameras.new('c'); cd.sensor_fit='HORIZONTAL'; cd.lens_unit='FOV'; cd.angle=2*math.atan(math.tan(math.radians(40.1)/2)*W/H); cd.clip_end=400; co=bpy.data.objects.new('c',cd); sc.collection.objects.link(co); sc.camera=co
sc.render.engine='CYCLES'; c=sc.cycles; c.samples=AM; c.use_denoising=True; c.max_bounces=4; c.use_adaptive_sampling=True; c.adaptive_threshold=.03; sc.render.threads_mode='AUTO'
sc.render.resolution_x=W; sc.render.resolution_y=H; sc.view_settings.view_transform='Standard'
sc.render.image_settings.file_format='PNG'; sc.render.film_transparent=True; sc.render.image_settings.color_mode='RGBA'; sc.render.filepath=SAI+'.png'
print('pes',n,'montou',time.time()-T0,flush=True)

c.pixel_filter_type='BOX'; c.filter_width=.55; c.use_adaptive_sampling=False; c.use_denoising=True
import json
if QUAL==[0]:
    gx=[round(-12+i*.15,3) for i in range(121)]; gy=[round(i*.15,3) for i in range(175)]
    json.dump({'x0':-12,'y0':0,'passo':.15,'nx':121,'ny':175,'h':[round(alt(x,y),3) for y in gy for x in gx]},open(SAI+'_alt.json','w'))
def mira(i):
    co.location=CAMS[i][0]; co.rotation_euler=(V(CAMS[i][1])-co.location).to_track_quat('-Z','Y').to_euler()
for i in QUAL:
    mira(i); sc.render.filepath=SAI+'_%d.png'%i; bpy.ops.render.render(write_still=True); print('render',i,time.time()-T0,flush=True)
def zmat(extra):
    ov=bpy.data.materials.new('z'); ov.use_nodes=True; N=ov.node_tree.nodes; L=ov.node_tree.links; N.clear(); g_=N.new('ShaderNodeCameraData'); a=N.new('ShaderNodeMath'); a.inputs[1].default_value=extra; d=N.new('ShaderNodeMath'); d.operation='DIVIDE'; d.inputs[1].default_value=100; em=N.new('ShaderNodeEmission'); ou=N.new('ShaderNodeOutputMaterial'); L.new(g_.outputs['View Distance'],a.inputs[0]); L.new(a.outputs[0],d.inputs[0]); L.new(d.outputs[0],em.inputs[0]); L.new(em.outputs[0],ou.inputs[0]); return ov
za,zc=zmat(0),zmat(.35)
for o in sc.objects:
    if o.type=='MESH':
        for q in range(len(o.data.materials)): o.data.materials[q]=zc if o.name.split('.')[0] in('chao','capim','palha') else za
sc.world=None; sc.view_settings.view_transform='Raw'; c.samples=1; c.use_adaptive_sampling=False; c.use_denoising=False; c.max_bounces=0; c.pixel_filter_type='BOX'; c.filter_width=.01
sc.render.image_settings.color_mode='BW'; sc.render.image_settings.color_depth='16'
for i in QUAL: mira(i); sc.render.filepath=SAI+'_%d_z.png'%i; bpy.ops.render.render(write_still=True)
print('fim',time.time()-T0)
