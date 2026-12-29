"""Builds PlantCare's Lottie animations from the same drawings as the icon font.

    pip install fonttools skia-pathops
    python anim.py            (writes the .json files next to this script)

Only plain Lottie features are used (shapes, fills, strokes, trim paths and
keyframed transforms), so the files play the same in lottie-web and Flutter.
"""
import json, math, os, sys
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
for f in ('../plant-icons', '../icons'): sys.path.insert(0, os.path.join(HERE, f))
from build import I, CHECK, leaf, ring, star
from fontTools.pens.basePen import BasePen
from fontTools.svgLib.path import parse_path

EASE, LIN, IN, OUT = (.4, 0, .2, 1), (0, 0, 1, 1), (.5, 0, 1, 1), (0, 0, .3, 1)
S = lambda name, part, j=0: I[name][1][part][j]

class Pen(BasePen):
    def __init__(s): super().__init__(None); s.subs = []
    def _moveTo(s, p): s.c = {'v': [p], 'i': [(0, 0)], 'o': [(0, 0)], 'c': False}; s.subs.append(s.c)
    def _lineTo(s, p): s.c['v'].append(p); s.c['i'].append((0, 0)); s.c['o'].append((0, 0))
    def _curveToOne(s, a, b, p):
        v = s.c['v'][-1]; s.c['o'][-1] = (a[0] - v[0], a[1] - v[1])
        s.c['v'].append(p); s.c['i'].append((b[0] - p[0], b[1] - p[1])); s.c['o'].append((0, 0))
    def _closePath(s):
        c = s.c; c['c'] = True
        if len(c['v']) > 1 and math.dist(c['v'][0], c['v'][-1]) < 1e-6:
            c['i'][0] = c['i'][-1]
            for x in 'vio': c[x].pop()

def path(d, k=10, dx=0, dy=0):
    """An SVG path on the icon grid, as Lottie shapes scaled by k and moved by dx, dy."""
    pen = Pen(); parse_path(d, pen)
    f = lambda p, ox=0, oy=0: [round(p[0] * k + ox, 2), round(p[1] * k + oy, 2)]
    return [{'ty': 'sh', 'ks': {'a': 0, 'k': {'c': s['c'], 'v': [f(p, dx, dy) for p in s['v']], 'i': [f(p) for p in s['i']], 'o': [f(p) for p in s['o']]}}} for s in pen.subs]

rgb = lambda h: [round(int(h[i:i + 2], 16) / 255, 4) for i in (1, 3, 5)] + [1]
val = lambda v: {'a': 0, 'k': v}
st = lambda c, w, o=100: {'ty': 'st', 'c': val(rgb(c)), 'o': val(o), 'w': val(w), 'lc': 2, 'lj': 2}
fl = lambda c, o=100: {'ty': 'fl', 'c': val(rgb(c)), 'o': val(o), 'r': 1}

def kf(keys, ease=EASE, pos=False):
    """Keyframes from (frame, value) or (frame, value, ease to the next key)."""
    out = []
    for j, key in enumerate(keys):
        e = key[2] if len(key) > 2 else ease
        v = list(key[1]) if isinstance(key[1], (list, tuple)) else [key[1]]
        d = {'t': key[0], 's': v}
        if j < len(keys) - 1:
            d['o'] = {'x': e[0], 'y': e[1]} if pos else {'x': [e[0]] * len(v), 'y': [e[1]] * len(v)}
            d['i'] = {'x': e[2], 'y': e[3]} if pos else {'x': [e[2]] * len(v), 'y': [e[3]] * len(v)}
        out.append(d)
    return {'a': 1, 'k': out}

pair = lambda v: list(v) if isinstance(v, (list, tuple)) else [v, v]
sc = lambda keys, ease=EASE: kf([(k[0], pair(k[1]) + [100], *k[2:]) for k in keys], ease)
mv = lambda piv, keys, ease=EASE: kf([(k[0], [piv[0] + k[1][0], piv[1] + k[1][1], 0], *k[2:]) for k in keys], ease, pos=True)
wave = lambda n, amp, phase=0, base=0, steps=16: [(round(n * j / steps), round(base + amp * math.sin(2 * math.pi * j / steps + phase), 3), LIN) for j in range(steps + 1)]

