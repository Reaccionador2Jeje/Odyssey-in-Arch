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

# Each design is an original fantasy machine, with project-specific palette and chassis.
import re
cast=open(os.path.join(ROOT,"scripts","cast.gd")).read().split("const ALLIES")[0]
specs=re.findall(r'\["([^"]+)","([^"]+)","([^"]+)","([0-9a-f]+)","([^"]+)"\]',cast)
for i,(name,epithet,kind,hexcolor,pattern) in enumerate(specs):
 if (os.environ.get("ODYSSEY_EXPANSION") and i<24) or (not os.environ.get("ODYSSEY_EXPANSION") and i>=24):continue
 rgb=tuple(int(hexcolor[j:j+2],16)/255 for j in (0,2,4))
 s=setup(192,192,5.6,(0,0,2.25),(3,-12,5.1));s.cycles.samples=8
 a=mat("Enamel",rgb,.13);b=mat("Steel",tuple(v*.28+.035 for v in rgb),.17);c=mat("Core",tuple(min(1,v*.55+.5) for v in rgb))
 eye=mat("Optics",(.98,.65,.16));black=mat("Joints",(.06,.07,.09))
 if kind=="dragon":
  sphere((0,0,1.8),(.82,.62,1.05),a);sphere((0,-.05,3.15),(.74,.67,.60),a)
  box((0,-.64,3.02),(.9,.75,.42),b)
  for d in [-1,1]:
   cone((d*.48,.1,3.9),.23,.85,c);sphere((d*.35,-.54,3.3),(.16,.11,.14),eye)
   o=box((d*1.05,.25,2.5),(1.85,.18,.92),a);o.rotation_euler[1]=d*.55
   sphere((d*.54,-.03,.55),(.37,.46,.53),b)
  cone((0,.9,1.45),.42,1.7,b)
 elif kind=="hydra":
  sphere((0,0,1.65),(.85,.70,1.0),b)
  for n in [-1,0,1]:
   o=box((n*.68,0,2.4),(.30,.4,1.4),a);o.rotation_euler[1]=n*.38
   sphere((n*1.0,-.12,3.2+(.22 if n==0 else 0)),(.62,.53,.55),a)
   box((n*1.0,-.59,3.2+(.22 if n==0 else 0)),(.53,.12,.18),eye)
   cone((n*1.0,.02,3.93),.18,.48,c)
 elif kind=="orb":
  sphere((0,0,2.15),(1.35,.83,1.27),a)
  sphere((0,-.72,2.22),(.80,.22,.67),b)
  sphere((0,-.93,2.22),(.34,.14,.34),eye)
  for d in [-1,1]:
   box((d*1.36,0,1.8),(.56,.72,.97),b);sphere((d*1.45,-.1,1.28),(.34,.32,.35),c)
   cone((d*.85,0,3.49),.25,.58,c)
 elif kind=="prism":
  rock((0,0,2.16),(1.15,.78,1.35),a,random.Random(i))
  sphere((0,-.72,2.16),(.55,.24,.52),eye)
  for d in [-1,1]:
   rock((d*1.38,.03,2.48),(.58,.5,.90),b,random.Random(i+d))
   cone((d*1.32,0,3.52),.33,.7,c,4)
 elif kind=="vault":
  box((0,0,2.03),(2.24,1.32,2.42),b,.12)
  box((0,-.76,2.05),(1.86,.22,1.95),a,.1)
  sphere((0,-.93,2.05),(.57,.20,.57),c)
  for d in [-1,1]:
   box((d*1.39,0,1.7),(.58,.77,1.64),a,.08);box((d*.76,-.91,3.0),(.3,.1,.16),eye)
 else:
  box((0,0,2.15),(1.65,1.05,2.65),a,.10)
  box((0,-.60,2.72),(1.34,.16,.64),b,.08)
  for d in [-1,1]:
   box((d*.39,-.71,2.75),(.37,.09,.22),eye)
   box((d*1.21,0,2.14),(.64,.74,1.75),b,.12)
   cone((d*.67,0,3.73),.26,.65,c)
  for j in range(3):box((0,-.59,1.45+j*.26),(1.1,.12,.12),c)
 if i>=24:
  # Add distinct silhouette modules to each original machine.
  module=(i-24)%6
  if module==0:
   for d in [-1,1]:
    o=box((d*1.31,.11,2.7),(.26,.7,1.65),c);o.rotation_euler[1]=d*.55
    sphere((d*1.65,-.02,3.23),(.23,.23,.23),eye)
  elif module==1:
   for d in [-1,1]:
    o=box((d*.94,.10,2.25),(.25,1.15,.75),c,.07);o.rotation_euler[2]=d*.45
    cone((d*.98,.10,3.68),.16,1.1,a,5)
  elif module==2:
   for d in [-1,1]:sphere((d*1.52,0,2.05),(.43,.46,.73),b)
   box((0,-.94,1.7),(.95,.16,.55),c,.05)
  elif module==3:
   for d in [-1,1]:
    o=cone((d*1.49,0,2.80),.38,1.25,c,6);o.rotation_euler[1]=d*.45
  elif module==4:
   for d in [-1,1]:box((d*.88,-.72,1.75),(.45,.20,1.04),c,.06)
   cone((0,.01,4.0),.29,.64,b,6)
  else:
   box((0,.52,2.22),(2.20,.30,.44),c,.06)
   for d in [-1,1]:sphere((d*1.24,.25,2.22),(.29,.29,.33),eye)
 if kind!="dragon":
  for d in [-1,1]:
   box((d*.53,0,.66),(.58,.75,.68),b,.08);box((d*.53,-.15,.23),(.84,1.0,.35),a,.08)
  for j in range(1+i%4):box((-.48+j*.32,-.82,1.15),(.14,.1,.16),c)
 render(s,"boss_%02d"%i)
