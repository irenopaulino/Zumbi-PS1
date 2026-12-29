# Texturas da casa da fazenda por dentro. Tudo desenhado aqui; nenhuma vem de pacote.
# Uso: python3 casa_tex.py (grava em arte/dentro)
import numpy as np, sys; from PIL import Image, ImageDraw, ImageFilter, ImageFont
import os; AQUI=os.path.dirname(os.path.abspath(__file__)); ARTE=os.path.join(AQUI,'../../arte/'); R=np.random.RandomState(7); h=lambda x: np.array([int(x[i:i+2],16)/255 for i in(0,2,4)])
def nuvem(w,hh,kx,ky,sd,o=4):
    r=np.random.RandomState(sd); z=0
    for k in range(o):
        a=r.rand(max(2,ky*2**k),max(2,kx*2**k)).astype('f'); a=np.concatenate([a,a[:,:1]],1); z=z+.5**k*np.asarray(Image.fromarray(a).resize((w,hh),Image.BICUBIC))
    return (z-z.min())/(z.max()-z.min())
def rampa(u,*c): u=np.clip(u,0,1)*(len(c)-1); i=np.minimum(u.astype(int),len(c)-2); f=(u-i)[...,None]; C=np.array([h(q) for q in c]); return C[i]*(1-f)+C[i+1]*f
def salva(n,a): Image.fromarray((np.clip(a,0,1)*255).astype('uint8')).save(ARTE+'dentro/'+n+'.png')
def madeira(w,hh,N,sd,c,junta=True):          # tabuas deitadas com veio, no e emenda
    o=np.zeros((hh,w,3)); p=hh//N; r=np.random.RandomState(sd)
    for i in range(N):
        v=nuvem(w,p,3,14,sd*31+i,3); f=nuvem(w,p,2,3,sd*57+i,3); y=np.arange(p)[:,None]; anel=.5+.5*np.sin((y/p*9+f*7)*2.2); t=rampa(.18+.42*v+.28*anel+r.uniform(-.13,.13),*c)
        nx,ny=r.randint(10,w-10),r.randint(4,p-4); d=np.hypot((np.arange(w)[None]-nx)/2.2,y-ny); t*=np.clip(.35+d/5,0,1)[...,None]
        if junta: t[0]*=1.18; t[-1]*=.22; t[-2]*=.55; x=r.randint(w); t[:,x]*=.25; t[:,(x+1)%w]*=1.1
        o[i*p:i*p+p]=t
    return o
C=('241f19','4d4335','7b6d56','9a8b6e')
piso=madeira(256,256,8,3,C); m=nuvem(256,256,3,3,9)[...,None]; salva('piso',piso*(.55+.55*m)*np.array([1,.97,.93])); salva('tabua',madeira(128,64,2,5,C)); salva('teto',madeira(256,256,8,8,('1c1a17','3a352c','5a5243','716752')))
# parede de 2,7 m: papel listrado com ramo, manchado de infiltracao, lambri embaixo
W=H=256; x=np.arange(W)[None]; y=np.arange(H)[:,None]; pap=rampa(.45+.12*np.sign(np.sin(x*2*np.pi/32))*np.ones((H,1))+.18*(nuvem(W,H,24,24,4,2)-.5),'4a4c3c','6f705a','8d8c72')
im=Image.new('L',(W*4,H*4),0); d=ImageDraw.Draw(im)
for i in range(8):
    for j in range(8):
        cx=(i*32+16)*4; cy=(j*32+(16 if i%2 else 0))*4
        for s in(-1,1):
            for a,b in((10,0),(6,-9),(7,9)): d.ellipse([cx+s*a*4-14,cy+b*4-22,cx+s*a*4+14,cy+b*4+22],fill=170)
        d.ellipse([cx-16,cy-26,cx+16,cy+26],fill=255); d.line([cx,cy-60,cx,cy+60],fill=200,width=6)
