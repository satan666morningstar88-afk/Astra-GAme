"""Caravan guard equipment, driver's cab, and hand-shaped skyline for the first-person camera."""
import math
import random
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from geometry import bpy, b, cone, rock, shape, export, mats, r, pick, sin, cos, tau

random.seed(134)
bronze, brass, leather, cord = '9d5d36', 'e4ae5a', '6c3828', '361f20'
trim, iron, plate, silver = '20313b', '394752', '779196', 'd6e5d9'
wrap, jade, flame, teal = '285c63', '61f3d9!', 'ff9846!', '1c807a'
sun, red = 'f9d994', 'b0422c'


def disc(color, x, y, z, diameter, depth, n=12):
    return shape('cone', color, x, y, z, diameter, depth, diameter, 0, n, 1, math.pi/2)


def gemstone(x, y, z, radius, color=jade):
    b(bronze, x, y, z, radius*1.25, radius*1.25, .015, 45)
    b(brass, x, y, z+.009, radius*1.07, radius*1.07, .013, 45)
    b(color, x, y, z+.016, radius*.75, radius*.75, .012, 45)


def custom_mesh(name, vertices, faces, colors):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata([(x, -z, y) for x, y, z in vertices], [], faces)
    mesh.update()
    for i, color in enumerate(colors):
        if color not in mats:
            temp = b(color, 0, 0, 0, 1, 1, 1)
            bpy.data.objects.remove(temp, do_unlink=True)
        if mesh.materials.get(color) is None:
            mesh.materials.append(mats[color])
        mesh.polygons[i].material_index = mesh.materials.find(color)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    return obj


def forged_edge(rows):
    # (offset, height, half-width, ridge depth). A dark fuller and bright cutting bevels.
    vertices, faces, colors = [], [], []
    for x, y, half, d in rows:
        for u,v in [(-1,0),(-.73,.61),(-.15,1),(.15,1),(.73,.61),(1,0),(.73,-.61),(-.73,-.61)]:
            vertices.append((x+u*half,y,v*d))
    for i in range(len(rows)-1):
        for j,col in enumerate([silver,'859fa7',iron,'57717f','d9eae2',silver,plate,silver]):
            k = (j+1)%8
            a = 8*i
            faces.append((a+j,a+k,a+8+k,a+8+j))
            colors.append(col)
    custom_mesh("Blade", vertices, faces, colors)


def grip(height):
    cone(cord, 0, height/2-.107, 0, .046, height+.214, 1, 0, 10)
    for i in range(10):
        cone(leather if i%2 else '64332b', 0, -.075+i*.017, 0, .052, .014, 1, 6)
    for y in [-.103, .092, height+.06]:
        cone(brass, 0, y, 0, .062, .016, .98)
    rock(bronze, 0, -.133, 0, .081, .066, .081)


grip(.052)
for s in [-1,1]:
    b(bronze, s*.075,.119,0,.128,.037,.055,s*17)
    b(brass,s*.075,.126,.014,.13,.017,.039,s*17)
    b(iron,s*.14,.146,0,.036,.063,.054,s*14)
    b(brass,s*.14,.169,0,.037,.02,.059,s*14)
forged_edge([(0,.11,.052,.019),(0,.183,.063,.019),(0,.222,.054,.017),
             (.014,.507,.047,.014),(.048,.629,.03,.009),(.076,.708,.0002,.0001)])
b(trim, 0,.129,.023,.092,.091,.022,45)
gemstone(0,.132,.037,.053)
for i in range(3):
    b(jade,i*.0016,.23+.027*i,.019,.009,.009,.002,45)
export("fp_road_knife")

grip(.31)
for i in range(7):
    cone(teal if i%2 else bronze,0,.142+i*.031,0,.054,.019,1)
forged_edge([(0,.321,.026,.015),(0,.434,.079,.02),(0,.519,.045,.014),
             (0,.755,.0001,.0001)])
