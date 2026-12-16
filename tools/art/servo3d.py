"""Build the rigid, vertex-painted parts of Last Delivery. Blender 4.2, run from repo root."""
from math import cos, sin, tau, pi
from pathlib import Path
import bpy
import bmesh
from mathutils import Matrix, Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
ink, rail, steel, silver = '201b28', '413746', '756263', 'ceb69b'
gold, ochre, ivory, orange = 'ffb12d', 'bb6123', 'ffe3b4', 'fa431c'
hot, ion = 'ffff86', '45ffeb'
X = Matrix.Rotation(pi/2, 4, 'Z')
Z = Matrix.Rotation(pi/2, 4, 'X')
I = Matrix.Identity(4)
verts, faces, paint = [], [], []
copper, clay, brass, iron = '9c5841', 'bd8c68', 'd1973b', '726d78'
chrome, lead, ebony = 'c4c6cf', '464657', '181623'
AXLE_EDGE = .00125147  # Match the original drum envelope after simplifying its bevel.


def yaw(a):
    return Matrix.Rotation(a, 4, 'Y')


def pitch(a):
    return Matrix.Rotation(a, 4, 'X')


def roll(a):
    return Matrix.Rotation(a, 4, 'Z')


def add(point, color):
    x, y, z = point
    verts.append((x, -z, y))
    paint.append(color)


def strip(base, count, loop=False):
    for i in range(count if loop else count-1):
        a, b = base+i, base+(i+1)%count
        faces.append((a, b, b+count, a+count))


def hose(points, radius, color=ink, n=7):
    """Sweep a flexible line with buried ends. Orient its frame along the joint."""
    points = [Vector(p) for p in points]
    tangent = (points[1]-points[0]).orthogonal().normalized()
    for i, p in enumerate(points):
        axis = (points[min(i+1, len(points)-1)]-points[max(0, i-1)]).normalized()
        tangent = (tangent-tangent.dot(axis)*axis).normalized()
        across = axis.cross(tangent)
        for k in range(n):
            angle = tau*k/n
            add(p + radius*(cos(angle)*tangent+sin(angle)*across), color)
        if i:
            strip(len(verts)-n*2, n, True)


def hoop(y, r, h, gauge, color, n=32, offset=(0, 0, 0)):
    """Hollow rim with a proper opening for each fan."""
    for j, (dy, dr) in enumerate([(-1, 0), (1, 0), (1, -1), (-1, -1), (-1, 0)]):
        for i in range(n):
            a = tau*i/n
            pos = ((r+dr*gauge)*sin(a), y+h*.5*dy, (r+dr*gauge)*cos(a))
            add(Vector(pos)+Vector(offset), color)
        if j:
            strip(len(verts)-n*2, n, True)


def livery(y, r1, r2, height, count, base, stripe, lean=.32):
    """Alternating slanted panels directly tessellated on a flared shell."""
    for k in range(count*2):
        color = stripe if k%2 else base
        # Fold both ends over the backing hoop to seat the paint on the shell.
        for j_ring, (sign, radius) in enumerate([(-1, r1-.025), (-1, r1),
                                                  (1, r2), (1, r2-.025)]):
            for j in range(5):
                a = pi*(k+j/4+sign*lean)/count
                add((radius*sin(a), y+height*sign*.5, radius*cos(a)), color)
            if j_ring:
                strip(len(verts)-10, 5)


def bolt(p, r, axis=Z, color=ink):
    drum(p, r, r*.49, color, axis, 0, 6)


def plate(p, size, color, rot=I, bevel=.008):
    box(p, size, color, bevel, rot)


def part(name):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    col = mesh.color_attributes.new(name="Color", type='BYTE_COLOR', domain='POINT')
    for cell, color in zip(col.data, paint):
        cell.color_srgb = [x/255 for x in bytes.fromhex(color)] + [1]
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    verts.clear()
    faces.clear()
    paint.clear()


