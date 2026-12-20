"""Abandoned main streets. Run with blender --background --python blender_src/towns.py."""
import sys
import math
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from geometry import (bpy, b, rock, cone, shape, export, mats, pick, r, random, ink, gold,
                      cyan, stone, wood, oak, glow, red, teal, cloth, dark, leaf)

random.seed(402)
steel, tin, glass, rubber = "364351", "7c8b90", "285662", "21232a"
sand, bone, rust, green = "cbaa83", "ebe0bc", "a24934", "6a9656"
lamp, ice, berry, lime = "ffb960!", "6ae1ff!", "ff6252!", "b6fc73!"


def sign(text, y, z, size, color):
    bpy.ops.object.text_add(location=(0, -z, y), rotation=(math.pi/2, 0, 0))
    label = bpy.context.object
    label.data.body = text
    label.data.align_x = 'CENTER'
    label.data.align_y = 'CENTER'
    label.data.size = size
    label.data.extrude = .026
    label.data.materials.append(mats[color])
    bpy.ops.object.convert(target='MESH')


def crate(x, y, z, col):
    b(col, x, y+.47, z, 1.12, .94, .83)
    for t in [-1, 1]:
        b(steel, x+t*.34, y+.49, z, .085, .984, .879)
    b(gold, x, y+.65, z+.439, .135, .135, .048, 45)


def cross(x, y, z, color, size):
    for w, h in [(1, .31), (.31, 1)]:
        b(color, x, y, z, w*size, h*size, .105)


def vent(x, y, z):
    b(steel, x, y, z, 1.56, .55, 1.34)
    for i in range(-4, 5):
        b(tin, x+i*.15, y+.29, z, .095, .07, 1.19)


# Low wall stubs show the collision line when the camera removes the roof.
b("727578", 0, -.048, 0, 12.45, .16, 10.5)
for x in range(6):
    for z in range(5):
        b(pick(["8f8b82", "a69f8c", "a19d8d"]), x*2-5, .033, z*2-4, 1.97, .034, 1.97)
for s in [-1, 1]:
    b(steel, 5.84*s, .255, 0, .32, .51, 10)
    b(steel, 3.73*s, .255, 4.84, 4.54, .51, .32)
    b(gold, s*1.54, .35, 4.84, .19, .7, .46)
    b(lamp, s*1.54, .73, 4.84, .19, .1, .45)
    b(steel, s*1.59, .064, 5.39, .18, .069, .82)
b(steel, 0, .25, -4.84, 12, .5, .32)
for x in range(-3, 4):
    b(gold, x*.38, .063, 5.15, .22, .035, .58)
for i in range(23):
    rock(pick([tin, "827468", sand]), pick([-1, 1])*r(1.7, 5.5), .09, r(-4, 4),
         r(.13, .44), r(.093, .32), r(.15, .51))
export("shop_floor")

