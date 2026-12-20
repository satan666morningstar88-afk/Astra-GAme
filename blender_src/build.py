"""Run with blender --background --python blender_src/build.py. Helpers use game XYZ."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from geometry import *

coat=teal
for s in [-1,1]:
    b(dark,s*.18,.2,0,.25,.41,.35)
    b(ink,s*.18,.1,.05,.27,.2,.4)
    rock(coat,s*.37,.84,0,.36,.55,.39)
    rock(oak,s*.4,.65,.13,.25,.26,.25)
cone(coat,0,.69,0,1,.73,.54)
cone(gold,0,.37,0,1.02,.067,.96)
cone(red,0,1.04,0,.84,.17,.89)
rock(coat,0,1.39,0,1.16,1.17,1.05)
rock(ink,0,1.38,.29,.91,.83,.62)
for s in [-1,1]: b(glow,s*.146,1.41,.57,.064,.143,.055)
b(wood,0,.9,-.39,.74,.81,.42)
b(oak,0,1.14,-.61,.78,.3,.08)
b(gold,0,1,-.66,.16,.16,.08)
cone(red,0,1.82,-.06,.32,.22)
export('merchant_hero')

for s in [-1,1]:
    rock(stone,s*.4,.36,0,.8,.85,.86)
    b(stone,s*.99,1,0,.61,.88,.78,s*-12)
    rock('919ab0',s*.95,1.55,0,1,.87,1)
    b(gold,s*1.05,.86,0,.68,.13,.82,s*-12)
b('45536b',0,1.27,0,1.35,1.2,.93)
b(stone,0,2,0,1.06,.82,.89)
b(ink,0,2,.46,.94,.24,.07)
for s in [-1,1]: b('ff4821!',s*.22,2,.51,.21,.09,.06)
b(cyan,0,1.32,.51,.39,.39,.09,45)
export('ruin_guardian')

for i in range(7): rock(stone,r(-.58,.58),.23,r(-.38,.38),.8,.65,.79)
for i in range(-2,3):
    x=i*.3
    h=1.55-abs(x)
    c=pick([cyan,'3dbcef','7f9aff'])
    cone(c,x,h*.5,0,.47,h,1,i*11,5)
    cone(c,x+sin(math.radians(i*11))*h*.6,h,.0,.47,.44,0,i*11,5)
export('crystal_vein')
for i in range(18):
    x=r(-.53,.53)
    z=r(-.4,.4)
    rock(pick([leaf,'148569','abd946']),x,.33,z,.33,r(.65,1.27),.32,x*77)
    if i%3==0: rock('ff6975',x,.7,z,.26,.3,.27)
export('herb_cluster')
b(wood,0,.4,0,1.3,.8,.8)
b(oak,0,.77,0,1.36,.26,.86)
for x in [-.48,.48]: b(gold,x,.46,0,.13,.92,.91)
b(glow,0,.56,.48,.27,.27,.15,45)
export('relic_chest')

for s in [-1,1]:
    for t in [-1,1]: b(dark,s*1.24,.5,t*.42,.2,1,.2)
for i in range(9): b([wood,oak][i%2],(i-4)*.3,.54,.44,.29,.84,.1)
b(dark,0,.98,0,3.12,.2,1.32)
b(oak,0,1.09,0,3.18,.1,1.36)
b(ink,-.58,1.4,0,.64,.56,.5)
b(stone,-.58,1.7,0,1.24,.2,.56)
b(dark,.71,1.21,0,.18,.14,1)
b(stone,.71,1.29,-.35,.69,.28,.33)
lamp(1.24,1.45,.31)
export('workbench')
for s in [-1,1]:
    b(wood,s*.7,.96,0,.16,1.92,.2)
    b(gold,s*.7,1.91,0,.22,.2,.24)
for i in range(4): b([wood,oak][i%2],0,.85+i*.29,0,1.96,.28,.17)
for s in [-1,1]: b(cloth,s*.17,1.42,.12,.46,.12,.08,s*36)
b(cloth,0,1.21,.12,.13,.49,.08)
export('board')

b(dark,0,.79,0,5.5,.42,2.28)
for i in range(7): b([wood,oak][i%2],0,1+i*.26,0,5.1,.25,2.12)
for x in [-2.37,2.37,0]:
    b(dark,x,1.88,1.09,.16,2,.22)
for x in [-1.24,1.24]:
    b(dark,x,1.97,1.1,1.55,1.23,.17)
    for s in [-1,1]:
        for t in [-1,1]: b(glow,x+s*.32,1.97+t*.24,1.21,.56,.4,.08)
    b(oak,x,1.31,1.24,1.85,.15,.4)
for x in [-1.8,1.8]:
    for z in [-1.22,1.22]:
        for c,d,h in [(dark,1.52,.28),(oak,1.31,.3),(wood,1.08,.32),(gold,.37,.4)]:
            shape('cone',c,x,.76,z,d,h,d,0,14,1,math.pi/2)
        for a in [0,45,90,135]: b(oak,x,.76,z+(.17 if z>0 else -.17),.09,1.25,.055,a)
for i in range(-5,6):
    c=red if i%2 else cloth
    x=i*.52
    for j in range(-3,4):
        a=j*.36
        shape('box',c,x,2.43+1.62*cos(a),1.62*sin(a),.525,.16,.64,tilt=a)
    b(c,x,2.9,1.48,.52,.56,.12)
    rock(c,x,2.66,1.48,.58,.43,.16)
for s in [-1,1]: lamp(s*2.39,2.18,1.49)
export('caravan_wagon')

for i in range(9):
    a=i*tau/9
    rock(stone,.79*sin(a),.16,.79*cos(a),.59,.44,.55)
    cone(pick([glow,'ff5522!']),.36*sin(a),.48,.36*cos(a),.39,r(.74,1.54),0,r(-21,21))
export('fire')
for winter in [False,True]:
    b(wood,0,1,0,.48,2,.48)
    for i,c in enumerate(['204855','226366','298578'] if winter else ['185546','237755','529448']):
        cone(c,0,1.94+i*1.07,0,3.6-i*.65,2.87,0,0,9)
    export('pine_blue' if winter else 'pine')

for color,name in [('ed375e','heal'),('18bdb6','speed')]:
    rock(color,0,.29,0,.67,.66,.67)
    cone(cloth,0,.6,0,.27,.22,1)
    cone(oak,0,.75,0,.18,.14,1)
    b(cloth,0,.3,.29,.31,.087,.05)
    b(cloth,0,.3,.29,.088,.31,.05)
    export(name)
b(dark,-.21,.18,0,.09,.41,.1,32)
b(gold,-.1,.35,0,.48,.09,.12,32)
b('b5f6ff',.1,.67,0,.16,.71,.12,32)
cone('b5f6ff',.32,1.02,0,.19,.21,0,32,4)
export('blade')
b(gold,0,.46,0,.55,.55,.22,45)
b('973dd9',0,.46,.13,.37,.37,.08,45)
b(cyan,0,.46,.18,.16,.16,.04,45)
cone(oak,0,.08,0,.58,.16,1)
export('artifact')
b(stone,0,.25,0,1.67,.48,1.64)
cone('566080',0,.6,0,1.37,.29,1)
cone(stone,0,1.53,0,1.15,1.65,.91)
cone('526385',0,2.37,0,1.36,.32,1)
b(stone,0,2.7,0,1.47,.36,1.45)
b(cyan,0,1.69,.55,.34,.34,.07,45)
export('pillar')
for x in [-1.6,0,1.6]:
    b(wood,x,.64,0,.19,1.28,.24)
    b(oak,x,1.28,0,.24,.12,.28)
for y in [.4,.95]: b(oak,0,y,0,3.58,.19,.16)
export('fence')

# Regenerate the survival vehicles, terrain, enemies and trader kits as well.
import wasteland
