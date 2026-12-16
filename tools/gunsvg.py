#!/usr/bin/env python3
"""Side drawings of the boat's two weapons for the manual (SVG), in the
style of shipsvg.py: QF 12-pounder 12 cwt deck gun on its submarine
mounting and the .303 Lewis gun on its bridge pintle.  Units in metres,
x to the right (muzzle), y up from the deck."""
import math
import os

OUT = os.path.join(os.path.dirname(__file__), '..', 'docs', 'img', 'ships')
STEEL = '#5b6670'; LIGHT = '#8a96a0'; DARK = '#2c3338'; PALE = '#b9c2c9'
WOOD = '#8a5a34'; DECKC = '#6e655a'; BG = '#eef3f7'; LINE = '#1d2226'


class Pic:
    def __init__(self, x0, x1, y0, y1, width):
        self.x0, self.x1, self.y0, self.y1 = x0, x1, y0, y1
        self.k = width / (x1 - x0)
        self.o = []

    def T(self, x, y):
        return (x - self.x0) * self.k, (self.y1 - y) * self.k

    def poly(self, pts, col, sw=0.8):
        s = ' '.join('%.1f,%.1f' % self.T(*p) for p in pts)
        self.o.append('<polygon points="%s" fill="%s" stroke="%s" stroke-width="%.1f"/>' % (s, col, LINE, sw))

    def rot(self, pts, cx, cy, a):
        c, s = math.cos(a), math.sin(a)
        return [(cx + (x - cx) * c - (y - cy) * s, cy + (x - cx) * s + (y - cy) * c) for x, y in pts]

    def rect(self, x0, y0, x1, y1, col, a=0.0, cx=0.0, cy=0.0):
        self.poly(self.rot([(x0, y0), (x0, y1), (x1, y1), (x1, y0)], cx, cy, a), col)

    def circle(self, x, y, r, col, fill='none', sw=1.2):
        px, py = self.T(x, y)
        self.o.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" stroke="%s" stroke-width="%.1f"/>' % (px, py, r * self.k, fill, col, sw))

    def line(self, x0, y0, x1, y1, col=DARK, w=1.2):
        a, b = self.T(x0, y0)
        c, d = self.T(x1, y1)
        self.o.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-width="%.1f" stroke-linecap="round"/>' % (a, b, c, d, col, w))

    def save(self, name, bar=1.0, label='1 m'):
        W = (self.x1 - self.x0) * self.k
        H = (self.y1 - self.y0) * self.k
        head = ['<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">' % (W, H, W, H),
                '<rect x="0" y="0" width="%d" height="%d" fill="%s"/>' % (W, H, BG)]
        tail = ['<g font-family="DejaVu Sans,Arial" font-size="11" fill="#fff"><line x1="8" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#fff" stroke-width="2"/>'
                '<text x="%.1f" y="%.1f">%s</text></g>' % (H - 8, 8 + bar * self.k, H - 8, 12 + bar * self.k, H - 4, label), '</svg>']
        with open(os.path.join(OUT, name + '.svg'), 'w') as f:
            f.write('\n'.join(head + self.o + tail))


