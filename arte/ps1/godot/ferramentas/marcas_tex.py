# Marcas de tiro: oito quadros de 64 numa tira só (madeira, metal, reboco, terra, sangue, pano, vidro, nuvem de poeira).
import os, numpy as np
from PIL import Image, ImageFilter
R=np.random.default_rng(7); N=64; F=4; M=N*F
yy,xx=np.mgrid[0:M,0:M]; X=(xx+.5)/M*2-1; Y=(yy+.5)/M*2-1; ANG=np.arctan2(Y,X); D=np.hypot(X,Y)
def grao(e):
    a=R.random((max(2,M//e),)*2)*255; return np.asarray(Image.fromarray(a.astype('uint8')).resize((M,M),Image.BICUBIC)).astype(float)/255
def borda(n,f,s): return sum(s/(k+1)*np.sin(ANG*f*(k+1)+R.random()*6.3) for k in range(n))
def lim(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def junta(C): 
    cor=np.zeros((M,M,3)); al=np.zeros((M,M))
    for c,a in C:
        a=np.clip(a,0,1)[...,None]; g=al[...,None]; novo=a+g*(1-a); cor=np.where(novo>0,(np.array(c)*a+cor*g*(1-a))/np.maximum(novo,1e-6),cor); al=novo[...,0]
    im=np.dstack([np.clip(cor,0,1),al])*255; return Image.fromarray(im.astype('uint8'),'RGBA').resize((N,N),Image.BOX)
def var(c,g,k=.35): return np.array(c)*(1-k+2*k*g[...,None])
furo=lambda r,n=.02: 1-lim(r,r+.05,D+borda(4,3,n)+.0)
def madeira():
    L=[]; g=grao(6)
    a=np.zeros((M,M))
    for _ in range(26):                                    # lascas arrancadas no sentido da tábua
        y0=R.normal(0,.13); x0=R.normal(0,.10); c=R.uniform(.18,.62); h=R.uniform(.012,.035); a=np.maximum(a,(np.abs(Y-y0-(X-x0)*R.normal(0,.06))<h*(1-np.abs(X-x0)/c))*1.0)
    return junta([((.10,.07,.05),(1-lim(.20,.52,np.hypot(X*.7,Y*1.3)))*.55),(var((.72,.56,.38),g),a*.95),((.30,.20,.12),(1-lim(.13,.24,D+borda(5,4,.05)))*.9),((.03,.02,.02),furo(.16,.03))])
def metal():
    g=grao(8); return junta([((.12,.10,.09),(1-lim(.18,.50,D))*.6),(var((.80,.80,.76),g,.3),(1-lim(.24,.32,D+borda(6,5,.05)))*.95),((.32,.31,.30),(1-lim(.16,.21,D))),((.02,.02,.02),furo(.15))])
def reboco():
    g=grao(10); r=[]
    for _ in range(6): t=R.random()*6.3; q=np.abs(np.sin(ANG-t+.25*np.sin(D*14+t))); r.append((q*D<.013)*(np.cos(ANG-t)>0)*(D<R.uniform(.4,.85)))
    return junta([((.16,.14,.12),np.max(r,0)*.75),(var((.66,.62,.55),g,.35),(1-lim(.32,.37,D+.30*(grao(14)-.5)+.22*(grao(30)-.5)))*.9),((.26,.23,.20),(1-lim(.20,.30,D+.16*(grao(12)-.5)))*.95),((.03,.025,.02),furo(.17,.025))])
def terra():
    g=grao(8); f=grao(20); return junta([(var((.30,.22,.14),f,.4),(1-lim(.25,.85,D+borda(5,5,.10)))*.75),(var((.17,.12,.08),g,.4),(1-lim(.20,.42,D+borda(5,4,.08)))*.95),((.05,.035,.025),furo(.13,.04)*.9)])
def sangue():
    a=(1-lim(.24,.34,D+borda(7,4,.13)))
    for _ in range(46): t=R.random()*6.3; r=R.uniform(.25,.9); q=R.uniform(.015,.06)*(1.15-r); u=(X-np.cos(t)*r)*np.cos(t)+(Y-np.sin(t)*r)*np.sin(t); w=-(X-np.cos(t)*r)*np.sin(t)+(Y-np.sin(t)*r)*np.cos(t); a=np.maximum(a,(np.hypot(u/2.6,w)<q)*1.0)
    for _ in range(5): x0=R.normal(0,.16); c=R.uniform(.35,.9); a=np.maximum(a,(np.abs(X-x0)<.022)*(Y>0)*(Y<c)*1.0)
    return junta([(var((.27,.035,.035),grao(12),.35),a*.92)])
def pano(): return junta([((.10,.08,.07),(1-lim(.14,.40,D))*.6),((.03,.025,.025),(1-lim(.12,.15,np.hypot(X*1.7,Y*.8)+borda(5,5,.04))))])
def vidro():
    a=np.zeros((M,M))
    for _ in range(11): t=R.random()*6.3; a=np.maximum(a,(np.abs(np.sin(ANG-t+.12*np.sin(D*18+t)))*D<.011)*(np.cos(ANG-t)>0)*(D<R.uniform(.5,.98))*.85)
    for r in(.26,.45): a=np.maximum(a,(np.abs(D+borda(5,5,.05)-r)<.012)*(np.sin(ANG*3+r*20)>-.2)*.7)
    return junta([((.85,.92,.90),a),((.03,.04,.04),furo(.10,.04))])
def nuvem():
    g=grao(24)*.6+grao(10)*.4; return junta([((1,1,1),(1-lim(.15,.92,D+borda(4,3,.10)))*(.35+.75*g))])
T=Image.new('RGBA',(N*8,N)); 
for k,f in enumerate([madeira,metal,reboco,terra,sangue,pano,vidro,nuvem]): T.paste(f(),(k*N,0))
aqui=os.path.dirname(os.path.abspath(__file__)); T.save(os.path.join(aqui,'../arte/marcas.png'))
