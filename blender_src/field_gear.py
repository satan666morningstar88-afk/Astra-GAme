"""Weapons in grip space, a roadside lockbox and a scavenger's satchel."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from geometry import b, cone, rock, export, ink, dark, gold, stone, cyan, red, glow, cloth

steel, edge, oxidized = '455869', 'afd5d5', '21898d'


def grip(length):
    cone(ink, 0, length / 2 - .22, 0, .118, length, 1)
    for index in range(4):
        cone(dark, 0, -.14 + .087 * index, 0, .14, .06, .96)
    for y in [-.22, length - .22]:
        cone(gold, 0, y, 0, .164, .082, 1)


grip(.47)
b(ink, 0, .26, 0, .43, .094, .13)
b(steel, 0, .72, 0, .21, .86, .092)
b(edge, .104, .73, 0, .055, .86, .1)
cone(edge, 0, 1.24, 0, .25, .23, 0, 0, 4)
b(gold, 0, .39, .052, .085, .085, .025, 45)
export("road_knife")

grip(1.63)
for y in [.42, .55, 1.24]:
    cone(oxidized, 0, y, 0, .144, .08, 1)
b(red, -.175, 1.33, 0, .38, .11, .045, 15)
b(red, -.146, 1.24, 0, .33, .056, .044, 35)
cone(steel, 0, 1.55, 0, .16, .28, 2.4, 0, 4)
cone(edge, 0, 1.98, 0, .385, .59, 0, 0, 4)
b(cyan, 0, 1.69, .15, .096, .096, .03, 45)
export("relay_pike")

grip(1.34)
b(ink, 0, .98, 0, .89, .47, .395)
for s in [-1, 1]:
    b(steel, s * .425, .98, 0, .215, .555, .475)
    b(gold, s * .28, .98, 0, .073, .494, .415)
    b(edge, s * .542, .98, 0, .058, .454, .37)
    b(red, s * .124, .98, 0, .09, .435, .405, -24)
b(glow, 0, .98, .215, .13, .13, .049, 45)
export("breaker_maul")

grip(.55)
for s in [-1, 1]:
    b(oxidized, s * .104, .968, 0, .119, 1.21, .144)
    b(gold, s * .223, .42, 0, .142, .52, .175, s * 57)
    b(cyan, s * .165, .985, 0, .038, 1.201, .084)
    b(edge, s * .09, 1.705, 0, .125, .347, .116, -s * 26)
b(cyan, 0, 1.072, 0, .074, 1.405, .08)
b(ink, 0, .35, 0, .34, .34, .197, 45)
b(glow, 0, .35, 0, .203, .203, .213, 45)
export("arclight")

# Watertight, reinforced box with a signal lamp, latches and lid rails.
b(ink, 0, .41, 0, 1.66, .8, .984)
b(oxidized, 0, .406, 0, 1.693, .57, 1.02)
b(gold, 0, .737, 0, 1.79, .095, 1.091)
b(steel, 0, .868, 0, 1.754, .18, 1.062)
for s in [-1, 1]:
    b(ink, s * .64, .531, 0, .154, .975, 1.108)
    b(steel, s * .64, .576, .568, .22, .292, .075)
    b(edge, s * .64, .624, .62, .126, .117, .054)
    b(ink, 0, .983, s * .353, 1.39, .077, .075)
    b(gold, s * .166, .98, 0, .137, .046, .485, -30)
b(ink, 0, .54, .567, .44, .28, .12)
b(cyan, 0, .54, .634, .278, .101, .052)
export("lockbox")

rock('b8783c', 0, .307, 0, .955, .791, .738)
b(dark, 0, .284, 0, .713, .43, .539)
b('c78342', 0, .375, 0, .762, .36, .56)
b(cloth, 0, .553, 0, .727, .067, .565)
for s in [-1, 1]:
    b(ink, s * .24, .339, 0, .09, .553, .594)
    b(gold, s * .24, .385, .3, .146, .141, .05)
b(glow, 0, .375, .3, .144, .144, .05, 45)
export("satchel")

# Radio courier. A low cargo clamp leaves the satchel visible in flight.
b(ink, 0, .155, 0, .98, .34, .76)
b(gold, 0, .316, 0, .9, .168, .717)
b(steel, 0, .427, 0, .64, .078, .548)
b(cyan, 0, .204, .391, .55, .095, .048)
for s in [-1, 1]:
    b(edge, 0, .28, 0, 2.42, .086, .102).rotation_euler.z = s * .58
    b(steel, .407 * s, -.18, 0, .09, .453, .484)
    for t in [-1, 1]:
        x, z = s * 1.0, t * .665
        cone(ink, x, .323, z, .777, .132, 1.12, 0, 12)
        cone(oxidized, x, .406, z, .705, .052, 1, 0, 12)
        cone(cyan, x, .23, z, .601, .057, 1)
        cone(ink, x, .45, z, .287, .095, .76)
        cone(glow, x, .516, z, .135, .059, 1)
export("courier")
