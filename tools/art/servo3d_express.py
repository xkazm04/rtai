"""Blender 4.2, invoked from repo root. Static airport clusters and a service tram."""
from math import cos, sin, tau, tan
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
PAINT, AMBER, BONE, WHITE = 'ffbd20', 'e68113', 'ccd5eb', 'fff3d4'
NAVY, STEEL, GLASS, ICE = '23365d', '687ba6', '1561a3', '65c6ff'
RED = 'fa6232'
I = Matrix.Identity(4)
X, Y, Z = Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))
verts, faces, colors = [], [], []
origin = I


def batch(name):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    col = mesh.color_attributes.new(name="Color", type='BYTE_COLOR', domain='POINT')
    for cell, color in zip(col.data, colors):
        cell.color_srgb = [x/255 for x in bytes.fromhex(color)] + [1]
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    verts.clear()
    faces.clear()
    colors.clear()


def rotate(r):
    return Matrix.Rotation(r, 4, 'Y')


def shape(bm, pos, color, rot, bevel):
    if bevel:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=1, affect='EDGES')
    transform = origin @ Matrix.Translation(Vector(pos)) @ rot
    base = len(verts)
    bm.verts.index_update()
    for v in bm.verts:
        x, y, z = transform @ v.co
        verts.append((x, -z, y))
        colors.append(color)
    faces.extend(tuple(base+v.index for v in f.verts) for f in bm.faces)
    bm.free()


def box(pos, size, color, rot=I, bevel=0):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1, matrix=Matrix.Diagonal(Vector((*size, 1))))
    shape(bm, pos, color, rot, bevel)


def rod(a, b, w, color, depth=None):
    a, b = Vector(a), Vector(b)
    rot = Y.rotation_difference((b-a).normalized()).to_matrix().to_4x4()
    box(a.lerp(b, .5), (w, (b-a).length, depth or w), color, rot)


def drum(pos, r, h, color, r2=None, steps=20):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=steps,
                          radius1=r, radius2=r2 or r, depth=h)
    shape(bm, pos, color, Matrix.Rotation(-tau/4, 4, 'X'), 0)


def gantry():
    for s in (-1, 1):
        cx = s*8
        for z in (-1, 1):
            rod((cx, .5, z*3.1), (cx, 10.1, z*.74), 1.15, PAINT, .93)
            box((cx, .6, z*3), (2, 1.2, 3.8), STEEL, bevel=.15)
            box((cx, .89, z*3), (2.03, .37, 3.85), PAINT)
            box((cx, 10.7, z*.8), (2.2, 1.73, 1.25), AMBER, bevel=.18)
            box((cx, 10.6, z*1.35), (1.7, 1.2, .28), PAINT, bevel=.08)
            for i in (-1, 1):
                box((cx+i*.5, 10.65, z*1.49), (.16, .6, .08), STEEL)
        box((cx, 4.4, 0), (.69, .65, 4.65), AMBER)
        box((0, 10.65, s*.6), (27, 1.23, .79), PAINT, bevel=.09)
        box((0, 10.01, s*.6), (26.8, .13, 1), AMBER)
        for i in range(-13, 14):
            box((i, 10.71, s), (.086, 1.01, .072), AMBER)
            if i % 2:
                box((i, 11.76, s*.92), (.083, 1.02, .083), NAVY)
        box((0, 12.22, s*.92), (26.2, .085, .083), NAVY)
        for i in range(7):
            box((s*8.62, 9.55-i*.42, 0), (.085, .087, 1.35), STEEL)
    box((-3, 11.81, 0), (3.4, 1.25, 2.45), PAINT, bevel=.12)
    box((-3, 12.76, 0), (2.7, .78, 2.17), GLASS, bevel=.12)
    box((-3, 13.26, 0), (2.85, .27, 2.31), PAINT)
    box((4.98, 9.85, 0), (1.81, .71, 2.27), NAVY, bevel=.11)
    for s in (-1, 1):
        rod((5+s*.55, 9.65, .05), (5+s*.3, 5.85, .05), .055, NAVY)
    box((5, 5.37, .05), (1.18, 1.06, .83), PAINT, bevel=.16)
    box((5, 4.82, .05), (.41, .65, .45), NAVY)


def control():
    drum((0, 12, 0), 2.4, 24, BONE, 1.7)
    for y, h, r, r2, c in [
        (22, 1.5, 2, 3.7, STEEL), (23, .62, 4, 4, BONE),
        (23.55, .55, 3.5, 3.5, AMBER), (25, 2.85, 3.45, 4.74, GLASS),
        (25.97, .35, 4.46, 4.63, ICE), (26.48, .58, 4.93, 4.93, WHITE),
        (27.4, 1.33, 4.8, 3.93, PAINT), (28, .34, 4, 4, BONE),
        (28.8, 1.44, 2.89, 2.61, STEEL), (29.76, .52, 2.81, 2.81, WHITE),
    ]:
        drum((0, y, 0), r, h, c, r2)
    for i in range(20):
        d = rotate(i*tau/20) @ X
        rod(d*3.5+23.55*Y, d*4.74+26.36*Y, .12, WHITE)
        if i % 2 == 0:
            rod(d*2.35, d*1.77+22*Y, .22, STEEL)
    for x, h in [(-2, 5), (0, 8), (2, 3.5)]:
        drum((x, 30+h/2, 0), .1, h, NAVY)
        drum((x, 30+h, 0), .16, .42, RED)


