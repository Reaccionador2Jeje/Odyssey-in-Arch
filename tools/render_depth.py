"""Original modular 3D art rendered offline for Odyssey 0.3.0."""
import bpy, math, os, random
from mathutils import Vector
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT=os.path.join(ROOT,"assets","sprites","frames");os.makedirs(OUT,exist_ok=True)
REGIONS=[
("snow",(.65,.81,.90),(.28,.49,.60),(.93,.97,1.0)),
("mountain",(.35,.52,.75),(.19,.30,.48),(.74,.87,.97)),
("library",(.62,.29,.29),(.25,.14,.20),(.91,.63,.38)),
("market",(.75,.45,.22),(.43,.20,.14),(.96,.71,.38)),
("forest",(.24,.53,.34),(.12,.27,.18),(.61,.82,.44)),
("lab",(.32,.51,.67),(.16,.25,.37),(.46,.85,.91)),
("garden",(.32,.66,.36),(.20,.39,.23),(.79,.88,.45)),
("forge",(.51,.36,.64),(.24,.22,.29),(.93,.43,.29)),
("ice",(.67,.82,.93),(.34,.45,.60),(.83,.97,1.0)),
("station",(.31,.47,.47),(.14,.25,.26),(.79,.73,.46)),
("archive",(.35,.53,.80),(.18,.28,.45),(.66,.83,1.0)),
("fortress",(.37,.24,.50),(.17,.12,.27),(.83,.50,.91))]
if os.environ.get("ODYSSEY_EXPANSION"):
 import json
 def rgb(h):return tuple(int(h[i:i+2],16)/255 for i in (0,2,4))
 for line in open(os.path.join(ROOT,"scripts","regions.gd")):
  if '"biome":' in line:
   d=json.loads(line.strip().rstrip(","))
   REGIONS.append((d["biome"],rgb(d["ground"]),rgb(d["sky"]),rgb(d["accent"])))
def aim(o,at):o.rotation_euler=(Vector(at)-o.location).to_track_quat("-Z","Y").to_euler()
def mat(name,c,noise=0.0):
 m=bpy.data.materials.new(name);m.use_nodes=True;m.diffuse_color=(*c,1);nt=m.node_tree;bs=nt.nodes.get("Principled BSDF")
 bs.inputs["Base Color"].default_value=(*c,1);bs.inputs["Roughness"].default_value=.85
 if noise:
  t=nt.nodes.new("ShaderNodeTexNoise");t.inputs["Scale"].default_value=25;t.inputs["Detail"].default_value=2
  ramp=nt.nodes.new("ShaderNodeValToRGB")
  ramp.color_ramp.elements[0].position=.15;ramp.color_ramp.elements[0].color=(*(v*.54 for v in c),1)
  ramp.color_ramp.elements[1].position=.85;ramp.color_ramp.elements[1].color=(*(min(1,v*1.15) for v in c),1)
  nt.links.new(t.outputs["Fac"],ramp.inputs["Fac"]);nt.links.new(ramp.outputs[0],bs.inputs["Base Color"])
  bump=nt.nodes.new("ShaderNodeBump");bump.inputs["Strength"].default_value=noise;bump.inputs["Distance"].default_value=.09;nt.links.new(t.outputs["Fac"],bump.inputs["Height"]);nt.links.new(bump.outputs["Normal"],bs.inputs["Normal"])
 return m
def obj(o,m):o.data.materials.append(m);return o
def box(loc,size,m,bevel=.035):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc);o=bpy.context.object;o.dimensions=size;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 if bevel:
  b=o.modifiers.new("Bevel","BEVEL");b.width=bevel;b.segments=2
 return obj(o,m)
def rock(loc,scale,m,rng):
 bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,location=loc);o=bpy.context.object;o.scale=scale;o.rotation_euler=(rng.random(),rng.random(),rng.random());return obj(o,m)
def cone(loc,r,h,m,n=8):
 bpy.ops.mesh.primitive_cone_add(vertices=n,radius1=r,radius2=.03,depth=h,location=loc);return obj(bpy.context.object,m)
def sphere(loc,scale,m):
 bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,location=loc);o=bpy.context.object;o.scale=scale
 for p in o.data.polygons:p.use_smooth=True
 return obj(o,m)
def light(loc,energy,c,size):
 bpy.ops.object.light_add(type="AREA",location=loc);o=bpy.context.object;o.data.energy=energy;o.data.color=c;o.data.size=size;aim(o,(0,0,1.9))
def setup(w,h,scale,target,camera):
 bpy.ops.wm.read_factory_settings(use_empty=True);s=bpy.context.scene;s.render.engine="CYCLES";s.cycles.samples=24;s.cycles.use_denoising=False;s.render.film_transparent=True
 s.render.resolution_x=w;s.render.resolution_y=h;s.render.resolution_percentage=100;s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGBA"
 s.world=bpy.data.worlds.new("Sky");s.world.use_nodes=True;s.world.node_tree.nodes["Background"].inputs[0].default_value=(.40,.52,.72,1);s.world.node_tree.nodes["Background"].inputs[1].default_value=.55
 try:s.view_settings.view_transform="Standard"
 except:pass
 bpy.ops.object.camera_add(location=camera);o=bpy.context.object;o.data.type="ORTHO";o.data.ortho_scale=scale;aim(o,target);s.camera=o
 light((-5,-5,8),1650,(1,.84,.67),5);light((4,-1,5),850,(.6,.78,1),4)
 return s
