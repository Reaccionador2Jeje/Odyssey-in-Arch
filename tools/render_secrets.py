"""Offline original playable secret mascots, 8 poses per hero."""
from pathlib import Path
import os
exec(Path(__file__).with_name("render_allies.py").read_text().split('for name in ["chispa"')[0])
def recolor(name, color):
    m=bpy.data.materials.get(name)
    if m:
        m.diffuse_color=(*color,1)
        m.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value=(*color,1)
def secret(name):
    if name=="penny":
        ft,ar,_=penguin();recolor("Woven scarf",(.20,.61,.85));recolor("Blue-black feathers",(.10,.15,.25));return ft,ar
    if name in ("geeko","kali"):
        ft,ar=model("konqi")
        recolor("Green",(.52,.21,.70) if name=="kali" else (.30,.70,.22))
        recolor("Cream",(.95,.59,.29) if name=="kali" else (.86,.88,.35))
        if name=="geeko":
            # Curled tail and bulging eyes distinguish the chameleon.
            green=bpy.data.materials.get("Green")
            torus("Curled tail",(-.92,0,.86),.26,.095,green,(math.pi/2,0,0))
            for d in [-1,1]:sphere("Eye crest",(.19,d*.35,2.15),(.23,.18,.24),green)
        return ft,ar
    bodycolor={"luma":(.09,.47,.51),"pipo":(.59,.25,.09),"archie":(.77,.29,.095),"nix":(.36,.47,.73),"vivi":(.49,.34,.66)}[name]
    fur=mat("Fur",bodycolor);cream=mat("Chest",(.93,.83,.65));dark=mat("Nose",(.025,.024,.04));eye=mat("Eyes",(.98,.91,.72));scarf=mat("Scarf",(.15,.65,.55))
    sphere("Body",(0,0,1.0),(.52,.40,.67),fur);sphere("Chest",(.28,0,.98),(.32,.29,.5),cream)
    sphere("Head",(.04,0,1.88),(.58,.48,.51),fur)
    feet=[];arms=[]
    for d in [-1,1]:
        sphere("Eye",(.45,d*.27,2.0),(.18,.15,.20),eye);sphere("Pupil",(.55,d*.30,2.0),(.07,.075,.12),dark)
        if name=="luma":
            for j in range(3):
                sphere("Coral gills",(-.16,d*(.51+.05*j),1.78+j*.26),(.13,.32,.105),scarf,(d*(j-1)*.58,0,0))
        elif name=="pipo":
            sphere("Round ear",(-.15,d*.38,2.27),(.21,.14,.22),fur)
            sphere("Ear center",(-.05,d*.42,2.29),(.13,.10,.13),cream)
        elif name=="vivi":
            sphere("Long ear",(-.04,d*.30,2.60),(.15,.14,.49),fur,(d*.15,-.14,0))
            sphere("Inner ear",(.05,d*.31,2.60),(.07,.10,.34),cream)
        elif name=="archie":
            tube("Pointed ear",[(-.05,d*.27,2.16),(-.08,d*.36,2.62)],.17,fur)
        else:sphere("Brow",(.27,d*.30,2.22),(.24,.21,.09),cream)
        feet.append(sphere("Foot",(.2,d*.24,.18),(.29,.20,.14),dark))
        arms.append(sphere("Wing" if name=="nix" else "Arm",(-.06,d*.46,1.05),(.20,.13,.44),fur))
    if name=="pipo":
        for j in range(4):
            sphere("Striped tail",(-.58-.13*j,0,.72+.24*j),(.25,.23,.22),dark if j%2 else fur)
        sphere("Snout",(.55,0,1.7),(.26,.26,.19),cream)
        sphere("Nose",(.76,0,1.76),(.12,.13,.10),dark)
    elif name=="luma":
        sphere("Fin",(-.66,0,.99),(.49,.13,.39),scarf,(0,.42,0))
        sphere("Smile",(.59,0,1.76),(.045,.21,.04),dark)
    elif name=="nix":
        sphere("Beak",(.65,0,1.8),(.21,.16,.18),cream)
        for j in range(3):sphere("Feather",(.1+j*.13,0,.72+j*.18),(.13,.26,.08),cream)
    else:
        sphere("Muzzle",(.58,0,1.72),(.33,.28,.23),cream);sphere("Nose",(.82,0,1.79),(.13,.15,.10),dark)
        sphere("Tail",(-.70,0,.85),(.44,.21,.25) if name=="archie" else (.23,.21,.23),cream)
    torus("Neckerchief",(0,0,1.43),.38,.08,scarf)
    return feet,arms
for name in (["luma","pipo"] if os.getenv("NEW_ONLY") else ["penny","archie","geeko","kali","nix","vivi","luma","pipo"]):
 for frame in range(8):
    s=scene();s.cycles.samples=6
    feet,arms=secret(name)
    phase=math.sin((frame-1)*math.pi/2) if 1<=frame<=4 else 0
    for i,o in enumerate(feet):
        d=phase*(1 if i==0 else -1);o.location.x+=d*.26;o.location.z+=max(0,d)*.16+(0.26 if frame==6 else 0)
    for i,o in enumerate(arms):
        o.rotation_euler.y=phase*.5*(1 if i==0 else -1)
        if frame==5:o.rotation_euler.y=-1.35
        elif frame==6:o.rotation_euler.y=-.9
        elif frame==7:o.rotation_euler.y=.55
    s.render.filepath=os.path.join(OUT,f"secret_{name}_{frame:02d}.png")
    bpy.ops.render.render(write_still=True)
