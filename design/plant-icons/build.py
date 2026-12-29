"""Draws the PlantCare icons and builds them as three fonts plus a Dart class.

    pip install fonttools skia-pathops
    python build.py            (writes the .ttf files and plant_icons.dart here)

Every icon is drawn once on a 24 x 24 grid:
  S  closed shapes: outlined in Line, filled in Solid, shaded on one side in Shade
  D  lines inside a shape: cut out where the shape is filled
  C  small solid marks inside a shape: cut out where the shape is filled
  L  lines outside any shape
  F  small solid marks outside any shape
  X  lines on top of everything, with a clear gap around them
  H  the area in shade, for shapes where the automatic one is not the obvious one
Add new icons at the END of the list: the position sets the character code.
"""
import math, os, sys
import pathops
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path

n = lambda *v: ' '.join(f'{x:.3f}' for x in v)

# ---- shapes the whole family is made from ----
HALVES = {}  # leaf -> the side of it that lies in shade, right of the midrib
def leaf(x0, y0, x1, y1, b, k=.12):
    """A leaf from its base to its pointed tip; b is how far each side bulges."""
    dx, dy = x1 - x0, y1 - y0
    l = math.hypot(dx, dy); nx, ny = -dy / l * b * 1.33, dx / l * b * 1.33
    p = lambda t, s: (x0 + dx * t + nx * s, y0 + dy * t + ny * s)
    d = f'M{n(x0, y0)}C{n(*p(k, 1))} {n(*p(.68, 1))} {n(x1, y1)}C{n(*p(.68, -1))} {n(*p(k, -1))} {n(x0, y0)}Z'
    s = 1 if (round(nx + ny, 6), nx) > (0, 0) else -1
    HALVES[d] = f'M{n(x0, y0)}C{n(*p(k, s))} {n(*p(.68, s))} {n(x1, y1)}Z'
    return d

def bud(cx, cy, r):
    """A circle whose top right corner is drawn out into a leaf tip."""
    k = r * .5523; t = r * 1.02
    return (f'M{n(cx, cy - r)}C{n(cx + r * .5, cy - r)} {n(cx + r * .78, cy - t)} {n(cx + t, cy - t)}'
            f'C{n(cx + t, cy - r * .78)} {n(cx + r, cy - r * .5)} {n(cx + r, cy)}'
            f'C{n(cx + r, cy + k)} {n(cx + k, cy + r)} {n(cx, cy + r)}C{n(cx - k, cy + r)} {n(cx - r, cy + k)} {n(cx - r, cy)}'
            f'C{n(cx - r, cy - k)} {n(cx - k, cy - r)} {n(cx, cy - r)}Z')

def box(x, y, w, h, R=5, r=.5):
    """A rectangle cut like a leaf: round at two corners, pointed top right, tight bottom left."""
    q = R * .45; s = max(r, R * .36); u = s * .45; X, Y = x + w, y + h
    return (f'M{n(x + R, y)}H{X:.3f}V{Y - R:.3f}C{n(X, Y - q)} {n(X - q, Y)} {n(X - R, Y)}'
            f'H{x + s:.3f}C{n(x + u, Y)} {n(x, Y - u)} {n(x, Y - s)}V{y + R:.3f}C{n(x, y + q)} {n(x + q, y)} {n(x + R, y)}Z')

def ring(cx, cy, r):
    return f'M{n(cx - r, cy)}A{r} {r} 0 1 1 {n(cx + r, cy)}A{r} {r} 0 1 1 {n(cx - r, cy)}Z'

def star(cx, cy, r):
    q = r * .16
    return (f'M{n(cx, cy - r)}Q{n(cx + q, cy - q)} {n(cx + r, cy)}Q{n(cx + q, cy + q)} {n(cx, cy + r)}'
            f'Q{n(cx - q, cy + q)} {n(cx - r, cy)}Q{n(cx - q, cy - q)} {n(cx, cy - r)}Z')

def pot(cx, top, w, h):
    """The glass pot of the PlantCare logo."""
    a, b = cx - w / 2, cx + w / 2; Y = top + h; k = h * .52
    return (f'M{n(a, top)}H{b:.3f}V{top + h - k:.3f}C{n(b, Y - k * .4)} {n(cx + w * .4, Y)} {n(cx + w * .2, Y)}'
            f'H{cx - w * .2:.3f}C{n(cx - w * .4, Y)} {n(a, Y - k * .4)} {n(a, Y - k)}Z')

def cog(cx, cy, r, a, m=8):
    p = [(cx + (r + a * math.cos(m * t)) * math.sin(t), cy - (r + a * math.cos(m * t)) * math.cos(t))
         for t in (i * 2 * math.pi / 96 for i in range(96))]
    return 'M' + 'L'.join(n(*q) for q in p) + 'Z'

