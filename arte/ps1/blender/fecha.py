
import numpy as np, sys, math
from PIL import Image
P,D=sys.argv[1],sys.argv[2]; CAMS=[((-.3,-1.2,2.5),(-.2,24,3.3)),((3.0,6.6,2.9),(-3.2,14.6,1.0)),((6.4,15.2,2.8),(-4.6,21.4,1.35))]
NEV=np.array([20/31,22/31,20/31]); rng=np.random.RandomState(4)
def onda(a,s,am):
    r=np.random.RandomState(s); h=0
    for k,p in zip((3,5,9,17,33),(1,.7,.45,.22,.12)): h=h+p*np.abs(np.sin(a*k*.5+r.uniform(0,6.28)))
    return h*am
for i in map(int,sys.argv[4].split(',')):
    im=np.asarray(Image.open(f'{P}_{i}.png').convert('RGBA')).astype(float)/255; b=im[...,:3]; al=im[...,3:]; H,W=b.shape[:2]; d=np.asarray(Image.open(f'{P}_{i}_z.png')).astype(float)/65535*100; ceu=d<.01; m=np.pad(d,1,mode='edge'); dm=np.max([m[a:a+H,e:e+W] for a in range(3) for e in range(3)],0); dc=np.where(ceu,dm,d)
    g=b.mean(-1,keepdims=True); b=g+(b-g)*.80
    f=np.clip((dc-10)/(62-10),0,1)*.94; b=b*(1-f[...,None])+NEV*f[...,None]
    o,a=map(np.array,CAMS[i]); fw=(a-o)/np.linalg.norm(a-o); r=np.cross(fw,[0,0,1]); r/=np.linalg.norm(r); u=np.cross(r,fw); th=math.tan(math.radians(40.1)/2)
    X=((np.arange(W)+.5)/W*2-1)*th*W/H; Y=(1-(np.arange(H)+.5)/H*2)*th; v=fw+X[None,:,None]*r+Y[:,None,None]*u; az=np.arctan2(v[...,0],v[...,1]); el=np.arctan2(v[...,2],np.hypot(v[...,0],v[...,1]))
    s=np.ones((H,W,3))*NEV
    for sd,am,bs,t in((3,.050,.035,.955),(8,.036,.025,.90),(15,.022,.015,.845)): s=np.where((el<bs+onda(az,sd,am))[...,None],NEV*np.array([t*.985,t,t*.985]),s)
    pin=np.zeros((H,W),bool); r2=np.random.RandomState(6)
    for _ in range(150):
        c0=r2.uniform(-3.1,3.1); h=r2.uniform(.05,.12); y=(h-el)/h; dx=np.abs(np.angle(np.exp(1j*(az-c0)))); pin|=(y>0)&(dx<h*.20*y*(.62+.38*((y*8)%1)))
    s=np.where((pin&(el>-.05))[...,None],NEV*np.array([.80,.83,.82]),s); b=b*al+s*(1-al)
    Image.fromarray((np.clip(b,0,1)*255).round().astype('uint8')).save(f'{D}/fazenda_{i}.png',optimize=True)
    v=np.where(ceu,0,np.clip(d*655.35,1,65535)).round().astype(int); Image.fromarray(np.stack([v>>8,v&255,v*0],-1).astype('uint8')).save(f'{D}/fazenda_{i}_z.png',optimize=True)
