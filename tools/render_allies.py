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
def model(name):
    black=mat("Dark",(.045,.048,.062));ivory=mat("Ivory",(.95,.93,.82));pupil=mat("Pupil",(.015,.018,.027));gold=mat("Gold",(.98,.63,.17));red=mat("Red",(.68,.07,.06));rust=mat("Rust",(.87,.28,.075));blue=mat("Blue",(.17,.63,.75));green=mat("Green",(.24,.63,.23));cream=mat("Cream",(.9,.79,.53));purple=mat("Lilac",(.45,.36,.7))
    feet=[];arms=[]
    def eye(x,y,z):
        sphere("White eye",(x,y,z),(.16,.13,.18),ivory)
        sphere("Pupil",(x+.10,y,z),(.065,.08,.10),pupil)
    if name=="chispa":
        # Firecrest bird with a swept triple plume and charcoal wing tips.
        sphere("Chest",(0,0,1.07),(.63,.5,.71),rust)
        sphere("Bib",(.36,0,1.02),(.35,.37,.49),gold)
        sphere("Head",(.09,0,1.93),(.57,.49,.52),rust)
        for j in range(3):
            sphere("Plume",(-.39+j*.2,0,2.27+.1*j),(.13,.14,.4),red if j!=1 else gold,(0,-.94,0))
        sphere("Bill",(.69,0,1.8),(.33,.24,.15),gold)
        for d in [-1,1]:
            eye(.48,d*.26,2.04)
            sphere("Tail feather",(-.69,d*.13,1.05),(.49,.12,.15),red,(0,.55,0))
            feet.append(sphere("Foot",(.18,d*.22,.16),(.31,.19,.15),black))
            arms.append(sphere("Wing",(-.07,d*.47,1.12),(.27,.14,.48),black))
    elif name in ("erizo","brisa","nube","hoja","basalto"):
        # Original silhouettes. Each mesh is built here without external textures.
        coat={"erizo":rust,"brisa":green,"nube":ivory,"hoja":green,"basalto":purple}[name]
        sphere("Torso",(0,0,1.04),(.54,.45,.68),coat)
        sphere("Bib",(.32,0,1.02),(.29,.33,.46),blue if name=="nube" else cream)
        sphere("Head",(.1,0,1.88),(.59,.51,.53),coat)
        for d in (-1,1):
            eye(.52,d*.26,1.99)
            feet.append(sphere("Paw",(.18,d*.24,.18),(.29,.21,.16),black))
            arms.append(sphere("Forelimb",(.02,d*.48,1.04),(.18,.14,.41),coat))
        if name=="erizo":
            sphere("Mask",(.52,0,1.69),(.35,.32,.2),cream)
            sphere("Nose",(.86,0,1.73),(.12,)*3,black)
            for j in range(7):
                a=j*.41
                for d in (-1,1):
                    sphere("Quill",(-.57*math.sin(a),d*.25,1.48+.85*math.cos(a)),(.17,.18,.45),gold if j%2 else rust,(0,-a,0))
        elif name=="brisa":
            for d in (-1,1):
                for z,tilt in [(1.65,-.7),(.94,-2.15)]:
                    sphere("Moth wing",(-.54,d*.56,z),(.37,.16,.68),blue,(0,tilt,0))
                    sphere("Wing spot",(-.67,d*.7,z),(.17,.05,.17),gold)
                tube("Feeler",[(0,d*.21,2.24),(.07,d*.4,2.63),(.27,d*.46,2.69)],.045,black)
                sphere("Tip",(.27,d*.46,2.69),(.1,)*3,gold)
            torus("Ruff",(0,0,1.48),.41,.12,cream)
        elif name=="nube":
            for d in (-1,1):
                sphere("Muzzle",(.62,d*.12,1.72),(.23,.17,.15),cream)
                for j in range(2):
                    tube("Whisker",[(.72,d*.21,1.72),(.77,d*.62,1.64+j*.14)],.018,black)
                sphere("Flipper",(-.65,d*.16,.55),(.43,.15,.13),blue,(0,.55,0))
            sphere("Nose",(.81,0,1.8),(.11,.14,.08),black)
            torus("Blue collar",(0,0,1.47),.39,.09,blue)
        elif name=="hoja":
            for d in (-1,1):
                sphere("Leaf",(-.38,d*.36,1.5),(.32,.16,1.07),green,(0,-.56,0))
                tube("Vein",[(-.92,d*.51,2.35),(-.45,d*.52,1.56),(-.12,d*.48,.81)],.035,gold)
                sphere("Cheek",(.43,d*.38,1.73),(.13,.1,.09),rust)
            sphere("Bud",(.05,0,2.49),(.2,.17,.27),gold)
        else:
            sphere("Jaw",(.59,0,1.69),(.39,.31,.2),black)
            for d in (-1,1):
                for j in range(3):
                    sphere("Stone wing",(-.57,d*(.45+.14*j),1.25+.24*j),(.59,.1,.15),black,(0,.4,0))
                sphere("Ember",(.81,d*.15,1.85),(.07,)*3,gold)
            for j in range(4):
                sphere("Crest",(.11-j*.21,0,2.36-j*.09),(.14,.13,.29),rust,(0,-.48,0))
            tube("Tail",[(-.28,0,.88),(-.8,0,.54),(-1.12,0,.8)],.14,purple)
    elif name=="ferris":
        sphere("Crab carapace",(0,0,1.05),(.79,.60,.57),rust);sphere("Belly",(.25,0,.89),(.57,.44,.22),cream)
        for d in [-1,1]:
            tube("Eye stem",[(.3,d*.25,1.4),(.38,d*.3,1.8)],.075,rust);eye(.43,d*.3,1.82)
            for i in range(3):
                tube("Leg",[(-.32+i*.32,d*.42,.91),(-.32+i*.32,d*.73,.56),(.05+i*.18,d*.77,.24)],.115,rust)
            feet.append(sphere("Front foot",(.38,d*.53,.23),(.24,.19,.13),rust))
            arms.append(sphere("Claw",(.55,d*.82,1.13),(.40,.28,.33),rust))
            sphere("Claw tip",(.88,d*.83,1.25),(.26,.13,.13),cream)
    elif name=="gopher":
        sphere("Body",(0,0,1.08),(.58,.5,.88),blue);sphere("Head",(.08,0,1.93),(.58,.50,.54),blue)
        for d in [-1,1]:
            sphere("Ear",(-.05,d*.40,2.34),(.18,.17,.19),blue);eye(.45,d*.27,2.05)
            feet.append(sphere("Foot",(.23,d*.25,.19),(.29,.20,.14),cream))
            arms.append(sphere("Arm",(-.03,d*.51,1.03),(.15,.12,.39),blue))
        sphere("Muzzle",(.61,0,1.78),(.28,.22,.21),cream);sphere("Nose",(.78,0,1.86),(.13,.17,.1),black)
        for d in [-1,1]:sphere("Tooth",(.79,d*.08,1.66),(.10,.07,.12),ivory)
    elif name=="mora":
        # Mountain weevil with a brass climbing hook on a spool.
        sphere("Shell",(-.24,0,1.03),(.66,.59,.78),purple)
        sphere("Vest",(.21,0,1.06),(.41,.47,.66),black)
        sphere("Head",(.09,0,1.94),(.6,.53,.51),purple)
        sphere("Snout",(.66,0,1.78),(.35,.16,.15),purple,(0,.35,0))
        torus("Reel",(-.71,0,1.32),.34,.095,gold,(math.pi/2,0,0))
        tube("Hook",[(-.78,0,1.6),(-1.08,0,1.95),(-1.05,0,2.22),(-.79,0,2.24),(-.73,0,2.08)],.075,gold)
        for d in [-1,1]:
            eye(.49,d*.29,2.04)
            tube("Antenna",[(0,d*.25,2.25),(.09,d*.48,2.66)],.04,black)
            sphere("Tip",(.09,d*.48,2.66),(.115,)*3,gold)
            feet.append(sphere("Boot",(.18,d*.27,.18),(.32,.22,.17),gold))
            arms.append(sphere("Arm",(.15,d*.49,1.03),(.18,.15,.41),purple))
    else:
        raise ValueError(name)
    return feet,arms