def shape(pos, size, color, bevel, rot, sides=0):
    bm = bmesh.new()
    if sides:
        bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=sides,
                              radius1=size[0], radius2=size[0], depth=size[1], matrix=Z)
    else:
        bmesh.ops.create_cube(bm, size=1, matrix=Matrix.Diagonal(Vector((*size, 1))))
    if bevel:
        steps = 2 if not sides and bevel >= .07 else 1
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=steps,
                         affect='EDGES', clamp_overlap=True)
    base = len(verts)
    bm.verts.index_update()
    for v in bm.verts:
        add((rot @ v.co) + Vector(pos), color)
    faces.extend(tuple(base+v.index for v in f.verts) for f in bm.faces)
    bm.free()


def box(p, size, color=ink, bevel=0.01, rot=I):
    shape(p, size, color, bevel, rot)


def drum(p, r, h, color=ink, rot=I, bevel=0, n=12):
    shape(p, (r, h), color, bevel, rot, n)


def axle(y, radius, width, color):
    drum((0, y, 0), radius, width, ink, X, n=20)
    for s in (-1, 1):
        for d, r, c in ((0, .88, color), (.02, .61, lead), (.036, .32, chrome)):
            drum((s*(width/2+d), y, 0), radius*r, .035, c, X, n=12)
        for k in range(4):
            a = tau*k/4 + .45
            bolt((s*(width/2+.0175), y+.74*radius*cos(a), .74*radius*sin(a)), .092*radius, X)


def hub():
    box((0, .05, 0), (1.66, 1.02, 1.24), ebony, .23)
    box((0, .51, -.18), (.64, 1.11, .65), lead, .12)
    for i in range(3):
        box((0, 1.055, -.295+i*.104), (.377, .041, .058), ink, .008)
    box((0, .68, -.357), (1.83, .285, .48), iron, .07)
    for s in (-1, 1):
        # Split chest shroud and stamped diagonal panel.
        plate((s*.78, .09, .12), (.67, .98, 1.22), gold, roll(-s*.23), .15)
        plate((s*.817, .09, .733), (.43, .105, .02), ebony, roll(s*.38), 0)
        plate((s*.813, -.086, .733), (.376, .09, .02), ebony, roll(s*.38), 0)
        drum((s*1.03, .32, .16), .46, .32, rail, X, .035, 20)
        box((s*.33, -.497, .31), (.18, .42, .41), lead, .04)
        for h in [.296, -.236]:
            bolt((s*(.78+h*.23), h, .73), .026)
        hose([(s*.67, -.21, .22), (s*.59, -.43, .32), (s*.57, -.68, .377),
              (s*.49, -.83, .43), (s*.26, -.951, .407)], .049, ebony)
        hose([(s*.58, -.21, .245), (s*.53, -.43, .38), (s*.49, -.68, .45),
              (s*.41, -.82, .476), (s*.25, -.951, .429)], .027, copper, 6)
        drum((s*.29, -.661, .35), .072, .377, chrome)
        drum((s*.29, -.612, .35), .099, .173, rail)
    # Narrow hydraulic waist below the ventilated breastplate.
    for i in range(4):
        drum((0, -.45-i*.12, 0), .399-i*.03, .125, [steel, ink][i%2])
    box((0, -.125, .54), (1.255, .611, .476), gold, .133)
    box((0, -.248, .761), (.58, .464, .121), rail, .058)
    for s in [-1,1]:
        bolt((s*.39,-.204,.779), .029)
        bolt((s*.39,-.312,.779), .029)
    for i in range(3):
        box((0, -.163-.1*i, .83), (.416, .058, .047), ebony, .013)
    box((0, -.613, .382), (.293, .55, .179), iron, .033)
    for i in range(3):
        box((0, -.554-.077*i, .467), (.181, .035, .037), ink, .004)
    box((0, -.99, 0), (1.47, .45, .83), rail, .12)
    box((0, -.98, .44), (.716, .383, .18), brass, .04)
    box((0, -.989, .533), (.39, .186, .042), iron)
    for s in (-1, 1):
        bolt((s*.27, -.98, .533), .037)
    # Heavy visor under a reinforced scanner hood.
    box((0, .46, .63), (1.18, .74, .86), lead, .18)
    plate((0, .484, .962), (1.06, .55, .308), ebony, pitch(.07), .106)
    plate((0, .712, .891), (1.132, .158, .447), iron, pitch(.11), .056)
    box((0, .49, 1.13), (.87, .147, .05), ochre)
    box((0, .49, 1.16), (.81, .066, .02), hot)
    for s in (-1, 1):
        drum((s*.59, .54, .58), .208, .09, ochre, X)
        drum((s*.633, .54, .58), .151, .048, ink, X)
        drum((s*.39, 1, .53), .029, .58, rail, n=8)
        drum((s*.39, .891, .53), .049, .187, iron)
        bolt((s*.44, .692, 1.107), .027)
        bolt((s*.37, .389, 1.109), .024, Z, iron)
        box((s*.394, .281, 1.074), (.131, .04, .035), iron)
        box((s*.573, .392, .591), (.062, .216, .38), rail, .027)
    part('Hub')