# Each shell lifts away as a unit. The furnished room is a separate mesh.
for kind, name, col, paint, neon in [
    ("garage", "MOTORS", "864e3c", "da793a", lamp),
    ("diner", "DINER", "457677", "be4543", berry),
    ("clinic", "CLINIC", "c1bfa7", "348b83", cyan),
    ("mart", "MART", "8a813d", "6c9136", lime),
    ("vault", "VAULT", "425568", "c09248", ice)
]:
    b(col, 0, 1.57, -4.86, 12, 3.16, .32)
    b(paint, 0, 1.07, -4.64, 12, .35, .14)
    for s in [-1, 1]:
        x = s*4.71
        b(col, s*5.84, 1.2, 0, .32, 2.39, 9.5)
        b(paint, s*5.84, 2.39, 0, .35, .13, 9.6)
        b(steel, s*2.53, 1.69, -4.61, .2, 3.37, .22)
        b(steel, s*4, 2.3, -4.55, 2.28, 1.15, .15)
        for t in [-1, 1]:
            b(glass, s*4+t*.52, 2.29, -4.438, .943, .94, .09)
        b(wood, s*4, 2.25, -4.334, 2.36, .17, .09, s*19)
        b(neon, s*1.2, 2.72, -4.52, .687, .155, .172)
        if kind == "diner":
            for z in [-2.55, 1.64]:
                b(steel, x, .51, z, .23, 1, .23)
                b(bone, x, 1.04, z, 1.77, .154, 1.19)
                cone(red, x+.24, 1.29, z, .15, .35, .65)
                for t in [-1, 1]:
                    b(red, x, .42, z+t*1.17, 1.77, .8, .69)
                    b(paint, x, .88, z+t*1.48, 1.74, .89, .13)
            for i in range(8):
                b(ink if i%2 else bone, s*1.93, .063, i-3.5, .71, .028, .96)
        elif kind == "clinic":
            for z in [-2.42, 1.65]:
                b(steel, x, .41, z, 1.53, .78, 3.06)
                b(bone, x, .9, z, 1.55, .23, 3)
                b(paint, x, 1.04, z+.49, 1.52, .097, 1.8)
                b("f4e9ce", x, 1.12, z-1, 1.18, .196, .62)
                b(tin, x-.82*s, 1.14, z-1.17, .08, 2.28, .085)
                b(ice, x-.82*s, 1.89, z-1.17, .254, .46, .22)
            cross(s*3.04, 1.09, -4.51, berry, .84)
        elif kind == "garage":
            b(steel, x, .54, 0, 1.54, 1.08, 6.24)
            b(tin, x, 1.107, 0, 1.73, .16, 6.39)
            for z in [-1.91, .35, 2.1]:
                if z == .35:
                    crate(x, 1.17, z, red)
                else:
                    for i in range(2):
                        cone(rubber, x, 1.37+i*.33, z, 1.18, .32, 1, 0, 12)
                    cone(tin, x, 1.889, z, .66, .063, 1)
                    cone(steel, x, 1.924, z, .36, .06, 1)
        elif kind == "mart":
            for z in [-2, .14, 2.28]:
                for y in [.19, .98, 1.78]:
                    b(wood, x, y, z, 1.6, .13, 2.15)
                    for t in [-1, 0, 1]:
                        if random.random() < .32:
                            continue
                        cone(pick([red, teal, gold, bone]), x+r(-.49,.49), y+.296,
                             z+t*.56, .34, .48, 1)
                for t in [-1, 1]:
                    b(steel, x+t*.76, 1, z-.99, .083, 2, .084)
        else:
            for z in [-2.86, -1, .86, 2.72]:
                b(steel, x, .81, z, 1.55, 1.61, 1.75)
                for t in range(3):
                    b(tin, x, 1.65, z+(t-1)*.51, 1.31, .125, .43)
                    b(neon, x-s*.38, 1.732, z+(t-1)*.51, .175, .072, .11)
                b(gold, x, 1.166, z+.891, .858, .105, .063)
    b(steel, 0, 1.54, -4.57, 3.87, 2.8, .147)
    b(paint, 0, .106, -2.59, 3.78, .11, 2.13)
    for s in [-1, 1]:
        b(neon, s*1.69, 1.72, -4.457, .072, 1.98, .112)
    if kind == "clinic":
        cross(0, 1.96, -4.399, berry, 1.14)
    else:
        for i in [-1, 0, 1]:
            b(neon, .58*i, 2.09, -4.392, .27, .68, .1, 38)
    export(kind + "_room")

    # Fascia, damaged windows, rooftop equipment and a projecting enamel sign.
    b(steel, 0, 3.44, 0, 12.57, .47, 10.39)
    b(col, 0, 3.742, -.1, 11.93, .13, 9.74)
    for s in [-1, 1]:
        b(col, s*3.73, 1.72, 4.84, 4.54, 3.44, .35)
        b(paint, s*3.73, .61, 5.025, 4.56, .56, .09)
        b(col, s*5.84, 2.86, 0, .32, 1.15, 9.81)
        b(steel, s*1.56, 1.43, 4.968, .28, 2.86, .45)
        b(neon, s*1.56, 1.74, 5.217, .086, 1.72, .092)
        b(steel, s*3.75, 1.84, 5.06, 3.35, 1.57, .115)
        for i in [-1, 0, 1]:
            b(glass, s*3.75+i*1.07, 1.84, 5.141, .965, 1.36, .094)
        for a in [-14, 18]:
            b(wood if a<0 else oak, s*3.79, 1.8, 5.286, 3.13, .276, .096, a*s)
        for z in [-4.58, 4.375]:
            b(paint, s*5.88, 3.95, z, .23, .41, .62)
        if kind == "clinic":
            cross(s*4.96, 3.33, 5.205, berry, 1.1)
        if kind in ["garage", "vault"]:
            for i in range(7):
                b(tin, s*5.2, 3.93, -3+i, .18, .22, .43)
        for x in [2, 4]:
            b(steel, s*x, 3.95, -4.81, .17, .32, .2)
    b(paint, 0, 3.31, 5.148, 12.58, .46, .23)
    b(ink, 0, 3.86, 5.24, 4.97, 1.16, .16)
    b(neon, 0, 3.33, 5.349, 4.73, .099, .13)
    sign(name, 3.909, 5.347, .86, neon)
    for i in range(12):
        b(paint if i%2 else bone, i*.616-3.38, 2.918, 5.59, .616, .133, 1.02)
    vent(-3.86, 4, -2.85)
    if kind == "vault":
        vent(-3.86, 4, -.89)
        for i in [-1, 0, 1]:
            cone(tin, 3.6, 4.43, i, .58, 1.37, 1, 0, 8)
            cone(steel, 3.6, 5.062, i, .697, .095, 1, 0, 8)
    else:
        b(steel, 1.6, 3.84, -1.35, 3.43, .12, 2.2)
        for i in range(3):
            for j in range(2):
                b("36506b", .54+i*1.05, 3.924, -1.82+j, .94, .094, .87)
    for i in range(8):
        rock(pick([rubber, tin, steel]), r(-4,4), 3.83, r(1,3.9), r(.44,1.26), .137, r(.38,1.06))
    for i in range(3):
        b(wood, -2.94+i*.484, 3.929, .313, .317, .193, 2.43, 0).rotation_euler.z = .27+i*.131
    export(kind+"_cover")

