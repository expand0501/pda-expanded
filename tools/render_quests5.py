"""Scenes of the five task pictures without an HD version (corpse, campfire, giant, Prometheus, swamp): compose_quests5.py adds fire, fog and paint.
blender.exe --background --python render_quests5.py -- [quick] <name> [...]  (names: S5 below; probe <motion> [...] = quick views of a pose)."""
import sys,os,math; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from render_people import *
OUT=WORK+'quests5/'
def logs(at,n=6,r=.055,l=.62,seed=2):
    """Charred firewood leaning together in a ring."""
    import random; R=random.Random(seed); m=None
    for i in range(n):
        a=2*math.pi*i/n+R.uniform(-.2,.2); lean=math.radians(R.uniform(56,72)); d=Vector((math.cos(a)*math.sin(lean),math.sin(a)*math.sin(lean),math.cos(lean)))
        q=r*R.uniform(.75,1.15); L=l*R.uniform(.85,1.15); c=Vector(at)+d*L*.42+Vector((0,0,.03))
        bpy.ops.mesh.primitive_cylinder_add(vertices=20,radius=q,depth=L,location=c); o=bpy.context.object; o.rotation_euler=d.to_track_quat('Z','Y').to_euler()
        for p in o.data.polygons: p.use_smooth=len(p.vertices)==4
        if m is None: m=bpy.data.materials.new('log'); m.use_nodes=True; N=m.node_tree.nodes; b=next(x for x in N if x.type=='BSDF_PRINCIPLED'); t=N.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(GD+'textures/wood/wood_stolb.dds'); m.node_tree.links.new(t.outputs[0],b.inputs['Base Color']); b.inputs['Roughness'].default_value=.9
        o.data.materials.append(m)
def stones(at,r=.52,n=13,seed=4):
    import random; from mathutils import noise; R=random.Random(seed); m=bpy.data.materials.new('st'); m.use_nodes=True; b=next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value=(.11,.10,.09,1); b.inputs['Roughness'].default_value=.95
    for i in range(n):
        a=2*math.pi*i/n+R.uniform(-.08,.08); s=R.uniform(.07,.115); bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=4,radius=s,location=Vector(at)+Vector((math.cos(a)*r,math.sin(a)*r,s*.45))); o=bpy.context.object
        for v in o.data.vertices: v.co*=1+.55*noise.noise(v.co*9+Vector((i*3.1,0,0)))
        o.scale=(1.2,.95,.75); o.rotation_euler.z=a; o.data.materials.append(m)
        for p in o.data.polygons: p.use_smooth=True
def fire(at,k=1.):
    p=Vector(at)
    for dz,e,s in((.30,95,.10),(.75,55,.16)):
        d=bpy.data.lights.new('f','POINT'); d.energy=e*k; d.color=(1,.42,.12); d.shadow_soft_size=s; o=bpy.data.objects.new('f',d); bpy.context.collection.objects.link(o); o.location=p+Vector((0,-.05,dz))
def campfire():
    terrain('grnd/grnd_dirt_dark',2.6,.10,40,seed=7,dark=.9); figure(N+'2',[('sit_1_idle_0',.4,(-1.25,.35,0))],rot=180+72); figure(B+'3',[('sit_0_idle_0',.3,(1.22,.45,0))],rot=180-70); figure(N+'1_mas2',[('sit_2_idle_0',.3,(.30,1.35,0))],rot=180-8)
    logs((0,0,0)); stones((0,0,0)); fire((0,0,0)); world((.10,.16,.30),.22); light('AREA',(-3,4.5,3.5),70,2,(.45,.6,1),(0,.6,.6)); camera((.1,-4.5,1.25),(.0,.2,.56),52)
