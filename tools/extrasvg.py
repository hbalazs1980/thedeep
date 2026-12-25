#!/usr/bin/env python3
"""Side drawings for the manual's chapter 14 (SVG, BUILD 299), in the style of shipsvg.py / gunsvg.py:
a small Sicilian sailing schooner (goletta) and a gun of a coast battery in its concrete pit.
Units in metres, x to the right, y up."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gunsvg import Pic, STEEL, LIGHT, DARK, PALE, WOOD, DECKC, LINE

SAIL = '#efe6cf'; SAILD = '#d9ccab'; HULL = '#6b4a30'; STONE = '#b8a98a'; CONC = '#a7a59b'; CONCD = '#86847b'; EARTH = '#8d7a55'; GREEN = '#6f7f4a'


def schooner():
    p = Pic(-24, 24, -4.2, 25, 640)
    # masts, bowsprit (bow to the right)
    p.rect(-6.2, 0, -5.8, 21.5, WOOD); p.rect(5.8, 0, 6.2, 20.5, WOOD)
    p.line(15, 2.6, 22.6, 5.2, WOOD, 4)
    # gaffs and booms, gaff sails, topsails, headsails
    p.poly([(-6.3, 3.6), (-16.8, 3.2), (-14.6, 17.2), (-6.3, 13.6)], SAIL)
    p.poly([(5.7, 3.9), (-4.4, 3.7), (-3.2, 16.6), (5.7, 13.0)], SAIL)
    p.poly([(-6.3, 14.2), (-14.0, 17.6), (-6.3, 21.0)], SAILD)
    p.poly([(5.7, 13.6), (-2.7, 17.0), (5.7, 20.0)], SAILD)
    p.poly([(6.6, 16.8), (15.2, 3.2), (8.2, 3.9)], SAIL)
    p.poly([(6.6, 19.4), (22.2, 5.4), (13.2, 5.0)], SAILD)
    p.line(-6, 3.4, -17.4, 3.0, WOOD, 3); p.line(6, 3.7, -4.8, 3.5, WOOD, 3)
    p.line(-6, 13.4, -14.9, 17.5, WOOD, 3); p.line(6, 12.8, -3.5, 16.9, WOOD, 3)
    # seams of the sails, stays, shrouds
    for a in (-8.6, -11.0, -13.4):
        p.line(a, 3.6, a + 0.5, 14.4 + (-a - 8.6) * 0.42, '#b9ab88', 0.7)
    for a in (3.4, 1.0, -1.6):
        p.line(a, 4.0, a + 0.4, 13.9 + (3.4 - a) * 0.42, '#b9ab88', 0.7)
    p.line(6, 20.4, 22.6, 5.2, w=0.9); p.line(-6, 21.4, 6, 20.4, w=0.9); p.line(-6, 21.4, -17.2, 3.1, w=0.7)
    for m in (-6, 6):
        for a in (-1.4, 1.4):
            p.line(m, 14.5, m + a, 2.4, w=0.8)
    # hull with its sheer, rail, planks, deckhouse, wheel, hatches, a boat
    p.poly([(-17.5, 3.0), (-8, 1.9), (2, 1.7), (10, 2.2), (16.5, 3.4), (14.0, 0.6), (11.5, -2.6), (-12.5, -3.0), (-15.4, -0.6)], HULL)
    p.poly([(-17.5, 3.0), (-8, 1.9), (2, 1.7), (10, 2.2), (16.5, 3.4), (16.3, 2.95), (10, 1.75), (2, 1.25), (-8, 1.45), (-17.3, 2.5)], PALE)
    p.poly([(-15.2, 2.7), (-15.2, 4.4), (-10.6, 4.4), (-10.6, 2.2)], '#c9b48a'); p.rect(-15.5, 4.4, -10.3, 4.7, DARK)
    for a in (-14.2, -12.6):
        p.rect(a, 3.3, a + 0.8, 4.0, DARK)
    p.rect(-3.0, 1.9, 2.6, 2.9, DECKC); p.poly([(8.0, 2.2), (12.6, 2.6), (12.2, 3.5), (8.3, 3.3)], WOOD)
    for a, b in ((-9.4, 2.0), (4.2, 1.8), (7.0, 2.0)):                 # crew
        p.rect(a, b, a + 0.45, b + 1.35, DARK); p.circle(a + 0.22, b + 1.62, 0.26, DARK, DARK)
    p.line(-17.0, 3.0, -17.0, 6.6, WOOD, 1.6)                           # ensign
    p.poly([(-17.0, 6.6), (-17.0, 5.2), (-17.8, 5.2), (-17.8, 6.6)], '#3c8a4a', 0.4); p.poly([(-17.8, 6.6), (-17.8, 5.2), (-18.6, 5.2), (-18.6, 6.6)], '#f4f4f0', 0.4); p.poly([(-18.6, 6.6), (-18.6, 5.2), (-19.4, 5.2), (-19.4, 6.6)], '#b8322c', 0.4)
    water(p, 0)
    p.save('schooner', 5, '5 m')


def water(p, y, x0=None):
    a, b = p.T(p.x0 if x0 is None else x0, y); c, d = p.T(p.x1, p.y0)
    p.o.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="#2f5d8a" fill-opacity="0.72"/>' % (a, b, c - a, d - b))
    p.o.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#9cc3e6" stroke-width="1.5"/>' % (a, b, c, b))


def battery():
    p = Pic(-10.5, 10.5, -4.6, 5.6, 640)
    # the shore: slope down to the sea at the right, terrace, concrete pit with its parapet
    p.poly([(-10.5, 0.9), (-7.4, 0.9), (-7.0, 0), (4.2, 0), (4.9, 0.95), (6.4, 0.95), (7.2, -0.6), (8.1, -1.9), (8.6, -3.4), (10.5, -3.6), (10.5, -4.6), (-10.5, -4.6)], EARTH)
    p.poly([(-7.0, 0), (4.2, 0), (4.2, -0.45), (-7.0, -0.45)], CONC)
    p.poly([(3.7, 0), (3.7, 1.15), (5.6, 1.15), (6.3, 0.3), (6.3, -0.45), (3.7, -0.45)], CONC)
    p.poly([(3.9, 1.15), (4.2, 1.5), (5.2, 1.5), (5.5, 1.15)], '#c8b78c')
    # command post / magazine cut into the hillside
    p.poly([(-10.5, 0.9), (-10.5, 4.0), (-9.6, 4.2), (-6.4, 3.4), (-5.6, 2.5), (-5.6, 0), (-7.0, 0)], CONC)
    p.poly([(-10.5, 4.0), (-9.6, 4.2), (-6.4, 3.4), (-5.6, 2.5), (-6.0, 3.6), (-8.0, 4.7), (-10.5, 4.9)], GREEN)
    p.rect(-9.4, 2.4, -6.6, 2.85, DARK); p.rect(-6.9, 0, -5.9, 1.95, DARK)
    # 102 mm gun: pedestal, cradle, shield, barrel with a stepped jacket, breech, sights
    p.poly([(-1.1, 0), (-0.7, 1.0), (0.7, 1.0), (1.1, 0)], STEEL); p.rect(-1.4, 0, 1.4, 0.16, DARK)
    a = 0.12
    R = lambda x0, y0, x1, y1, c: p.rect(x0, y0, x1, y1, c, a, 0, 1.45)
    R(1.0, 1.36, 3.6, 1.54, LIGHT); R(3.6, 1.38, 3.9, 1.52, LIGHT); R(-0.2, 1.28, 1.6, 1.62, STEEL); R(-1.2, 1.24, -0.2, 1.66, DARK); R(-0.3, 1.62, 1.3, 1.8, PALE)
    p.poly([(0.5, 0.75), (0.95, 0.75), (1.15, 1.5), (0.55, 2.75), (-0.9, 2.95), (-0.9, 2.8), (0.38, 2.55)], LIGHT)
    p.circle(-0.35, 1.0, 0.36, DARK); p.circle(-0.35, 1.0, 0.07, DARK, DARK); p.line(-0.55, 1.95, -0.1, 2.05, DARK, 3)
    # the crew: layer, loader with a shell, an officer with binoculars; ready ammunition
    for x, c in ((-1.65, '#59603f'), (-3.0, '#59603f'), (-4.6, '#4b5136')):
        p.poly([(x - 0.22, 0), (x - 0.26, 1.25), (x + 0.26, 1.25), (x + 0.22, 0)], c); p.circle(x, 1.48, 0.17, LINE, '#d8b48c', 0.8); p.poly([(x - 0.24, 1.52), (x + 0.24, 1.52), (x + 0.15, 1.75), (x - 0.15, 1.75)], c)
    p.line(-1.6, 1.1, -0.75, 1.05, '#59603f', 4); p.rect(-2.8, 0.88, -1.95, 1.06, '#b08a3c'); p.line(-4.5, 1.15, -4.15, 1.5, '#4b5136', 3); p.rect(-4.45, 1.44, -4.05, 1.56, DARK)
    for i in range(5):
        p.rect(1.75 + 0.3 * i, 0.0, 1.95 + 0.3 * i, 0.75, '#b08a3c'); p.poly([(1.75 + 0.3 * i, 0.75), (1.95 + 0.3 * i, 0.75), (1.85 + 0.3 * i, 1.0)], DARK)
    # camouflage net on poles, prickly pears
    p.line(-5.2, 0, -5.2, 3.9, WOOD, 2.4); p.line(3.1, 0, 3.1, 4.3, WOOD, 2.4)
    p.poly([(-6.2, 3.3), (-5.2, 3.95), (-1.2, 3.75), (3.1, 4.35), (4.0, 3.5), (3.1, 4.15), (-1.2, 3.45), (-5.2, 3.7)], GREEN)
    for x, y in ((6.7, -0.1), (7.3, -0.9)):
        for dx, dy in ((0, 0.35), (-0.3, 0.8), (0.32, 0.85), (0.02, 1.2)):
            p.circle(x + dx, y + dy, 0.27, '#4f6236', GREEN, 0.8)
    water(p, -3.2, 8.5)
    p.save('battery', 1, '1 m')


if __name__ == '__main__':
    schooner(); battery()