def g(shapes, *styles, trim=None, at=None, s=None):
    """A group: shapes, then the styles that paint them. at and s scale it around a point."""
    it = list(shapes)
    if trim: a, b = trim if isinstance(trim, tuple) else (val(0), trim); it.append({'ty': 'tm', 's': a, 'e': b, 'o': val(0), 'm': 1})
    at = at or [0, 0]
    return {'ty': 'gr', 'it': it + list(styles) + [{'ty': 'tr', 'p': val(at), 'a': val(at), 's': s or val([100, 100]), 'r': val(0), 'o': val(100)}]}

def layer(name, groups, piv, p=None, s=None, r=None, o=None):
    return {'ddd': 0, 'ty': 4, 'nm': name, 'sr': 1, 'ao': 0, 'bm': 0, 'st': 0, 'shapes': groups,
            'ks': {'o': o or val(100), 'r': r or val(0), 'p': p or val([*piv, 0]), 'a': val([*piv, 0]), 's': s or val([100, 100, 100])}}

def anim(name, size, n, layers):
    for j, l in enumerate(layers): l.update(ind=j + 1, ip=0, op=n)
    return {'v': '5.9.0', 'fr': 60, 'ip': 0, 'op': n, 'w': size, 'h': size, 'nm': name, 'ddd': 0, 'assets': [], 'layers': layers}

# ---- icons: 240 x 240, one colour, so the app can tint them ----
G, W = '#2E7D52', 18
line = lambda ds, **kw: g([x for d in ds for x in path(d)], st(G, W), **kw)
solid = lambda ds, **kw: g([x for d in ds for x in path(d)], fl(G), **kw)
on = lambda t: kf([(t - 1, 0), (t, 100)])  # hidden until frame t
pop = lambda t, big=114: sc([(t, 0), (t + 18, big), (t + 28, 100)])

def icon_water():  # a drop lands and settles
    piv = (120, 215)
    return anim('icon_water', 240, 90, [
        layer('splash', [line(['M5.2 19.4L3.4 17.4', 'M18.8 19.4L20.6 17.4'])], piv, s=sc([(20, 60), (42, 112)], OUT), o=kf([(19, 0), (22, 100), (30, 100), (44, 0)])),
        layer('shine', [line([S('water', 'D')], trim=kf([(34, 0), (54, 100)]))], piv, o=on(34)),
        layer('drop', [line([S('water', 'S')])], piv, p=mv(piv, [(0, (0, -150), IN), (20, (0, 0))]), o=kf([(0, 0), (8, 100)]),
              s=sc([(20, (100, 100)), (27, (116, 84)), (36, (94, 106)), (46, (100, 100))]))])

def icon_feed():  # two leaves open, then the plant food drops in
    return anim('icon_feed', 240, 90, [
        *[layer('food', [solid([S('feed', 'F', j)])], piv, s=sc([(t, 0), (t + 10, 135), (t + 18, 100)])) for j, (piv, t) in enumerate([((66, 192), 44), ((120, 208), 52), ((174, 192), 60)])],
        layer('left', [line([S('feed', 'S', 1)])], (120, 144), s=pop(22), r=kf([(22, 30), (40, -4), (50, 0)])),
        layer('right', [line([S('feed', 'S', 0)])], (120, 126), s=pop(12), r=kf([(12, -30), (30, 4), (40, 0)])),
        layer('stem', [line([S('feed', 'L')], trim=kf([(0, 0), (18, 100)]))], (120, 150), o=on(1))])

def icon_done():  # the ring draws, the tick follows, both pulse once
    pulse = lambda: sc([(46, 100), (56, 112), (68, 100)])
    return anim('icon_done', 240, 80, [
        layer('tick', [line([CHECK], trim=kf([(26, 0), (46, 100)]))], (120, 120), s=pulse(), o=on(26)),
        layer('ring', [line([S('check_circle', 'S')], trim=kf([(0, 0), (30, 100)]))], (120, 120), s=pulse(), o=on(1))])

def icon_bell():  # rings, then rests: loops
    piv = (120, 45)
    return anim('icon_bell', 240, 120, [
        layer('sound', [line([S('bell', 'L', 2), S('bell', 'L', 3)])], (120, 70), s=sc([(4, 80), (30, 108)], OUT), o=kf([(4, 0), (14, 100), (50, 100), (70, 0)])),
        layer('clapper', [line([S('bell', 'L', 1)])], piv, r=kf([(0, 0), (14, -22), (28, 20), (42, -14), (56, 9), (68, -4), (80, 0), (120, 0)])),
        layer('bell', [line([S('bell', 'S'), S('bell', 'L', 0)])], piv, r=kf([(0, 0), (10, -16), (24, 14), (38, -10), (52, 7), (64, -3), (76, 0), (120, 0)]))])