ram=np.asarray(im.resize((W,H),Image.LANCZOS))/255.; pap=pap*(1-.34*ram[...,None])+h('3e3a2c')*.34*ram[...,None]
inf=nuvem(W,H,4,2,12); esc=nuvem(W,H,26,2,13,3); suj=np.clip((inf-.45)*2.2,0,1)*.6+np.clip(1-y/70,0,1)*np.clip(esc*1.6-.3,0,1)*.75; pap=pap*(1-suj[...,None]*np.array([.62,.68,.78])); borda=np.clip(1-abs(inf-.47)/.018,0,1)[...,None]; pap=pap*(1-borda*.45)
rasg=nuvem(W,H,5,5,21,5); q=np.clip((rasg-.66)/.02,0,1)[...,None]; rip=madeira(W,H,16,11,C)*.62; fio=np.clip(1-abs(rasg-.655)/.012,0,1)[...,None]; pap=pap*(1-q)+rip*q; pap=pap*(1-fio)+(h('a7a288')*.9)*fio
lam=np.rot90(madeira(86,W,8,6,('1f1b16','3f382c','655a47','857860')))[:, :]; lam=np.asarray(Image.fromarray((np.clip(lam,0,1)*255).astype('uint8')).resize((W,86))).astype(float)/255; pap[170:]=lam; pap[166:172]=h('6b5f4a')*np.array([1.2,1.1,.9,.7,.4,.25])[:,None,None]; pap[238:241]*=.35; pap[241:]*=.85
salva('papel',pap)
pr=np.random.RandomState(4); tj=np.zeros((128,128,3)); n=nuvem(128,128,24,24,3,3)
for i in range(8):
    for j in range(-1,5):
        a=j*32+(16 if i%2 else 0); t=rampa(.3+pr.rand()*.45+.3*(n-.5),'2a1c17','573a2e','7c5442'); m=np.zeros((128,128)); m[i*16+1:i*16+15,max(a+1,0):max(a+31,0)]=1; tj+=t*m[...,None]
tj=np.where(tj.sum(2,keepdims=True)<.02,h('35322b')*(.7+.5*n[...,None]),tj); salva('tijolo',tj); salva('fuligem',np.ones((8,8,3))*.018)
# ---- sangue: (alfa) grosso e escuro no meio, fino na beira
SG=('6b1a14','4a0f0c','2a0807','180505')
def sangue(n,campo,corte,alt=.35):
    a=np.clip((campo-corte)/.05,0,1); u=np.clip((campo-corte)/alt,0,1); c=rampa(u,*SG); c+=np.clip(nuvem(campo.shape[1],campo.shape[0],30,30,5,2)-.80,0,1)[...,None]*np.array([1.,.5,.45])*1.6*(u[...,None]>.3); salva(n,np.dstack([c,a*(.80+.18*u)]))
def bola(w,hh,sd,f=.42):
    yy,xx=np.mgrid[:hh,:w]; r=np.hypot((xx/w-.5)*2,(yy/hh-.5)*2); return 1-r+(nuvem(w,hh,5,5,sd,4)-.5)*f*2
def pingos(b,sd,n,r0=.01,r1=.05,cx=.5,cy=.5,esp=.5):
    r=np.random.RandomState(sd); hh,w=b.shape; yy,xx=np.mgrid[:hh,:w]
    for _ in range(n): a=r.rand()*6.28; q=r.rand()**.6*esp; px=(cx+np.cos(a)*q)*w; py=(cy+np.sin(a)*q)*hh; s=r.uniform(r0,r1)*w*(1-q); e=1+r.rand()*1.5; dx,dy=xx-px,yy-py; u=dx*np.cos(a)+dy*np.sin(a); v=-dx*np.sin(a)+dy*np.cos(a); b=np.maximum(b,.75-.45*np.hypot(u/e,v)/max(s,.8))
    return b
sangue('poca',pingos(bola(256,256,31),2,60,.008,.03,esp=.55),.34)
sangue('jorro',pingos(bola(256,256,44,.7)*.0+pingos(np.zeros((256,256))-1,9,150,.012,.07,.5,.55,.5),6,90,.004,.02,esp=.5),.30)
w,hh=512,128; yy,xx=np.mgrid[:hh,:w]; risc=nuvem(w,hh,2,26,17,3); meio=1-abs((yy/hh-.5+.08*np.sin(xx/w*7))*2.3); sangue('arrasto',meio*.75+risc*.62-.28*(nuvem(w,hh,9,3,18)),.42)
def pinta(n,w,hh,f,corte=.35,bl=1.2):
    im=Image.new('L',(w*4,hh*4),0); f(ImageDraw.Draw(im)); a=np.asarray(im.filter(ImageFilter.GaussianBlur(bl*4)).resize((w,hh),Image.LANCZOS))/255.; sangue(n,a*(.62+.55*nuvem(w,hh,10,10,len(n)*7,3)),corte)
