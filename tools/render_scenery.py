"""Generate unique transparent scenic 3D backdrops for the original world."""
import bpy, math, os, random
from mathutils import Vector
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT=os.path.join(ROOT,"assets","sprites","frames")
os.makedirs(OUT,exist_ok=True)
rng=random.Random(451)
def material(name,col):
    m=bpy.data.materials.new(name);m.use_nodes=True;m.diffuse_color=(*col,1)
    bs=m.node_tree.nodes.get("Principled BSDF");bs.inputs["Base Color"].default_value=(*col,1);bs.inputs["Roughness"].default_value=.85
    return m
def ico(x,y,z,scale,mat):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,location=(x,y,z))
    o=bpy.context.object;o.scale=scale;o.rotation_euler=(rng.random(),rng.random(),rng.random());o.data.materials.append(mat);return o
def cone(x,y,z,r,depth,mat,vertices=10):
    bpy.ops.mesh.primitive_cone_add(vertices=vertices,radius1=r,radius2=.06,depth=depth,location=(x,y,z));o=bpy.context.object;o.data.materials.append(mat);return o
def cube(x,y,z,scale,mat):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(x,y,z));o=bpy.context.object;o.scale=scale;o.data.materials.append(mat);return o
def aim(o,at):o.rotation_euler=(Vector(at)-o.location).to_track_quat("-Z","Y").to_euler()
def light(loc,energy,color):
    bpy.ops.object.light_add(type="AREA",location=loc);o=bpy.context.object;o.data.energy=energy;o.data.color=color;o.data.size=6;aim(o,(0,0,2))
for biome,colors in {
    "ice":((.42,.62,.74),(.84,.91,.95),(.36,.47,.61)),
    "forest":((.10,.29,.19),(.26,.49,.29),(.24,.16,.09)),
    "desert":((.54,.25,.11),(.78,.47,.21),(.36,.22,.17)),
    "city":((.19,.28,.42),(.39,.48,.60),(.64,.65,.44)),
    "mountain":((.22,.31,.49),(.45,.53,.70),(.67,.73,.83))
}.items():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s=bpy.context.scene;s.render.engine="CYCLES";s.cycles.samples=24;s.cycles.use_denoising=False;s.render.film_transparent=True
    s.render.resolution_x=384;s.render.resolution_y=216;s.render.resolution_percentage=100;s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGBA"
    s.world=bpy.data.worlds.new("Ambient");s.world.use_nodes=True;s.world.node_tree.nodes["Background"].inputs[0].default_value=(.43,.52,.75,1);s.world.node_tree.nodes["Background"].inputs[1].default_value=.5
    try:s.view_settings.view_transform="Standard"
    except:pass
    bpy.ops.object.camera_add(location=(1,-14,5));o=bpy.context.object;o.data.type="ORTHO";o.data.ortho_scale=12;aim(o,(0,0,2.4));s.camera=o
    light((-5,-6,9),1700,(1,.82,.62));light((5,0,7),1000,(.52,.71,1))
    a,b,c=[material(k,v) for k,v in zip(("base","highlights","detail"),colors)]
    if biome=="forest":
        for i in range(16):
            x=-5.5+i*.73;y=rng.uniform(-.7,2.1);h=rng.uniform(2.5,5.2)
            cube(x,y,h*.33,(.24,.22,h*.66),c)
            for j in range(3):cone(x,y,h*(.55+j*.17),h*(.24-j*.035),h*.4,a if i%2 else b,12)
        for i in range(8):ico(-5+i*1.4,-1,.28,(.65,.55,.45),a)
    elif biome=="city":
        for i in range(9):
            x=-5+i*1.3;h=rng.uniform(2,5.6);y=rng.uniform(-.25,1.8)
            cube(x,y,h/2,(1.1,1.2,h),a)
            cube(x,y,h+.12,(1.15,1.25,.18),b)
            for z in range(1,int(h*2)):
                for dx in [-.31,.31]:
                    cube(x+dx,y-.61,z*.49,(.17,.035,.22),c)
            if i%3==0:cone(x,y,h+.35,.31,.55,b)
    else:
        for i in range(10):
            x=-5.8+i*1.28;y=rng.uniform(-.3,2.0);h=rng.uniform(2.0,4.8)
            if biome=="desert":
                ico(x,y,h*.36,(rng.uniform(.9,1.5),1,h*.85),a)
                ico(x-.04,y-.12,h*.80,(.8,.7,h*.4),b)
            else:
                cone(x,y,h*.48,rng.uniform(1.15,1.7),h,a,7)
                cone(x,y,h*.80,.65,h*.39,b,7)
            ico(x,-.9,.35,(.8,.55,.5),c)
    s.render.filepath=os.path.join(OUT,"scenery_"+biome+".png")
    bpy.ops.render.render(write_still=True)