CHECK = 'M7.3 12.9C8.8 13.5 9.9 14.6 10.7 16.3C11.9 13.4 13.6 11.1 16.2 9.4'
SICK = leaf(6, 18, 20.4, 3.4, 5.4)

# name: (what it replaces in the app, parts)
I = {
 # care jobs
 'water': ('water_drop', dict(S=['M12.9 2.6C13.6 6.6 18.7 9.4 18.7 14.8A6.7 6.7 0 0 1 5.3 14.8C5.3 9.8 11.2 7.8 12.9 2.6Z'], D=['M8.6 15.6C8.6 13.9 9.3 12.8 10.5 11.7'])),
 'feed': ('grass, 🧪', dict(S=[leaf(12, 12.6, 20, 3.4, 2.7), leaf(12, 14.4, 4.2, 7.6, 2.3)], L=['M12 17.4V12.2'], F=[ring(6.6, 19.2, 1.25), ring(12, 20.8, 1.25), ring(17.4, 19.2, 1.25)])),
 'mist': ('shower', dict(S=[box(8.2, 11, 10.6, 10, 3.4), 'M8.8 3.4H14.6C16.8 3.4 18 5 18.2 7.4H8.8Z'], L=['M13.5 7.6V10.8', 'M10.4 7.6C10.2 8.8 9.6 9.6 8.4 10'], D=['M8.4 15.4C10 14.2 11.6 16.6 13.5 15.4C15.4 14.2 17 16.4 18.6 15.4'], H=['M8.4 15.4C10 14.2 11.6 16.6 13.5 15.4C15.4 14.2 17 16.4 18.6 15.4V24H8.4Z'], F=[ring(5.4, 5.4, 1), ring(2.7, 3.4, 1), ring(2.7, 7.4, 1)])),
 'rotate': ('rotate_right', dict(S=[pot(12, 6.6, 10.4, 8.4), leaf(12, 6.4, 16.2, 1.6, 1.5)], L=['M4 11.6C1.8 13 1.6 14.8 3.4 16.4C5.4 18.2 8.8 19 12.8 19', 'M20 11.6C22 13 22.4 14.6 20.8 16.2C20 17 18.8 17.6 17.4 18.1', 'M10.6 16.2C11.1 17.5 11.9 18.4 13.2 19C11.9 19.6 11.1 20.5 10.6 21.8'])),
 'wipe': ('cleaning_services', dict(S=[leaf(5, 18.6, 17.8, 3.2, 4.4)], D=['M5 18.6L13.4 8.5'], L=['M5 18.6L3 21'], F=[star(18.4, 16.6, 4.2), star(12.8, 20.6, 1.9)])),
 'repot': ('yard', dict(S=[pot(12, 9.6, 7.6, 7), leaf(12, 7, 17.2, 2, 1.7), leaf(12, 8, 7, 3.8, 1.5)], L=['M12 9.4V6.8', 'M3.6 12.6H5V15.4C5 19 7.2 21.2 10 21.2H14C16.8 21.2 19 19 19 15.4V12.6H20.4'])),
 'task': ('task_alt', dict(S=[box(3.4, 3.8, 17.2, 16.8, 5.6)], D=[CHECK])),
 # plants
 'plant': ('local_florist, 🪴', dict(S=[pot(12, 13.2, 12, 8), leaf(12, 13, 12.8, 2.4, 2.1), leaf(10.4, 13, 3.6, 6, 1.8), leaf(13.6, 13, 20.8, 6.6, 1.8)], D=['M6.2 16.4H17.8'], H=['M0 16.4H24V24H0Z'])),
 'leaf': ('eco, 🌿', dict(S=[leaf(6, 18, 20.4, 3.4, 5.2)], D=['M6 18L15 8.6', 'M9.6 14.2V9.8', 'M10.6 13.2H15.2'], L=['M6 18L3.4 20.8'])),
 'sprig': ('🌿', dict(S=[leaf(16, 8, 20.8, 2.6, 1.5), leaf(11, 10.4, 11.6, 3.4, 1.5), leaf(13.4, 12, 20.6, 11.8, 1.5), leaf(7.4, 14, 5, 7.4, 1.4), leaf(9.4, 16, 15.8, 18.2, 1.4)], L=['M3.6 21C6 17 10 13 16 8'])),
 'sprout': ('🌱', dict(S=[leaf(12, 12, 20.4, 4, 2.9), leaf(12, 14, 4, 7.4, 2.4)], L=['M12 20.4V11.8', 'M6.4 20.6H17.6'])),
 'wilted': ('🚨', dict(S=[pot(9.6, 13.6, 11, 7.8), leaf(18.6, 7, 17.4, 16.6, 2.3)], L=['M9.6 13.4V8.4C9.6 5 11.6 3 14.2 3C16.8 3 18.6 4.6 18.6 7.2'])),
 'bloom': ('🌟', dict(S=[leaf(12 + 2.6 * math.sin(a), 8.8 - 2.6 * math.cos(a), 12 + 7.2 * math.sin(a), 8.8 - 7.2 * math.cos(a), 1.9, .3) for a in (math.radians(72 * i) for i in range(5))] + [leaf(12.2, 20.8, 18.8, 17.4, 1.2)], F=[ring(12, 8.8, 1.7)], L=['M12 15.4V21.4'])),
 # actions
 'add': ('add', dict(L=['M12 4.6V19.4', 'M4.6 12H19.4'])),
 'add_plant': ('add (new plant), ✨', dict(S=[leaf(12.2, 8.6, 18.6, 1.8, 1.9)], L=['M12 21V8.4', 'M5 14.6H19'])),
 'remove': ('remove', dict(L=['M4.6 12H19.4'])),
 'close': ('close', dict(L=['M6 5.6C9.2 10 13.6 14.4 18.4 18', 'M18 6C13.6 9.2 9.2 13.6 5.6 18.4'])),
 'check': ('check', dict(L=['M4.4 12.6C6.8 13.6 8.6 15.4 9.8 18.2C11.8 12.8 15 8.8 19.8 5.8'])),
 'check_circle': ('check_circle', dict(S=[bud(11.8, 12.2, 8.9)], D=[CHECK])),
 'back': ('chevron_left, arrow_back', dict(L=['M15 4.6C13.6 8.2 11.4 10.6 8 12C11.4 13.4 13.6 15.8 15 19.4'], rtl=1)),
 'next': ('chevron_right, arrow_forward_ios', dict(L=['M9 4.6C10.4 8.2 12.6 10.6 16 12C12.6 13.4 10.4 15.8 9 19.4'], rtl=1)),
 'search': ('search', dict(S=[bud(10.4, 10.8, 7)], D=['M7 11A3.5 3.5 0 0 1 10.4 7.5'], L=['M15.6 16L20.8 21'])),
 'edit': ('edit', dict(S=['M3.8 20.2L5.2 14.8L14.2 5.8C16.2 3.8 18.4 3.4 20.8 3.2C20.6 5.6 20.2 7.8 18.2 9.8L9.2 18.8Z'], D=['M13 7L17 11'], L=['M14.4 20.6H20.4'], H=['M30 -6L-6 30H60V-6Z'])),
 'delete': ('delete', dict(S=['M6 7.2H18L17.2 17.4C17 19.8 15.8 21 13.6 21H10.4C8.2 21 7 19.8 6.8 17.4Z'], D=['M10.2 11.2V16.8', 'M13.8 11.2V16.8'], H=['M13.8 0H24V24H13.8Z'], L=['M4.2 7H19.8', 'M9 6.8C9.2 4.4 11 3 15 2.8V6.8'])),
 'swap': ('swap_horiz', dict(L=['M4.2 8.4H19.6C17.4 7.6 15.9 6.2 15 4.2', 'M19.8 15.6H4.4C6.6 16.4 8.1 17.8 9 19.8'])),
 'compare': ('before and after handle', dict(L=['M12 3.8V20.2', 'M7.8 7.6C7 9.8 5.6 11.2 3.4 12C5.6 12.8 7 14.2 7.8 16.4', 'M16.2 7.6C17 9.8 18.4 11.2 20.6 12C18.4 12.8 17 14.2 16.2 16.4'])),
 'share': ('share', dict(S=[ring(5.8, 12.4, 2.6), leaf(14, 8.4, 21, 2.8, 2), leaf(14, 16, 21, 21.2, 2)], L=['M8.2 11.2L14 8.4', 'M8.2 13.4L14 16'])),
 # time
 'today': ('today', dict(S=[box(3.4, 5.2, 17.2, 15.6, 5)], D=['M3.4 9.8H20.6', 'M8.6 14.9C9.8 15.3 10.6 16 11.2 17.3C12 15.3 13.4 13.8 15.4 12.8'], L=['M8.4 3V7', 'M15.4 3V7'])),
 'calendar': ('date_range, 📅', dict(S=[box(3.4, 5.2, 17.2, 15.6, 5)], D=['M3.4 9.8H20.6'], C=[ring(8, 13.4, 1.15), ring(12, 13.4, 1.15), ring(16, 13.4, 1.15), ring(8, 17, 1.15), ring(12, 17, 1.15)], L=['M8.4 3V7', 'M15.4 3V7'])),
 'calendar_edit': ('edit_calendar', dict(S=[box(3, 5.2, 16.6, 15.6, 5)], D=['M3 9.8H19.6'], C=[ring(7.4, 13.6, 1.15)], L=['M7.8 3V7', 'M14.6 3V7'], X=['M12.4 21.2L13 18.4L19.4 12C20 11.4 21 11.4 21.6 12C22.2 12.6 22.2 13.6 21.6 14.2L15.2 20.6Z'])),
 'clock': ('access_time, ⏰', dict(S=[bud(11.8, 12.2, 8.9)], D=['M11.8 7.4V12.6L15.2 14.8'])),
 'history': ('history', dict(L=['M4.4 8.8C5.8 5.6 8.8 3.4 12.4 3.4C15.8 3.4 18.2 3.3 20.8 3.2C20.8 5.8 20.7 8.6 20.7 12A8.6 8.6 0 0 1 3.6 13.6', 'M3.6 4.2C3.6 5.9 3.8 7.4 4.3 9C6 9.2 7.4 9.2 9 8.8', 'M12.2 8V12.4L15.4 14.4'])),
 'repeat': ('🔁', dict(L=['M3.8 11.4C3.8 7.8 6 5.8 9.4 5.8H19.6C17.8 5.2 16.6 4.2 15.8 2.6', 'M19.6 5.8C17.8 6.4 16.6 7.4 15.8 9', 'M20.2 12.6C20.2 16.2 18 18.2 14.6 18.2H4.4C6.2 17.6 7.4 16.6 8.2 15', 'M4.4 18.2C6.2 18.8 7.4 19.8 8.2 21.4'])),
 'schedule': ('📋', dict(S=[box(4.2, 4.6, 15.6, 16.4, 4.8)], C=['M9 2.8H15.6V5C15.6 6.4 14.8 7.2 13.4 7.2H9Z'], D=['M8.2 11.8H15.8', 'M8.2 16H13'])),
 # messages
 'bell': ('notifications_active, 🔔', dict(S=['M12 5C8.6 5 6.8 7.4 6.8 11C6.8 14.2 5.8 15.8 4.2 17.4H19.8C18.2 15.8 17.2 14.2 17.2 11C17.2 7.4 15.4 5 12 5Z'], L=['M12 4.8C12 3.4 12.8 2.4 14.6 2.2', 'M9.6 20.2A2.6 2.6 0 0 0 14.4 20.2', 'M2.8 9.4C2.9 7.4 3.6 5.8 4.8 4.4', 'M21.2 9.4C21.1 7.4 20.4 5.8 19.2 4.4'])),
 'bell_off': ('notifications_off, 🔕', dict(S=['M12 5C8.6 5 6.8 7.4 6.8 11C6.8 14.2 5.8 15.8 4.2 17.4H19.8C18.2 15.8 17.2 14.2 17.2 11C17.2 7.4 15.4 5 12 5Z'], L=['M12 4.8C12 3.4 12.8 2.4 14.6 2.2', 'M9.6 20.2A2.6 2.6 0 0 0 14.4 20.2'], X=['M3.6 3.2L20.6 20.8'])),
 'warning': ('warning_amber', dict(S=['M12.4 2.8C14 8 17.4 12 20.6 16.2C22.4 18.6 21.2 20.8 18.6 20.8H5.4C2.8 20.8 1.6 18.6 3.4 16.2C6.6 12 10.8 8.2 12.4 2.8Z'], D=['M12 10.6V14.4'], C=[ring(12, 17.6, 1.15)])),
 'info': ('info', dict(S=[bud(11.8, 12.2, 8.9)], D=['M11.8 11.8V16.6'], C=[ring(11.8, 8.3, 1.2)])),
 'heart': ('favorite, ❤️', dict(S=['M12 20.8C6.8 17 3 13.6 3 9.2C3 6.2 5.2 4.2 7.8 4.2C9.8 4.2 11.3 5.4 12 7.2C13.4 4.6 16.4 3.3 21 3.4C21.4 10.6 18.6 16 12 20.8Z'], D=['M12.4 16.4C13.4 12.8 15 10 17.4 7.4'], H=['M12 20.8L12.4 16.4C13.4 12.8 15 10 17.4 7.4L21 3.4H30V24H12Z'])),
 # facts
 'sun': ('wb_sunny, light_mode, ☀️', dict(S=[ring(12, 12, 4.1)], F=[leaf(12 + 6.5 * math.sin(a), 12 - 6.5 * math.cos(a), 12 + 10.4 * math.sin(a), 12 - 10.4 * math.cos(a), 1.15) for a in (math.radians(45 * i) for i in range(8))])),
 'moon': ('dark_mode', dict(S=['M10.4 3.2C8 9 13 15.8 20.8 14.2C19.6 18.2 16.2 20.8 12.2 20.8C7.2 20.8 3.2 17 3.2 12.2C3.2 7.8 6.2 4 10.4 3.2Z'], F=[star(17.4, 6.8, 3.6)])),
 'paw': ('pets', dict(S=['M12 12.6C9.4 12.6 6.2 15.4 6.2 18C6.2 19.8 7.4 20.8 9 20.8C10.3 20.8 10.9 20.2 12 20.2C13.1 20.2 13.7 20.8 15 20.8C16.6 20.8 17.8 19.8 17.8 18C17.8 15.4 14.6 12.6 12 12.6Z'], F=[leaf(5.2, 14, 2.6, 8.4, 1.5), leaf(9.6, 9.8, 7.8, 3, 1.6), leaf(14.4, 9.8, 16.2, 3, 1.6), leaf(18.8, 14, 21.4, 8.4, 1.5)])),
 'paw_off': ('warning_amber (pets)', dict(S=['M12 12.6C9.4 12.6 6.2 15.4 6.2 18C6.2 19.8 7.4 20.8 9 20.8C10.3 20.8 10.9 20.2 12 20.2C13.1 20.2 13.7 20.8 15 20.8C16.6 20.8 17.8 19.8 17.8 18C17.8 15.4 14.6 12.6 12 12.6Z'], F=[leaf(5.2, 14, 2.6, 8.4, 1.5), leaf(9.6, 9.8, 7.8, 3, 1.6), leaf(14.4, 9.8, 16.2, 3, 1.6), leaf(18.8, 14, 21.4, 8.4, 1.5)], X=['M3.6 3.2L20.6 20.8'])),
 'thermometer': ('🌡️', dict(S=['M7.4 13V6C7.4 4.2 8.4 3 10 3C11 3 11.8 3 12.6 2.8V13A4.9 4.9 0 1 1 7.4 13Z'], D=['M10 16.4V8.4'], C=[ring(10, 16.9, 2)], L=['M16.4 5.4H20.4', 'M16.4 9.4H19'])),
 'bug': ('pests', dict(S=['M12 8.4C15 8.4 16.8 10.8 16.8 14C16.8 17.8 14.8 20.8 12 20.8C9.2 20.8 7.2 17.8 7.2 14C7.2 10.8 9 8.4 12 8.4Z'], D=['M12 8.4V20.8'], H=['M12 0H24V24H12Z'], L=['M9.2 8.6C9.2 6.6 10.2 5.4 12 5.4C13.8 5.4 14.8 6.6 14.8 8.6', 'M9.8 5.2L8 2.8', 'M14.2 5.2L16 2.8', 'M7 14H3.4', 'M17 14H20.6', 'M7.8 10.6L4.4 8.6', 'M16.2 10.6L19.6 8.6', 'M8 17.8L4.8 20', 'M16 17.8L19.2 20'])),
 'tip': ('lightbulb, 💡', dict(S=['M9 17.4C9 15.2 5.4 13.8 5.4 9.4C5.4 5.6 8.2 3 12 3C14.4 3 16.6 2.9 18.6 2.8V9.4C18.6 13.8 15 15.2 15 17.4Z'], D=['M12 17.4V11', 'M12 12.6C12.2 10.4 13.2 9.2 15.2 8.6', 'M12 13.8C11.6 12 10.6 11 8.8 10.6'], L=['M9.8 20.8H14.2'])),
 # pages
 'doctor': ('medical_services', dict(S=[leaf(18.8, 14.2, 20.6, 6.6, 2.1)], L=['M6 3H4V8.2A5 5 0 0 0 14 8.2V3H12', 'M9 13.4V15.8A5 5 0 0 0 18.8 15.8V14'])),
 'holiday': ('luggage', dict(S=[box(3.2, 7.4, 17.6, 13, 4.6)], L=['M8.6 7.2V5.8C8.6 4 9.6 3 11.4 3H15.4V7.2'], C=[leaf(9.4, 17.2, 15.4, 10.2, 2.3)])),
 'library': ('menu_book', dict(S=['M12 20.8C9.8 19 6.8 18.4 3 18.6V8C6.8 7.8 9.8 8.6 12 10.4Z', 'M12 20.8C14.2 19 17.2 18.4 21 18.6V8C17.2 7.8 14.2 8.6 12 10.4Z'], L=['M12 10.4V6'], F=[leaf(12, 7, 17.2, 2.2, 1.5), leaf(12, 7.6, 7.4, 3.8, 1.3)])),
 'camera': ('photo_camera, 📷', dict(S=[box(2.8, 7, 18.4, 13.4, 4.8)], D=[ring(12, 13.6, 3.5)], L=['M8 6.8L9.4 3.8H15.2L16 6.8'])),
 'add_photo': ('add_a_photo', dict(S=['M7.4 8.2H19.4V16C19.4 19 17.8 20.8 14.8 20.8H4.4C3.2 20.8 2.4 20 2.4 18.8V13C2.4 10 4.2 8.2 7.4 8.2Z'], D=[ring(10.9, 14.4, 3.2)], L=['M7.4 8L8.6 5.2H13'], X=['M18.8 2.2V9.4', 'M15.2 5.8H22.4'])),
 'gallery': ('photo_library', dict(S=[box(6.6, 3, 14.4, 13.6, 4.4)], D=['M6.8 14C8.8 10.4 10.8 10.4 12.8 12.8C14.6 11 17 11.2 20.8 14.6'], C=[ring(16.2, 7.2, 1.3)], H=['M6.8 14C8.8 10.4 10.8 10.4 12.8 12.8C14.6 11 17 11.2 20.8 14.6V24H6.8Z'], L=['M3 8V16C3 19.2 4.8 21 8 21H16.4'])),
 'photo_broken': ('broken_image', dict(S=['M9.8 4.2H8.4C5 4.2 3 6.2 3 9.6V18C3 19.2 3.8 20 5 20H9.2L7.8 15.8L10.6 12.2L8 8.2Z', 'M13.8 4.2H21V14.4C21 17.8 19 20 15.6 20H13L11.8 16.2L14.8 12.2L12 8.2Z'], C=[ring(17, 8.4, 1.3)])),
 'name_tag': ('badge', dict(S=[box(3.4, 3.2, 17.2, 10.2, 4)], D=['M7.6 8.3H16.4'], L=['M12 13.6V20.8', 'M6.6 20.8H17.4'])),
 'backup': ('save', dict(S=['M3.6 13.2H20.4V14.6C20.4 18.8 18 21.2 14.6 21.2H9.4C6 21.2 3.6 18.8 3.6 14.6Z'], L=['M12 2.8V9.8', 'M8.4 6.8C10.2 7.4 11.4 8.4 12 10.2C12.6 8.4 13.8 7.4 15.6 6.8'], D=['M4 16.6H20'], H=['M0 16.6H24V24H0Z'])),
 'file_up': ('upload_file', dict(S=['M9.4 3H14L19.4 8.4V16C19.4 19.2 17.8 21 14.6 21H6.2C5.2 21 4.6 20.4 4.6 19.4V7.8C4.6 4.8 6.4 3 9.4 3Z'], D=['M12 17.6V11', 'M8.8 13.6C10.4 13 11.5 12.1 12 10.6C12.5 12.1 13.6 13 15.2 13.6'])),
 'restore': ('restore', dict(S=[leaf(12.2, 13, 17, 7.6, 1.7), leaf(12.2, 14.4, 7.6, 10.8, 1.3)], L=['M4.4 8.8C5.8 5.6 8.8 3.4 12.4 3.4C15.8 3.4 18.2 3.3 20.8 3.2C20.8 5.8 20.7 8.6 20.7 12A8.6 8.6 0 0 1 3.6 13.6', 'M3.6 4.2C3.6 5.9 3.8 7.4 4.3 9C6 9.2 7.4 9.2 9 8.8', 'M12.2 17.4V13'])),
 # settings
 'settings': ('settings, ⚙️', dict(S=[cog(12, 12, 8.4, 1.15)], D=[ring(12, 12, 3.1)])),
 'palette': ('palette', dict(S=['M12 3.2C7 3.2 3 7 3 12C3 17 7 20.8 11.8 20.8C13.8 20.8 14.4 19.6 13.8 18.2C13.2 16.6 14 15.2 16 15.2H17.4C19.8 15.2 21 13.8 21 11.4V3.2Z'], C=[ring(7.4, 12.6, 1.35), ring(9.2, 8.2, 1.35), ring(14.4, 7.6, 1.35)])),
 'translate': ('translate', dict(L=['M11 2.8L5.6 5L9.8 8C11.6 9.4 11 11.8 8.6 11.8H5.4C3.4 11.8 2.6 10.6 2.8 8.6', 'M12 20.8L16.6 10L21.2 20.8', 'M13.6 17.4H19.6'])),
 'language': ('language', dict(S=[bud(11.8, 12.2, 8.9)], D=['M2.9 12.2H20.7', 'M11.8 3.3C7.6 8 7.6 16.4 11.8 21.1', 'M11.8 3.3C16 8 16 16.4 11.8 21.1'], H=['M14.95 12.2C14.95 15.4 13.9 18.8 11.8 21.1L30 30V12.2Z'])),
 'privacy': ('privacy_tip', dict(S=['M12 2.8C14.2 4.8 16.8 5.6 19.8 5.8V11.4C19.8 16 17 19.4 12 21.4C7 19.4 4.2 16 4.2 11.4V5.8C7.2 5.6 9.8 4.8 12 2.8Z'], C=[leaf(9, 16, 15, 8, 2.3)])),
 'widget': ('widgets', dict(S=[box(3.2, 3.2, 7.4, 7.4, 2.8), leaf(14, 10, 20.8, 2.8, 2.6), box(3.2, 13.4, 7.4, 7.4, 2.8), box(13.4, 13.4, 7.4, 7.4, 2.8)])),
 'chart': ('📊', dict(S=[leaf(6, 16.6, 6.4, 10.2, 1.4), leaf(12, 13, 12.4, 6.4, 1.4), leaf(18, 9.4, 18.4, 2.6, 1.4)], L=['M3.4 20.8H20.6', 'M6 20.6V16.4', 'M12 20.6V12.8', 'M18 20.6V9.2'])),
 'garden': ('grid of plants', dict(S=[pot(7, 13.8, 7.2, 6.4), pot(17, 13.8, 7.2, 6.4), leaf(6.8, 13.6, 8.4, 2.6, 2.4), leaf(16.8, 13.6, 18.6, 6, 2.1)], L=['M2.8 21.4H21.2'])),
 # plant doctor signs
 'sign_yellow': ('yellow leaves', dict(S=[SICK], D=['M6 18L16.6 7.2'], C=[ring(9.4, 11, 1.3), ring(14.4, 12.6, 1.5), ring(11, 16.2, 1.1)], L=['M6 18L3.4 20.8'])),
 'sign_brown': ('brown tips', dict(S=[SICK], C=[(SICK, 'M10.4 3.4C13 5 12.8 7.6 15 8.4C17.2 9.2 17.8 12 20.8 13.6H26V-2H10Z')], D=['M6 18L11.6 12.2'], L=['M6 18L3.4 20.8'])),
 'sign_droop': ('drooping', dict(S=[leaf(17.4, 7.6, 14.8, 18.6, 2.9)], D=['M17.4 7.6L15.8 14.4'], L=['M7 20.8V10C7 5.6 9.4 3.2 12.8 3.2C15.6 3.2 17.4 5 17.4 7.8', 'M3.6 20.8H10.4'])),
 'sign_flies': ('tiny flies', dict(S=[leaf(11, 9.6, 4.4, 5.6, 1.8), leaf(13, 9.6, 19.6, 5.6, 1.8)], F=[leaf(12, 7.6, 12, 14.4, 1.7, .3), ring(5.6, 14, 1.2), ring(18.4, 14, 1.2)], L=['M3.4 19.6C6 17.8 8.6 21 12 19.4C15.4 17.8 18 20.8 20.6 19.2'])),
 'sign_leggy': ('long, pale stems', dict(S=[pot(12, 16.6, 8, 4.8)], L=['M12 16.4C10.6 12 13.6 8.4 12 3.6'], F=[leaf(11.6, 13, 6.4, 11.4, 1.1), leaf(12.6, 9.2, 18, 7.2, 1.1), leaf(12, 4.4, 7.4, 2.4, 1.1)])),
 'sign_pests': ('webs or sticky spots', dict(S=[leaf(3.4, 8.8, 20.4, 3, 2.9)], F=[ring(12.6, 15.8, 2.5)], L=['M12.6 9V13.4', 'M10.6 14.6L7.8 12.8', 'M10.2 16.4L6.8 17', 'M11 17.8L8.8 20.8', 'M14.6 14.6L17.4 12.8', 'M15 16.4L18.4 17', 'M14.2 17.8L16.4 20.8'])),
 # small marks
 'party': ('🎉', dict(F=[star(9.6, 13.6, 7.2), star(18.4, 5.6, 3.4), star(18.8, 18.2, 2.4)])),
 'dot': ('circle', dict(F=[ring(12, 12, 6)])),
}
NAMES = list(I)
STYLES = {'Line': 1.8, 'Solid': 1.8, 'Shade': 1.7}