def mao(d,ox=0,oy=0,k=1,desce=0):
    P=lambda x,y:(ox+x*k,oy+y*k); d.ellipse([*P(120,250),*P(290,420)],fill=255)
    for a,b,c,e,r in((140,290,95,140,20),(180,270,165,90,21),(222,270,232,85,21),(262,290,295,130,19),(140,350,50,270,22)):
        for t in np.linspace(0,1,26): q=P(a+(c-a)*t,b+(e-b)*t); d.ellipse([q[0]-r*k,q[1]-r*k,q[0]+r*k,q[1]+r*k],fill=255)
        if desce:
            x0,y0=P(a,b); d.line([x0,y0,x0+r*k,y0+desce*(.6+.4*R.rand())],fill=230,width=int(26*k))
pinta('maos',128,256,lambda d:(mao(d,20,0,.85,560),mao(d,200,130,.75,480)),.40)
def pe(d,ox,oy,s):                             # pe pequeno, descalco
    d.ellipse([ox-20,oy+48,ox+20,oy+98],fill=255); d.polygon([(ox-15,oy+70),(ox+17,oy+70),(ox+27,oy+10),(ox-25,oy+10)],fill=235); d.ellipse([ox-29,oy-18,ox+29,oy+34],fill=255)
    for i in range(5): r=11-i*1.4; px=ox+s*(-22+i*11.5); py=oy-32+i*i*1.3+(0 if i else 3); d.ellipse([px-r,py-r,px+r,py+r],fill=255)
pinta('pezinho',32,48,lambda d: pe(d,64,82,1),.36,.5)
# ---- pistas: cartaz e desenhos de giz de cera
def fonte(t):
    for f in('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf','/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf'):
        try: return ImageFont.truetype(f,t)
        except OSError: pass
    return ImageFont.load_default(t)
def papelzinho(im,sd,cor=(.80,.77,.64)):
    a=np.asarray(im.convert('RGB')).astype(float)/255; hh,w=a.shape[:2]; n=nuvem(w,hh,3,4,sd); return a*np.array(cor)*(.62+.45*n[...,None])*(1-.35*np.clip((nuvem(w,hh,2,3,sd+1)-.55)*4,0,1))[...,None]
im=Image.new('RGB',(384,512),(240,238,230)); d=ImageDraw.Draw(im); f=fonte(78); d.rectangle([0,18,384,112],fill=(120,24,20)); d.text((192,64),'MISSING',font=f,fill=(240,235,225),anchor='mm')
fo=Image.new('L',(256,256),150); g=ImageDraw.Draw(fo); g.rectangle([0,150,256,256],fill=120); g.ellipse([66,30,190,190],fill=46); g.rectangle([62,100,92,214],fill=46); g.rectangle([164,100,194,214],fill=46); g.polygon([(50,256),(82,196),(174,196),(206,256)],fill=205); g.rectangle([112,160,144,206],fill=176); g.ellipse([84,60,172,178],fill=196); g.pieslice([76,34,180,122],180,360,fill=46)
for ex in(110,146): g.ellipse([ex-8,108,ex+8,121],fill=60); g.line([ex-10,99,ex+10,98],fill=90,width=3)
g.line([112,150,128,154,144,150],fill=120,width=4); g.line([128,122,126,136],fill=165,width=4)
fo=fo.filter(ImageFilter.GaussianBlur(2.2)).resize((250,250)); im.paste(Image.merge('RGB',[fo.point(lambda v:v*k) for k in(1,.96,.86)]),(67,124)); d.rectangle([66,123,317,374],outline=(40,38,34),width=4)
d.text((192,408),'AGE 9',font=fonte(38),fill=(40,38,34),anchor='mm')
for k,wd in((442,260),(464,220),(486,250)): d.rectangle([192-wd/2,k,192+wd/2,k+7],fill=(96,92,84))
salva('cartaz',papelzinho(im.resize((192,256),Image.LANCZOS),61))
def giz(d,p,c,w=9):
    for _ in range(3): d.line([(x+R.uniform(-3,3),y+R.uniform(-3,3)) for x,y in p],fill=c,width=int(w*R.uniform(.5,1)))
