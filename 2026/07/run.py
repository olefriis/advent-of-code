import sys
L = [l.split() for l in open(sys.argv[1]) if l.strip()]
B = [(w[0], w[3], w[5]) for w in L if w[2] == 'between']
par, off, known = {}, {}, {}  # off: pos(v) - pos(root); known: root -> its position
def find(v):
    if par.setdefault(v, v) == v: return v, 0
    r, o = find(par[v]); par[v] = r; off[v] += o
    return r, off[v]
def link(a, b, d):  # pos(a) - pos(b) = d
    (ra, oa), (rb, ob) = find(a), find(b)
    if ra != rb: par[ra], off[ra] = rb, d + ob - oa
    return ra != rb
for w in L:
    if w[2] not in ('at', 'between'): link(w[0], w[4], complex(*map(int, w[2].split(','))))
ch = True
while ch:  # imply: between lines with rigidly linked ends / midpoint and end link the rest
    ch, E, M = False, {}, {}
    for m, a, b in B:
        (rm, om), (ra, oa), (rb, ob) = find(m), find(a), find(b)
        k = tuple(sorted((ra, rb)))
        if k in E: ch |= link(m, E[k][0], (oa + ob - E[k][1]) / 2)
        else: E[k] = m, oa + ob
        for rx, ox, y in (ra, oa, b), (rb, ob, a):
            if (rm, rx) in M: y2, om2, ox2 = M[rm, rx]; ch |= link(y, y2, 2 * (om - om2) - (ox - ox2))
            else: M[rm, rx] = y, om, ox
def pos(v):
    r, o = find(v)
    return known[r] + o if r in known else None
for w in L:
    if w[2] == 'at': r, o = find(w[0]); known[r] = complex(*map(int, w[3].split(','))) - o
ch = True
while ch:  # propagate: a between line with two points known gives the third
    ch = False
    for m, a, b in B:
        for x, p, q, f in (m, a, b, lambda p, q: (p + q) / 2), (a, m, b, lambda p, q: 2 * p - q), (b, m, a, lambda p, q: 2 * p - q):
            if pos(x) is None and pos(p) is not None and pos(q) is not None:
                r, o = find(x); known[r] = f(pos(p), pos(q)) - o; ch = True
for n in ['SHOVEL', 'X']:
    if n in par and (p := pos(n)) is not None: print(f'{p.real:g},{p.imag:g}')