def rack():
    box((0, 0, -.28), (2.66, 2.23, .62), rail, .13)
    for j in range(3):
        for k in range(3):
            x, y = (j-1)*.84, (k-1)*.7
            box((x, y, 0), (.83, .69, .65), silver, .058)
            box((x, y, .064), (.737, .6, .57), ebony, .06)
            box((x, y-.16, .35), (.54, .135, .076), lead)
            box((x, y+.22, .36), (.22, .026, .04), hot, 0)
            for s in (-1, 1):
                bolt((x+s*.36, y-.29, .327), .026)
                box((x+s*.285, y-.175, .351), (.044, .124, .07), iron, 0)
            # Top-down targets on the stowage doors.
            box((x, 1.059, .16-k*.249), (.65, .106, .121), lead, .024)
            box((x, -1.059, .16-k*.249), (.65, .105, .121), iron, .024)
    for s in (-1, 1):
        box((s*1.32, 0, 0), (.15, 2.19, 1.04), gold, .05)
        for k in range(5):
            box((s*1.32, k*.4-.81, .515), (.154, .19, .02), ink, 0)
        for k in range(3):
            box((s*1.38, (k-1)*.687, .048), (.034, .621, .558), brass, .016)
        for y in [-.934,.934]:
            bolt((s*1.32, y, .514), .035)
            box((s*1.208, y, .166), (.048, .156, .438), iron, .013)
    part('Rack')


def link(name):
    is_shin = name == 'Shin'
    is_boom = name == 'Boom'
    axle(0, .24-AXLE_EDGE, .58, gold if not is_boom else iron)
    # Retaining straps bridge the bearing and keep its curve visible from the front.
    for s in (-1, 1):
        for a in [-.53, 0, .53]:
            pos = pitch(a) @ Vector((s*.185, 0, .232))
            plate(pos, (.059, .131, .043), iron, pitch(a), .009)
        bolt((s*.185, 0, .251), .019)
    drum((0, -.51, 0), .127, .93, chrome)
    drum((0, -.34, 0), .183, .39, rail)
    drum((0, -.86, 0), .177, .18, rail)
    drum((0, -.801, 0), .181, .026, iron)
    for s in (-1, 1):
        # Paired piston rods plus a loop behind the bearing.
        drum((s*.177, -.569, -.067), .035, .702, chrome, n=8)
        drum((s*.177, -.712, -.067), .052, .275, iron, n=8)
        hose([(s*.09, -.053, -.131), (s*.19, -.237, -.161),
              (s*.24, -.321, -.176), (s*.239, -.52, -.192),
              (s*.212, -.635, -.162), (s*.144, -.812, -.05)],
             .034 if is_shin else .046, ink)
        drum((s*.184, -.794, -.067), .057, .055, brass, n=8)
    if is_shin:
        plate((0, -.252, .063), (.496, .344, .39), lead, pitch(.137), .052)
        plate((0, -.252, .221), (.416, .303, .107), gold, pitch(.137), .036)
        box((0, -.594, .15), (.146, .437, .116), iron, .022)
        box((0, -.604, .205), (.067, .28, .024), ebony, 0)
        box((0, -.839, .13), (.324, .176, .213), brass, .047)
        bolt((0, -.254, .285975), .045)
        # Shield on the leading surface of the cylindrical knee joint.
        box((0, .003, .191), (.427, .233, .122), iron, .052)
        box((0, .013, .246), (.31, .144, .049), lead, .014)
        for s in (-1, 1):
            bolt((s*.106,.013,.272), .035, Z, gold)
    elif is_boom:
        box((0, -.412, .07), (.429, .42, .381), iron, .054)
        box((0, -.438, .256), (.236, .367, .065), lead, .016)
        for k in range(4):
            box((0, -.32-.073*k, .29), (.167, .036, .014), ebony, 0)
        for s in (-1, 1):
            box((s*.224, -.286, .052), (.108, .358, .284), gold, .039)
    else:
        plate((0, -.37, .057), (.49, .505, .383), gold, pitch(.063), .063)
        box((0, -.427, .241), (.239, .318, .103), ochre, .027)
        box((0, -.407, .285), (.142, .222, .024), lead, .011)
        for s in (-1, 1):
            bolt((s*.166, -.253, .246), .026)
            box((s*.193, -.559, .205), (.049, .186, .128), iron, .013)
            hose([(s*.1,-.078,-.01), (s*.288,-.26,.15), (s*.301,-.425,.155),
                  (s*.299,-.534,.133), (s*.151,-.693,-.03)], .025, copper)
    part(name)