def des(n,f,sd): im=Image.new('RGB',(512,384),(238,234,222)); f(ImageDraw.Draw(im)); salva(n,papelzinho(im.filter(ImageFilter.GaussianBlur(1)).resize((192,144),Image.LANCZOS),sd))
def boneco(d,x,y,a,c,saia=None):
    giz(d,[(x+np.cos(t)*a*.16,y-a*.84+np.sin(t)*a*.16) for t in np.linspace(0,6.3,14)],c); giz(d,[(x,y-a*.68),(x,y-a*.3)],c); giz(d,[(x-a*.14,y),(x,y-a*.3),(x+a*.14,y)],c); giz(d,[(x-a*.25,y-a*.5),(x,y-a*.6),(x+a*.25,y-a*.45)],c)
    if saia: giz(d,[(x,y-a*.62),(x-a*.2,y-a*.24),(x+a*.2,y-a*.24),(x,y-a*.62)],saia,14)
def mina(d):                                   # ela de maos dadas com um homem alto e preto, indo para a boca do morro
    giz(d,[(180,330),(260,150),(340,90),(430,130),(505,320)],(70,90,60),12)
    for k in range(60): a=R.rand()*6.28; giz(d,[(360,270),(360+np.cos(a)*48,270+np.sin(a)*62)],(20,18,18),12)
    boneco(d,95,335,110,(60,40,30),(170,40,34))
    for k in range(5): boneco(d,170+R.uniform(-3,3),338,250,(22,20,20))
    giz(d,[(120,285),(128,250)],(60,40,30)); giz(d,[(10,345),(500,342)],(90,80,50),12)
def casa(d):
    giz(d,[(150,320),(150,190),(250,110),(350,190),(350,320),(150,320)],(90,60,40),12); giz(d,[(230,320),(230,250),(270,250),(270,320)],(150,40,34),12)
    for x in(60,95): boneco(d,x,325,120,(50,40,36))
    for _ in range(26): giz(d,[(40+R.rand()*80,190+R.rand()*140),(40+R.rand()*80,190+R.rand()*140)],(150,26,22),12)
    boneco(d,420,325,90,(60,40,30),(170,40,34))
des('des0',mina,71); des('des1',casa,83)
rt=Image.new('RGB',(192,256),(52,46,36)); d=ImageDraw.Draw(rt); d.rectangle([0,0,191,255],fill=(66,50,34)); d.rectangle([14,14,177,241],fill=(74,70,56))
for x,y,r,c in((66,96,22,(150,132,104)),(128,86,22,(146,126,100)),(98,160,17,(156,138,110))): d.polygon([(x-r*1.7,241),(x-r*1.1,y+r),(x+r*1.1,y+r),(x+r*1.7,241)],fill=(38,36,34) if r>20 else (120,112,92)); d.ellipse([x-r*1.05,y-r*1.4,x+r*1.05,y+r*.9],fill=(36,30,26)); d.ellipse([x-r*.78,y-r,x+r*.78,y+r*1.1],fill=c)
a=np.asarray(rt.filter(ImageFilter.GaussianBlur(1.6))).astype(float)/255; k=Image.new('L',(192,256),0); kd=ImageDraw.Draw(k)
for x,y in((66,96),(128,86)):
    for _ in range(16): kd.line([(x+R.randint(-26,26),y+R.randint(-26,26)) for _ in range(3)],fill=255,width=2)