def icon_sun():  # rays turn and breathe: loops
    return anim('icon_sun', 240, 120, [
        layer('core', [line([S('sun', 'S')])], (120, 120), s=sc([(0, 100), (60, 108), (120, 100)])),
        layer('rays', [solid(I['sun'][1]['F'])], (120, 120), r=kf([(0, 0), (120, 45)], LIN), s=sc([(0, 100), (60, 93), (120, 100)]))])

def icon_grow():  # a sprout comes up: for the empty garden and a new plant
    return anim('icon_grow', 240, 100, [
        layer('left', [line([S('sprout', 'S', 1)])], (120, 140), s=pop(38), r=kf([(38, 40), (58, -5), (68, 0)])),
        layer('right', [line([S('sprout', 'S', 0)])], (120, 120), s=pop(28), r=kf([(28, -40), (48, 5), (58, 0)])),
        layer('stem', [line([S('sprout', 'L', 0)], trim=kf([(10, 0), (34, 100)]))], (120, 200), o=on(10)),
        layer('ground', [line([S('sprout', 'L', 1)], trim=(kf([(0, 50), (16, 0)]), kf([(0, 50), (16, 100)])))], (120, 206))])

# ---- onboarding: 480 x 480, in colour, each one loops ----
def onboarding_welcome():  # the logo's plant sways, gets a drop of water and perks up
    n, L = 240, []
    for x, y, r, t in [(8, 9, 2.6, 96), (40, 7, 2, 116), (42, 31, 1.6, 136)]:
        L.append(layer('sparkle', [g(path(star(x, y, r)), fl('#F5C542'))], (x * 10, y * 10), s=sc([(t, 0), (t + 14, 100), (t + 40, 100), (t + 56, 0)]), r=kf([(t, 0), (t + 56, 90)], LIN)))
    L += [layer('pot', [g(path('M16.4 30V33.4'), st('#FFFFFF', 14, 70)), g(path('M11.6 27H36.4'), st('#C3D3E4', 24)),
                        g(path('M14 35H34V36C34 39.4 31.6 41 28.4 41H19.6C16.4 41 14 39.4 14 36Z'), fl('#4A3341')),
                        g(path('M14 31.5H34V35.2H14Z'), fl('#38A3EA', 80), at=[240, 352], s=kf([(58, [100, 100]), (68, [100, 135]), (90, [100, 100])])),
                        g(path('M13 27H35V36C35 40 32 42 28.5 42H19.5C16 42 13 40 13 36Z'), fl('#DCE8F4'))], (240, 350)),
          layer('drop', [g(path(S('water', 'S'), 3, 264, 0), fl('#38A3EA'))], (300, 36), p=mv((300, 36), [(20, (0, -90), IN), (58, (0, 290))]), o=kf([(19, 0), (24, 100), (58, 100), (59, 0)]))]
    leaves = [((19.5, 27.8), (6.5, 20), 2.8, '#1C6E3E', 2.6, 0), ((28.5, 27.8), (41.5, 20.5), 2.8, '#1C6E3E', 2.6, 1.2),
              ((21.5, 27.8), (11, 11.5), 3.6, '#2C8F49', 2.2, 2.1), ((26.5, 27.8), (37.5, 12), 3.6, '#2C8F49', 2.2, 3.3), ((24, 27.8), (24.6, 7), 4.2, '#4BAE55', 1.8, 4.4)]
    for j, ((bx, by), (tx, ty), b, c, amp, ph) in reversed(list(enumerate(leaves))):
        at = lambda f: f'{bx + (tx - bx) * f:.2f} {by + (ty - by) * f:.2f}'
        L.append(layer('leaf', [g(path(f'M{at(.14)}L{at(.8)}'), st('#D8F09A', 7, 60)), g(path(leaf(bx, by, tx, ty, b)), fl(c))], (bx * 10, by * 10),
                       r=kf(wave(n, amp, ph)), s=sc([(62 + j * 3, 100), (78 + j * 3, 107), (100 + j * 3, 100)])))
    L.append(layer('shadow', [g(path(ring(0, 0, 1), 1, 0, 0), fl('#000000', 10), at=[0, 0], s=val([12000, 1500]))], (0, 0), p=val([240, 434, 0])))
    return anim('onboarding_welcome', 480, n, L)