def corpse():
    terrain('grnd/grnd_rostok_grass2',2.2,.07,30,seed=3,dark=.9); figure(N+'1_mas2',[('cr_death_0',.98,(0,0,0))],omf='stalker_animation',rot=180+75)
    item('dynamics/weapons/wpn_abakan/wpn_abakan',(.46,-.72,.02),(90,90,24),.95)
    camera((.2,-3.0,1.25),(.02,.05,.13),52); world((.45,.55,.72),.45); light('AREA',(-2.4,1.8,2.2),190,.8,(1,.86,.68)); light('AREA',(2.2,-2.4,1.8),42,1.4,(.7,.82,1))
def giant(shut=14):
    """Pseudogiant frowning; every game motion bares its teeth, so the jaw bone is turned shut degrees more (Expand, 2026-12-22: no open mouth)."""
    new,ms=load('monsters/psevdogigant/psevdogigant_big'); arm=next(o for o in new if o.type=='ARMATURE'); bpy.context.view_layer.objects.active=arm; arm.select_set(True)
    bpy.ops.xray_import.omf(directory=GD+'meshes/monsters'+os.sep,files=[{'name':'psevdogigant_big_animation.omf'}],import_motions=True,import_bone_parts=True)
    for o in ms:
        for m in o.material_slots: fix_material(m.material)
    act=bpy.data.actions['stand_idle_0']; ad=arm.animation_data_create(); ad.action=act; ad.action_slot=act.slots[0]; f=act.frame_range; bpy.context.scene.frame_set(int(f[0]+(f[1]-f[0])*.1)); ad.action=None
    j=arm.pose.bones['jaw']; j.matrix_basis=j.matrix_basis@Matrix.Rotation(math.radians(shut),4,'X'); arm.matrix_world=Matrix.Rotation(math.pi,4,'Z')@arm.matrix_world
    t=Vector((.03,-.6,1.12)); a=math.radians(14); d=Vector((math.sin(a),-math.cos(a),.05)); camera(t+d*2.35,t,50); world((.6,.62,.7),.6)
    light('AREA',t+Vector((-1.7,-2.4,.9)),105,1.4,(1,.9,.8),t); light('AREA',t+Vector((1.3,-2.3,-.1)),48,1.6,(.95,.85,.8),t); light('AREA',t+Vector((1.9,.9,1.1)),120,.7,(1,.55,.4),t)
def prometheus():
    head(N+'2_mas2',-10,.80,0,-.03,motion='idle_0_idle_0',key=.12,rim=.1); h=HEADS_()
    for x,e in((-1.1,170),(1.1,170)): light('AREA',h+Vector((x,1.1,.2)),e,.9,(1,.40,.10),h)
    light('AREA',h+Vector((0,1.0,1.3)),120,.8,(1,.5,.16),h); bpy.context.scene.world.node_tree.nodes['Background'].inputs[1].default_value=.05
def HEADS_(): return blend_lib.HEADS[0].copy()
S5=dict(campfire=campfire,corpse=corpse,giant=giant,prometheus=prometheus)
if __name__=='__main__':
    a=sys.argv[sys.argv.index('--')+1:]; os.makedirs(OUT,exist_ok=True)
    if a[0]=='probe':
        for mo in a[1:]:
            s=reset(); s.cycles.samples=12; mo,_,o=mo.partition('@'); blend_lib.HEADS.clear(); r=figure(N+'2_mas2',[(mo,.98 if 'dea' in mo else .4,(0,0,0))],omf=o or 'stalker_scripts_animation',rot=180)
            if not r: continue
            camera((2.2,-3,1.7),(0,0,.4),40); world((.7,.75,.8),1); light('AREA',(-2,-2,3),120,1); surface('grnd/grnd_dirt_dark',2.4); render(OUT+f'probe_{mo}.png',332,188)
        sys.exit()
    q=a[0]=='quick'
    for n in a[q:]:
        s=reset(); s.cycles.samples=24 if q else 256; s.render.film_transparent=True; s.render.image_settings.color_mode='RGBA'; blend_lib.HEADS.clear(); S5[n](); render(OUT+n+'.png',664,376); print('DONE',n)
