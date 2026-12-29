# Texturas da fazenda desenhadas aqui (telha, tijolo, chao, estrada, capim, janela, porta, caixote). Uso: python3 fazenda_tex.py
import numpy as np, os; from PIL import Image, ImageDraw, ImageFilter
SAI=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../arte/fazenda_ps1/'); h=lambda x: np.array([int(x[i:i+2],16)/255 for i in(0,2,4)])
def nuvem(w,hh,kx,ky,sd,o=4):                    # emenda dos dois lados
    r=np.random.RandomState(sd); z=0
    for k in range(o):
        a=r.rand(max(2,ky*2**k),max(2,kx*2**k)).astype('f'); a=np.tile(a,(3,3)); z=z+.55**k*np.asarray(Image.fromarray(a).resize((w*3,hh*3),Image.BICUBIC))[hh:2*hh,w:2*w]
    return (z-z.min())/(z.max()-z.min())
def rampa(u,*c): u=np.clip(u,0,1)*(len(c)-1); i=np.minimum(u.astype(int),len(c)-2); f=(u-i)[...,None]; C=np.array([h(q) for q in c]); return C[i]*(1-f)+C[i+1]*f
def salva(n,a): Image.fromarray((np.clip(a,0,1)*255).astype('uint8')).save(SAI+n+'.png')
def madeira(w,hh,N,sd,c):
    o=np.zeros((hh,w,3)); p=hh//N; r=np.random.RandomState(sd)
    for i in range(N):
        v=nuvem(w,p,3,12,sd*31+i,3); f=nuvem(w,p,2,3,sd*57+i,2); y=np.arange(p)[:,None]; t=rampa(.2+.45*v+.22*(.5+.5*np.sin((y/p*8+f*6)*2.2))+r.uniform(-.12,.12),*c); t[0]*=1.15; t[-1]*=.3; o[i*p:i*p+p]=t
    return o
M=('2f281e','5d503c','85765a','a08e70')
# telha: fiadas desencontradas, cada uma de um tom
r=np.random.RandomState(3); o=np.zeros((256,256,3)); g=nuvem(256,256,40,40,2,3)
for j in range(16):
    x=-r.randint(4,20) if j%2 else 0; ini=x
    while x<256:
        w=r.randint(18,30); w=w if x+w<246 else 256-x; a,b=max(x,0),min(x+w,256); y=np.arange(16)[:,None]/16; t=rampa(np.clip(.30+r.uniform(-.16,.22)+.45*(g[j*16:j*16+16,a:b]-.4)+.10*y,0,1),'25221c','565040','7f745c'); t[:2]*=.38; t[-1]*=1.2; t[:,:1]*=.45; o[j*16:j*16+16,a:b]=t; x+=w
m=nuvem(256,256,4,3,5); o*=(1.08-.40*m)[...,None]; o=o*(1-.18*np.clip(m*2-1,0,1)[...,None])+h('4b5a42')*.18*np.clip(m*2-1,0,1)[...,None]; salva('telha',o)
# tijolo
o=np.ones((128,128,3))*h('3a2f29')*(.7+.6*nuvem(128,128,30,30,6,2)[...,None]); g=nuvem(128,128,30,30,8,3)
for i in range(16):
    for j in range(-1,8):
        a=j*16+(8 if i%2 else 0); t=rampa(.28+r.rand()*.45+.35*(g-.5),'3c231b','7a4736','a06a50'); m=np.zeros((128,128)); m[i*8+1:i*8+8,max(a+1,0):max(a+16,0)]=1; m[i*8+1:i*8+8,(a+1)%128:128 if a+16>128 else 0]=1; o=np.where(m[...,None]>0,t*(1.12 if 0 else 1),o)
o*=(1.1-.35*nuvem(128,128,4,4,9))[...,None]; salva('tijolo',o)
def fios(w,hh,n,sd,c0,c1,c2,comp=(6,16)):        # capim visto de cima: milhares de riscos curtos
    q=np.random.RandomState(sd); K=2; im=Image.new('L',(w*K,hh*K),70); d=ImageDraw.Draw(im)
    for _ in range(n):
        x,y=q.rand()*w*K,q.rand()*hh*K; a=q.rand()*6.28; l=q.uniform(*comp)*K; v=int(q.uniform(30,235)); 
        for dx in(-w*K,0,w*K):
            for dy in(-hh*K,0,hh*K):
                if -40<x+dx<w*K+40 and -40<y+dy<hh*K+40: d.line([x+dx,y+dy,x+dx+np.cos(a)*l,y+dy+np.sin(a)*l],fill=v,width=2)
    u=np.asarray(im.resize((w,hh),Image.LANCZOS)).astype(float)/255; return rampa(.12+.78*u,c0,c1,c2)