k=np.asarray(k)[...,None]/255.; salva('retrato',a*(1-k)+k*h('b0a890')*.8)
salva('pano',rampa(.5+.5*(nuvem(64,64,8,8,3)-.5)*1.6,'2b2623','5a4d44','83746a')); salva('vestido',rampa(.35+.6*nuvem(64,64,6,6,8),'3a1614','6e2a24','8a4238')); salva('cera',rampa(nuvem(32,32,4,6,2),'8c7a58','c9b88e')); salva('lata',rampa(nuvem(64,64,5,5,6),'17150f','342e26','584c3c')); salva('corda',rampa(nuvem(32,64,3,30,2),'2a241a','6a5c42'))
b=Image.new('RGB',(64,64),(150,134,108)); d=ImageDraw.Draw(b)
for ex in(20,44): d.ellipse([ex-6,24,ex+6,36],fill=(16,14,13))
d.line([18,50,26,46,38,46,46,50],fill=(60,20,18),width=2)
for q in(22,28,34,40): d.line([q,43,q,52],fill=(50,18,16),width=1)
salva('cara',np.asarray(b.filter(ImageFilter.GaussianBlur(.6))).astype(float)/255*(.6+.5*nuvem(64,64,4,4,9)[...,None]))
yy,xx=np.mgrid[:128,:128]/127.; ab=np.zeros((128,128))                        # luz da janela no chao, cortada pelas ripas
jan=(np.minimum(xx,1-xx)>.04)&(abs(xx-.5)>.03); 
for c,g,i in((.20,.07,.10),(.47,.08,-.12),(.76,.075,.07)): jan&=abs(yy-c-(xx-.5)*i)>g
l=np.asarray(Image.fromarray((jan*255).astype('uint8')).filter(ImageFilter.GaussianBlur(3))).astype(float)/255; salva('luzchao',np.dstack([np.ones((128,128,3))*h('b7c9b8'),l*(.75+.25*nuvem(128,128,6,6,4))]))
f=np.clip(1-abs(yy-.5)*2,0,1)**1.3*np.clip(1-xx,0,1)**1.1*np.clip(xx*14,0,1)*(.55+.6*nuvem(128,128,3,9,14)); salva('facho',np.dstack([np.ones((128,128,3))*h('a4b5a4'),f]))
r=np.hypot(xx-.5,yy-.5)*2; salva('halo',np.dstack([np.ones((128,128,3))*h('ffb060'),np.clip(1-r,0,1)**2.4])); r2=np.hypot((xx-.5)*3.2*(1+.0*yy),(yy-.55)*1.7); salva('chama',np.dstack([rampa(np.clip(1.25-r2*1.5,0,1),'ff7a20','ffc860','fff2c8'),np.clip((1-r2)*3,0,1)]))
yy,xx=np.mgrid[:96,:64]; lum=np.clip(yy/96*.10+.0,0,1); j=np.zeros((96,64,3))+h('9fb4a6')*(.80+.25*nuvem(64,96,3,3,5))[...,None]; j[:, 30:34]=h('2b261f'); j[46:50]=h('2b261f'); salva('vidro',j)
# ---- itens e relogio
def item(n,w,hh,f): im=Image.new('RGB',(w*4,hh*4)); f(ImageDraw.Draw(im)); a=np.asarray(im.resize((w,hh),Image.LANCZOS)).astype(float)/255; salva(n,a*(.62+.5*nuvem(w,hh,5,5,len(n)*3))[...,None])
def med(d): d.rectangle([0,0,512,384],fill=(176,180,162)); d.rectangle([10,10,502,374],outline=(110,112,98),width=8); d.rectangle([216,92,296,292],fill=(60,110,78)); d.rectangle([156,152,356,232],fill=(60,110,78))
def cx(a,b,c,cor):
    def f(d): d.rectangle([0,0,512,320],fill=cor); d.rectangle([0,220,512,320],fill=(188,176,140)); d.text((256,108),a,font=fonte(150),fill=(226,214,176),anchor='mm'); d.text((256,270),b,font=fonte(62),fill=(40,34,28),anchor='mm')
    return f
item('kit',128,96,med); item('cx9',128,80,cx('9MM','50 ROUNDS',0,(58,74,62))); item('cx12',128,80,cx('12 GA','SHELLS',0,(122,38,28)))
def ponteiros(d,cx0,cy,r,hh,mm,c,k=1):
    for a,l,w in(((hh%12+mm/60)*30,.5,16),(mm*6,.80,10)): t=np.radians(a-90); d.line([cx0,cy,cx0+np.cos(t)*r*l,cy+np.sin(t)*r*l],fill=c,width=int(w*k))