# ---- drawing ----
def region(ds):
    p = pathops.Path()
    for d in ds:
        if isinstance(d, tuple): q = AND(region(d[:1]), region(d[1:]))  # where two shapes overlap
        else: q = pathops.Path(); parse_path(d, q.getPen(glyphSet=None)); q.convertConicsToQuads(); q.simplify(fix_winding=True)
        p = pathops.op(p, q, pathops.PathOp.UNION)
    return p

def lines(ds, w):
    p = pathops.Path()
    for d in ds:
        q = pathops.Path(); parse_path(d, q.getPen(glyphSet=None))
        q.stroke(w, pathops.LineCap.ROUND_CAP, pathops.LineJoin.ROUND_JOIN, 4); q.convertConicsToQuads(); q.simplify(fix_winding=True)
        p = pathops.op(p, q, pathops.PathOp.UNION)
    return p

U = lambda a, b: pathops.op(a, b, pathops.PathOp.UNION)
MINUS = lambda a, b: pathops.op(a, b, pathops.PathOp.DIFFERENCE)
AND = lambda a, b: pathops.op(a, b, pathops.PathOp.INTERSECTION)

def shade(s, one, inner):
    """The part of a shape that lies in shade: half a leaf, or the lower right of anything else."""
    if s in HALVES: return region([HALVES[s]])
    x0, y0, x1, y1 = one.bounds; c = (x0 + y0 + x1 + y1) / 2
    while c < x1 + y1:  # move the edge outwards until it is clear of the lines inside
        part = AND(one, region([f'M{n(c + 30, -30)}L{n(-30, c + 30)}H90V-30Z']))
        if not AND(part, inner).bounds or AND(part, inner).area == 0: return part
        c += .4
    return pathops.Path()

