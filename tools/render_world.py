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
def landmark(kind,x,y,h,a,b,c,rng):
 if kind=="observatory":
  box((x,y,h*.23),(1.5,1.5,h*.46),b)
  sphere((x,y,h*.51),(.85,.85,h*.26),a)
  o=box((x,y-.27,h*.75),(.37,1.05,.36),c);o.rotation_euler[0]=-.4
 elif kind in ("crystal","mirror","obsidian"):
  for k in range(3):
   o=cone((x+(k-1)*.48,y,h*(.34+k*.08)),.44,h*(.7+k*.12),[a,b,c][k],4 if kind=="mirror" else 6)
   o.rotation_euler[1]=(k-1)*.20
 elif kind=="orbital":
  sphere((x,y,h*.63),(.45,.45,h*.45),a)
  cone((x,y,h*1.05),.46,.72,c,8)
  for d in [-1,1]:box((x+d*.55,y,h*.27),(.42,.38,h*.49),b)
 elif kind=="port":
  box((x,y,h*.48),(.25,.35,h*.96),a)
  box((x+.48,y,h*.89),(1.45,.36,.26),c)
  box((x+1,y,h*.56),(.05,.07,h*.53),b)
  box((x+.99,y,h*.28),(.38,.46,.31),a)
 elif kind=="desert":
  for d in [-1,1]:box((x+d*.45,y,h*.40),(.48,.65,h*.8),a)
  box((x,y,h*.78),(1.43,.73,.28),b)
  for d in [-1,1]:cone((x+d*.45,y,h*.97),.4,.55,c,4)
 elif kind=="coral":
  for k in range(5):
   dx=(k-2)*.27;z=h*(.2+.11*(k%3))
   o=sphere((x+dx,y,z),(.22,.23,h*.36),[a,b,c][k%3]);o.rotation_euler[1]=dx*.7
 elif kind=="islands":
  cone((x,y,h*.35),.41,h*.70,a,8)
  sphere((x,y-.35,h*.73),(.22,.22,.22),c)
  for k in range(4):
   angle=k*math.pi/2+.25
   o=box((x+math.sin(angle)*.55,y-.38,h*.73+math.cos(angle)*.55),(.19,.12,.85),b);o.rotation_euler[1]=angle
 elif kind=="nexus":
  for d in [-1,1]:
   box((x+d*.50,y,h*.43),(.38,.65,h*.86),a)
   cone((x+d*.5,y,h*.96),.35,.40,c,6)
  box((x,y,h*.86),(1.4,.7,.28),b)
  sphere((x,y-.28,h*.60),(.29,.16,.35),c)
 else:building(x,y,h,a,b,c,kind)
def prop(idx,a,b,c,rng):
 kind=REGIONS[idx][0]
 if kind in ("observatory","crystal","orbital","mirror","port","desert","coral","islands","obsidian","nexus"):
  landmark(kind,0,0,2.3,a,b,c,rng)
 elif kind in ("snow","mountain","forest","garden","ice"):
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
 rng=random.Random(120+i*19)
 s=setup(512,256,13,(0,0,2.3),(1,-16,5.4));a=mat("Top",top,.23);b=mat("Rock",base,.3);c=mat("Light",accent)
 for j in range(9):
  x=-6+j*1.5;y=rng.uniform(.5,2.4);h=rng.uniform(2.3,5.5)
  if kind in ("snow","mountain","ice","forest","garden"):
   if kind in ("forest","garden"):tree(x,y,h,a,b,c,kind)
   else:
    rock((x,y,h*.30),(1.55,1.15,h*.85),b,rng)
    rock((x,y-.05,h*.81),(.85,.72,h*.31),a,rng)
  elif kind=="market":
   building(x,y,h*.72,a,b,c,kind)
   if j%2==0:cone((x,y,h*.72+.38),.65,.8,c,8)
  elif kind=="forge":
   building(x,y,h*.8,a,b,c,kind);box((x+.2,y,h*.9+1),(.36,.42,1.8),b)
  elif kind=="station":
   building(x,y,h*.67,a,b,c,kind);box((x,y-.6,1.6),(1.04,.16,.12),c)
  else:landmark(kind,x,y,h,a,b,c,rng)
  rock((x,-.8,.28),(.70,.53,.46),a,rng)
 render(s,"world_"+str(i))
 # Front-lit tile, transparent outside. Repeating surface with rock strata.
 s=setup(128,96,2.75,(0,0,.62),(0,-9,4));a=mat("Top",top,.38);b=mat("Rock",base,.45);c=mat("Accent",accent,.15)
 box((0,0,.42),(2.8,1.18,.84),b,.045);box((0,0,.88),(2.8,1.18,.20),a,.06)
 for j in range(14):
  x=-1.25+(j%7)*.40;z=.15+(j//7)*.33
  rock((x,-.60,z),(.19,.075,.14),a if j%5==0 else b,rng)
 for j in range(6):rock((-1.15+j*.45,-.41,1.02),(.15,.14,.05),c,rng)
 render(s,"tile_"+str(i))
 s=setup(160,160,3.3,(0,0,1.15),(2,-8,3.4));a=mat("Body",top,.16);b=mat("Base",base,.3);c=mat("Accent",accent)
 prop(i,a,b,c,rng);render(s,"prop_"+str(i))