def claw():
    axle(.32, .28-AXLE_EDGE, .62, steel)
    box((0, .17, .02), (.68, .29, 1.02), rail, .1)
    for s in (-1, 1):
        box((s*.28, .14, .43), (.32, .28, .78), ink, .06)
        plate((s*.28, .221, .536), (.249, .18, .489), gold, pitch(.294), .054)
        bolt((s*.28, .331, .481), .04, I)
        box((s*.278, .08, .813), (.206, .039, .014), iron, 0)
        box((s*.151, .067, -.304), (.221, .134, .31), ink, .045)
    part('Claw')


def rotor():
    hoop(0, 1.121, .44, .164, ink, n=48)
    hoop(.208, 1.089, .064, .128, iron, n=48)
    hoop(-.018, 1.141, .372, .052, lead, n=88)
    livery(.001, 1.158, 1.158, .319, 11, gold, ink, lean=.25)
    drum((0, .071, 0), .324, .538, lead, n=20)
    drum((0, -.186, 0), .366, .068, iron, n=16)
    drum((0, .292, 0), .352, .083, ochre, n=24)
    drum((0, .33, 0), .258, .071, ink, n=24)
    drum((0, .346, 0), .201, .068, gold, n=12)
    for i in range(12):
        rot = yaw(i*tau/12)
        # Pitch and stagger the vanes under the shared motion streaks.
        box(rot @ Vector((0, .189, .646)), (.248, .06, .751), lead, .014,
            rot @ yaw(.196) @ roll(.35))
        bolt(rot @ Vector((0, .241, 1.016)), .033, I)
        if i%2 == 0:
            bolt(rot @ Vector((0, .334, .29)), .029, I)
            box(rot @ Vector((0, -.138, .62)), (.125, .108, .721), rail, .014, rot)
            bolt(rot @ Vector((0, .25, 1.016)), .013, I, silver)
    part('Rotor')


