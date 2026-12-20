"""Blender helpers for flat-shaded props. Coordinates use Godot XYZ."""
import bpy, random, math
from pathlib import Path
from math import sin, cos, tau

out = Path(__file__).resolve().parents[1]/'assets/models'
random.seed(25)
r = random.uniform
pick = random.choice
wood, oak, dark, gold, cloth, teal, red, ink, stone, leaf, glow, cyan = (
    '965137','cb8044','512f32','ffc358','ffe2a3','168184','cd4431','282338',
    '69748a','63a742','ffac32!','38e5ef!')
mats = {}
bpy.ops.wm.read_factory_settings(use_empty=True)

def shape(kind,c,x,y,z,w,h,d,a=0,n=8,top=0,tilt=0):
    if kind=='box':
        bpy.ops.mesh.primitive_cube_add(size=1)
    elif kind=='rock':
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=.5)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=n,radius1=.5,radius2=top*.5,depth=1)
    o=bpy.context.object
    o.location=(x,-z,y)
    o.scale=(w,d,h)
    o.rotation_euler=(tilt,math.radians(a),0)
    if c not in mats:
        m=bpy.data.materials.new(c)
        rgb=tuple((int(c[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
        m.diffuse_color=rgb
        m.use_nodes=True
        bs=m.node_tree.nodes.get('Principled BSDF')
        bs.inputs['Base Color'].default_value=rgb
        if c.endswith('!'):
            bs.inputs['Emission Color'].default_value=rgb
            bs.inputs['Emission Strength'].default_value=1.65
        mats[c]=m
    o.data.materials.append(mats[c])
    return o

def b(*args): return shape('box',*args)
def rock(*args): return shape('rock',*args)
def cone(c,x,y,z,w,h,t=0,a=0,n=8): return shape('cone',c,x,y,z,w,h,w,a,n,t)
def export(name):
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.join()
    o=bpy.context.object
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    o.name=name
    if name=='merchant_hero':
        hand=bpy.data.objects.new('WeaponSocket',None)
        bpy.context.collection.objects.link(hand)
        hand.location=(.45,-.22,.65)
        hand.parent=o
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB')
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()

def lamp(x,y,z):
    cone(glow,x,y,z,.3,.43,1)
    for s in [-1,1]: cone(dark,x,y+s*.24,z,.44,.12,.55)
    for s in [-1,1]: b(wood,x+s*.13,y,z+.07,.035,.4,.04)
