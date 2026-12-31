"""Own models for the things carried in delivery and stash quests, the laboratory documents and the electronic parts (Expand,
2026-12-31), each shaped after its GRIP inventory icon (reference only, none of its pixels; no lettering, seals or faction marks).
exec'd by items.py after models.py (uses its helpers). Built standing on z=0, front to -y, longest side about 1."""

def _band(path,side,w,t,m):
    """A flat strap w wide and t thick along 3D points; side = its width direction."""
    P=[Vector(p) for p in path]; S=Vector(side).normalized(); V=[]; F=[]; n=len(P); c=t*.4
    for i in range(n):
        T=(P[min(i+1,n-1)]-P[max(i-1,0)]).normalized(); N=T.cross(S).normalized()
        for a,b in ((-w/2,0),(-w/2,t-c),(-w/2+c,t),(w/2-c,t),(w/2,t-c),(w/2,0)): V.append(P[i]+S*a+N*b)
    for i in range(n-1):
        for j in range(6): a,b=i*6+j,i*6+(j+1)%6; F.append((a,b,b+6,a+6))
    F+=[tuple(range(5,-1,-1)),tuple(range(n*6-6,n*6))]
    o=mesh('band',V,F,m); _normals(o); o.data.set_sharp_from_angle(angle=math.radians(50)); return o
def _normals(o):
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.to_mesh(o.data); bm.free()
    for p in o.data.polygons: p.use_smooth=True
