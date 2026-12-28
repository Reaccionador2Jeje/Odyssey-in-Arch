"""Render original low-resolution characters in Blender; run blender -b -t 4 -P tools/render_sprites.py."""
import bpy, math, os, sys
from mathutils import Vector
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT=os.path.join(ROOT,"assets","sprites","frames")
os.makedirs(OUT,exist_ok=True)
def mat(name,rgb,rough=.6):
    m=bpy.data.materials.new(name);m.diffuse_color=(*rgb,1);m.use_nodes=True
    bs=m.node_tree.nodes.get("Principled BSDF");bs.inputs["Base Color"].default_value=(*rgb,1);bs.inputs["Roughness"].default_value=rough
    return m
def sphere(name,loc,scale,m,rotation=(0,0,0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=12,location=loc)
    o=bpy.context.object;o.name=name;o.scale=scale;o.rotation_euler=rotation;o.data.materials.append(m)
    for p in o.data.polygons:p.use_smooth=True
    return o
def torus(name,loc,major,minor,m,rotation=(0,0,0),scale=(1,1,1)):
    bpy.ops.mesh.primitive_torus_add(major_segments=32,minor_segments=12,location=loc,rotation=rotation,major_radius=major,minor_radius=minor)
    o=bpy.context.object;o.name=name;o.scale=scale;o.data.materials.append(m)
    for p in o.data.polygons:p.use_smooth=True
    return o
def tube(name,points,radius,m):
    curve=bpy.data.curves.new(name,"CURVE");curve.dimensions="3D";curve.resolution_u=12;curve.bevel_depth=radius;curve.bevel_resolution=4
    s=curve.splines.new("BEZIER");s.bezier_points.add(len(points)-1)
    for bp,p in zip(s.bezier_points,points):bp.co=p;bp.handle_left_type="AUTO";bp.handle_right_type="AUTO"
    o=bpy.data.objects.new(name,curve);bpy.context.collection.objects.link(o);o.data.materials.append(m);return o
def aim(o,at):o.rotation_euler=(Vector(at)-o.location).to_track_quat("-Z","Y").to_euler()
def area(name,loc,energy,color,size):
    bpy.ops.object.light_add(type="AREA",location=loc);o=bpy.context.object;o.name=name;o.data.energy=energy;o.data.color=color;o.data.shape="DISK";o.data.size=size;aim(o,(0,0,1))
def scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s=bpy.context.scene
    s.render.engine="CYCLES";s.cycles.samples=32;s.cycles.use_denoising=False
    s.render.resolution_x=112;s.render.resolution_y=112;s.render.resolution_percentage=100;s.render.film_transparent=True
    s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGBA"
    s.world=bpy.data.worlds.new("Ambient");s.world.use_nodes=True;s.world.node_tree.nodes["Background"].inputs[0].default_value=(.22,.26,.35,1);s.world.node_tree.nodes["Background"].inputs[1].default_value=.55
    try:s.view_settings.view_transform="Standard"
    except:pass
    bpy.ops.object.camera_add(location=(4.2,-9,3.6));cam=bpy.context.object;cam.data.type="ORTHO";cam.data.ortho_scale=3.65;aim(cam,(0,0,1.28));s.camera=cam
    area("Key",(-3,-5,6),650,(1,.84,.66),4)
    area("Fill",(4,-4,3),310,(.53,.72,1),3)
    area("Rim",(-2,3,5),600,(.86,.95,1),3)
    return s
def penguin():
    dark=mat("Blue-black feathers",(.035,.055,.085),.40);light=mat("Cream feathers",(.93,.9,.79));gold=mat("Amber beak",(.95,.46,.07),.36);eyes=mat("Pupil",(.008,.012,.018),.25);white=mat("Eye ivory",(.98,.98,.94));red=mat("Woven scarf",(.64,.055,.045))
    body=sphere("Body",(0,0,1.1),(.70,.54,.91),dark)
    sphere("Chest",(.35,0,1.05),(.43,.44,.71),light)
    sphere("Head",(.03,0,2.00),(.53,.49,.54),dark)
    for y in [-.33,.33]:
        sphere("Eye",(.32,y,2.12),(.18,.16,.23),white)
        sphere("Pupil",(.435,y*1.10,2.13),(.075,.08,.14),eyes)
    sphere("Upper beak",(.64,0,1.91),(.30,.23,.12),gold)
    sphere("Lower beak",(.59,0,1.82),(.23,.18,.07),gold)
    torus("Scarf",(.05,0,1.58),.46,.085,red,scale=(1,1,.85))
    sphere("Scarf tail",(-.49,-.17,1.33),(.14,.08,.32),red,(0,-.45,0))
    feet=[];wings=[]
    for sign in [-1,1]:
        feet.append(sphere("Foot",(.23,sign*.25,.18),(.39,.22,.13),gold))
        wings.append(sphere("Flipper",(-.13,sign*.54,1.07),(.23,.10,.52),dark,(sign*.28,.28,0)))
    return feet,wings,body
def gnu():
    wool=mat("Umber fur",(.34,.20,.13));face=mat("Ochre fur",(.53,.32,.20));mane=mat("Dark mane",(.085,.045,.035));horn=mat("Bone",(.78,.69,.49));hoof=mat("Hooves",(.075,.055,.047));green=mat("Green scarf",(.10,.39,.23));white=mat("Eyes",(.91,.86,.72));eye=mat("Pupil",(.014,.018,.019))
    body=sphere("Torso",(-.07,0,1.07),(.60,.47,.77),wool)
    sphere("Chest",(.17,0,1.3),(.46,.36,.53),face)
    sphere("Neck",(.08,0,1.66),(.32,.34,.52),mane)
    sphere("Head",(.17,0,2.02),(.50,.38,.38),face)
    sphere("Muzzle",(.56,0,1.83),(.33,.31,.26),wool)
    sphere("Nose",(.78,0,1.89),(.13,.27,.16),mane)
    for y in [-.29,.29]:
        sphere("Eye",(.39,y,2.13),(.13,.12,.12),white)
        sphere("Pupil",(.46,y*1.08,2.14),(.05,.065,.075),eye)
        sphere("Ear",(-.03,y*1.55,2.11),(.25,.12,.10),wool,(.3,0,0))
        sign=1 if y>0 else -1
        tube("Horn",[(.02,y,2.22),(-.11,sign*.56,2.30),(-.19,sign*.62,2.62),(.02,sign*.55,2.72)],.075,horn)
    for i in range(4):sphere("Mane tuft",(-.27,0,2.22-i*.15),(.15,.32,.18),mane)
    sphere("Beard",(.36,0,1.58),(.16,.18,.31),mane)
    torus("Scarf",(.04,0,1.55),.36,.085,green)
    feet=[];arms=[]
    for sign in [-1,1]:
        sphere("Leg",(-.04,sign*.25,.58),(.17,.18,.40),wool)
        feet.append(sphere("Hoof",(.10,sign*.25,.18),(.24,.19,.16),hoof))
        arms.append(sphere("Arm",(.02,sign*.49,1.12),(.17,.14,.43),wool,(0,-.15,0)))
    return feet,arms,body
def enemy(kind):
    metal=mat("Body",(.24,.31,.38),.32);trim=mat("Trim",(.50,.62,.66),.38);gold=mat("Eye",(.98,.49,.08));dark=mat("Dark",(.035,.05,.08));red=mat("Warning",(.68,.14,.10))
    if kind=="dragon":
        purple=mat("Dragon hide",(.34,.14,.49),.42);belly=mat("Belly",(.72,.45,.38));horn=mat("Horn",(.86,.72,.44))
        sphere("Dragon torso",(0,0,1.05),(.70,.48,.82),purple)
        sphere("Belly",(.40,0,1.05),(.36,.33,.53),belly)
        sphere("Dragon head",(.19,0,1.95),(.60,.38,.45),purple)
        sphere("Snout",(.68,0,1.78),(.37,.28,.24),purple)
        for sign in [-1,1]:
            sphere("Eye",(.47,sign*.32,2.03),(.15,.12,.12),gold)
            sphere("Pupil",(.52,sign*.41,2.04),(.05,.03,.08),dark)
            tube("Horn",[(-.07,sign*.27,2.21),(-.25,sign*.40,2.43),(-.45,sign*.38,2.60)],.09,horn)
            mesh=bpy.data.meshes.new("Wing");mesh.from_pydata([(-.12,sign*.25,1.5),(-.90,sign*1.12,2.25),(-1.05,sign*.85,.92),(-.30,sign*.38,1.05)],[],[(0,1,2,3)]);o=bpy.data.objects.new("Wing",mesh);bpy.context.collection.objects.link(o);o.data.materials.append(belly);mod=o.modifiers.new("Thickness","SOLIDIFY");mod.thickness=.04
            sphere("Foot",(.15,sign*.27,.16),(.33,.22,.14),purple)
        tube("Tail",[(-.35,0,.82),(-.73,0,.54),(-1.03,0,.55),(-1.23,0,.78)],.13,purple)
    else:
        sphere("Machine",(-.02,0,1.1),(.65,.55,.79),metal)
        sphere("Face",(.34,0,1.38),(.38,.43,.40),dark)
        for sign in [-1,1]:
            sphere("Eye",(.61,sign*.22,1.48),(.12,.10,.13),gold)
            sphere("Arm",(-.02,sign*.55,1.10),(.22,.19,.40),trim)
            sphere("Foot",(.12,sign*.28,.18),(.33,.20,.14),metal)
        if kind=="shooter":sphere("Barrel",(.60,0,.9),(.49,.23,.23),trim)
        if kind=="shield":sphere("Shield",(.68,-.33,1.1),(.12,.42,.64),red)
        if kind=="hopper":
            tube("Antenna",[(0,0,1.7),(-.2,0,2.1),(-.3,0,2.4)],.05,trim)
            sphere("Antenna tip",(-.3,0,2.4),(.12,.12,.12),gold)
        if kind=="charge":sphere("Ram",(.66,0,1.17),(.34,.43,.39),red)
        if kind=="storm":sphere("Orb",(.02,0,2.05),(.25,.25,.25),gold)
    return [],[],None

from mathutils import Matrix
for name in ["tux","gnu"]:
 for frame in range(16):
    s=scene();s.cycles.samples=10
    feet,arms,body=penguin() if name=="tux" else gnu()
    phase=math.sin(frame*math.pi/4)
    tilt=0.0
    if frame<8:
        for i,o in enumerate(feet):
            d=phase*(1 if i==0 else -1);o.location.x+=d*.37;o.location.z+=max(0,d)*.25
        for i,o in enumerate(arms):o.rotation_euler.y=phase*.7*(1 if i==0 else -1)
        tilt=.13
    elif frame==8:
        for o in feet:o.location.z+=.27
        for o in arms:o.rotation_euler.y=-.75
        tilt=-.10
    elif frame==9:
        for o in arms:o.rotation_euler.y=-1.0
        tilt=.18
    elif frame in [10,11]:
        for i,o in enumerate(arms):o.rotation_euler.y=(-1.2 if (i+frame)%2==0 else .6)
        for o in feet:o.location.z+=.10
        tilt=.55
    elif frame==12:
        for o in arms:o.rotation_euler.y=-2.1
        for o in feet:o.location.z+=.3
    elif frame==13:
        for o in feet:o.location.x+=.15;o.location.z+=.2
        for o in arms:o.rotation_euler.y=-.8
        tilt=.18
    elif frame==14:
        for o in arms:o.rotation_euler.y=.55
        tilt=-.28
    else:
        for o in arms:o.rotation_euler.y=-1.25
        tilt=.08
    bpy.context.view_layer.update()
    pivot=Matrix.Translation((0,0,1.0)) @ Matrix.Rotation(tilt,4,"Y") @ Matrix.Translation((0,0,-1.0))
    for o in list(bpy.context.scene.objects):
        if o.type in ["MESH","CURVE"]:o.matrix_world=pivot @ o.matrix_world
    s.render.filepath=os.path.join(OUT,f"motion_{name}_{frame:02d}.png")
    bpy.ops.render.render(write_still=True)