class Escala:                                  # o mesmo desenho no dobro do tamanho
    def __init__(s,d,k): s.d,s.k=d,k
    def rectangle(s,p,**q): s.d.rectangle([v*s.k for v in p],**q)
    def ellipse(s,p,**q): s.d.ellipse([v*s.k for v in p],**q)
    def text(s,p,t,font=None,**q): s.d.text((p[0]*s.k,p[1]*s.k),t,font=fonte(font.size*s.k),**q)
def mostr(d,limpo=False):
    d.rectangle([0,0,512,512],fill=(52,38,26)); d.ellipse([16,16,496,496],fill=(96,74,44)); d.ellipse([34,34,478,478],fill=(186,176,142))
    for i,q in enumerate(['XII','I','II','III','IIII','V','VI','VII','VIII','IX','X','XI']): t=np.radians(i*30-90); d.text((256+np.cos(t)*178,256+np.sin(t)*178),q,font=fonte(52),fill=(30,26,22),anchor='mm')
    if not limpo: ponteiros(d,256,256,200,11,38,(24,20,18))
    d.ellipse([242,242,270,270],fill=(24,20,18))
item('relogio',128,128,mostr); item('mostrador',256,256,lambda d:mostr(Escala(d,2),True))
def drel(d):                                   # o relogio desenhado por ela: 3 e 15 nao, 4 e 10 em vermelho
    giz(d,[(180,370),(180,30),(332,30),(332,370),(180,370)],(84,58,38),13); giz(d,[(256+np.cos(t)*62,105+np.sin(t)*62) for t in np.linspace(0,6.3,22)],(84,58,38),11); ponteiros(d,256,105,64,4,10,(160,26,22),1.3)
    giz(d,[(205,360),(205,205),(307,205),(307,360)],(84,58,38),9); boneco(d,256,352,120,(60,40,30),(170,40,34)); boneco(d,430,368,250,(22,20,20)); giz(d,[(360,180),(345,150)],(22,20,20))
des('des1',drel,83)
r=np.random.RandomState(3); b=np.zeros((256,256)); yy,xx=np.mgrid[:256,:256]            # espirro de sangue: gotas finas para cima, escorrendo
for _ in range(170):
    a=r.normal(-1.57,.62); q=abs(r.normal(0,.36)); px,py=128+np.cos(a)*q*230,205+np.sin(a)*q*230; s=r.uniform(1.2,6)*(1-min(q,.8)); e=1.2+r.rand()*2.2; dx,dy=xx-px,yy-py; u=dx*np.cos(a)+dy*np.sin(a); v=-dx*np.sin(a)+dy*np.cos(a); b=np.maximum(b,1-.5*np.hypot(u/e,v)/s)
    if r.rand()<.2: b=np.maximum(b,np.where((yy>py)&(yy<py+r.uniform(15,60)),.9-.4*abs(dx)/1.3,0))
sangue('jorro',b,.42)
yy,xx=np.mgrid[:64,:64]/63.; salva('sombra',np.dstack([np.zeros((64,64,3)),np.clip(1-np.hypot((yy-.5)*2,np.where(xx<.16,(.16-xx)/.16,(xx-.16)/.84)),0,1)**.8*.80]))
nn=nuvem(64,64,3,12,77); yy,xx=np.mgrid[:64,:64]/63.; salva('tripa',rampa(.35+.5*nn+.18*np.sin(yy*6.28*2),'3a0f0d','7c2c25','b0645a','c98d80'))