def draw(name, style):
    g = {k: I[name][1].get(k, []) for k in 'SDCLFXH'}; w = STYLES[style]
    # Solid shapes carry more weight, so lines beside them, or on their own, are heavier.
    thick = 1 if style != 'Solid' else 1.12 if g['S'] else 1.3
    edge, inner, outer = lines(g['S'], w), U(lines(g['D'], w), region(g['C'])), U(lines(g['L'], w * thick), region(g['F']))
    if style == 'Line':
        out = U(U(edge, inner), outer)
    else:
        body = pathops.Path()
        for s in g['S']:  # one at a time, so shapes that touch keep a gap between them
            one = region([s])
            if style == 'Shade': one = AND(one, region(g['H'])) if g['H'] and s not in HALVES else shade(s, one, U(lines(g['D'], w + 2.2), region(g['C'])) if s not in HALVES else None)
            if style == 'Solid' and body.bounds and len(g['S']) > 1: body = MINUS(body, AND(body, lines([s], w)))
            body = U(body, one)
        cut = inner if not (style == 'Shade' and g['H']) else pathops.Path()
        out = U(U(U(MINUS(body, cut), MINUS(inner, body)), edge), outer)
    if g['X']: out = U(MINUS(out, lines(g['X'], w + 2.6)), lines(g['X'], w))
    out.simplify(fix_winding=True)
    return out