def gun12():
    """QF 12-pdr 12 cwt (76.2 mm, 40 calibres = 3.05 m barrel) on the
    submarine HA/LA pedestal, forward of the bridge on the casing; no
    shield.  Muzzle to the right (the bow), slight elevation."""
    p = Pic(-1.6, 3.2, -0.55, 2.2, 520)
    # casing (deck) and the hull curve below it
    p.poly([(-1.6, 0.0), (3.2, 0.0), (3.2, -0.55), (-1.6, -0.55)], STEEL)
    for x in (-1.2, -0.6, 0.0, 0.6, 1.2, 1.8, 2.4, 3.0):               # deck slats
        p.line(x, -0.02, x, -0.12, DARK, 0.8)
    p.poly([(-0.55, 0.0), (-0.45, 0.12), (0.55, 0.12), (0.65, 0.0)], DECKC)  # gun platform
    p.poly([(-0.3, 0.12), (-0.18, 1.0), (0.18, 1.0), (0.3, 0.12)], STEEL)    # pedestal
    p.line(-0.25, 0.4, 0.25, 0.4, DARK, 1.0)
    trx, try_ = 0.0, 1.2                                                     # trunnions
    a = math.radians(6)                                                      # elevation
    p.poly([(-0.42, 0.98), (-0.34, 1.18), (0.36, 1.18), (0.42, 0.98)], LIGHT)  # carriage (swivel)
    # layer's shoulder piece and seat at the rear, on the left side
    p.poly([(-0.85, 0.82), (-0.85, 0.9), (-0.45, 0.9), (-0.45, 0.82)], DARK)
    p.line(-0.62, 0.82, -0.36, 0.5, DARK, 1.6)
    p.poly(p.rot([(-1.15, 1.0), (-1.15, 1.32), (-1.02, 1.32), (-0.98, 1.0)], trx, try_, a), DARK)
    # barrel: breech ring, tapering chase, muzzle swell
    p.poly(p.rot([(-0.75, 1.08), (-0.75, 1.36), (-0.35, 1.36), (-0.35, 1.08)], trx, try_, a), STEEL)    # breech
    p.poly(p.rot([(-0.35, 1.12), (-0.35, 1.31), (0.6, 1.29), (2.3, 1.255), (2.3, 1.145), (0.6, 1.11)], trx, try_, a), PALE)
    p.poly(p.rot([(2.3, 1.14), (2.3, 1.26), (2.32, 1.27), (2.32, 1.13)], trx, try_, a), LIGHT)
    # cradle with the recoil cylinder below and the run-out spring case above
    p.poly(p.rot([(-0.3, 1.06), (-0.3, 1.33), (0.85, 1.33), (0.85, 1.06)], trx, try_, a), LIGHT)
    p.poly(p.rot([(-0.2, 0.94), (-0.2, 1.06), (1.15, 1.06), (1.2, 1.0), (1.15, 0.94)], trx, try_, a), STEEL)
    p.poly(p.rot([(-0.15, 1.33), (-0.15, 1.42), (0.95, 1.42), (1.0, 1.375), (0.95, 1.33)], trx, try_, a), STEEL)
    p.circle(trx, try_, 0.05, LINE, DARK)
    # elevating and training handwheels, telescope sight on its bracket
    p.circle(-0.45, 0.72, 0.14, DARK, 'none', 1.6)
    p.line(-0.45, 0.72, -0.25, 0.98, DARK, 1.2)
    p.circle(0.35, 0.62, 0.12, DARK, 'none', 1.6)
    p.line(0.35, 0.62, 0.2, 0.98, DARK, 1.2)
    p.poly(p.rot([(-0.55, 1.5), (-0.55, 1.58), (0.15, 1.58), (0.15, 1.5)], trx, try_, a), DARK)
    p.line(*p.rot([(-0.2, 1.36), (-0.2, 1.5)], trx, try_, a)[0], *p.rot([(-0.2, 1.36), (-0.2, 1.5)], trx, try_, a)[1], DARK, 1.6)
    # ready-use ammunition locker and a 12-pdr round lying on it
    p.poly([(1.6, 0.0), (1.6, 0.42), (2.35, 0.42), (2.35, 0.0)], DECKC)
    p.line(1.62, 0.36, 2.33, 0.36, DARK, 0.8)
    p.poly([(1.72, 0.47), (1.72, 0.55), (2.05, 0.55), (2.05, 0.47)], '#b08d3c')   # brass case
    p.poly([(2.05, 0.47), (2.05, 0.55), (2.2, 0.53), (2.26, 0.51), (2.2, 0.49)], DARK)  # shell
    # guard rail stanchions with the wire
    for x in (-1.45, 2.95):
        p.line(x, 0.0, x, 0.9, DARK, 1.2)
    p.line(-1.45, 0.88, -0.9, 0.88, '#555', 0.8)
    p.line(2.5, 0.88, 2.95, 0.88, '#555', 0.8)
    p.save('gun12pdr', 0.5, '50 cm')