# ---- resto da casa
yy,xx=np.mgrid[:128,:128]/127.
est=rampa(.30+.30*nuvem(128,128,6,6,51)+.16*np.sign(np.sin(xx*2*np.pi*8)),'1d1913','4b4030','7d6c50'); salva('estofo',est*(1-.5*np.clip((nuvem(128,128,4,4,52)-.6)*5,0,1))[...,None])
salva('sacopreto',rampa(.20+.6*nuvem(128,128,7,12,53,5)**1.6,'0c0d0c','232622','4a4e46','7a7f74')); salva('lencol',rampa(.25+.6*nuvem(128,128,8,8,54,5)-.35*np.clip((nuvem(128,128,3,3,55)-.55)*4,0,1),'2b281f','80775f','b9af93'))
salva('carne',rampa(.15+.75*nuvem(64,64,9,9,56,4),'260607','6b1a16','a14a3c','c99a84'))
def ladrilho(n,N,c,rej,sd,quebra=.10):
    r=np.random.RandomState(sd); a=np.zeros((256,256,3)); p=256//N; z=nuvem(256,256,20,20,sd)
    for i in range(N):
        for j in range(N):
            v=.45+.35*r.rand()+.25*(z[i*p:i*p+p,j*p:j*p+p]-.5); q=rampa(v,*c[(i+j)%len(c)]); q[:2]=h(rej); q[:,:2]=h(rej)
            if r.rand()<quebra: k=nuvem(p,p,3,3,sd*9+i*N+j)>.55; q[k]=h(rej)*(.7+.4*r.rand())
            a[i*p:i*p+p,j*p:j*p+p]=q
    m=nuvem(256,256,3,3,sd+5); a*=(.50+.62*m)[...,None]*np.array([1,.97,.90]); salva(n,a)
ladrilho('pisoc',8,[('55564a','8d8c78'),('1f211d','3b3d35')],'191a16',61); ladrilho('pisob',16,[('6b6f64','a2a493')],'2a2b26',62)
# paredes: mesmo desenho do papel da sala (lambri embaixo), outra estampa
def parede(n,cor,fig,sd,emb):
    x=np.arange(256)[None]; y=np.arange(256)[:,None]; p=rampa(.35+.35*nuvem(256,256,20,20,sd,3),*cor); im=Image.new('L',(1024,1024),0); fig(ImageDraw.Draw(im),np.random.RandomState(sd)); f=np.asarray(im.resize((256,256),Image.LANCZOS))[...,None]/255.
    p=p*(1-.42*f)+h('3a3328')*.42*f; i=nuvem(256,256,4,2,sd+1); e=nuvem(256,256,26,2,sd+2,3); s=np.clip((i-.45)*2.2,0,1)*.6+np.clip(1-y/70,0,1)*np.clip(e*1.6-.3,0,1)*.75; p=p*(1-s[...,None]*np.array([.62,.68,.78]))
    r=nuvem(256,256,5,5,sd+3,5); q=np.clip((r-.68)/.02,0,1)[...,None]; p=p*(1-q)+madeira(256,256,16,11,C)*.62*q; fi=np.clip(1-abs(r-.675)/.012,0,1)[...,None]; p=p*(1-fi)+h('a7a288')*.85*fi
    if emb is not None: a=np.asarray(Image.fromarray((np.clip(emb,0,1)*255).astype('uint8')).resize((256,86),Image.LANCZOS)).astype(float)/255; p[170:]=a; p[164:170]=h('6b5d47')*np.linspace(1.1,.5,6)[:,None,None]
    salva(n,p)
def rosas(d,r):
    for i in range(6):
        for j in range(6): cx=i*170+85+(40 if j%2 else 0); cy=j*170+70; [d.ellipse([cx+np.cos(a)*26-20,cy+np.sin(a)*26-20,cx+np.cos(a)*26+20,cy+np.sin(a)*26+20],outline=255,width=7) for a in np.linspace(0,6.28,6)[:-1]]; d.line([cx,cy+40,cx-14,cy+96],fill=220,width=8)
def estrelas(d,r):
    for i in range(7):
        for j in range(7):
            cx=i*146+60+(50 if j%2 else 0); cy=j*146+60; P=[]
            for k in range(10): a=k*np.pi/5-np.pi/2; q=30 if k%2==0 else 12; P.append((cx+np.cos(a)*q,cy+np.sin(a)*q))
            d.polygon(P,fill=230)
def nada(d,r): pass
az=np.zeros((86,256,3)); zz=nuvem(256,86,20,8,71)
for i in range(4):
    for j in range(12): y0,x0=i*21,j*21; q=rampa(np.full((21,21),.4+.3*np.random.RandomState(i*31+j).rand())+.2*(zz[y0:y0+21,x0:x0+21]-.5),'5f6a62','a3aa9a'); q[:1]=h('24251f'); q[:,:1]=h('24251f'); az[y0:y0+21,x0:x0+21]=q