if __name__ == "__main__":
    for name in ["chispa","erizo","ferris","gopher","brisa","mora"]:
        for frame in range(8):
            s=scene();s.cycles.samples=10
            feet,arms=model(name)
            phase=math.sin((frame-1)*math.pi/2) if 1<=frame<=4 else 0
            for i,o in enumerate(feet):
                d=phase*(1 if i==0 else -1);o.location.x+=d*.25;o.location.z+=max(0,d)*.16
                if frame==6:o.location.z+=.25
            for i,o in enumerate(arms):
                o.rotation_euler.y=phase*.5*(1 if i==0 else -1)
                if frame==5:o.rotation_euler.y=-1.35
                elif frame==6:o.rotation_euler.y=-.9
                elif frame==7:o.rotation_euler.y=.55
            bpy.context.view_layer.update()
            tilt=.12 if frame in [1,2,3,4,5] else (-.2 if frame==7 else 0)
            pivot=Matrix.Translation((0,0,1.0)) @ Matrix.Rotation(tilt,4,"Y") @ Matrix.Translation((0,0,-1.0))
            for o in list(s.objects):
                if o.type in ["MESH","CURVE"]:o.matrix_world=pivot @ o.matrix_world
            s.render.filepath=os.path.join(OUT,f"ally_{name}_{frame:02d}.png")
            bpy.ops.render.render(write_still=True)
