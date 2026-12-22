"""Five task pictures that had no HD version: renders of render_quests5.py (the swamp: the game's own loading picture) with fire, fog and the
painted look of compose.py. python tools/compose_quests5.py [name] -> <work>/render/comp/<id>.png (664x376); then tools/put_picture.py.
Names and texture ids: IDS."""
import compose as C
from compose import *
NTA='F:/GAMMA/mods/403- New Tasks - iTheon/gamedata/textures/ui/new_tasks_addon_icons.dds'
IDS=dict(corpse=('ui_icons_corpse_stalker_27',DDS+'ui_icons_mlr.dds',83,376),campfire=('ui_new_tasks_addon_campfire',NTA,0,141),giant=('ui_new_tasks_addon_giant',NTA,83,47),
    prometheus=('ui_new_tasks_addon_prometheus',NTA,0,188),swamp=('ui_new_tasks_addon_swamp',NTA,83,0))
def original(n):
    _,f,x,y=IDS[n]; p=np.array(Image.open(f).convert('RGB'))[y:y+47,x:x+83,::-1]; return cv2.resize(p[7:-7,8:-8],(W,H),interpolation=cv2.INTER_CUBIC)
C.orig=original   # art() moves the colours towards the game's own picture
def cut(n): a=cv2.imread(R+f'quests5/{n}.png',-1).astype(np.float32); return a[...,:3],a[...,3:]/255
def cells(n,k): i=np.array(Image.open(GD+'new_pfx/'+n+'.dds').convert('RGB'))[...,::-1].astype(np.float32); s=i.shape[0]//k; return lambda c,r:i[r*s:(r+1)*s,c*s:(c+1)*s]
FLAME=cells('pfx_fire_burning1.2048',8); SMOKE=cells('pfx_smoke_01.2048',4)
def screen(a,b): return 255-(255-np.clip(a,0,255))*(255-np.clip(b,0,255))/255
def sprite(canvas,s,cx,base,h,wide=1.,gain=1.,flip=False):
    """Additive sprite, its lit part cropped, standing on base."""
    m=s.max(2)>28; ys,xs=np.where(m); s=s[ys.min():ys.max()+1,xs.min():xs.max()+1]; s=s[:,::-1] if flip else s
    k=h/s.shape[0]; w=int(s.shape[1]*k*wide); s=blur(cv2.resize(s,(w,int(h)),interpolation=cv2.INTER_CUBIC),max(.6,k*.45)) ; b=np.zeros((H,W,3),np.float32)
    x,y=int(cx-w/2),int(base-h); x0,y0=max(x,0),max(y,0); x1,y1=min(x+w,W),min(y+int(h),H)
    if x1>x0 and y1>y0: b[y0:y1,x0:x1]=s[y0-y:y1-y,x0-x:x1-x]
    return screen(canvas,b*gain)
def glow(i,cx,cy,r,col,k): y,x=np.mgrid[:H,:W]; return screen(i,np.exp(-(((x-cx)**2+(y-cy)**2)/r**2))[...,None]*np.float32(col)*k)
def cloud(seed,size,aspect=2.2):
    g=np.random.default_rng(seed); o=np.zeros((H,W),np.float32); t=0
    for j in range(5): s=size/2**j; q=.55**j; t+=q; o+=q*cv2.resize(g.random((max(2,int(H/s*aspect)),max(2,int(W/s)))).astype(np.float32),(W,H),interpolation=cv2.INTER_CUBIC)
    return o/t
def sparks(i,cx,cy,n,sx,sy,seed):
    g=np.random.default_rng(seed); o=np.zeros((H*4,W*4,3),np.float32)
    for _ in range(n): x,y=(cx+g.normal(0,sx))*4,(cy-g.exponential(sy))*4; a=g.normal(-1.57,.5); l=g.uniform(6,22); cv2.line(o,(int(x),int(y)),(int(x+math.cos(a)*l),int(y+math.sin(a)*l)),tuple(float(v)*g.uniform(.5,1) for v in(70,170,255)),int(g.integers(4,9)),cv2.LINE_AA)
    o=cv2.resize(o,(W,H),interpolation=cv2.INTER_AREA); return screen(screen(i,o),blur(o,3)*1.4)
def corpse():
    f,a=cut('corpse'); C.MASK[0]=None; i=tone(f*a,.95,1.02,.85,1.05,40); i=i*np.float32((1.06,1.0,.93)); y=np.linspace(0,1,H)[:,None,None]; fog=np.clip(.5-y*1.5,0,1)*(.6+.8*cloud(3,160)[...,None]); return i*(1-fog*.75)+np.float32((96,92,84))*fog*.75
def campfire():
    f,a=cut('campfire'); bg=tone(crop(cv2.imread(R+'quests5/marsh3.png'),.42,.42,.8),.42,.9,.5,1.05,30)*np.float32((1.25,1,.8)); C.MASK[0]=None
    i=blur(bg,2)*(1-a)+tone(f,1.15,1.12,1.0,1.,40)*a; x,b=C_X,C_B
    i=glow(i,x,b-40,190,(20,80,190),.42)
    for c,r,dx,h,w,fl in((3,2,-14,118,1.25,0),(2,2,14,135,1.2,1),(0,3,2,150,1.25,0),(3,3,-4,108,1.5,1)): i=sprite(i,FLAME(c,r),x+dx,b,h,w,.95,fl)
    i=glow(i,x,b-34,62,(60,150,255),.5); return i