def _cord(P,r,m,closed=True,k=10):
    """A round cord along points in a plane."""
    P=[Vector(p) for p in P]; n=len(P); C=sum(P,Vector())/n; up=(P[0]-C).cross(P[n//4]-C).normalized(); V=[]; F=[]
    for i in range(n):
        T=(P[(i+1)%n]-P[i-1] if closed else P[min(i+1,n-1)]-P[max(i-1,0)]).normalized(); N=T.cross(up)
        V+=[P[i]+N*r*math.cos(a)+up*r*math.sin(a) for a in np.linspace(0,2*math.pi,k,endpoint=False)]
    for i in range(n if closed else n-1):
        for j in range(k): a,b=i*k+j,i*k+(j+1)%k; q=((i+1)%n-i)*k; F.append((a,b,b+q,a+q))
    if not closed: F+=[tuple(range(k)),tuple(range(n*k-k,n*k))]
    o=mesh('cord',V,F,m); _normals(o); return o
def _even(P,n):
    """n points evenly spaced along the closed outline."""
    P=np.array(list(P)+[P[0]],float); s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]; t=np.linspace(0,s[-1],n,endpoint=False)
    return np.c_[np.interp(t,s,P[:,0]),np.interp(t,s,P[:,1])]
def _pillow(w,h,r,D,m,front=.04,back=.01,edge=.05,wr=.012,seed=0,freq=3.,at=(0,0,0),name='pillow',sag=0.):
    """A stuffed soft body: rounded outline w x h (x, z), D deep, both faces bulging, creased. at = middle of its bottom edge."""
    O=_even(_rect(w,h,r,14),220); rings=[]
    for s in np.linspace(.03,.93,34): rings.append((s,-D/2-front*(1-(s/.93)**2.4)))
    e=min(edge,D*.45)
    for a in np.linspace(0,math.pi/2,9)[1:]: rings.append((.93+.07*math.sin(a),-D/2+e*(1-math.cos(a))))
    for y in np.linspace(-D/2+e,D/2-e,12)[1:-1]: rings.append((1.+.012*math.sin((y/D+.5)*math.pi),y))
    for a in np.linspace(math.pi/2,0,9): rings.append((.93+.07*math.sin(a),D/2-e*(1-math.cos(a))))
    for s in np.linspace(.93,.03,16)[1:]: rings.append((s,D/2+back*(1-(s/.93)**2.4)))
    n=len(O); V=[Vector((p[0]*s,y,p[1]*s)) for s,y in rings for p in O]; F=[]
    for k in range(len(rings)-1):
        for i in range(n): j=(i+1)%n; F.append((k*n+i,k*n+j,(k+1)*n+j,(k+1)*n+i))
    F.append(tuple(range(n))); F.append(tuple(range(len(V)-n,len(V))))
    o=mesh(name,V,F,m); _normals(o); off=Vector((seed*7.3,seed*3.1,seed*1.7)); N=[v.normal.copy() for v in o.data.vertices]
    for v,q in zip(o.data.vertices,N):
        p=v.co*freq+off; f=noise.fractal(p,1.,2.,4)+.8*(1-abs(noise.noise(Vector((p.x*.7+p.z*.5,p.y,p.z*2.2)))))**5-.3
        v.co+=q*wr*f
        if sag: v.co.x*=1+sag*max(0,-v.co.z/h); v.co.y*=1+sag*max(0,-v.co.z/h)
        v.co.z=max(v.co.z,-h/2+.004)
        v.co+=Vector((at[0],at[1],at[2]+h/2))
    o.data.update(); return o
def _flap(path,W,rc,t,m,taper=0.,wr=.004,seed=3,n=60,inset=0.):
    """A sheet of width W along a (y, z) path from the back over the top and down the front, its front corners rounded by rc.
    Returns the object and at(x share -1..1, distance from the front end) -> point on its outer face."""
    P=np.array(path,float); s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]; L=s[-1]; off=Vector((seed,seed*2.,0))
    def half(q):
        d=L-q; w=W/2-taper*max(0,1-d/L); return w-(rc-math.sqrt(max(0,rc*rc-(rc-d)**2)) if d<rc else 0)
    def at(u,q,lift=0.,cut=0.):
        q=min(max(q,0),L); y,z=np.interp(q,s,P[:,0]),np.interp(q,s,P[:,1]); e=1e-3
        T=Vector((0,np.interp(min(q+e,L),s,P[:,0])-np.interp(max(q-e,0),s,P[:,0]),np.interp(min(q+e,L),s,P[:,1])-np.interp(max(q-e,0),s,P[:,1]))).normalized()
        N=Vector((0,T.z,-T.y)); N=N if N.z>.2 or N.y<0 else -N; x=u*(half(q)-cut)
        return Vector((x,y,z))+N*(lift+wr*noise.fractal(Vector((x*4,q*4,0))+off,1.,2.,3))
    Q=list(np.linspace(0,L-rc,n))+[L-rc*(1-math.sin(a)) for a in np.linspace(0,math.pi/2,16)[1:]]; k=48
    V=[at(u,q) for q in Q for u in np.linspace(-1,1,k+1)]; F=[]
    for i in range(len(Q)-1):
        for j in range(k): a=i*(k+1)+j; F.append((a,a+1,a+k+2,a+k+1))
    o=mesh('flap',V,F,m); _normals(o); mid=o.data.polygons[(len(Q)//2)*k+k//2]
    if (mid.normal.z<0 if abs(mid.normal.z)>.5 else mid.normal.y>0): o.data.flip_normals()
    x=o.modifiers.new('s','SOLIDIFY'); x.thickness=t; x.offset=1; x=o.modifiers.new('b','BEVEL'); x.width=t*.3; x.segments=2; x.limit_method='ANGLE'
    o=_bake([o])[0]; return o,lambda u,d,lift=0.,cut=0.: at(u,L-d,t+lift,cut),half,L
def _stitches(P,m,ln=.013,gap=.008,r=.0024):
    """Thread along a list of points lying on a surface."""
    P=[Vector(p) for p in P]; out=[]; V=[]; F=[]; s=[0]
    for a,b in zip(P,P[1:]): s.append(s[-1]+(b-a).length)
    def pt(d):
        i=max(1,min(len(P)-1,int(np.searchsorted(s,d)))); f=(d-s[i-1])/max(1e-9,s[i]-s[i-1]); return P[i-1].lerp(P[i],f)
    d=0
    while d+ln<s[-1]:
        a,b=pt(d),pt(d+ln); T=(b-a).normalized(); X=T.orthogonal().normalized(); Y=T.cross(X); c=len(V)
        for q,k in ((a,.35),(a.lerp(b,.25),1),(a.lerp(b,.75),1),(b,.35)): V+=[q+(X*math.cos(t)+Y*math.sin(t))*r*k for t in np.linspace(0,2*math.pi,6,endpoint=False)]
        for i in range(3):
            for j in range(6): F.append((c+i*6+j,c+i*6+(j+1)%6,c+i*6+6+(j+1)%6,c+i*6+6+j))
        d+=ln+gap
    o=mesh('thread',V,F,m); _normals(o); return o
def _over(m,col,scale,lo,hi,share=1.,seed=0.,stretch=(1,1,1),rough=None):
    """Lays blotches of a colour over a material (noise from lo = none to hi = full)."""
    N=m.node_tree.nodes; L=m.node_tree.links; b=next(n for n in N if n.type=='BSDF_PRINCIPLED'); g=N.new('ShaderNodeNewGeometry'); mp=N.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value=stretch
    L.new(g.outputs['Position'],mp.inputs['Vector']); t=N.new('ShaderNodeTexNoise'); t.noise_dimensions='4D'; t.inputs['W'].default_value=seed; t.inputs['Scale'].default_value=scale; t.inputs['Detail'].default_value=7; L.new(mp.outputs[0],t.inputs['Vector'])
    r=N.new('ShaderNodeMapRange'); L.new(t.outputs[0],r.inputs['Value'])
    for k,v in (('From Min',lo),('From Max',hi),('To Max',share)): r.inputs[k].default_value=v
    x=N.new('ShaderNodeMix'); x.data_type='RGBA'; L.new(r.outputs[0],x.inputs[0]); x.inputs[7].default_value=(*col,1); s=b.inputs['Base Color']
    if s.links: L.new(s.links[0].from_socket,x.inputs[6])
    else: x.inputs[6].default_value=s.default_value
    L.new(x.outputs[2],s)
    if rough is not None:
        y=N.new('ShaderNodeMix'); L.new(r.outputs[0],y.inputs[0]); y.inputs[3].default_value=rough; s=b.inputs['Roughness']
        if s.links: L.new(s.links[0].from_socket,y.inputs[2])
        else: y.inputs[2].default_value=s.default_value
        L.new(y.outputs[0],s)
    return m
def _grain(m,scale=90,strength=.35,cells=True):
    """Leather pores or cloth weave instead of the material's own bump."""
    N=m.node_tree.nodes; L=m.node_tree.links; b=next(n for n in N if n.type=='BSDF_PRINCIPLED'); g=N.new('ShaderNodeNewGeometry')
    if cells: t=N.new('ShaderNodeTexVoronoi'); t.feature='DISTANCE_TO_EDGE'; t.inputs['Scale'].default_value=scale; h=t.outputs['Distance']
    else: t=N.new('ShaderNodeTexChecker'); t.inputs['Scale'].default_value=scale; h=t.outputs['Fac']
    L.new(g.outputs['Position'],t.inputs['Vector']); k=N.new('ShaderNodeBump'); k.inputs['Strength'].default_value=strength; k.inputs['Distance'].default_value=.004
    L.new(h,k.inputs['Height']); s=b.inputs['Normal']
    if s.links: L.new(s.links[0].from_socket,k.inputs['Normal'])
    L.new(k.outputs[0],s); return m

# --- packages to deliver ---------------------------------------------------------------------------------------------------
def _plank_material(name,tint,value):
    """The game's old wood, coloured; one texture for all boards, each board shows another part of it."""
    im=bpy.data.images.load(VAN+'textures/wood/wood_old.dds',check_existing=True); w,h=im.size; a=np.array(im.pixels[:],np.float32).reshape(h,w,4)[...,:3]
    g=a.mean(2); g=(g/g.mean())**1.5; c=np.clip(g[...,None]*np.array(tint)*value,0,1)
    return textured(name,image(name,c),.78,.55)
def _board(size,at,m,seed,r=.004,rot=None):
    """A sawn board: the grain runs along its longest side."""
    o=_rbox(*size,r,m,(0,0,-size[2]/2),'board',3); ax=int(np.argmax(size)); q=random.Random(seed); du,dv=q.random(),q.random(); lay=o.data.uv_layers.new(name='UVMap').data
    for p in o.data.polygons:
        k=int(np.argmax([abs(x) for x in p.normal])); other=[i for i in range(3) if i!=ax and i!=k] or [i for i in range(3) if i!=ax][:1]
        for li in p.loop_indices: c=o.data.vertices[o.data.loops[li].vertex_index].co; lay[li].uv=(c[other[0]]*2.2+du+k*.31,c[ax]*1.1+dv)
    bend=q.uniform(-.004,.004); s=size[ax]
    for v in o.data.vertices: v.co[2 if ax!=2 else 1]+=bend*(1-(2*v.co[ax]/s)**2)
    return _move(o,Matrix.Translation(at)@(rot or Matrix()))
def quest_package_1():
    """A nailed wooden box with two battens around it."""
    wood=[_plank_material('plank%d'%i,t,v) for i,(t,v) in enumerate((((.2,.14,.092),1.),((.17,.118,.08),.9),((.24,.17,.115),1.)))]; nail=_finish('steel_nails',(.1,.095,.09),.5,.7,(.16,.07,.03),.8,1.)
    L,D,H,t=1.0,.56,.3,.026; out=[]; k=0
    def b(size,at,i=None):
        nonlocal k; k+=1; out.append(_board(size,at,wood[k%3 if i is None else i],k))
    out.append(_rbox(L-.05,D-.05,H-.02,.002,_pbr('inside',(.012,.009,.006),.9),(0,0,.005)))
    for s in (-1,1):
        for j in range(3): b((L,t,H/3-.004),(0,s*(D/2-t/2),H*(j+.5)/3))
        for j in range(3): b((t,D-2*t-.002,H/3-.004),(s*(L/2-t/2-.004),0,H*(j+.5)/3))
    for j in range(5): b((L+.024,D/5-.005,t),(0,(j-2)*D/5,H+t/2+.001))
    def pin(p,axis):
        o=_turn([(0,0),(.0075,0),(.0065,.0035),(0,.005)],nail,14); R=Matrix.Rotation(math.radians(90),4,'X') if axis=='y' else Matrix(); out.append(_move(o,Matrix.Translation(p)@R))
    for x in (-.27,.27):
        w=.1; b((w,D+.05,t),(x,0,H+t*1.5+.002),2)
        for s in (-1,1): b((w,t,H+t*1.6),(x,s*(D/2+t/2+.001),(H+t*1.6)/2),0)
        for j in range(5):
            for dx in (-.026,.026): pin((x+dx+.004*(j%2),(j-2)*D/5+.012,H+t*2+.002),'z')
        for j in range(3):
            for dx in (-.026,.026): pin((x+dx,-D/2-t-.001,H*(j+.5)/3+.01),'y')
    for x in (-.475,.475):
        for j in range(3): pin((x,-D/2-.001,H*(j+.5)/3),'y')
        for j in range(5): pin((x,(j-2)*D/5,H+t+.001),'z')
    return out
def quest_package_2():
    """A round-cornered black leather travel bag: piped front panel, zip over the top, a buckled flap in the middle."""
    lea=_grain(_finish('bag_leather',(.012,.012,.0125),.34,0.,(.05,.046,.042),.3,.45,.1,.4,.25),70,.22); trim=_finish('bag_trim',(.008,.008,.008),.4,0.,(.04,.037,.034),.4,.3,.1)
    met=_finish('bag_metal',(.42,.42,.4),.28,.95,(.6,.6,.58),.2,.7,.03); dark=_pbr('bag_zip',(.004,.004,.004),.5); th=_pbr('bag_thread',(.035,.033,.03),.7)
    W,H,D=1.,.61,.4; out=[_pillow(W,H,.235,D,lea,.05,.03,.055,.011,2,2.6)]
    O=_even(_rect(W*.985,H*.975,.23,16),200)
    for y in (-D/2+.022,D/2-.022): out.append(_cord([(p[0],y,p[1]+H/2) for p in O],.0105,trim))
    I=_even(_rect(W*.93,H*.9,.205,16),200); out.append(_stitches([(p[0],-D/2-.006,p[1]+H/2) for p in I]+[(I[0][0],-D/2-.006,I[0][1]+H/2)],th,.012,.008,.0021))
    top=[p for p in _even(_rect(W+.012,H+.012,.24,16),260) if p[1]>.02]; top.sort(key=lambda p:-math.atan2(p[1]+.1,p[0]))       # zip: tape and teeth over the top
    path=[(p[0],0,p[1]+H/2) for p in top]
    for dy,w,t,m in ((0,.05,.005,trim),(0,.012,.011,dark)):
        o=_band([Vector(p) for p in path],(0,1,0),w,t,m); out.append(o)
    yf=-D/2-.012; wrap=_fil([(.12,H+.012),(-D/2+.04,H+.016),(yf-.004,H-.075),(yf-.034,H-.16)],[0,.06,.04,0],8,.01)
    f,at,half,L=_flap(wrap,.17,.045,.013,lea,0.,.002,5); out.append(f)
    edge=[at(-1,d,.001,.013) for d in np.linspace(.28,.04,24)]+[at(u,.014,.001,.013) for u in np.linspace(-.75,.75,12)]+[at(1,d,.001,.013) for d in np.linspace(.04,.28,24)]
    out.append(_stitches(edge,th,.011,.007,.0022))
    P=[at(0,d,.001) for d in np.linspace(.3,.055,20)]; out.append(_band(P,(1,0,0),.075,.009,trim))                       # strap and its buckle
    c=at(0,.1,.017); T=(at(0,.06)-at(0,.14)).normalized(); Q=Matrix.Translation(c)@Matrix(((1,0,0),(0,T.y,T.z),(0,T.z,-T.y))).to_4x4()
    fr=_even(_rect(.112,.082,.014,6),60); out.append(_cord([Q@Vector((p[0],p[1],0)) for p in fr],.0075,met)); out.append(_rod(Q@Vector((0,-.041,.004)),Q@Vector((0,.043,.008)),.005,met))
    for x in (-.24,.24):                                                                                                      # rivets beside the flap
        q=Matrix.Translation((x,-D/2-.004,H-.075))@Matrix.Rotation(math.radians(68),4,'X'); out.append(_move(_turn([(0,0),(.021,0),(.021,.006),(.014,.013),(0,.016)],met,28),q))
    return out
def quest_package_3():
    """An old steel case, blue-grey paint going to rust: thick lips, short ribs beside two round bars that run over the lid."""
    m=_finish('steel_blue',(.1,.13,.15),.55,.25,(.2,.21,.21),.75,.9,.12,.4); _over(m,(.035,.07,.14),2.2,.5,.6,.55,4); _over(m,(.085,.034,.014),4.2,.52,.57,.8,7,(1,1,1.6),.85); _over(m,(.045,.018,.009),13,.53,.6,.85,9,rough=.9); _over(m,(.13,.055,.02),30,.56,.62,.8,3,rough=.85); _over(m,(.2,.215,.21),17,.63,.67,.7,12)
    bar=_finish('steel_bar',(.17,.15,.13),.5,.6,(.3,.27,.24),.6,1.); _over(bar,(.1,.04,.016),9,.48,.62,.85,2,rough=.85)
    L,D,hb,H=1.,.6,.235,.45; c,side=_hard_case(L,D,hb,H,.1,.03,.03,.07,.036,.024,m,.03); out=[c]
    for x in (-.375,.375):
        P=_cut(side,.012); P=[np.array((p[0]-.013-(.036 if abs(p[1]-hb)<.04 else 0),p[1]) if p[1]<H-.03 else (p[0],p[1]+.012)) for p in P]; out.append(_cord([(x,p[0],p[1]) for p in P],.0115,bar,False))
    for s in (-1,1):
        for i in range(5): out.append(_rbox(.013,.05,.125,.006,m,(s*(.215+i*.029),-D/2-.018,hb-.045)))
        out.append(_rbox(.012,.26,.028,.005,bar,(s*(L/2+.004),0,hb-.09))); out.append(_bail([(s*(L/2+.012),-.1,hb-.075),(s*(L/2+.045),-.1,hb-.14),(s*(L/2+.045),.1,hb-.14),(s*(L/2+.012),.1,hb-.075)],.009,bar))
    return out
def _camo(name):
    m=_pbr(name,(.115,.1,.06),.88)
    _over(m,(.05,.058,.026),3.6,.5,.515,1,1.3); _over(m,(.045,.029,.016),4.2,.555,.57,1,5.1); _over(m,(.2,.175,.115),4.6,.6,.615,1,8.7); _over(m,(.03,.024,.015),7,.45,.75,.4,2.2)
    return _grain(m,210,.3,False)
def _side_buckle(at,m,w=.1):
    """Side-release buckle on a strap, front to -y."""
    x,y,z=at; h=w*1.05
    return [_rbox(w,.024,h*.55,.008,m,(x,y-.012,z-h*.55)),_rbox(w*.62,.02,h*.5,.007,m,(x,y-.012,z-h*.08)),_rbox(w*.98,.018,h*.16,.006,m,(x,y-.011,z+h*.36)),
        _rbox(w*.16,.018,h*.36,.006,m,(x-w*.42,y-.012,z-h*.03)),_rbox(w*.16,.018,h*.36,.006,m,(x+w*.42,y-.012,z-h*.03))]
def quest_package_4():
    """A camouflage field pouch: tall main pocket under a flap, a smaller pocket in front, a strap with a side-release buckle."""
    cam=_camo('camo'); web=_grain(_finish('webbing',(.085,.08,.045),.85,0.,(.15,.14,.09),.3,.8,.1,.25,.1),260,.35,False); pl=_finish('buckle',(.06,.058,.036),.5,0.,(.13,.125,.09),.5,.7,.08); th=_pbr('thread',(.09,.085,.055),.8)
    W,H,D=.74,.86,.36; yf=-D/2; out=[_pillow(W,H,.09,D,cam,.03,.0,.06,.017,3,3.2,sag=.05)]
    pw,ph,pd=.56,.5,.17; py=yf-pd/2-.005; out.append(_pillow(pw,ph,.08,pd,cam,.03,0,.045,.016,8,4,(-.02,py,.012),sag=.04))
    out.append(_cord([(p[0]-.02,py-pd/2+.018,p[1]+.012+ph/2) for p in _even(_rect(pw*.985,ph*.98,.078,12),160)],.008,web))
    f,at,half,L1=_flap(_fil([(D/2+.012,H-.12),(D/2+.012,H+.02),(yf-.03,H+.028),(yf-.055,H-.2)],[0,.06,.075,0],10,.01),W+.05,.13,.014,cam,0.,.011,4); out.append(f)
    e=lambda a,L,c=.016:[a(-1,d,.0012,c) for d in np.linspace(L*.55,.09,50)]+[a(-1+2*u,max(.017,.13-.113*math.sin(math.pi*u)**.35),.0012,c) for u in np.linspace(.02,.98,40)]+[a(1,d,.0012,c) for d in np.linspace(.09,L*.55,50)]
    rim=lambda a,h_,L,rc,l=.0:[a(-1,d,l) for d in np.linspace(L*.6,rc,20)]+[a(s*1.,rc*(1-math.sin(t)),l) for s,T in ((-1,np.linspace(0,math.pi/2,14)),(1,np.linspace(math.pi/2,0,14))) for t in T]+[a(1,d,l) for d in np.linspace(rc,L*.6,20)]
    out.append(_tape(rim(at,half,L1,.13),web,.0085))
    f2,at2,half2,L2=_flap(_fil([(yf+.0,ph+.012),(yf-.02,ph+.05),(py-pd/2-.03,ph+.03),(py-pd/2-.05,ph-.155)],[0,.02,.05,0],10,.01),pw+.05,.11,.013,cam,0.,.009,7); _move(f2,Matrix.Translation((-.02,0,0))); out.append(f2)
    out.append(_move(_tape(rim(at2,half2,L2,.11),web,.0075),Matrix.Translation((-.02,0,0))))
    x=-.05; y2=py-pd/2-.066
    P=[(x,q.y,q.z) for q in (at(0,d,.002) for d in np.linspace(.36,.004,24))]+[(x,yf-.09,H-.235),(x,y2+.022,ph+.02),(x,y2-.004,ph-.05),(x,y2-.004,.3)]; out.append(_band(_curve(P),(1,0,0),.085,.01,web))
    out+=_side_buckle((x,y2-.012,.345),pl,.135); out.append(_band(_curve([(x,y2-.0,.3),(x,y2+.008,.2),(x,y2+.022,.09),(x,y2+.05,.014)]),(1,0,0),.075,.011,web))
    out+=[_rbox(.115,.026,.022,.006,pl,(x,y2-.012,.205+i*.036)) for i in range(2)]+[_rbox(.018,.026,.058,.006,pl,(x+s*.05,y2-.012,.205)) for s in (-1,1)]
    for z in (.2,.36,.52):                                                                              # webbing on the sides
        for s in (-1,1): out.append(_band([(s*(W/2+.012),y,z+.02*0) for y in np.linspace(yf+.05,D/2-.04,8)][::(-s)],(0,0,1),.05,.009,web))
    for s in (-1,1): out.append(_band([(s*(W/2+.026),.02,z) for z in np.linspace(.1,.66,8)][::s],(0,1,0),.05,.009,web))
    return out
def _curve(P,per=8): return [Vector(p) for p in _spline(P,per,False)]+[Vector(P[-1])]
def _tape(P,m,r): return _cord(P,r,m,False,8)
def quest_package_5():
    """A brown leather pouch: soft body, a wide stitched flap closed by a brass stud."""
    lea=_grain(_finish('pouch_leather',(.1,.037,.018),.42,0.,(.27,.13,.07),.4,.7,.12,.42,.3),75,.2); _over(lea,(.045,.016,.008),2.6,.45,.7,.75,3); trim=_finish('pouch_trim',(.06,.022,.011),.5,0.,(.18,.085,.045),.5,.6); br=_finish('brass',(.5,.33,.12),.3,.95,(.7,.52,.25),.3,.8,.03); th=_pbr('pouch_thread',(.03,.014,.008),.8)
    W,H,D=.86,.82,.24; yf=-D/2; out=[_pillow(W,H,.12,D,lea,.055,.02,.05,.013,6,2.6,sag=.03)]
    for y in (yf+.02,D/2-.02): out.append(_cord([(p[0],y,p[1]+H/2) for p in _even(_rect(W*.99,H*.985,.118,14),200)],.0085,trim))
    f,at,half,L=_flap(_fil([(D/2+.016,H-.14),(D/2+.014,H+.014),(yf-.015,H+.016),(yf-.066,H-.16),(yf-.074,H-.34)],[0,.06,.055,.3,0],10,.01),W+.03,.12,.016,lea,0.,.008,2); out.append(f)
    line=[at(-1,d,.0008,.022) for d in np.linspace(L*.62,.12,60)]+[at(s,.12*(1-math.sin(t))+.022*math.sin(t),.0008,.022) for s,T in ((-1,np.linspace(0,math.pi/2,16)),(1,np.linspace(math.pi/2,0,16))) for t in T]+[at(1,d,.0008,.022) for d in np.linspace(.12,L*.62,60)]
    out.append(_stitches(line,th,.015,.009,.0032))
    q=at(0,.065); M=Matrix.Translation(q)@Matrix.Rotation(math.radians(88),4,'X')
    out.append(_move(_turn([(0,0),(.033,0),(.033,.004),(.026,.007),(.024,.013),(.016,.021),(0,.024)],br,36),M))
    return out
def quest_package_6():
    """A dark green sheet-steel box: folded lid, two wire-bail latches, scratched paint."""
    m=_finish('box_green',(.034,.042,.026),.42,.25,(.26,.27,.25),.62,.75,.1,.3,.45); _over(m,(.012,.014,.009),2.6,.5,.75,.55,6); met=_finish('box_latch',(.075,.078,.062),.42,.75,(.36,.36,.34),.8,.9,.05); dark=_pbr('dark',(.006,.006,.005),.9)
    L,D,H,h=1.,.52,.55,.1; hb=H-h; out=[_rbox(L,D,hb,.018,m),_rbox(L-.02,D-.02,.02,.002,dark,(0,0,hb-.008)),_rbox(L+.022,D+.022,h,.016,m,(0,0,hb+.004)),_rbox(L+.034,D+.034,.018,.007,m,(0,0,hb+.002))]
    for s in (-1,1): out.append(_rbox(.03,D*.99,.02,.006,m,(s*(L/2-.05),0,-.004)))
    y=-D/2
    for x in (-.41,.41):
        out.append(_rbox(.07,.012,.075,.004,met,(x,y-.014,hb+.018))); out.append(_rbox(.078,.026,.018,.006,met,(x,y-.026,hb+.066)))             # hook on the lid
        out.append(_rbox(.064,.012,.13,.004,met,(x,y-.006,hb-.17)))
        for k in (-1,1): out.append(_rbox(.01,.036,.05,.004,met,(x+k*.036,y-.022,hb-.12))); out.append(_rod((x+k*.03,y-.034,hb-.095),(x+k*.03,y-.043,hb+.082),.0048,met))
        out.append(_rod((x-.032,y-.043,hb+.08),(x+.032,y-.043,hb+.08),.0048,met)); out.append(_rod((x-.05,y-.032,hb-.095),(x+.05,y-.032,hb-.095),.007,met))
        t=_rbox(.046,.012,.125,.005,met,(0,0,-.125)); out.append(_move(t,Matrix.Translation((x,y-.032,hb-.075))@Matrix.Rotation(math.radians(-9),4,'X')))
        out.append(_x(_turn([(0,-.02),(.009,-.02),(.009,.02),(0,.02)],met,16),(x,y-.054,hb-.197)))
        for dz in (.03,-.155):
            for k in (-1,1): out+=_screw((x+k*.021,y-(.0205 if dz>0 else .0125),hb+dz),'-y',met,dark,.0052)
    for s in (-1,1):
        X=s*L/2; out+=[_rbox(.012,.24,.055,.004,met,(X+s*.004,0,hb-.12))]; out.append(_bail([(X+s*.012,-.09,hb-.09),(X+s*.045,-.09,hb-.16),(X+s*.045,.09,hb-.16),(X+s*.012,.09,hb-.09)],.0095,met))
    return out

# --- things from the stash quests -------------------------------------------------------------------------------------------
def main_story_7_mon_con_documents():
    """The documents from the control room: a thick old book bound in mottled brown leather."""
    lea=_grain(_finish('book_leather',(.2,.105,.045),.5,0.,(.36,.23,.12),.75,.7,.12,.4,.4),80,.25); _over(lea,(.3,.185,.085),4.5,.47,.6,.8,3); _over(lea,(.07,.032,.014),6,.56,.68,.75,9); _over(lea,(.045,.02,.01),19,.62,.7,.6,5)
    return _ledger(.15,lea,lea,False)
def drx_sl_quest_item_1():
    """The encrypted documents: a closed ledger, worn pale boards, a brown leather spine, yellowed page block."""
    pale=_finish('board_cover',(.4,.375,.32),.72,0.,(.22,.16,.1),.55,.45,.1,.12,.25); _over(pale,(.2,.16,.105),3.,.52,.75,.6,4,(1,3.5,1)); _over(pale,(.13,.085,.045),6,.66,.74,.55,8); _over(pale,(.28,.25,.2),14,.5,.7,.5,5,(1,7,1))
    spine=_grain(_finish('spine_leather',(.115,.053,.024),.55,0.,(.27,.15,.08),.7,.8,.12,.4,.4),85,.25); return _ledger(.082,pale,spine)
def _ledger(T,pale,spine,strip=True):
    """A closed book T thick, its spine at the back; strip = the spine leather reaches over the boards with a seam."""
    page=_pbr('page_block',(.5,.41,.27),.9); ln=_pbr('page_line',(.27,.2,.115),.9)
    L,D,t=1.,.68,.013; q=random.Random(5); out=[_outline('cover0',_rect(L,D,.022),0,t,pale,round_=.004)]
    for i in range(13):                                                                                 # signatures of paper, not quite flush
        z=t+(T-2*t)*i/13; d=q.uniform(-.004,.004); out.append(_rbox(L-.035+d,D-.03+d,(T-2*t)/13-.0009,.0016,page if i%4 else ln,(d,.005+d,z),seg=2))
    lid=_outline('cover1',_rect(L,D,.022),T-t,T,pale,round_=.004); out.append(lid)
    _subdivided(lid,3)
    for v in lid.data.vertices: v.co.z+=.018*max(0,v.co.x/L+.05)*max(0,.5-v.co.y/D)**2                      # the front corner lifts a little
    s_=.13 if strip else .03
    a=np.linspace(-math.pi/2,math.pi/2,13); P=[(0,D/2-s_,-.003)]+[(0,D/2-.012+(.03)*math.cos(x),T/2+(T/2+.003)*math.sin(x)) for x in a]+[(0,D/2-s_,T+.003)]
    out.append(_band([Vector(p) for p in P[::-1]],(1,0,0),L+.006,.005,spine))
    if not strip: return out+[_band([Vector((0,D/2-.052,T-.0005)),Vector((0,D/2-.04,T-.0005))],(1,0,0),L-.004,.0012,_pbr('hinge',(.03,.014,.007),.8))]
    th=_pbr('spine_thread',(.04,.02,.01),.8); out.append(_stitches([(x,D/2-.124,T+.0085) for x in np.linspace(-L/2+.012,L/2-.012,40)],th,.014,.011,.0026))
    return out
def _cipher(w=384,h=576):
    """The locked screen: a padlock over rows of scrambled blocks (no letters)."""
    r=np.random.RandomState(11); y,x=np.mgrid[0:h,0:w].astype(float); a=np.zeros((h,w,3))+(.006,.02,.03); a*=(1.5-.8*(y/h))[...,None]
    for j in range(24):
        if 7<=j<=16: continue
        X=26
        while X<w-34:
            n=r.randint(1,6)*9; on=r.rand()<.82; v=r.uniform(.25,.8)
            if on: a[24+j*22:24+j*22+11,X:min(X+n,w-26)]=np.array((.02,.28,.3))*v
            X+=n+7
    cx,cy=w/2,h*.505; body=(abs(x-cx)<62)&(abs(y-(cy+34))<46); R=np.hypot(x-cx,y-(cy-14)); arch=((abs(R-42)<9)&(y<cy-14))|((abs(abs(x-cx)-42)<9)&(y>=cy-14)&(y<cy))
    col=np.array((.75,.32,.05)); a[body|arch]=col; hole=(np.hypot(x-cx,y-(cy+26))<11)|((abs(x-cx)<4.5)&(y>cy+26)&(y<cy+54)); a[hole]=(.02,.015,.01)
    a[int(h*.72):int(h*.72)+5,60:w-60]=(.03,.09,.1); a[int(h*.72):int(h*.72)+5,60:150]=col
    a*=(.93+.07*(np.arange(h)%4<2))[:,None,None]; return a[::-1]
def drx_sl_quest_item_3():
    """The encrypted PDA: the same handheld as rioc_duty_item (GRIP gives both one icon), switched on and locked."""
    out=rioc_duty_item(); m=_pbr('lock_screen',(.004,.006,.008),.12); N=m.node_tree.nodes; L=m.node_tree.links; b=next(n for n in N if n.type=='BSDF_PRINCIPLED')
    t=N.new('ShaderNodeTexImage'); t.image=image('cipher',_cipher()); L.new(t.outputs[0],b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=1.5
    w,h,z=.388,.561,.1074; o=mesh('lock',[(-w/2,.105-h/2,z),(w/2,.105-h/2,z),(w/2,.105+h/2,z),(-w/2,.105+h/2,z)],[(0,1,2,3)],m,False); return out+[_uv(o,((0,0),(1,0),(1,1),(0,1)))]

# --- laboratory documents ----------------------------------------------------------------------------------------------------
def _typed(w=760,h=1060,seed=3,figure=True):
    """A typed page seen from afar: grey rows of broken strokes, a title block, a small scheme; nothing that can be read."""
    r=np.random.RandomState(seed); a=np.zeros((h,w,3))+(.62,.575,.47); a*=(1+.1*(fbm(h,w,160,seed)-.5)*2)[...,None]; a=mix(a,(.42,.32,.18),(fbm(h,w,260,seed+1)-.6)*3)
    def row(y,x0,x1,s=5,v=.8):
        x=x0
        while x<x1:
            n=int(r.randint(2,9)*s*1.25); e=min(x+n,x1)
            for c in range(x,e,int(s*1.25)):
                hh=s+(r.rand()<.3)*3; k=v*r.uniform(.6,1); a[y-hh:y,c:min(c+s,e)]=a[y-hh:y,c:min(c+s,e)]*(1-k)+np.array((.05,.05,.055))*k
            x=e+s+3
    row(64,250,560,9); row(88,300,510,6)
    y=130
    while y<h-50:
        fig=figure and 560<y<800
        row(y,70,w-330 if fig else w-60-int(r.rand()**4*300)); y+=15 if r.rand()>.12 else 30
    if figure:
        yy,xx=np.mgrid[0:h,0:w]; ink=np.array((.05,.05,.06)); P=[(w-280,600),(w-190,640),(w-100,590),(w-230,720),(w-120,740)]
        for i,j in ((0,1),(1,2),(1,3),(1,4),(3,4)):
            (x0,y0),(x1,y1)=P[i],P[j]; d=np.hypot(x1-x0,y1-y0); u=((xx-x0)*(x1-x0)+(yy-y0)*(y1-y0))/d; v=abs((xx-x0)*(y1-y0)-(yy-y0)*(x1-x0))/d; a[(v<1.6)&(u>0)&(u<d)]=ink
        for x0,y0 in P: q=np.hypot(xx-x0,yy-y0); a[q<17]=(.6,.55,.45); a[abs(q-17)<2]=ink
    return np.clip(a,0,1)[::-1]
def _floppy():
    """A 3.5-inch disk, blank label up, centred, 1 unit wide."""
    sh=_finish('disk_shell',(.012,.018,.045),.42,0.,(.06,.07,.11),.35,.5,.12,.2,.4); met=_finish('disk_shutter',(.4,.41,.42),.3,.9,(.6,.6,.6),.2,.4,.02); lab=_finish('disk_label',(.5,.49,.44),.75,0.,(.4,.36,.28),.3,.4,.05,.08,.15); dark=_pbr('disk_dark',(.003,.003,.004),.7)
    c=.05; pts=[(-.5,-.5),(.5-c,-.5),(.5,-.5+c),(.5,.5),(-.5,.5)]                                     # shutter at -y, one cut corner
    out=[_outline('disk',pts[:],0,.036,sh,round_=.006),_rbox(.46,.33,.004,.0015,dark,(.02,-.335,.0345)),_rbox(.36,.335,.008,.002,met,(-.03,-.336,.035)),_rbox(.1,.21,.003,.001,dark,(-.12,-.33,.0415))]
    out+=[_rbox(.76,.5,.0032,.0012,lab,(0,.235,.0355)),_rbox(.055,.055,.003,.001,dark,(.43,.43,.0352))]; blue=_pbr('disk_rule',(.12,.16,.24),.8)
    out+=[_rbox(.68,.004,.0008,.0002,blue,(0,.12+i*.07,.0387)) for i in range(5)]; return out
def drx_x18_documents():
    """Laboratory papers, one picture for all drx_*_documents: a bound report, a disk and a photograph of a laboratory on it."""
    page=textured('typed',image('typed',_typed()),.85,.0); under=[textured('typed%d'%i,image('typed%d'%i,_typed(seed=20+i,figure=False)),.85,.0) for i in range(2)]
    bind=_finish('binding',(.012,.017,.055),.5,0.,(.08,.09,.15),.6,.6,.1); edge=_pbr('sheet_edge',(.5,.45,.35),.9)
    W,D=.74,1.; q=random.Random(4); out=[]; bend=lambda x,y:.03+.05*max(0,x/W+.18)**2*max(0,.62-y/D)**2*4
    for i in range(7): out.append(_rbox(W-.004+q.uniform(-.006,.006),D+q.uniform(-.006,.006),.0038,.0012,edge,(q.uniform(-.003,.003),q.uniform(-.003,.003),i*.0042),seg=2))
    out.append(_move(_page('under',-W/2,W/2,-D/2,D/2,lambda x,y:bend(x,y)*.6+.0125,under[0]),Matrix.Translation((.016,-.012,0))@Matrix.Rotation(math.radians(-1.6),4,'Z')))
    out.append(_page('page',-W/2,W/2,-D/2,D/2,bend,page,0,0,40))
    out.append(_rbox(.062,D+.012,.04,.006,bind,(-W/2+.022,0,-.002)))
    M=Matrix.Translation((.035,.165,.0315))@Matrix.Rotation(math.radians(-9),4,'Z')@Matrix.Scale(.38,4)
    for o in _floppy(): out.append(_move(o,M))
    ph=_print('l04u_labx18_3',4); im=next(n for n in ph.node_tree.nodes if n.type=='TEX_IMAGE').image; a=np.array(im.pixels[:],np.float32).reshape(im.size[1],im.size[0],4)[...,:3]
    g=a.mean(2,keepdims=True); bw=textured('photo_bw',image('photo_bw',np.clip(g*np.array((.95,.97,1.))*1.05,0,1)),.28,0)
    out.append(_page('photo',-.13,.31,-.40,-.085,lambda x,y:bend(x,y)+.006+.012*max(0,(x-.1)*3)**2,bw,0,6)); return out

# --- electronic parts ----------------------------------------------------------------------------------------------------------
def prt_i_transistors():
    """A black plastic tray heaped with small parts: transistors, resistors, ceramic and electrolytic capacitors. Parts are drawn
    about half as big again as real ones, or the small picture shows only gravel. They fall into the tray (rigid bodies)."""
    pl=_finish('tray',(.011,.011,.012),.42,0.,(.09,.09,.09),.4,.6,.12); blk=_pbr('chip',(.012,.012,.013),.38); tin=_metal(_pbr('lead',(.55,.55,.56),.3),.95); alu=_metal(_pbr('can',(.62,.63,.64),.3),.85)
    tan=_pbr('res_tan',(.42,.27,.13),.4); blue=_pbr('res_blue',(.05,.19,.36),.35); orange=_pbr('disc',(.5,.17,.03),.4); green=_pbr('poly',(.03,.2,.07),.35); sleeve=[_pbr('sleeve%d'%i,c,.32) for i,c in enumerate(((.52,.53,.55),(.025,.04,.12),(.03,.03,.032)))]
    bands=[_pbr('ring%d'%i,c,.4) for i,c in enumerate(((.28,.012,.01),(.03,.012,.006),(.36,.09,.01),(.5,.36,.02),(.01,.01,.01),(.06,.02,.2),(.35,.22,.06)))]; stripe=_pbr('stripe',(.7,.7,.7),.4); gold=_metal(_pbr('gold',(.55,.36,.1),.3),.9)
    L,D,H,w=1.,.58,.2,.028; q=random.Random(9)
    walls=[_rbox(L,D,.02,.005,pl),_rbox(L,w,H,.009,pl,(0,-D/2+w/2,0)),_rbox(L,w,H,.009,pl,(0,D/2-w/2,0)),_rbox(w,D,H,.009,pl,(-L/2+w/2,0,0)),_rbox(w,D,H,.009,pl,(L/2-w/2,0,0)),_rbox(.014,D-.02,H-.045,.004,pl,(-.2,0,0))]
    rim=[_rbox(L+.02,w+.012,.018,.007,pl,(0,s*(D/2-w/2+.004),H-.012)) for s in (-1,1)]+[_rbox(w+.012,D+.02,.018,.007,pl,(s*(L/2-w/2+.004),0,H-.012)) for s in (-1,1)]
    X=lambda r,h,m:_x(_turn([(0,-h/2),(r,-h/2),(r,h/2),(0,h/2)],m,14))
    def lead(P,r=.0032): return tube([Vector(p) for p in P],r,r,tin)
    def resistor():
        r=.0165; ln=.066; c=q.choice((tan,tan,blue)); o=[_x(_turn([(0,-ln/2),(r*.8,-ln/2),(r*1.12,-ln/2+.006),(r*1.12,-ln/2+.017),(r,-ln/2+.022),(r,ln/2-.022),(r*1.12,ln/2-.017),(r*1.12,ln/2-.006),(r*.8,ln/2),(0,ln/2)],c,18))]
        for i,x in enumerate((-.022,-.008,.004,.021)): o.append(_move(X(r*(1.15 if abs(x)>.02 else 1.04),.0055,gold if i==3 else q.choice(bands)),Matrix.Translation((x,0,0))))
        b=q.uniform(-.018,.018); return o+[lead([(-ln/2,0,0),(-ln/2-.028,0,b*.3),(-ln/2-.05,0,b)]),lead([(ln/2,0,0),(ln/2+.028,b*.3,0),(ln/2+.05,b,0)])]
    def power():                                                                                      # TO-220 transistor
        o=[_rbox(.062,.03,.056,.003,blk,(0,0,-.028)),_rbox(.064,.008,.1,.002,tin,(0,.015,-.03)),_y(_turn([(0,0),(.0115,0),(.0115,.0012),(0,.0012)],_pbr('hole',(.004,.004,.004),.8),16),(0,.0105,.05))]
        return o+[_rbox(.008,.004,.075,.001,tin,(x,.004,-.102)) for x in (-.02,0,.02)]
    def small():                                                                                      # TO-92 transistor
        a=np.linspace(math.radians(-28),math.radians(208),16); o=[_outline('to92',[(.0215*math.cos(t),.0215*math.sin(t)) for t in a],-.02,.022,blk,round_=.03)]
        return o+[lead([(x*.6,.004,-.02),(x,.004,-.042),(x,.004,-.075)],.003) for x in (-.015,0,.015)]
    def metal_can():                                                                                  # TO-18 / TO-5 transistor
        return [_turn([(0,0),(.034,0),(.034,.005),(.028,.007),(.028,.035),(.024,.04),(0,.04)],q.choice((tin,gold)),28)]+[lead([(.012*math.cos(t),.012*math.sin(t),0),(.013*math.cos(t),.013*math.sin(t),-.03),(.016*math.cos(t),.016*math.sin(t),-.06)],.0028) for t in (0,2.1,4.2)]
    def disc():
        o=_y(_turn([(0,-.007),(.02,-.0075),(.028,-.004),(.03,0),(.028,.004),(.02,.0075),(0,.007)],q.choice((orange,orange,green)),24)); return [o]+[lead([(x,0,-.02),(x,0,-.045),(x*1.2,0,-.08)],.003) for x in (-.012,.012)]
    def can(r,h,k):
        o=[_turn([(0,0),(r*.93,0),(r,.004),(r,.012),(r*.93,.016),(r,.02),(r,h-.005),(r*.94,h),(0,h)],sleeve[k],30),_turn([(0,h),(r*.86,h),(r*.86,h+.0012),(0,h+.0012)],alu,30)]
        o+=[_rbox(r*1.5,.0016,.0014,.0003,blk,(0,0,h+.0008)),_rbox(.0016,r*1.5,.0014,.0003,blk,(0,0,h+.0008))]
        V=[(r*1.012*math.cos(t),r*1.012*math.sin(t),z) for z in (.022,h-.008) for t in np.linspace(.0,.8,7)]; o.append(mesh('polarity',V,[(i,i+1,i+8,i+7) for i in range(6)],stripe if k else blk)); return o
    def one(parts,at,rot):
        """Joins the parts into one mesh and places it."""
        parts=_bake(parts); bpy.ops.object.select_all(action='DESELECT')
        for o in parts: o.select_set(True)
        bpy.context.view_layer.objects.active=parts[0]; bpy.ops.object.join(); o=bpy.context.view_layer.objects.active; o.location=at; o.rotation_euler=rot; o.name='part'; return o
    heap=HERE+'/art/parts_heap.json'                                                                  # where the parts came to rest; delete it to let them fall again (2 min)
    sc=bpy.context.scene; bpy.ops.rigidbody.world_add(); sc.rigidbody_world.substeps_per_frame=20; sc.rigidbody_world.solver_iterations=30; sc.rigidbody_world.time_scale=.5; sc.gravity=(0,0,-6)
    kinds=[resistor]*8+[power]*6+[small]*6+[metal_can]*3+[disc]*5; things=[]; n=190
    for i in range(n):
        f=q.choice(kinds); things.append(one(f(),(q.uniform(-.1,.41),q.uniform(-.2,.2),.12+i*.045),[q.uniform(0,6.28) for _ in range(3)]))
    if not os.path.exists(heap):
        def body(o,kind,shape,margin=.001):
            bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.rigidbody.object_add(type=kind); b=o.rigid_body
            b.collision_shape=shape; b.use_margin=True; b.collision_margin=margin; b.friction=.6; b.restitution=.02; b.mass=.05
            if kind=='ACTIVE': b.linear_damping=.12; b.angular_damping=.3
        guard=[_rbox(.6,2,10,.001,pl,(x,0,-.5)) for x in (-.193-.3,L/2-w+.3)]+[_rbox(2,.6,10,.001,pl,(0,s*(D/2-w+.3),-.5)) for s in (-1,1)]+[_rbox(2,2,.5,.001,pl,(0,0,-.48))]   # thick walls while the parts fall
        for o in guard:                                                                                   # box shapes sit around the object's origin
            c=sum((v.co for v in o.data.vertices),Vector())/len(o.data.vertices); _move(o,Matrix.Translation(-c)); o.location=c; body(o,'PASSIVE','BOX')
        for o in things: body(o,'ACTIVE','CONVEX_HULL')
        sc.frame_start=1; sc.frame_end=400; sc.rigidbody_world.point_cache.frame_end=400
        for f in range(1,401): sc.frame_set(f)
        bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get(); put_=[(o,o.evaluated_get(dg).matrix_world.copy()) for o in things]
        for o in guard: bpy.data.objects.remove(o)
        json.dump([[list(r_) for r_ in M] for _,M in put_],open(heap,'w'))
    put_=[(o,Matrix(M)) for o,M in zip(things,json.load(open(heap)))]; out=[]; bpy.ops.rigidbody.world_remove()
    for o,M in put_:
        o.matrix_world=Matrix()
        if M.translation.z<H+.12 and abs(M.translation.x)<L/2 and abs(M.translation.y)<D/2: o.data.transform(M); out.append(o)
        else: bpy.data.objects.remove(o)
    print('PARTS',len(out),'top',max((o.data.vertices[0].co.z for o in out),default=0))
    for i in range(4):                                                                                # the big capacitors, lying in their own bay
        y=-.192+i*.128; k=(0,0,1,0)[i]; c=can(.058,.2,k)
        for o in _bake(c): out.append(_move(o,Matrix.Translation((-.448,y,.08))@Matrix.Rotation(math.radians(90),4,'Y')@Matrix.Rotation(math.radians((200,160,215,185)[i]),4,'Z')))
    return walls+rim+out

# --- how each picture is set up ------------------------------------------------------------------------------------------------
# name: (function, set, wall and light number, turn, camera height in degrees, share of the frame, real size in metres)
NEW={'prt_i_transistors':(prt_i_transistors,'bench',7,24,50,.92,.2),
    'quest_package_1':(quest_package_1,'steel',3,-21,27,.9,.6),'quest_package_2':(quest_package_2,'table',0,14,17,.86,.42),
    'quest_package_3':(quest_package_3,'pallet',5,18,25,.86,.5),'quest_package_4':(quest_package_4,'crate',11,-24,15,.9,.34),
    'quest_package_5':(quest_package_5,'darkwood',4,17,16,.88,.3),'quest_package_6':(quest_package_6,'cabinet',6,-19,24,.86,.5),
    'drx_sl_quest_item_1':(drx_sl_quest_item_1,'bench',8,34,42,.9,.3),'drx_sl_quest_item_3':(drx_sl_quest_item_3,'steel',2,-48,54,.9,.15),
    'main_story_7_mon_con_documents':(main_story_7_mon_con_documents,'crate',12,30,38,.88,.28),
    'drx_x18_documents':(drx_x18_documents,'table',10,-62,50,.92,.32)}
for n,v in NEW.items(): REMADE[n]=v[0]; TURN[n]=v[3]; LOW[n]=v[4]; FILL[n]=v[5]