g=fios(256,256,9000,11,'2f3f3b','53695f','7f9688'); s=fios(256,256,9000,12,'40392a','72674a','a49468'); m=np.clip(nuvem(256,256,3,3,4)*2-.95,0,1)[...,None]*.6; o=g*(1-m)+s*m; o*=(.86+.28*nuvem(256,256,6,6,14))[...,None]; salva('campo',o)
# estrada de terra com dois sulcos; beira comida
def terra(w,hh,sd,c): 
    a=nuvem(w,hh,60,60*hh//w,sd,2); b=nuvem(w,hh,7,7*hh//w,sd+1,4); q=np.random.RandomState(sd); o=rampa(.18+.38*a+.34*b,*c); 
    for _ in range(w*hh//420): x,y=q.randint(w-3),q.randint(hh-3); k=q.randint(1,3); o[y:y+k,x:x+k]*=1.22; o[y+k,x:x+k]*=.6      # pedrinha
    return o
W,H=256,512; e=terra(W,H,21,('6f573f','a0845f','c9ae86')); x=np.arange(W)[None]; bor=nuvem(W,H,7,14,7)
for c in(86,170): q=np.clip(1-np.abs(x+6*np.sin(np.arange(H)[:,None]*4*np.pi/H)-c)/19,0,1)*(.6+.6*bor); e*=(1-.42*q)[...,None]
d=np.minimum(x,W-1-x)+bor*44; e*=np.clip(.55+(d-38)/18,0,1)[...,None]; salva('estrada',np.dstack([e,np.clip((d-37)/2,0,1)]))
W,H=128,256; e=terra(W,H,31,('6b5a42','94805d','b09a74')); x=np.arange(W)[None]; d=np.minimum(x,W-1-x)+nuvem(W,H,5,10,17)*36; salva('trilha',np.dstack([e*np.clip(.6+(d-28)/28,0,1)[...,None],np.clip((d-27)/2,0,1)]))
# touceira: folhas finas que abrem para os lados
def touceira(n,sd,c,N=46):
    q=np.random.RandomState(sd); K=3; T=192*K; im=np.zeros((T,T,4)); I=Image.new('RGBA',(T,T),(0,0,0,0)); d=ImageDraw.Draw(I)
    for k in range(N):
        x0=T*q.uniform(.10,.90); alt=T*q.uniform(.45,.97)*(1-.35*abs(x0/T-.5)*2); incl=(x0/T-.5)*.55+q.uniform(-.22,.22); cv=q.uniform(-.10,.25)*np.sign(incl); lg=q.uniform(3.2,6.5)*K/2; tom=q.uniform(.30,1.0)*(.55+.45*k/N); P=[]
        for u in np.linspace(0,1,12): P.append((x0+T*(incl*u*.45+cv*u*u*.6),T-alt*(u-.10*u*u*abs(incl)*2)))
        for j in range(11):
            u=j/11; cor=rampa(np.array([[tom*(.25+.75*u)]]),*c)[0,0]; wd=max(2,int(lg*(1-u**1.6)*1.5)); d.line([P[j],P[j+1]],fill=tuple(int(v*255) for v in cor)+(255,),width=wd)
    a=np.asarray(I).astype(float)/255; a[...,:3]*=a[...,3:]; a=a.reshape(192,K,192,K,4).mean((1,3)); al=a[...,3:]; b=np.asarray(I.convert('RGBA').filter(ImageFilter.GaussianBlur(9)).resize((192,192))).astype(float)/255; fundo=b[...,:3]/np.maximum(b[...,3:],.02); cor=np.where(al>.02,a[...,:3]/np.maximum(al,1e-3),np.clip(fundo,0,1)*.9+h(c[1])*.1); salva(n,np.dstack([cor,np.clip(al[...,0]*1.5,0,1)]))
touceira('capim',5,('33443f','668073','a3baa6')); touceira('seca',8,('41382a','85754f','bcaa78'))
# janela, porta e caixote
f=np.rot90(madeira(192,128,8,41,M))[:192,:128]; f=np.asarray(Image.fromarray((f*255).astype('uint8')).resize((64,96),Image.LANCZOS)).astype(float)/255; j=f*1.05; v=np.linspace(.05,.17,82)[:,None,None]*np.array([.75,1,1.05])+.03*nuvem(50,82,4,3,5)[...,None]; j[7:89,7:57]=v
for a,b in((slice(46,51),slice(7,57)),(slice(7,89),slice(30,34))): j[a,b]=f[a,b]*.85
j[7:9,7:57]*=.3; j[7:89,7:9]*=.3; j[51:53,9:57]*=.3; j[14:30,14:16]=[.33,.40,.38]; j[60:70,40:41]=[.3,.36,.35]
for k in range(12): j[12+k,40-k]=[.30,.37,.36]
salva('janela',j)
w=np.rot90(madeira(192,96,4,61,('241c16','443629','66543f','83705a'))).copy(); m=nuvem(96,192,5,7,62)
for a,b,c,d in((10,14,86,88),(10,106,86,182)): w[b:b+3,a:c]*=.4; w[d-3:d,a:c]*=1.25; w[b:d,a:a+3]*=.4; w[b:d,c-3:c]*=1.2
w*=(.75+.5*m)[...,None]; w[92:104,78:84]=h('b0a78f')*.9; w[170:]*=np.linspace(1,.55,22)[:,None,None]; salva('porta',w)
w=np.rot90(madeira(128,128,8,71,M)).copy()*.95; q=madeira(128,16,1,72,M)
for y in(0,56,112): w[y:y+16]=q*1.15; w[y+16:y+19]*=.4
im=Image.fromarray((np.clip(w,0,1)*255).astype('uint8')); salva('caixote',np.asarray(im).astype(float)/255)
