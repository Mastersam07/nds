import math
import re
import sys

SPRITE, OUT = sys.argv[1], sys.argv[2]

TOKEN = re.compile(r"[MmLlHhVvCcSsQqTtAaZz]|[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?")
ARGS = {"M": 2, "L": 2, "H": 1, "V": 1, "C": 6, "S": 4, "Q": 4, "T": 2, "A": 7, "Z": 0}


def tokenize(d):
    out = []
    i = 0
    cmd = None
    while i < len(d):
        c = d[i]
        if c in " ,\n\t":
            i += 1
            continue
        if c.isalpha():
            out.append(c)
            cmd = c
            i += 1
            continue
        if cmd and cmd.upper() == "A":
            count_since = 0
            for t in reversed(out):
                if isinstance(t, str) and t.isalpha():
                    break
                count_since += 1
            pos = count_since % 7
            if pos in (3, 4) and c in "01":
                out.append(float(c))
                i += 1
                continue
        m = TOKEN.match(d, i)
        if not m:
            raise ValueError(f"bad path at {i}: {d[i:i+20]}")
        out.append(float(m.group(0)))
        i = m.end()
    return out


def fmt(v):
    s = f"{v:.4f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def convert(d):
    toks = tokenize(d)
    calls = []
    x = y = sx = sy = 0.0
    lcx = lcy = None
    lq = None
    i = 0
    cmd = None
    while i < len(toks):
        t = toks[i]
        if isinstance(t, str):
            cmd = t
            i += 1
            if cmd in "Zz":
                calls.append("..close()")
                x, y = sx, sy
                lcx = lq = None
                continue
        n = ARGS[cmd.upper()]
        a = toks[i:i + n]
        i += n
        rel = cmd.islower()
        C = cmd.upper()
        if C == "M":
            nx, ny = (x + a[0], y + a[1]) if rel else (a[0], a[1])
            calls.append(f"..moveTo({fmt(nx)}, {fmt(ny)})")
            x, y, sx, sy = nx, ny, nx, ny
            cmd = "l" if rel else "L"
            lcx = lq = None
        elif C == "L":
            nx, ny = (x + a[0], y + a[1]) if rel else (a[0], a[1])
            calls.append(f"..lineTo({fmt(nx)}, {fmt(ny)})")
            x, y = nx, ny
            lcx = lq = None
        elif C == "H":
            x = x + a[0] if rel else a[0]
            calls.append(f"..lineTo({fmt(x)}, {fmt(y)})")
            lcx = lq = None
        elif C == "V":
            y = y + a[0] if rel else a[0]
            calls.append(f"..lineTo({fmt(x)}, {fmt(y)})")
            lcx = lq = None
        elif C in "CS":
            if C == "C":
                pts = a
            else:
                rx, ry = (2 * x - lcx[0], 2 * y - lcx[1]) if lcx else (x, y)
                pts = [None, None] + a
            if rel:
                pts = [p if p is None else p + (x if k % 2 == 0 else y) for k, p in enumerate(pts)]
            if C == "S":
                pts[0], pts[1] = rx, ry
            calls.append("..cubicTo(" + ", ".join(fmt(p) for p in pts) + ")")
            lcx = (pts[2], pts[3])
            x, y = pts[4], pts[5]
            lq = None
        elif C in "QT":
            if C == "Q":
                pts = [p + (x if k % 2 == 0 else y) for k, p in enumerate(a)] if rel else list(a)
            else:
                cx, cy = (2 * x - lq[0], 2 * y - lq[1]) if lq else (x, y)
                ex, ey = (x + a[0], y + a[1]) if rel else (a[0], a[1])
                pts = [cx, cy, ex, ey]
            calls.append("..quadraticBezierTo(" + ", ".join(fmt(p) for p in pts) + ")")
            lq = (pts[0], pts[1])
            x, y = pts[2], pts[3]
            lcx = None
        elif C == "A":
            rx, ry, rot, large, sweep, ex, ey = a
            if rel:
                ex, ey = x + ex, y + ey
            calls.append(
                f"..arcToPoint(const Offset({fmt(ex)}, {fmt(ey)}), radius: const Radius.elliptical({fmt(abs(rx))}, {fmt(abs(ry))}), "
                f"rotation: {fmt(rot)}, largeArc: {'true' if large else 'false'}, clockwise: {'true' if sweep else 'false'})"
            )
            x, y = ex, ey
            lcx = lq = None
    return calls


def camel(name):
    parts = name.split("-")
    return parts[0] + "".join(p.capitalize() for p in parts[1:])


src = open(SPRITE).read()
symbols = re.findall(r"<symbol([^>]*)>(.*?)</symbol>", src, re.S)
entries = []
for attrs, body in symbols:
    sid = re.search(r'id="nds-icon-([^"]+)"', attrs).group(1)
    vb = [float(v) for v in re.search(r'viewBox="([^"]+)"', attrs).group(1).split()]
    shapes = []
    for tag, tattrs in re.findall(r"<(path|circle)([^>]*)/?>", body):
        stroke = re.search(r'stroke-width="([^"]+)"', tattrs)
        evenodd = 'fill-rule="evenodd"' in tattrs
        if tag == "circle":
            cx, cy, r = (float(re.search(rf'\b{k}="([^"]+)"', tattrs).group(1)) for k in ("cx", "cy", "r"))
            path = f"Path()..addOval(Rect.fromCircle(center: const Offset({fmt(cx)}, {fmt(cy)}), radius: {fmt(r)}))"
        else:
            d = re.search(r'\sd="([^"]+)"', tattrs).group(1)
            path = "Path()" + "".join(convert(d))
            if evenodd:
                path = f"({path})..fillType = PathFillType.evenOdd"
        shapes.append((path, float(stroke.group(1)) if stroke else None))
    entries.append((sid, vb, shapes))

lines = [
    "// GENERATED by tools/gen_icons.py from @nigerian-design-system/icons. Do not edit by hand.",
    "",
    "import 'dart:ui';",
    "",
    "import 'icon_data.dart';",
    "",
    "/// The NDS icon set, converted from the `@nigerian-design-system/icons` sprite.",
    "///",
    "/// Design guidance: https://www.design.gov.ng/foundations/icons/",
    "abstract final class NdsIcons {",
]
for sid, vb, shapes in entries:
    name = camel(sid)
    lines.append(f"  static final NdsIconData {name} = NdsIconData(")
    lines.append(f"    name: '{sid}',")
    lines.append(f"    viewBox: const Rect.fromLTWH({fmt(vb[0])}, {fmt(vb[1])}, {fmt(vb[2])}, {fmt(vb[3])}),")
    lines.append("    shapes: [")
    for path, stroke in shapes:
        if stroke is None:
            lines.append(f"      NdsIconShape.fill({path}),")
        else:
            lines.append(f"      NdsIconShape.stroke({path}, width: {fmt(stroke)}),")
    lines.append("    ],")
    lines.append("  );")
lines.append("")
lines.append("  static final List<NdsIconData> all = [")
for sid, _, _ in entries:
    lines.append(f"    {camel(sid)},")
lines.append("  ];")
lines.append("}")
open(OUT, "w").write("\n".join(lines) + "\n")
print(f"{len(entries)} icons")
