import re
import sys
from pathlib import Path

from z3 import Real, Solver, sat

TEST_DATA = """\
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
""".splitlines()

AT = re.compile(r"^([A-Z]+) is at (\d+),(\d+)$")
OFFSET = re.compile(r"^([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)$")
BETWEEN = re.compile(r"^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$")


class Point:
    """A complex number a + b*i, modelled as a pair of Z3 reals."""

    def __init__(self, name):
        self.re = Real(f"{name}_re")
        self.im = Real(f"{name}_im")


def parse(data):
    points = {}

    def pt(name):
        if name not in points:
            points[name] = Point(name)
        return points[name]

    constraints = []
    for line in data:
        line = line.strip()
        if not line:
            continue
        if m := AT.match(line):
            a, x, y = m.groups()
            p = pt(a)
            constraints += [p.re == int(x), p.im == int(y)]
        elif m := OFFSET.match(line):
            a, dx, dy, d = m.groups()
            p, q = pt(a), pt(d)
            constraints += [p.re == q.re + int(dx), p.im == q.im + int(dy)]
        elif m := BETWEEN.match(line):
            a, b, c = m.groups()
            p, q, r = pt(a), pt(b), pt(c)
            constraints += [p.re == (q.re + r.re) / 2, p.im == (q.im + r.im) / 2]
        else:
            raise ValueError(f"doh... {line}")
    return points, constraints


def to_num(val):
    frac = val.as_fraction()
    return frac.numerator if frac.denominator == 1 else float(frac)


def run(data, target):
    """Solve the constraints and return target's coordinate as a complex number (x + y*i)."""
    points, constraints = parse(data)
    if target not in points:
        raise KeyError(target)
    s = Solver()
    s.add(constraints)
    if s.check() != sat:
        raise RuntimeError("no solution")
    model = s.model()
    p = points[target]
    return complex(to_num(model.eval(p.re)), to_num(model.eval(p.im)))


if __name__ == "__main__":
    path = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).parent / "day7.txt"
    print(run(TEST_DATA, "SHOVEL"))
    print(run(path.read_text().splitlines(), "SHOVEL"))
    print(run(path.read_text().splitlines(), "X"))