def onboarding_reminders():  # a bell rings for water, then for plant food
    k, dx, dy, piv = 14, 72, 84, (240, 147)
    b = lambda d: path(d, k, dx, dy)
    badge = lambda c, x, y, t, art: layer('badge', [*art, g(path(ring(0, 0, 1), 46, x, y), fl(c))], (x, y), s=sc([(t, 0), (t + 16, 115), (t + 26, 100), (t + 80, 100), (t + 94, 0)]))
    white = lambda ds, x, y: g([s for d in ds for s in path(d, 3, x - 36, y - 37)], st('#FFFFFF', 6))
    return anim('onboarding_reminders', 480, 240, [
        badge('#2196F3', 372, 150, 30, [white([S('water', 'S')], 372, 150)]),
        badge('#2E7D52', 108, 196, 130, [white(I['feed'][1]['S'] + I['feed'][1]['L'], 108, 200)]),
        layer('sound', [g(b(S('bell', 'L', 2)) + b(S('bell', 'L', 3)), st('#FFA726', 22))], (240, 180), s=sc([(4, 85), (40, 106), (124, 85), (160, 106)], OUT),
              o=kf([(4, 0), (14, 100), (54, 100), (74, 0), (124, 0), (134, 100), (166, 100), (186, 0)])),
        layer('bell', [g(b('M4.2 17.4H19.8') + b(S('bell', 'L', 0)), st('#EF6C00', 24)), g(b(S('bell', 'S')), fl('#FFA726'))], piv,
              r=kf([(0, 0), (10, -14), (24, 12), (38, -9), (52, 6), (64, -3), (76, 0), (120, 0), (130, -10), (144, 8), (158, -5), (170, 3), (180, 0), (240, 0)])),
        layer('clapper', [g(b(ring(12, 19.4, 2.7)), fl('#EF6C00'))], piv,
              r=kf([(0, 0), (14, -20), (28, 18), (42, -13), (56, 8), (68, -4), (80, 0), (120, 0), (134, -14), (148, 11), (162, -7), (174, 4), (184, 0), (240, 0)]))])

def onboarding_private():  # your data circles the phone and stays behind its shield
    n, dots = 240, []
    for a, r, c in [(0, 13, '#2196F3'), (120, 10, '#FFA726'), (240, 12, '#4CAF50')]:
        dots.append(g(path(ring(0, 0, 1), r, 240 + 195 * math.sin(math.radians(a)), 240 - 195 * math.cos(math.radians(a))), fl(c)))
    sh = lambda d: path(d, 7, 156, 165)
    return anim('onboarding_private', 480, n, [
        layer('phone', [g([g(sh(S('privacy', 'C')), fl('#FFFFFF')), g(sh(S('privacy', 'S')), fl('#2E7D52'))], at=[240, 250], s=kf([(0, [100, 100]), (40, [110, 110]), (80, [100, 100]), (120, [100, 100]), (160, [110, 110]), (200, [100, 100])])),
                        g(path('M21.5 9.6H26.5'), st('#2E7D52', 10, 50)),
                        g(path('M17 6H31C33.2 6 35 7.8 35 10V38C35 40.2 33.2 42 31 42H17C14.8 42 13 40.2 13 38V10C13 7.8 14.8 6 17 6Z'), st('#2E7D52', 14), fl('#F7FAF8'))],
              (240, 240), p=kf([(t, [240, 240 + v, 0], e) for t, v, e in wave(n, 6)], pos=True)),
        layer('data', dots, (240, 240), r=kf([(0, 0), (n, 360)], LIN))])

if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else HERE
    for f in (icon_water, icon_feed, icon_done, icon_bell, icon_sun, icon_grow, onboarding_welcome, onboarding_reminders, onboarding_private):
        a = f(); assert all(l['shapes'] for l in a['layers']), a['nm']
        p = os.path.join(out, a['nm'] + '.json'); json.dump(a, open(p, 'w', encoding='utf-8'), separators=(',', ':'))
        print(os.path.getsize(p), a['nm'], f"{a['op'] / 60:.1f}s")