def coat():
    # The collar widens at the shoulders, with a continuous slant to the stripe.
    box((0, -.009, 0), (.59, .493, .417), ivory, .079)
    for i in range(3):
        drum((0, -.231-i*.047, 0), .229+i*.002, .046, ink if i == 1 else lead, n=16)
    box((0, -.3805, 0), (.62, .154, .431), ink, .033)
    for s in (-1, 1):
        for x in [.235, .084]:
            pos = (s*x, -.354, -.228 if x > .1 else -.251)
            plate(pos, (.141, .187, .123), rail, yaw(-s*.126), .018)
            box((s*x, -.331, pos[2]-.061), (.131, .094, .046), steel, .014)
            box((s*x, -.361, pos[2]-.086), (.042, .064, .018), brass, .006)
            bolt((s*x, -.35, pos[2]-.096), .011, Z, chrome)
        drum((s*.128, -.278, 0), .048, .17, iron)
        box((s*.179, .018, -.184), (.062, .347, .127), rail, .016)
        for y in [-.123, .127]:
            bolt((s*.18,y,-.248),.014,Z,silver)
    # Main service pack, coolant line and the clipped spanner below.
    box((0, .002, -.224), (.355, .387, .138), lead, .035)
    box((0, .041, -.296), (.275, .241, .045), silver, .02)
    for i in range(3):
        box((0, .104-i*.061, -.323), (.185, .031, .016), ebony, .005)
    box((0, -.122, -.301), (.139, .029, .026), ion)
    hose([(-.114,.137,-.221), (-.227,.097,-.235), (-.246,.012,-.24),
          (-.232,-.119,-.24),(-.151,-.194,-.22)], .017, ink)
    # Wrench carried upright, located off the glowing charge bar.
    box((-.169, -.28, -.339), (.05, .311, .037), iron, .011)
    box((-.169, -.224, -.363), (.028, .123, .013), chrome, .005)
    box((-.169, -.286, -.344), (.103, .052, .081), rail, .009)
    box((-.169, -.142, -.339), (.099, .068, .045), chrome, .022)
    for s in [-1, 1]:
        plate((-.169+s*.037, -.104, -.339), (.03, .061, .043), chrome, roll(-s*.354), .009)
    drum((0, .186, 0), .408, .022, ink, n=36)
    drum((0, .331, 0), .339, .043, ink, n=36)
    livery(.265, .408, .338, .145, 9, orange, ink, lean=.25)
    for k in range(8):
        rot = yaw(tau*(k+.54)/8)
        drum(rot @ Vector((0, .214, .395)), .014, .014, iron, rot @ pitch(1.11), 0, 6)
    box((0, .033, .218), (.213, .087, .054), lead, .013)
    box((0, .033, .247), (.116, .025, .017), ion, .004)
    part('Coat')


def helmet():
    box((0, 0, 0), (.456, .415, .423), ivory, .127)
    box((0, -.005, .173), (.393, .216, .141), ink, .061)
    box((0, -.022, -.187), (.26, .141, .065), silver, .021)
    for s in (-1, 1):
        box((s*.085, 0, .243), (.048, .098, .014), ion, .004)
        for x, r, c in [(.229, .131, ink), (.25, .106, steel), (.269, .073, lead)]:
            drum((s*x, -.019, 0), r, .033, c, X, n=16)
        drum((s*.277, -.019, 0), .039, .017, brass, X, n=8)
        for y in [-.05, .038]:
            bolt((s*.109, y, -.219), .013)
        box((s*.114, .185, -.04), (.076, .049, .137), rail, .014)
        plate((s*.129,.29,-.041), (.057,.198,.063), lead, roll(s*.184), .01)
        drum((s*.118, .389, -.041), .044, .079, ink, Z)
        bolt((s*.118,.389,-.082), .018, Z, chrome)
        # Recessed seams between the crown and two ear housings.
        hose([(s*.137,.105,.174), (s*.137,.16,.135), (s*.137,.185,.092),
              (s*.137,.198,.051), (s*.137,.196,-.099), (s*.137,.173,-.149),
              (s*.137,.114,-.19), (s*.137,-.068,-.203)], .006, steel, 5)
    box((0, .389, -.041), (.229, .068, .074), gold, .014)
    for i in [-1,1]:
        box((i*.087,.389,-.041),(.023,.07,.076), ink, .006)
    box((0, -.022, -.212), (.137, .061, .022), ink, .007)
    box((0, -.022, -.219), (.106, .029, .014), ion, .004)
    drum((0, -.179, .013), .166, .066, ink, n=16)
    part('Helmet')


def limbs():
    for name in ['Sleeve', 'Thigh']:
        shoulder = name == 'Sleeve'
        axle(0, .112-AXLE_EDGE, .187, rail if shoulder else iron)
        drum((0, -.148, 0), .086, .275, iron)
        drum((0, -.205, 0), .09, .11, ink)
        drum((0, -.248, 0), .093, .032, steel)
        drum((0, -.117, 0), .138, .151, ivory, I, .023, 16)
        drum((0, -.179, 0), .138525, .026, steel)
        if shoulder:
            box((0, -.065, -.071), (.184,.181,.126), ivory, .039)
            for s in (-1, 1):
                bolt((s*.053,-.064,-.134), .018)
        else:
            for i in range(3):
                box((0,-.078-i*.034,-.13),(.091,.018,.016), rail, 0)
        part(name)


