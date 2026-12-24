"""Enregistre tous les modèles dans un seul fichier .blend (une collection par modèle)."""
import sys; sys.path.insert(0,'.')
from kit import *; import machines as M, items as IT
reset(); studio(32); sc=bpy.context.scene
def add(name,f,x,y):
    objs=group(new_objs(f),x,y); col=bpy.data.collections.new(name); sc.collection.children.link(col)
    for o in objs:
        for c in list(o.users_collection): c.objects.unlink(o)
        col.objects.link(o); o.name=name
x=0
for n,(f,w,h,_,_) in M.MACHINES.items(): add(n,lambda: f(0),x+w/2,0); x+=w+.6
for i,(n,f) in enumerate(IT.ITEMS.items()): add(n,f,i*1.3+.5,-3)
for i,(n,f) in enumerate(M.PROPS.items()): add(n,f,i*1.5+.5,-5)
add("conveyor_straight",lambda: M.belt_straight(0,-.5,.5),14.5,-5); add("conveyor_turn",lambda: M.belt_turn(0),17,-5)
c=sc.camera; c.data.ortho_scale=30; c.location=(13,-18,30); c.rotation_euler=(math.radians(28),0,0)
bpy.ops.wm.save_as_mainfile(filepath=sys.argv[1],compress=True)
