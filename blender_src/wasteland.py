"""Run with blender --background --python blender_src/wasteland.py."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from geometry import *

# Oxidized steel, hazard paint, oxidized copper and warm work lights.
rust, metal, steel, paint = 'ad5032', '344349', '7c8782', 'e8a334'
mint, light, ash, rubber = '42dcb2!', 'ffe0a3!', 'bcb19a', '25242b'
random.seed(612)

def wheel(x,y,z,diameter):
    for col,rad,d in [(rubber,1,.31),(metal,.65,.35),(steel,.37,.38)]:
        shape('cone',col,x,y,z,diameter*rad,d,diameter*rad,0,12,1,math.pi/2)

def barrel(x,z,col):
    cone(col,x,.51,z,.75,1,1,0,10)
    for y in [.08,.84,1.01]:
        cone(metal,x,y,z,.79,.07,1,0,10)
    cone(steel,x+.15,1.08,z,.15,.09,1)
    b(paint,x,.48,z+.37,.27,.27,.035,45)

def panel(x,y,z):
    b(metal,x,y,z,2.36,.12,1.25)
    for i in range(-2,3):
        for j in [-1,1]:
            b('355782',x+i*.45,y+.07,z+j*.29,.41,.06,.54)

# Retrofitted camper, rooftop luggage, battery rig, armoured windows.
b(rubber,0,.76,0,5.96,.6,2.56)
b('b79f79',0,1.97,0,5.84,2.14,2.45)
b('547972',0,1.13,0,5.94,.65,2.52)
b(rust,0,1.4,0,5.99,.16,2.6)
b(metal,0,3.07,0,6,.22,2.65)
for s in [-1,1]:
    for t in [-1,1]:
        wheel(s*1.98,.61,t*1.24,1.24)
    b(metal,s*2.83,1.98,1.25,.19,2.05,.12)
    b(paint,s*2.84,1.6,1.34,.16,.38,.1)
for x in [-1.73,1.88]:
    b(metal,x,2.18,1.25,1.55,1.04,.15)
    for i in [-1,0,1]:
        b(light,x+i*.44,2.17,1.36,.38,.72,.08)
    b(steel,x,2.17,1.42,1.45,.075,.07)
    b(metal,x,2.78,1.42,1.83,.11,.55)
b(metal,.06,1.83,1.28,1.55,2.38,.22)
b('377774',.06,1.8,1.42,1.29,2.23,.12)
b(ink,.06,2.22,1.49,.93,.65,.09)
b(glow,.06,2.22,1.55,.76,.5,.065)
b(gold,.54,1.56,1.55,.12,.23,.07)
for i in range(2):
    b(steel,.03,.26+i*.24,2.04-i*.34,1.68,.23,.5)
for i in range(8):
    b('c8522f' if i%2 else cloth,(i-3.5)*.32,3.08,1.8,.32,.13,1.11)
    b('c8522f' if i%2 else cloth,(i-3.5)*.32,2.94,2.33,.32,.32,.1)
panel(-1.36,3.24,0)
for x in [1.15,2.06]:
    b(wood,x,3.52,0,.82,.78,1.25)
    for z in [-.5,.5]:
        b(dark,x,3.54,z,.89,.86,.14)
for x in [-.9,.96]:
    lamp(x,2.47,2.13)
export('safehouse')

# Distressed asphalt and ground tiles.
b('88725c',0,-.32,0,132,.48,126)
export('dust')
for i in range(15):
    rock(pick(['a28a65','90795d','7d6554','705c51']),r(-4,4),-.065,r(-4,4),r(1,4.5),r(.07,.12),r(1,3.2))
for i in range(24):
    x,z=r(-4,4),r(-4,4)
    rock(pick([ash,'604e42','c2996b']),x,.018,z,r(.13,.38),r(.1,.3),r(.15,.32))
    if i%4==0:
        for j in range(4):
            rock('c59a49',x+j*.08,.14,z,.08,r(.42,.82),.09,r(-35,35))
export('dust_patch')
b('525354',0,-.049,0,6,.065,8)
for i in [-1,1]:
    b(ash,2.67*i,-.009,0,.075,.013,8)
    for j in [-3,-1,1,3]:
        b('ce9545',.105*i,-.008,j,.09,.018,1.26)
for i in range(22):
    x=pick([-1,1])*r(.34,3)
    rock(pick(['414345','606160','7c6653']),x,-.011,r(-4,4),r(.25,1),.043,r(.18,.63))
for x,z,a in [(1.6,2,42),(1.89,1.62,-20),(2.08,1.24,64),(-2.4,-1.3,34)]:
    b(rubber,x,.007,z,.034,.012,.58).rotation_euler.z=math.radians(a)
export('highway')
cone('8c8857',0,.004,0,16.16,.035,1,0,48)
cone('bd9864',0,.024,0,13.6,.017,1,0,32)
for i in range(24):
    a=i*tau/24
    rock(pick(['ac844d','cfa368','d6ac70']),5.58*sin(a),.034,5.58*cos(a),r(1,2.1),.032,r(1,2.1))
for i in range(9):
    b(pick([oak,wood,'b17450']),(i-4)*.53,.063,-1.96,.5,.065,1.7)
export('yard')
# 8-metre radius. The luminous ground trace is passable from any direction.
for i in range(64):
    a=i*tau/64
    x,z=8*sin(a),8*cos(a)
    b(metal,x,.052,z,.795,.076,.16).rotation_euler.z=a
    b(mint,x,.099,z,.58,.034,.061).rotation_euler.z=a
export('perimeter')
cone(metal,0,.14,0,.67,.28,.83)
cone(steel,0,.63,0,.24,1,1)
for y in [.35,.6,.85]:
    cone(paint,0,y,0,.255,.12,1)
cone(metal,0,1.17,0,.53,.22,.8)
cone(mint,0,1.52,0,.32,.57,1)
cone(metal,0,1.85,0,.48,.16,.6)
export('beacon')

# Barricades, amber lights, road wrecks and half-buried city ruins.
for s in [-1,1]:
    b(metal,s*1.2,.55,0,.16,1.1,.79)
b('988a76',0,.36,0,3.1,.64,.61)
b(paint,0,.81,0,3.1,.4,.37)
for i in range(-3,4):
    b(ink,i*.41,.81,.2,.2,.41,.045,25)
export('barrier')
for s in [-1,1]:
    for t in [-1,1]:
        wheel(s*1.29,.38,t*.94,.87)
b(rust,0,.67,0,4.15,.72,2)
b('d47a3b',-.28,1.21,0,2.46,.78,1.92)
b(metal,-.19,1.38,0,2.21,.64,2)
for x in [-1.23,-.14,.85]:
    b(rust,x,1.42,0,.125,.66,2.04,8)
b('af492c',-.3,1.78,0,2.48,.14,2.03)
b(metal,1.56,1.29,0,1.33,.15,1.95,-17)
for x in [-2.05,2.05]:
    b(steel,x,.42,0,.22,.27,2.13)
    for z in [-.77,.77]:
        b(ash,x,.86,z,.21,.23,.34)
export('wreck')
for i,h in enumerate([2.7,4.2,3.45,1.66,.93]):
    x=i*1.05-2.1
    b('8a7971',x,h/2,0,1.04,h,.76)
    b('605859',x,.35,0,1.05,.7,.79)
    b('bc9e7d',x,h,0,1.04,.14,.81)
    for j in [-.23,.23]:
        b(rust,x+j,h+.38,0,.063,r(.7,1.3),.074,r(-22,22))
    if h>2:
        b(ink,x,1.87,.39,.72,.99,.11)
        b(steel,x,1.87,.48,.77,.05,.11)
        b(steel,x,1.87,.48,.052,1,.11)
for i in range(9):
    rock('766460',r(-2.5,2.5),.14,r(.43,.82),.83,.65,.72)
export('shell')
for y in [3.1,3.7]:
    b(dark,0,y,0,2.41,.14,.16)
    for x in [-1,-.62,.62,1]:
        cone(steel,x,y+.17,0,.17,.26,1)
cone(wood,0,2.01,0,.35,4.15,.7,2)
b(paint,0,1.28,.21,.48,.48,.08,45)
b(ink,0,1.29,.26,.082,.25,.04)
export('pole')
cone('5f4131',0,1.53,0,.56,3.15,.3,6,6)
for s in [-1,1]:
    cone(wood,s*.52,1.72+s*.43,0,.31,1.7,.18,s*51,5)
    cone(wood,s*.79,2.15+s*.43,0,.17,.95,.02,s*9,5)
for x in [-.23,.14,.4]:
    rock('77513c',x,.29,.03,.6,.7,.59)
export('snag')
barrel(.42,0,rust)
barrel(-.42,.28,'437680')
export('barrels')

# Gatherable salvage piles and timber.
for i in range(3):
    b([steel,rust,metal][i],0,.21+i*.22,0,1.51-i*.16,.21,1.04,r(-11,11))
wheel(.31,.72,.29,.86)
for x in [-.55,-.3]:
    b(paint,x,.77,0,.19,.79,.5,-22)
b(glow,0,.39,.54,.6,.08,.08)
export('salvage')
for y,z in [(.26,-.28),(.26,.28),(.72,0)]:
    for d,c in [(1.91,wood),(1.96,'ffc675')]:
        o=cone(c,0,y,z,.5 if c==wood else .37,d,1,90,9)
for x in [-.49,.49]:
    b(dark,x,.41,0,.13,.86,1.06)
    b(paint,x,.72,0,.14,.53,.51)
export('timber')
for i in [-1,0,1]:
    cone(['c8552e','909b63','c8552e'][i+1],i*.31,.27,0,.31,.48,1)
    cone(ash,i*.31,.51,0,.32,.055,1)
b(wood,0,.13,0,1.29,.29,.84)
b(cloth,0,.19,.43,.63,.13,.04)
export('provisions')

# Base attachments: field pack rack, grinding wheel, cookstove, radio array.
for s in [-1,1]:
    b(metal,s*.85,.77,0,.12,1.54,.79)
for y in [.12,.84,1.54]:
    b(wood,0,y,0,1.95,.13,.95)
for x in [-.46,.46]:
    for y in [.45,1.17]:
        b('68785a',x,y,0,.72,.5,.69)
        b(ash,x,y,0,.12,.53,.73)
export('rack')
b(metal,0,.37,0,1.35,.74,1.33)
wheel(0,1,0,1.06)
b(paint,0,.93,.3,.15,.87,.12,48)
b(glow,0,.38,.684,.85,.13,.04)
export('grinder')
b(metal,0,.46,0,1.28,.9,1.06)
b(glow,0,.51,.54,.97,.35,.04)
for x in [-.35,-.12,.12,.35]:
    b(rubber,x,.51,.59,.09,.39,.06)
cone(steel,0,1.14,0,.91,.51,1.21)
cone(metal,0,1.43,0,1.17,.13,.66)
cone(ink,0,1.56,0,.23,.18,1)
export('kitchen')
for s in [-1,1]:
    b(metal,s*.28,2.25,0,.11,4.5,.19,-s*5)
for i in range(5):
    b(rust,0,i*.8+.54,0,.12,1.21,.11,37 if i%2 else -37)
cone('ff453a!',0,4.61,0,.22,.31,1)
for y in [2,3.7]:
    b(ash,0,y,0,1.7,.13,.14)
b('496567',0,.56,0,1.44,1.12,.76)
b(mint,0,.66,.4,.79,.14,.05)
export('antenna')

# Three survivor silhouettes with masks and specialty equipment.
for index,(name,col) in enumerate([('medic','fbe3bd'),('scrapper','e89424'),('outfitter','4fb79e')]):
    for s in [-1,1]:
        b(ink,s*.2,.24,0,.29,.48,.36)
        rock(col,s*.45,.88,0,.32,.74,.42)
        rock(wood,s*.47,.64,.15,.24,.3,.26)
    cone(col,0,.84,0,1,.92,.72)
    b(metal,0,.79,.396,.72,.29,.13)
    rock(metal,0,1.61,0,1.09,1.02,1.03)
    b(rubber,0,1.64,.39,.87,.34,.27)
    for s in [-1,1]:
        b([mint,glow,light][index],s*.18,1.67,.536,.19,.12,.065)
        b(metal,s*.26,1.41,.44,.17,.24,.22)
    cone(col,0,1.99,0,1.01,.46,.53)
    b(wood,0,1.05,-.42,.94,1.04,.5)
    if index==0:
        for w,h in [(.45,.14),(.14,.45)]:
            b(red,0,1.99,.46,w,h,.07)
            b(red,0,.98,.463,w,h,.08)
    elif index==1:
        cone(paint,0,1.84,0,1.26,.13,1)
        b(gold,0,2.09,0,.13,.34,.73)
        b(steel,.59,1.42,0,.12,1.31,.13,18)
        b(metal,.77,2,0,.54,.29,.38,18)
    else:
        cone('598779',0,1.91,0,1.54,.17,.68)
        b(cloth,0,1.16,.44,.16,.83,.08,50)
    export(name)

# Ash hound with bone spikes, two-tone hide and luminous eyes.
for s in [-1,1]:
    for t in [-1,1]:
        rock('46313d',s*.34,.41,t*.47,.48,.94,.54,t*12)
        b(ink,s*.34,.12,t*.51,.32,.22,.44)
    rock('4c3135',s*.26,1.34,.62,.38,.73,.38,s*22)
    b('ff4326!',s*.19,1.06,1.22,.18,.09,.11,-s*18)
    cone(cloth,s*.18,.71,1.26,.03,.28,5,0,5)
rock('763d40',0,.84,0,1.15,1.04,2.09)
rock('342837',0,1.01,.78,1.05,1.03,1.06)
rock(ink,0,.81,1.21,.65,.4,.52)
for i in range(5):
    cone('f47035',0,1.44-i*.075,.41-i*.25,.26,.7-i*.06,0,0,5)
export('hound')
# Sickly green mutant with a crown of glowing fruiting bodies.
for s in [-1,1]:
    b(ink,s*.27,.32,0,.32,.62,.43,s*7)
    rock('46654b',s*.59,.88,0,.52,1.25,.47,s*-12)
    for j in [-.1,.1]: cone(ash,s*.69+j,.35,.11,.025,.45,5,0,5)
rock('627742',0,1.23,0,1.51,1.78,1.12)
rock('383841',0,1.72,.38,1.08,1.02,.78)
for s in [-1,1]:
    b('c4ff21!',s*.18,1.76,.72,.16,.15,.1)
for x in [-.56,-.27,0,.27,.56]:
    rock('8ab24b',x,2.26-abs(x)*.69,0,.64,.72,.67)
    rock('aff32b!',x,2.32-abs(x)*.69,.26,.29,.32,.34)
export('blight')

# Bolted-on diesel cab and roof intake. Local +X is the front of the vehicle.
b(metal,3.36,1.12,0,1.14,1.22,2.32)
b('587975',3.42,1.79,0,1.12,.22,2.36)
b(ink,3.95,1.1,0,.08,.83,1.37)
for i in range(-2,3):
    b(steel,4.03,1.1+i*.145,0,.11,.067,1.31)
b(rubber,4.11,.46,0,.37,.26,2.7)
b(metal,3.02,2.38,0,.41,1.28,2.45)
b('478f9c',3.26,2.42,0,.052,.81,2.1)
b(steel,3.32,2.42,0,.07,1.02,.1)
for s in [-1,1]:
    wheel(3.32,.57,s*1.12,1.15)
    b(paint,3.31,1.37,s*1.18,1.18,.23,.19)
    b(light,4.02,1.19,s*.926,.18,.44,.37)
    b('478f9c',2.98,2.41,s*1.235,.52,.81,.06)
    b(red,-3.08,1.16,s, .21,.43,.29)
    b(metal,-3.12,1.03,s*.77,.37,.24,.42)
    cone(rubber,-3.18,2.12,s*.77,.23,2.52,1)
    cone(steel,-3.18,3.4,s*.77,.37,.27,.8)
    b(glow,2.83,3.39,s*.77,.38,.23,.45)
b(metal,2.83,3.18,0,1.04,.22,2.84)
export('drivetrain')

b('525354',0,-.048,0,8,.065,8)
for s in [-1,1]:
    for i in range(-2,3):
        b('b2a88c',i*.92,-.009,s*3.28,.55,.016,1.06)
export('junction')