def lewis():
    """.303 Lewis Mk I (1.28 m long, 13 kg): finned aluminium cooling
    radiator in a tube shroud, 47-round pan magazine on top, wooden butt,
    on a pintle mount clamped to the bridge rail."""
    p = Pic(-0.25, 1.45, -0.62, 0.42, 520)
    # bridge front plating and the rail with the pintle post
    p.poly([(-0.25, -0.62), (-0.25, -0.38), (1.45, -0.38), (1.45, -0.62)], STEEL)
    p.line(-0.25, -0.38, 1.45, -0.38, DARK, 1.0)
    p.poly([(0.43, -0.38), (0.43, -0.1), (0.47, -0.06), (0.53, -0.06), (0.57, -0.1), (0.57, -0.38)], LIGHT)  # pintle post
    p.poly([(0.46, -0.06), (0.46, 0.01), (0.56, 0.01), (0.56, -0.06)], DARK)                             # swivel
    y = 0.06                                                                                            # bore axis
    # butt stock (wood) and pistol grip with trigger guard
    p.poly([(-0.2, y - 0.1), (-0.2, y + 0.04), (0.17, y + 0.02), (0.17, y - 0.04), (0.0, y - 0.08)], WOOD)
    p.poly([(0.15, y - 0.03), (0.13, y - 0.16), (0.18, y - 0.17), (0.22, y - 0.03)], WOOD)
    p.circle(0.25, y - 0.07, 0.035, DARK, 'none', 1.4)
    # receiver with the cocking handle slot
    p.poly([(0.15, y - 0.04), (0.15, y + 0.045), (0.5, y + 0.045), (0.5, y - 0.04)], STEEL)
    p.line(0.22, y - 0.0, 0.44, y - 0.0, DARK, 1.0)
    p.poly([(0.36, y - 0.04), (0.36, y - 0.07), (0.39, y - 0.07), (0.39, y - 0.04)], DARK)
    # gas cylinder under the barrel, ahead of the receiver
    p.poly([(0.5, y - 0.055), (0.5, y - 0.025), (1.05, y - 0.025), (1.05, y - 0.055)], DARK)
    # the big radiator shroud with its fins showing at the rear end, then the barrel
    p.poly([(0.5, y - 0.05), (0.5, y + 0.055), (1.02, y + 0.05), (1.1, y + 0.03), (1.1, y - 0.025), (1.02, y - 0.045)], PALE)
    for x in (0.53, 0.56, 0.59, 0.62):
        p.line(x, y - 0.045, x, y + 0.05, LIGHT, 1.0)
    p.poly([(1.1, y - 0.012), (1.1, y + 0.02), (1.24, y + 0.017), (1.24, y - 0.009)], STEEL)   # barrel
    p.poly([(1.21, y + 0.017), (1.21, y + 0.04), (1.225, y + 0.04), (1.225, y + 0.017)], DARK)   # front sight
    # 47-round pan magazine (seen edge-on), centre post, rear sight
    p.poly([(0.18, y + 0.045), (0.18, y + 0.105), (0.5, y + 0.105), (0.5, y + 0.045)], DARK)
    p.line(0.18, y + 0.075, 0.5, y + 0.075, LIGHT, 0.8)
    p.poly([(0.32, y + 0.105), (0.32, y + 0.125), (0.36, y + 0.125), (0.36, y + 0.105)], STEEL)
    p.poly([(0.12, y + 0.04), (0.12, y + 0.09), (0.15, y + 0.09), (0.15, y + 0.04)], DARK)      # rear sight
    # spent-case bag hanging under the receiver
    p.poly([(0.24, y - 0.04), (0.22, y - 0.2), (0.34, y - 0.22), (0.4, y - 0.04)], '#c9c0a8')
    p.save('lewis', 0.2, '20 cm')


gun12()
lewis()
print('ok')