C_X,C_B=318,300
def giant():
    f,a=cut('giant'); bg=tone(crop(cv2.imread(R+'quests5/marsh4.png'),.5,.45,.6),.42,.9,.5,1,30)*np.float32((.82,.88,1.15)); C.MASK[0]=a[...,0]; f=tone(f/np.maximum(a,1e-3),.98,1.02,1.02,1.08,42); return blur(bg,7)*(1-a)+f*a
def prometheus():
    f,a=cut('prometheus'); y,x=np.mgrid[0:1:H*1j,-1:1:W*1j]; n=cloud(5,150,.9); i=np.float32((8,34,120))*(.35+1.1*y[...,None]**1.2)*(.5+n[...,None])
    g=np.random.default_rng(8)
    for h0,h1,k,gain in((330,420,9,.5),(230,340,10,.62),(140,240,11,.62)):
        for j in range(k): i=sprite(i,FLAME(int(g.integers(0,6)),int(g.integers(2,4))),(j+.5)*W/k+g.normal(0,18),H+26,g.uniform(h0,h1),g.uniform(1.0,1.6),gain,g.random()<.5)
    i=glow(i,W/2,205,215,(70,170,255),.6); C.MASK[0]=a[...,0]; f=tone(f/np.maximum(a,1e-3),1.15,1.05,1.15,1.05,40)
    wrap=np.clip(blur(1-a[...,0],8)[...,None]-.05,0,1)*.5; f=screen(f,blur(i,10)*wrap); return i*(1-a)+f*a
def swamp():
    p=cv2.imread(R+'quests5/marsh5.png'); i=crop(p,.62,.60,.72); L=lab(i); v=L[...,0]; v=np.clip((v-8)*.72,0,100); y=np.linspace(0,1,H)[:,None]
    v=v*(.40+.60*np.clip((y-.18)*2.2,0,1)); i=bgr(np.dstack([v,L[...,1]*.3-9,L[...,2]*.3+7]))
    C.MASK[0]=None; n=cloud(11,210,3.2); lay=np.exp(-((y-.50)/.13)**2)+.75*np.exp(-((y-.80)/.13)**2); m=np.clip((n-.36)*2.6,0,1)*lay
    i=screen(i,np.float32((38,150,72))*m[...,None]*.85)
    for cx,cy,r,k in((455,176,46,.8),(250,196,34,.6),(565,205,26,.5),(345,268,38,.42)): i=glow(i,cx,cy,r,(60,235,120),k); i=glow(i,cx,cy,r*.28,(150,255,200),k)
    return i
P5=dict(corpse=corpse,campfire=campfire,giant=giant,prometheus=prometheus,swamp=swamp)
LOOK=dict(corpse=dict(pal=.0,brush=3,smooth=14,pop=1.1),campfire=dict(pal=.0,brush=3,smooth=10,pop=1.05),giant=dict(pal=.15,brush=3,pop=1.1,ink=.3,smooth=22),prometheus=dict(pal=.0,brush=4,smooth=22,pop=1.05,ink=.25),swamp=dict(pal=.0,brush=3,smooth=10,pop=1.05))
import math
if __name__=='__main__':
    for k,n in((3,'marsh3'),(4,'marsh4'),(5,'marsh5')):   # the game's loading pictures, frame cut, height as shown on screen
        q=np.array(Image.open(GD+f'intro/intro_k00_marsh_{k}.dds').convert('RGB'))[...,::-1]; h,w=q.shape[:2]; q=q[int(.075*h):int(.70*h),int(.06*w):int(.94*w)]; cv2.imwrite(R+f'quests5/{n}.png',cv2.resize(q,(1600,900),interpolation=cv2.INTER_CUBIC))
    for n in sys.argv[1:] or P5:
        i=art(P5[n](),n,**LOOK[n]); y=i.astype(np.float32)
        if n=='campfire': y=sparks(y,C_X,C_B-110,34,34,70,4)
        if n=='prometheus': y=sparks(y,W/2,H-20,80,230,150,6)
        cv2.imwrite(OUT+IDS[n][0]+'.png',finish(y))
    s=np.full((5*(H//2+26),W+10,3),35,np.uint8)
    for j,n in enumerate(P5):
        Y=j*(H//2+26)+22; s[Y:Y+H//2,:W//2]=cv2.resize(original(n),(W//2,H//2)); s[Y:Y+H//2,W//2+10:]=cv2.resize(cv2.imread(OUT+IDS[n][0]+'.png'),(W//2,H//2),interpolation=cv2.INTER_AREA); cv2.putText(s,n,(4,Y-6),0,.5,(255,255,255),1,cv2.LINE_AA)
    cv2.imwrite(WORK+'quest5/compare.png',s)
