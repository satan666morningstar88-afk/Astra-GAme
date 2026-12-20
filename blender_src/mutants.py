"""Mutated fauna guarding the overgrown streets."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from geometry import b, cone, rock, export, dark, gold, glow, ink, cyan, red, stone

bone, rust, slate = 'f4e1b9', 'b7442a', '404761'
fire, violet, acid = 'ff5c29!', 'd274ff!', 'bef644!'

# Kiln Row. A crab protects its core with rusty overlapping plates.
rock(ink, 0, .71, 0, 2.19, 1.24, 1.91)
for i in range(3):
    rock(rust if i%2 else '862d29', 0, 1.132, -.534+i*.507, 2.133-i*.118, .867, .929)
    cone(bone, 0, 1.6, -.54+i*.47, .182, .392)
for s in [-1, 1]:
    for i in range(3):
        z = -.67+i*.464
        b(slate, s*.948, .693, z, .616, .174, .252, s*26)
        b(rust, s*1.324, .453, z, .193, .854, .221, s*26)
    rock(rust, s*.995, .906, .849, .742, .871, 1.107)
    rock(gold, s*.779, .939, 1.216, .277, .311, .587)
    rock(ink, s*.362, 1.069, .772, .541, .476, .336)
    b(fire, s*.334, 1.083, .923, .224, .124, .098, s*23)
b(glow, 0, .68, .89, .245, .245, .1, 45)
export('slag_crab')

# Northstar. Free-floating porcelain shards held together by a magnetic storm.
rock('423d72', 0, 1.42, 0, 1.21, 1.698, .945)
rock(violet, 0, 1.48, .302, .72, .86, .561)
rock('6558ac', 0, 2.101, 0, 1.036, .946, .872)
b(ink, 0, 2.039, .342, .765, .236, .108)
b(cyan, 0, 2.031, .401, .502, .084, .076)
for s in [-1,1]:
    cone('a8c9ea', s*.555, 2.37, 0, .26, .966, 0, -s*27, 5)
    for i in range(4):
        rock(['645ea7','9cbeda','b8d3de','614f97'][i],
             s*(.79+.092*i), 1.946-i*.35, .11*i, .53, .641, .546, 27*s)
    cone(violet, s*1.11, .629, .458, .312, .467, 0, 180, 4)
    rock(cyan, s*.284, .63, .045, .164, .517, .179, s*24)
cone('8a77b6', 0, .577, 0, .566, .785, 0, 180, 6)
export('flux_wraith')

# Mossbank. A hooked proboscis beneath a pair of luminous folded wings.
rock('38674b', 0, 1.41, -.421, .84, .881, 1.82)
for i in range(3):
    rock(acid, 0, 1.615, -.425-i*.248, .716-i*.108, .433, .229)
rock(ink, 0, 1.354, .378, 1.014, .864, .932)
cone(bone, 0, 1.001, .769, .173, .818, 0, 180, 5)
for s in [-1,1]:
    rock(fire, s*.283, 1.468, .685, .422, .419, .435)
    for i in range(2):
        rock('3d6758', s*(.873+.14*i), 1.957, .02-.656*i, 1.011, 1.819, .374, -s*54)
        rock('97cd68', s*(.985+.14*i), 2.081, .142-.656*i, .64, 1.287, .28, -s*54)
        rock(acid, s*(1.277+.101*i), 2.311, .225-.656*i, .217, .359, .18, -s*54)
    b(ink, s*.244, 1.861, .4, .062, .621, .06, -s*31)
    for i in range(3):
        b(ink, s*.433, .881, .128-i*.361, .088, .918, .109, s*26)
        cone(red, s*.6, .486, .148-i*.361, .149, .285, 0, 180)
export('bloodwing')

# Dry Wells. Low, heavy mutant boar with twin tusks and a spined ridge.
rock('4e313c', 0, .983, -.272, 1.81, 1.761, 2.17)
rock('9a4736', 0, 1.024, .423, 1.75, 1.56, 1.575)
rock(ink, 0, .811, 1.004, 1.19, .779, 1.019)
b('c16448', 0, .781, 1.446, .652, .36, .194)
for s in [-1, 1]:
    b(ink, s*.17, .813, 1.549, .113, .139, .03)
    rock(glow, s*.409, 1.194, 1.042, .276, .217, .226)
    cone(bone, s*.605, 1.099, 1.221, .294, .981, 0, -s*19, 6)
    cone('50263b', s*.677, 1.564, .403, .372, .703, 0, -s*27, 5)
    for z in [-.622,.537]:
        b(ink, s*.532, .447, z, .386, .83, .489)
        b(gold, s*.532, .367, z, .41, .114, .512)
for i in range(6):
    cone(fire if i%2 else red, 0, 1.53+i*.079, -1.031+.272*i, .386, .886, 0, 0, 5)
export('razorback')