for s in [-1,1]:
    cone(brass,s*.059,.412,0,.045,.179,0,-s*22,5)
gemstone(0,.412,.018,.039)
export("fp_relay_pike")

grip(.354)
cone(plate,0,.23,0,.065,.24,1)
for y in [.137,.19,.31]:
    cone(brass,0,y,0,.074,.023,1)
b(iron,0,.427,0,.339,.187,.146)
for s in [-1,1]:
    b(trim,s*.151,.427,0,.068,.218,.184)
    b(plate,s*.183,.427,0,.029,.228,.19)
    b(brass,s*.111,.427,0,.028,.202,.182)
    for t in [-1,1]:
        disc(silver,s*.079,.427+.064*t,.076,.019,.012,6)
gemstone(0,.427,.083,.083,flame)
export("fp_breaker_maul")

grip(.05)
for s in [-1,1]:
    b(iron,s*.048,.369,0,.06,.494,.065)
    b(brass,s*.078,.362,0,.013,.487,.062)
    b(jade,s*.035,.379,.035,.01,.455,.009)
    b(teal,s*.045,.661,0,.052,.156,.057,-s*27)
    b(brass,s*.104,.14,0,.041,.173,.064,s*64)
b(jade,0,.423,0,.023,.575,.033)
b(iron,0,.145,0,.151,.151,.076,45)
gemstone(0,.145,.038,.089,flame)
export("fp_arclight")

# Leather glove, four curled fingers, overlapping thumb, knuckle guards.
rock(cord,.023,-.01,.023,.153,.191,.151)
for i in range(4):
    y=.051-i*.034
    rock(leather,-.017,y,.005,.119,.054,.109)
    rock('854935',-.045,y,.02,.054,.05,.069)
    rock(iron,.039,y,.059,.056,.037,.055)
    rock(bronze,.039,y,.081,.024,.025,.022)
rock(leather,-.008,.023,.063,.099,.068,.067,26)
rock('ab6442',-.051,.039,.065,.047,.064,.05,-32)
b(bronze,.067,.002,.033,.042,.133,.038,9)
export('fp_glove')

# The local +Y axis runs from the wrist back to the elbow.
cone(wrap,0,.226,0,.11,.458,1.89,0,12)
cone(leather,0,.133,0,.128,.241,1.29,0,12)
for y,w in [(.027,.156),(.061,.149),(.201,.172),(.236,.19)]:
    cone(iron,0,y,0,w,.034,1,0,12)
    cone(brass,0,y+.003,0,w+.006,.011,1,0,12)
for i in range(12):
    a=tau*i/12
    rock(brass,.083*sin(a),.143,.083*cos(a),.017,.017,.017)
for i in range(5):
    cone(teal if i%2 else trim,0,.276+i*.04,0,.178+i*.012,.039,1,0,12)
export('fp_bracer')

# Salvaged highway steel and enamel, visible from the inside of the buckler.
disc(iron,0,0,0,.534,.048,20)
disc(bronze,0,0,.024,.523,.019,20)
disc(brass,0,0,.035,.49,.011,20)
disc(trim,0,0,.042,.472,.013,20)
disc(wrap,0,0,.047,.433,.013,20)
for i in range(20):
    a=tau*i/20
    disc(iron,.246*sin(a),.246*cos(a),.037,.016,.012,6)
    if i%5==0:
        continue
    b(teal,.175*sin(a),.175*cos(a),.054,.006,.06,.006,math.degrees(a))
for i in range(4):
    a=tau*i/4
    b(bronze,.15*sin(a),.15*cos(a),.061,.045,.148,.021,math.degrees(a))
    b(brass,.176*sin(a),.176*cos(a),.071,.025,.084,.013,math.degrees(a))
    disc(jade,.142*sin(a),.142*cos(a),.073,.021,.012,6)