def render(s,name):s.render.filepath=os.path.join(OUT,name+".png");bpy.ops.render.render(write_still=True)
def tree(x,y,h,a,b,c,kind):
 box((x,y,h*.35),(.20,.20,h*.70),c)
 if kind in ("snow","mountain","ice"):
  for k in range(3):
   cone((x,y,h*(.51+k*.19)),h*(.25-k*.045),h*.45,a if k%2 else b,12)
 else:
  for dx,dz in [(-.38,.72),(.37,.77),(0,1.0)]:
   sphere((x+dx*h*.35,y,h*dz),(.46*h,.32*h,.32*h),a if dx<0 else b)
def building(x,y,h,a,b,c,kind):
 box((x,y,h/2),(1.16,1.4,h),a)
 box((x,y,h+.02),(1.28,1.55,.22),b)
 if kind in ("library","fortress","archive"):
  for dx in [-.44,0,.44]:box((x+dx,y,h+.26),(.25,.75,.52),b)
 else:cone((x,y,h+.38),.68,.85,b,4)
 for z in range(1,int(h*2)):
  for dx in [-.31,.31]:box((x+dx,y-.711,z*.5),(.18,.045,.23),c,.015)
def prop(idx,a,b,c,rng):
 kind=REGIONS[idx][0]
 if kind in ("snow","mountain","forest","garden","ice"):
  tree(0,0,2.6,a,b,c,kind)
  for x in [-.7,.55]:rock((x,-.18,.24),(.42,.4,.28),b,rng)
 elif kind in ("library","archive"):
  box((0,0,1.3),(1.6,.62,2.6),b)
  for z in [.4,1.1,1.8]:
   box((0,-.18,z),(1.48,.6,.12),a)
   for j in range(5):box((-.57+j*.27,-.23,z+.29),(.17,.32,.43),[a,c,b][j%3],.02)
 elif kind=="market":
  for x in [-.76,.76]:box((x,0,.98),(.1,.1,1.96),b)
  for j in range(6):box((-.72+j*.28,0,1.95),(.28,1.4,.17),a if j%2 else c)
  box((0,0,.56),(1.5,.65,.2),b)
 elif kind=="lab" or kind=="station":
  box((0,0,.7),(1.2,.78,1.4),b)
  box((0,-.4,.85),(.75,.14,.52),a)
  for x in [-.28,0,.28]:sphere((x,-.56,.9),(.08,.05,.08),c)
  box((0,0,1.7),(.1,.1,.8),a);sphere((0,0,2.2),(.21,.21,.21),c)
 elif kind=="forge":
  box((0,0,.74),(1.6,1.0,1.48),b)
  box((0,-.51,.55),(.72,.05,.58),c)
  box((.45,.1,1.83),(.4,.4,.9),a)
 else:
  for x in [-.7,.7]:box((x,0,.95),(.44,.6,1.9),a);cone((x,0,2.1),.34,.65,c)
  box((0,0,1.95),(1.65,.66,.25),b)

for i,(kind,top,base,accent) in enumerate(REGIONS):
 if os.environ.get("ODYSSEY_EXPANSION") and i<12:continue
 rng=random.Random(524+i*31)
 s=setup(384,192,9.1,(0,0,1.85),(0,-13,4.4));s.cycles.samples=16
 a=mat("Surface",top,.38);b=mat("Shadow",tuple(v*.50 for v in base),.38);c=mat("Highlight",accent,.18)
 for j in range(12):
  x=-4.1+j*.72;h=rng.uniform(.25,1.1)
  rock((x,.3,h*.35),(.64,.75,h),b,rng)
  rock((x,-.24,h*.25),(.42,.4,h*.55),a,rng)
 if kind in ["forest","garden","snow","mountain","ice"]:
  for x in [-3.5,-2.2,2.4,3.6]:
   h=rng.uniform(2,4.2)
   tree(x,.65,h,a,b,c,"forest" if kind in ["forest","garden"] else "mountain")
   for j in range(4):
    rock((x+rng.uniform(-.55,.55),-.36,.47),(.36,.31,.29),a,rng)
 else:
  for x in [-3.4,-2.3,2.6,3.7]:
   h=rng.uniform(1.8,4.0);building(x,.7,h,a,b,c,kind)
   box((x,-.12,.7),(.22,.24,1.4),b)
 for x in [-.8,0,.8]:
  rock((x,-.7,.23),(.65,.53,.37),b,rng)
  for k in range(4):
   o=cone((x+rng.uniform(-.45,.45),-.65,.48),.075,.45+rng.random()*.4,c,6);o.rotation_euler[1]=rng.uniform(-.65,.65)
 render(s,"depth_%02d"%i)