def boot():
    axle(0, .094-AXLE_EDGE, .203, rail)
    drum((0, -.157, 0), .105, .281, lead)
    drum((0, -.152, 0), .135, .166, ivory, I, .021, 16)
    drum((0, -.252, 0), .104, .055, ink)
    box((0, -.14, -.083), (.203, .163, .134), ivory, .022)
    for s in (-1, 1):
        bolt((s*.068,-.123,-.152), .016)
        box((s*.076, -.235, -.081), (.047, .118, .088), iron, .008)
    box((0, -.348, .053), (.287, .183, .435), rail, .046)
    box((0, -.398, .053), (.301, .082, .445), ebony, .016)
    box((0, -.319, .155), (.265, .134, .243), ivory, .04)
    box((0, -.332, -.125), (.278, .113, .081), iron, .023)
    box((0, -.39, -.167), (.086, .068, .018), gold, .005)
    box((0, -.386, .264), (.097, .087, .033), brass, .007)
    for s in (-1, 1):
        for i in range(4):
            box((s*.131, -.401, -.11+i*.106), (.048, .085, .087), lead, .007)
        bolt((s*.086, -.316, -.164), .019)
        drum((s*.127, -.297, .047), .044, .044, steel, X, n=10)
        bolt((s*.147, -.297, .047), .025, X)
    part('Boot')


def glove():
    axle(0, .104-AXLE_EDGE, .225, rail)
    for y, r, h, c in [(-.12, .15, .14, rail), (-.18, .164, .034, ion),
                        (-.254, .184-AXLE_EDGE, .127, ivory), (-.319, .17, .033, ink)]:
        drum((0, y, 0), r, h, c, n=16)
    for s in (-1, 1):
        box((s*.141, -.258, .069), (.067,.128,.088), silver, .017)
        bolt((s*.174,-.252,.059), .022, X)
    box((0, -.422, .025), (.281, .223, .302), rail, .055)
    for k in range(3):
        x = -.096+k*.096
        box((x, -.495, .074), (.086, .135, .215), steel, .022)
        box((x, -.495, .179), (.063, .039, .015), ion, .004)
        box((x, -.471, -.089), (.082, .117, .123), lead, .018)
        bolt((x,-.471,-.15), .018)
    part('Glove')


def cargo():
    box((0, 0, 0), (.7, .27, .54), gold, .06)
    box((0, 0, .259), (.43, .172, .066), ink)
    box((0, 0, .296), (.21, .044, .018), hot)
    for x in [-.431,.431]:
        for z in [-.32,.32]:
            box((x*.7, 0, z*.74), (.231, .09, .183), rail)
            center = (x, 0, z)
            hoop(.044, .203-AXLE_EDGE, .065, .039, gold, 20, center)
            hoop(.013, .195, .031, .033, ink, 20, center)
            drum((x, .044, z), .057, .109, rail, n=8)
            drum((x, .094, z), .044, .033, gold, n=8)
            for i in range(3):
                rot = yaw(tau*i/3)
                p = Vector(center)+rot @ Vector((0,.042,.101))
                box(p, (.067, .027, .147), iron, 0, rot @ yaw(.14))
    part('Drone')
    box((0,0,0), (.63,.53,.58), ochre, .032)
    box((0,.142,0), (.63,.033,.575), clay, 0)
    for s in (-1, 1):
        box((s*.2, 0, 0), (.065, .54, .59), ink, 0)
        box((0, .08, s*.29), (.223, .154, .012), ivory, 0)
        for k in range(4):
            box((k*.038-.064, .073, s*.296), (.015, .068, .002), lead, 0)
        box((s*.2, .157, 0), (.084, .072, .591), iron, 0)
    part('Parcel')


hub()
rack()
for component in ['Strut', 'Shin', 'Boom']:
    link(component)
claw()
rotor()
coat()
helmet()
limbs()
boot()
glove()
cargo()
bpy.ops.export_scene.gltf(filepath=str(Path.cwd() / 'project/dev/servo3d/kit.glb'),
                          export_vertex_color='ACTIVE', export_materials='NONE',
                          export_texcoords=False, export_animations=False)