# A powered safe, empty safe and a roadside fuse box.
for active in [True, False]:
    b(steel, 0, .795, 0, 2.12, 1.29, 1.343)
    b(tin, 0, .904, .692, 1.79, .933, .107)
    b(ink, 0, .904, .76, 1.6, .76, .079)
    for s in [-1,1]:
        b(gold if active else stone, s*.83, .892, 0, .136, 1.507, 1.404)
    if active:
        b(glow, 0, .904, .833, .451, .451, .116, 45)
        b(lamp, 0, 1.467, 0, .974, .057, .145)
    else:
        b(steel, 0, 1.62, -.478, 2.04, .484, .163)
    export("vault_full" if active else "vault_empty")

# Distinct silhouettes for the four districts.
for i, col in enumerate(["b65638", "3e82a0", "4e8857", "bf7633"]):
    for x in [-1.182,1.182]:
        for z in [-1.182,1.182]:
            b(steel, x, 2.22, z, .208, 4.44, .208)
        for angle in [-49,49]:
            b(rust, 0, 2.53, x, .179, 3.42, .176, angle)
    cone(steel, 0, 4.21, 0, 4.404, .387, 1, 0, 12)
    cone(col, 0, 5.63, 0, 3.753, 2.71, 1, 0, 12)
    for y in [4.48, 5.94, 6.87]:
        cone(bone if y==5.94 else steel, 0, y, 0, 3.889, .216, 1, 0, 12)
    cone(steel, 0, 7.48, 0, 4.34, 1.11, .26, 0, 12)
    cone(lamp, 0, 8.18, 0, .267, .314, 1)
    for j in range(i+1):
        b(lamp, (j-i/2)*.297, 5.27, 1.89, .151, .714, .135, 13)
    export("cistern_"+str(i))

# Street lamps illuminating the entrances.
b(steel, 0, 1.87, 0, .174, 3.74, .174)
b(steel, 0, 3.727, .36, .219, .156, .986)
b(ink, 0, 3.583, .83, .629, .207, .604)
b(lamp, 0, 3.427, .83, .546, .147, .556)
for i in range(3):
    b(gold if i%2 else rubber, 0, .36+i*.28, 0, .315, .282, .312)
export("streetlamp")