def font(style, folder):
    em = 1200; k = em / 24
    order = ['.notdef', 'space'] + NAMES
    pen0 = TTGlyphPen(None); glyphs = {'.notdef': pen0.glyph(), 'space': TTGlyphPen(None).glyph()}
    for nm in NAMES:
        pen = TTGlyphPen(None)
        draw(nm, style).draw(TransformPen(Cu2QuPen(pen, .6, reverse_direction=False), (k, 0, 0, -k, 0, em)))
        glyphs[nm] = pen.glyph()
    fb = FontBuilder(em, isTTF=True); fb.setupGlyphOrder(order)
    fb.setupCharacterMap({32: 'space', **{0xE900 + i: nm for i, nm in enumerate(NAMES)}})
    fb.setupGlyf(glyphs)
    fb.setupHorizontalMetrics({nm: (em, getattr(fb.font['glyf'][nm], 'xMin', 0) if fb.font['glyf'][nm].numberOfContours else 0) for nm in order})
    fb.setupHorizontalHeader(ascent=em, descent=0)
    fam = f'PlantIcons{style}'
    fb.setupNameTable({'familyName': fam, 'styleName': 'Regular', 'uniqueFontIdentifier': fam + ' 1.0', 'fullName': fam, 'psName': fam, 'version': 'Version 1.0'})
    fb.setupOS2(sTypoAscender=em, sTypoDescender=0, sTypoLineGap=0, usWinAscent=em, usWinDescent=0)
    fb.setupPost(keepGlyphNames=False)
    path = os.path.join(folder, fam + '.ttf'); fb.save(path); return path

def dart(folder):
    out = ["import 'package:flutter/widgets.dart';", '',
           '/// PlantCare\'s own icons, made by build.py.', '///',
           '/// Three styles share these names. To change the look of every icon, change',
           "/// [_font] to 'PlantIconsLine', 'PlantIconsSolid' or 'PlantIconsShade'.",
           'abstract final class PlantIcons {', "  static const String _font = 'PlantIconsLine';", '']
    for i, nm in enumerate(NAMES):
        w = nm.split('_'); cam = w[0] + ''.join(x.capitalize() for x in w[1:])
        rtl = ', matchTextDirection: true' if I[nm][1].get('rtl') else ''
        out += [f'  /// Replaces: {I[nm][0]}', f'  static const IconData {cam} = IconData(0x{0xE900 + i:x}, fontFamily: _font{rtl});']
    out += ['}', '']
    open(os.path.join(folder, 'plant_icons.dart'), 'w', encoding='utf-8', newline='\n').write('\n'.join(out))

if __name__ == '__main__':
    here = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.abspath(__file__))
    for s in STYLES: print(os.path.getsize(font(s, here)), s)
    dart(here); print(len(NAMES), 'icons')