az=np.asarray(Image.fromarray((np.clip(az[:84,:252],0,1)*255).astype('uint8')).resize((256,86),Image.LANCZOS)).astype(float)/255
az=az*(.55+.55*nuvem(256,86,4,3,72))[...,None]
lamb=pap[170:].copy(); parede('papelr',('4a3f38','6f5f54','8d7c6c'),rosas,81,lamb); parede('papele',('55523a','7d7852','9c9670'),estrelas,85,lamb); parede('papelc',('3f4a42','66736a','8b9486'),nada,89,madeira(256,86,1,90,('252b26','46524a','6a766a'),False)); parede('papelb',('4a5650','6b7870','8d998e'),nada,93,az)
salva('esmalte',rampa(.62+.35*nuvem(64,64,5,5,95)-.5*np.clip((nuvem(64,64,3,9,96)-.55)*4,0,1),'2f2a20','7a6e55','a7a593','c5c5b6')); salva('colcha',rampa(.35+.4*nuvem(128,128,5,5,97)+.12*np.sign(np.sin(xx*2*np.pi*4))*np.sign(np.sin(yy*2*np.pi*4)),'2a1d1c','5b3b36','8a6a5a')); salva('aco',rampa(.25+.6*nuvem(64,64,20,3,98),'22252a','5a5f63','a0a5a2'))
esp=rampa(.3+.4*nuvem(64,96,3,4,99),'101513','2c3833','5d6d64'); im=Image.new('L',(256,384),0); d=ImageDraw.Draw(im); r=np.random.RandomState(5)
for k in range(11): a=r.rand()*6.28; d.line([120,150,120+np.cos(a)*400,150+np.sin(a)*400],fill=255,width=3)
im=np.asarray(im.resize((64,96),Image.LANCZOS))[...,None]/255.; salva('espelho',esp*(1-im)+im*.62)
des('des2',casa,83)
# pele dos personagens sem pontinho: media 3x3 e dobro do tamanho
for n in('homem','zumbi'):
    a=np.asarray(Image.open(ARTE+n+'.png').convert('RGBA')).astype(float); p=np.pad(a,((1,1),(1,1),(0,0)),'edge'); b=sum(p[1+j:257+j,1+i:257+i]*[1,2,1][i+1]*[1,2,1][j+1]/16. for i in(-1,0,1) for j in(-1,0,1)); im=Image.fromarray(b.clip(0,255).astype('uint8')).resize((512,512),Image.BICUBIC); im.save(ARTE+'dentro/pele_'+n+'.png')
    c=np.asarray(im.resize((256,256),Image.LANCZOS)).astype(float)/255
    if n=='zumbi': l=(c[...,:3]@[.3,.59,.11])[...,None]; v=np.clip((c[...,0:1]-c[...,1:2]-.04)*7,0,1); c=np.dstack([(l*np.array([1.12,1.06,.86]))*(1-v)+c[...,:3]*np.array([.85,.55,.5])*v,c[...,3:]])
    salva('morto_'+n,c[...,:3])
# porta de tabua velha, pintada de marrom escuro que descasca (so madeira, sem vermelho)
po=np.rot90(madeira(192,96,6,61,('241c16','3d3027','5b493a','776250'))).copy()
m=nuvem(96,192,5,7,62); lasca=np.clip((m-.60)*9,0,1)[...,None]; salva('porta',po*.80*(1-lasca)+po*1.25*lasca)
# o ceu da janela aberta: neblina e pinheiros
yy,xx=np.mgrid[:96,:96]; ce=np.zeros((96,96,3))+h('a4b5a4')*(.86+.16*nuvem(96,96,3,2,64))[...,None]
for k,(px,alt,la) in enumerate([(8,52,11),(26,66,13),(47,44,10),(63,60,12),(84,50,11)]):
    d=np.clip((yy-(96-alt))/alt,0,1); borda=la*d*(.72+.28*np.abs(((yy*.23+k)%1)*2-1)); pi=(np.abs(xx-px)<borda)&(d>0); ce[pi]=ce[pi]*.45+h('4c5a4f')*.55*(.9 if k%2 else 1.05)
salva('ceu',ce)