disc(brass,0,0,.062,.226,.035)
disc(iron,0,0,.086,.201,.049)
gemstone(0,0,.111,.095)
export("fp_buckler")

# Dashboard, glowing gauges and worn A-pillars, in driver camera space.
b(trim,0,-.435,-.648,1.76,.36,.48)
b(wrap,0,-.231,-.72,1.65,.049,.27)
b(iron,0,-.246,-.555,.67,.17,.088)
for i in [-1,0,1]:
    x=.183*i
    disc(brass,x,-.245,-.491,.145,.028,20)
    disc(trim,x,-.245,-.475,.127,.012,20)
    for j in range(9):
        a=(j-4)*.48
        b(flame if j>6 else jade,x+.049*sin(a),-.245+.049*cos(a),-.466,.004,.01,.005,math.degrees(a))
    b(sun,x,-.241,-.46,.005,.065,.005,35*i-26)
for s in [-1,1]:
    b(trim,.68*s,.07,-.65,.08,1.21,.12,-s*14)
    b(bronze,.681*s,.07,-.58,.013,1.21,.02,-s*14)
    b(iron,s*.464,-.241,-.539,.192,.078,.064)
    for t in range(7):
        b(trim,s*.464-.072+t*.024,-.241,-.505,.012,.062,.01)
b(trim,0,.437,-.674,1.5,.098,.086)
b(leather,.29,.333,-.58,.006,.216,.006)
gemstone(.29,.213,-.58,.045)
export('fp_cab')

# Distant sawtooth ranges. Keep the nearest slope outside the entire driveable land.
vertices, faces, colors = [], [], []
for layer, radius in enumerate([157, 222, 295]):
    n=76
    for i in range(n):
        a=i/n*tau
        h = 16+12*layer+r(-5,5)+15*abs(sin(a*4+.86*layer))+(i%2)*r(4,22)
        start = len(vertices)
        for ring,(level,span) in enumerate([(-22, radius-20),(h*.54,radius-3),(h,radius+12)]):
            shift = a+r(-.012,.012)
            vertices.append((span*sin(shift),level,span*cos(shift)))
        prev = start-3 if i>0 else start+3*(n-1)
        for j in range(2):
            v, w = start+j,prev+j
            faces.extend([(w,w+1,v),(v,w+1,v+1)])
            palette = ['474b5b','5f5261','665965','62505b'] if layer==0 else ['72778c','7d7487','837580']
            if layer==2 and j:
                palette = ['aaa6aa','b9b5b3','d4cdbe']
            colors.extend([pick(palette),pick(palette)])
custom_mesh("Escarpment", vertices, faces, colors)
for i in range(57):
    a=i*tau/57
    x,z=144*sin(a),144*cos(a)
    width=r(8,24)
    rock(pick(['63444a','614650','4c4354']),x,2,z,width,r(13,27),width)
export("distant_ridge")

# Empty city blocks in small clusters beyond the playable boundary.
for group in range(8):
    a=tau*group/8+.165
    for j in range(6):
        turn=a+r(-.137,.137)
        span=r(131,143)
        x,z=span*sin(turn),span*cos(turn)
        w,h,d=r(4,8),r(11,26),r(4,8)
        b(pick(['534854','424250','4a4951']),x,h/2-1,z,w,h,d)
        b(trim,x,h,z,w*.76,2.27,d*.68)
        if j%2==0:
            b(trim,x,h+3,z,.42,5,.42)
            b('ff7854!',x,h+5.57,z,.49,.36,.49)
        for floor in range(3):
            b('695d63',x,h-3-floor*2.38,z,w+.06,.37,d+.06)
export("silent_city")

# A cloud bank, repeated well above the terrain.
for i in range(18):
    rock(pick(['e8dfce','eee8d8','f3e4cc']), r(-16,16), r(-.2,2.6),r(-4,4),
         r(9,24),r(3,9),r(7,12))
export("cirrus")
