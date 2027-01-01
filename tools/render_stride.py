"""Run blender -b -t 6 -P tools/render_stride.py. Reuse the original project rigs."""
from pathlib import Path
import subprocess
import sys, os
sys.path.insert(0,str(Path(__file__).resolve().parent))
from render_allies import bpy, math, ROOT, OUT, model, scene, penguin, gnu
from render_secrets import secret
from mathutils import Matrix
names = "tux gnu chispa erizo ferris gopher brisa mora nube archie hoja basalto nix vivi luma pipo".split()
files = []
for hero, name in enumerate(names):
    s = scene()
    s.cycles.samples = 8
    s.render.resolution_x = s.render.resolution_y = 80
    if hero < 2:
        feet, arms, _ = penguin() if hero == 0 else gnu()
    else:
        feet, arms = model(name) if hero < 8 else secret(name)
    bpy.context.view_layer.update()
    rest = [(obj, obj.matrix_world.copy()) for obj in s.objects if obj.type in ("MESH","CURVE")]
    for frame in range(12):
        phase = math.tau * frame / 12
        lift = 0.09 * math.sin(phase)**2
        pivot = Matrix.Translation((0,0,1+lift)) @ Matrix.Rotation(0.11+0.035*math.sin(2*phase),4,"Y") @ Matrix.Translation((0,0,-1))
        for obj, base in rest:
            obj.matrix_world = pivot @ base
        for i, foot in enumerate(feet):
            angle = phase + (i % 2)*math.pi
            foot.location.x += 0.32*math.cos(angle)
            foot.location.z += 0.26*max(0,math.sin(angle))-lift
            foot.rotation_euler.y += 0.23*math.sin(angle)
        for i, arm in enumerate(arms):
            arm.rotation_euler.y += 0.67*math.cos(phase+(i%2)*math.pi)
        out=os.path.join(OUT,f"stride_{hero:02d}_{frame:02d}.png")
        s.render.filepath=out
        bpy.ops.render.render(write_still=True)
        files.append(out)
subprocess.run(["montage",*files,"-tile","12x16","-geometry","+0+0","-background","none","-quality","87",os.path.join(ROOT,"assets/sprites/stride.webp")],check=True)