def bridge():
    r = 65
    w = 2*r*tan(tau/64)
    box((0, 2.81, -r), (1.53, 5.71, 2.2), BONE)
    box((0, 5.53, -r), (3, .64, 4.12), STEEL)
    box((0, 6.21, -r), (w+.75, 1.1, 3.85), BONE)
    box((0, 6.77, -r), (w+.75, .14, 3.91), NAVY)
    box((0, 7.01, -r+1.91), (w-.36, .44, .14), WHITE)
    box((0, 7.25, -r+1.91), (w-.36, .14, .14), PAINT)
    for i in range(-5, 6, 2):
        box((i, 7.55, -r+1.91), (.078, .67, .077), STEEL)
    box((0, 7.84, -r+1.91), (w-.34, .075, .078), STEEL)
    for i in (-5.85, 5.85):
        box((i, 6.21, -r+1.94), (.13, 1.12, .09), STEEL)


def floodlight():
    drum((0, 6.5, 0), .17, 13, STEEL, .084, 8)
    box((0, 13.4, 0), (2.6, 1.08, .45), NAVY)
    for x in [-.92, -.31, .31, .92]:
        for y in [13.16, 13.64]:
            box((x, y, .21), (.5, .37, .07), WHITE)
    box((0, 14.14, 0), (.14, .41, .14), RED)


def bay(count):
    for i in range(count):
        x = i * 2.69
        box((x, .48, 0), (2.66, .18, 2.25), PAINT)
        box((x, 1.72, 0), (2.5, 2.3, 2.09), BONE, bevel=.21)
        for a in [-1, 1]:
            box((x+a*.981, 1.72, 0), (.038, 2.227, 2.13), STEEL)
            box((x-.48, 1.22, a*1.052), (.42, .53, .036), WHITE)
            for k in range(5):
                box((x-.62+k*.07, 1.31, a*1.075), (.036, .165, .023), NAVY)
            box((x+.07, .695, a*1.076), (2.31, .092, .058), STEEL)
            for j in [-1, 1]:
                box((x+j*1.185, 1.7, a*1.019), (.111, 1.91, .126), WHITE)
            box((x+a*.77, 1.71, 0), (.066, 2.38, 2.14), STEEL)
            box((x+.07, 2.42, a*1.05), (.67, .45, .05), AMBER)
            box((x, 1.37, a*1.05), (2.36, .07, .044), WHITE)
            for s in [-1, 1]:
                box((x+a*.91, .21, s*.86), (.42, .42, .45), NAVY, bevel=.09)
                box((x+a*.91, .21, s*1.09), (.2, .2, .02), PAINT)


def hangar(i):
    h = 3.3 + i%3*1.1 + (4 if i%6 == 2 else 0)
    box((0,h/2,0), (12,h,8), STEEL, bevel=.18)
    box((0,h,0), (13,.46,9.3), WHITE)
    box((0,h-.75,4), (12.07,.59,.22), GLASS)
    box((0,h-.41,4.14), (12.07,.17,.22), PAINT)
    box((0,h*.36,4.1),(8,h*.71,.33), NAVY)
    for x in [-4.33, 0, 4.33]:
        box((x,h*.5,4.32), (.35,h,.42), BONE)
    for x in [-3.6, -2.1, 3]:
        box((x,h+.55,1), (1.07,.97,2.4), BONE)
    if i%3 == 2:
        drum((5,h+2.25,2),.12,4.5,STEEL)


def compose():
    global origin
    for i in range(32):
        origin = rotate(i*tau/32)
        bridge()
        if i % 3 == 2:
            origin = origin @ Matrix.Translation((0, 0, -51))
            floodlight()
    for i in [.047, .58, .792]:
        origin = rotate(-i*tau) @ Matrix.Translation((0, 0, -88)) @ Matrix.Scale(.78, 4)
        control()
    batch("Skyway")
    for i, t in enumerate([.128, .365, .656, .869]):
        origin = rotate(t*tau) @ Matrix.Translation((0, 0, -35)) @ rotate(.72-i*.34) @ Matrix.Scale(.83 + i*.027, 4)
        gantry()
    batch("Gantry")
    for i in range(39):
        origin = rotate((i+.15)*tau/39) @ Matrix.Translation((0, 0, -89-i%4*3))
        if i%7 not in (0, 3):
            hangar(i)
        if i%3 == 2:
            origin = rotate(i*tau/39) @ Matrix.Translation((0, 0, -55))
            for q in range(3):
                drum((q*3.4, 1.67, 0), 1.52, 3.34, BONE)
                drum((q*3.4, 3.4, 0), 1.55, .22, STEEL)
                drum((q*3.4, 3.72, 0), .28, .52, STEEL)
        if i%2 == 0:
            origin = rotate(i*tau/39) @ Matrix.Translation((0, 0, -42)) @ Matrix.Scale(.5, 4)
            bay(3)
    batch("Hangars")
    for i in range(23):
        if i in (0, 1, 3, 8, 11, 12, 15, 17, 20):
            continue
        origin = rotate(i*tau/23) @ Matrix.Translation((0, 0, -24-i%5*4)) @ rotate(-.21+i%4*.338) @ Matrix.Scale(.69+i%3*.045,4)
        bay(1+i%3)
    batch("Apron")
    origin = I
    for i in range(4):
        origin = rotate(-i*.081)
        x = 0
        box((x, 7.78, -65), (5.02, 1.81, 2.26), WHITE, bevel=.38)
        box((x, 7.62, -65), (5.09, .64, 2.31), GLASS, bevel=.12)
        box((x, 8.27, -65), (5, .38, 2.29), PAINT, bevel=.12)
        for j in [-2, -1.2, 1.2, 2]:
            box((j, 7.65, -63.8),(.068,.84,.069),STEEL)
    batch("Tram")


compose()
bpy.ops.export_scene.gltf(filepath=str(Path.cwd() / 'project/dev/servo3d/express/apron.glb'),
                          export_vertex_color='ACTIVE', export_materials='NONE',
                          export_texcoords=False, export_animations=False)
