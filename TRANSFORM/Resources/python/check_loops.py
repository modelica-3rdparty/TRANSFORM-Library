#!/usr/bin/env python3
"""Check that the heights around every closed fluid loop of a model add up to zero, and draw the loops.

    python3 TRANSFORM/Resources/python/check_loops.py TRANSFORM.Fluid.Examples.NaturalCirculation
    python3 TRANSFORM/Resources/python/check_loops.py MyPlant.Loop --load path/to/MyPlant/package.mo --draw loops.svg

A loop whose heights do not add up to zero drives a flow that is not there in the plant, and no simulation
tool warns about it. This script reads the flattened model from OpenModelica (omc must be installed). It does
not compile or run the model, and needs nothing but Python.

Height of a part from port_a to port_b, the first that exists: geometry.dheights, geometry.dheight, dheight,
height_ab. Vessels of the Modelica Standard Library have a height at every port. A part without any of these
counts as level: --verbose lists those parts. A loop that closes only through a boundary is not a loop here.

Exit code: 0 every loop closes, 1 a loop does not close, 2 a loop cannot be checked or the model cannot be read.
"""
import argparse
import math
import re
import subprocess
import sys
import tempfile
from collections import defaultdict, deque
from html import escape
from pathlib import Path

LIBRARY = Path(__file__).resolve().parents[2] / "package.mo"
NAME = r"(?:'[^']+'|[A-Za-z_$]\w*)(?:\[[^\[\]]*\])?(?:\.(?:'[^']+'|[A-Za-z_]\w*)(?:\[[^\[\]]*\])?)*"


class Unknown(Exception):
    """A value the script cannot work out from the flattened model."""


# ---------------------------------------------------------------- values from the flattened model
class Values:
    """Evaluates parameters and simple equations of a flattened model, only when they are asked for."""

    TOKEN = re.compile(rf"\s*(?:(?P<num>\d+\.?\d*(?:[eE][-+]?\d+)?)|(?P<str>\"(?:[^\"\\]|\\.)*\")|(?P<name>{NAME})"
                       r"|(?P<op>\.\*|\./|\.\+|\.-|\.\^|<=|>=|<>|==|[-+*/^(){},<>=:]))")
    FUNCTIONS = {"sin": math.sin, "cos": math.cos, "tan": math.tan, "asin": math.asin, "acos": math.acos,
                 "atan": math.atan, "atan2": math.atan2, "sqrt": math.sqrt, "exp": math.exp, "log": math.log,
                 "abs": abs, "noEvent": lambda x: x, "integer": math.floor, "floor": math.floor,
                 "ceil": math.ceil, "smooth": lambda _, x: x, "homotopy": lambda x, _=None: x, "Real": float,
                 "div": lambda x, y: float(int(x / y)), "mod": lambda x, y: x - math.floor(x / y) * y}

    def __init__(self, text):
        self.source, self.alias, self.declared = {}, {}, set()
        self.cache, self.active = {}, set()
        declaration = re.compile(rf"^\s*(?:(?:final|parameter|constant|protected|public|input|output|discrete)\s+)*"
                                 rf"(?:Real|Integer|Boolean)(?:\[[^\]]*\])?\s+({NAME})")
        # only equations that always hold: those inside an if or for are indented further
        equation = re.compile(rf"^  ({NAME}) = (.*);\s*$")
        for line in text.replace("/*Real*/", "").splitlines():
            found = declaration.match(line)
            if found:
                self.declared.add(found[1])
                rest = self._skip_attributes(line[found.end():])
                if rest.startswith("="):
                    self.source.setdefault(found[1], self._strip_comment(rest[1:]))
            else:
                found = equation.match(line)
                if found:
                    self.source.setdefault(found[1], found[2])
                    if re.fullmatch(NAME, found[2]):
                        self.alias.setdefault(found[2], found[1])

    @staticmethod
    def _skip_attributes(rest):
        rest = rest.lstrip()
        if not rest.startswith("("):
            return rest
        depth, quoted, k = 0, False, 0
        while k < len(rest):
            c = rest[k]
            if quoted:
                k += c == "\\"
                quoted = c != '"'
            elif c == '"':
                quoted = True
            elif c in "()":
                depth += 1 if c == "(" else -1
                if depth == 0:
                    return rest[k + 1:].lstrip()
            k += 1
        return ""

    @staticmethod
    def _strip_comment(rest):
        return re.sub(r'\s*(?:"(?:[^"\\]|\\.)*")?\s*;\s*$', "", rest)

    def __contains__(self, name):
        """Is there such a variable, whether or not its value can be read?"""
        return any(n in self.source or n in self.declared for n in (name, name + "[1]"))

    def __getitem__(self, name):
        if name in self.cache:
            return self.cache[name]
        if name in self.active:
            raise Unknown(name)
        self.active.add(name)
        try:
            value = self._find(name)
        except (ArithmeticError, ValueError, TypeError, IndexError, RecursionError):
            raise Unknown(name) from None
        finally:
            self.active.discard(name)
        self.cache[name] = value
        return value

    def _find(self, name):
        if name in self.source:
            return self.evaluate(self.source[name])
        if name.endswith("]"):                       # an element of an array given as a whole
            stem, _, index = name[:-1].rpartition("[")
            if not re.fullmatch(r"[\d,]+", index):   # the index is itself an expression
                where = [str(int(self.evaluate(i))) for i in re.split(r",(?![^()]*\))", index)]
                return self[f"{stem}[{','.join(where)}]"]
            if stem in self.source:
                value = self[stem]
                try:
                    for i in index.split(","):
                        value = value[int(i) - 1]
                    return value
                except (ValueError, IndexError, TypeError):
                    raise Unknown(name) from None
        # an array given element by element
        if name + "[1]" in self.source or (name + "[1]" in self and name not in self.alias):
            elements, i = [], 1
            while f"{name}[{i}]" in self:
                elements.append(self[f"{name}[{i}]"])
                i += 1
            return elements
        if name in self.alias:                       # given from the other side: other = name
            return self[self.alias[name]]
        raise Unknown(name)

    def evaluate(self, text):
        tokens, at = [], 0
        text = text.strip()
        while at < len(text):
            found = self.TOKEN.match(text, at)
            if not found:
                raise Unknown(text)
            tokens.append((found.lastgroup, found[found.lastgroup]))
            at = found.end()
        self_tokens = _Tokens(tokens)
        value = self._if(self_tokens)
        if self_tokens.peek() is not None:
            raise Unknown(text)
        return value

    # one method for each level of precedence
    def _if(self, t):
        if not t.take("if"):
            return self._or(t)
        condition = self._if(t)
        t.need("then")
        # both branches are read, but only the chosen one has to have a value
        yes = self._attempt(t)
        t.need("else")
        no = self._attempt(t)
        chosen = yes if condition else no
        if isinstance(chosen, Unknown):
            raise chosen
        return chosen

    def _attempt(self, t):
        start = t.at
        try:
            return self._if(t)
        except Unknown as problem:
            t.at = start
            t.skip()
            return problem

    def _or(self, t):
        value = self._and(t)
        while t.take("or"):
            other = self._and(t)
            value = value or other
        return value

    def _and(self, t):
        value = self._not(t)
        while t.take("and"):
            other = self._not(t)
            value = value and other
        return value

    def _not(self, t):
        return not self._not(t) if t.take("not") else self._relation(t)

    def _relation(self, t):
        a = self._sum(t)
        for op, f in (("<=", lambda x, y: x <= y), (">=", lambda x, y: x >= y), ("==", lambda x, y: x == y),
                      ("<>", lambda x, y: x != y), ("<", lambda x, y: x < y), (">", lambda x, y: x > y)):
            if t.take(op):
                return f(a, self._sum(t))
        return a

    def _sum(self, t):
        value = _elementwise(lambda x: -x, self._product(t)) if t.take("-") else (t.take("+"), self._product(t))[1]
        while True:
            if t.take("+") or t.take(".+"):
                value = _elementwise(lambda x, y: x + y, value, self._product(t))
            elif t.take("-") or t.take(".-"):
                value = _elementwise(lambda x, y: x - y, value, self._product(t))
            else:
                return value

    def _product(self, t):
        value = self._power(t)
        while True:
            if t.take("*") or t.take(".*"):
                value = _elementwise(lambda x, y: x * y, value, self._power(t))
            elif t.take("/") or t.take("./"):
                value = _elementwise(_divide, value, self._power(t))
            else:
                return value

    def _power(self, t):
        value = self._atom(t)
        if t.take("^") or t.take(".^"):
            value = _elementwise(lambda x, y: x ** y, value, self._atom(t))
        return value

    def _atom(self, t):
        if t.take("-"):
            return _elementwise(lambda x: -x, self._atom(t))
        if t.take("("):
            value = self._if(t)
            t.need(")")
            return value
        if t.take("{"):
            return self._list(t, "}")
        kind, word = t.next()
        if kind == "num":
            return float(word)
        if kind != "name":
            raise Unknown(word)
        if word in ("true", "false"):
            return word == "true"
        if not t.take("("):
            return self[word]
        if word == "array":
            return self._comprehension(t)
        arguments = self._list(t, ")")
        if word in ("sum", "max", "min"):
            flat = _flatten(arguments)
            return sum(flat) if word == "sum" else (max if word == "max" else min)(flat)
        if word == "fill" and len(arguments) == 2:
            return [arguments[0]] * int(arguments[1])
        if word in self.FUNCTIONS:
            try:
                return _elementwise(self.FUNCTIONS[word], *arguments)
            except (ValueError, TypeError):
                raise Unknown(word) from None
        raise Unknown(word + "()")

    def _comprehension(self, t):
        """array(expression for i in 1:n)"""
        start, depth = t.at, 1
        while depth:
            word = t.next()[1]
            depth += (word in ("(", "{")) - (word in (")", "}"))
        body = t.tokens[start:t.at - 1]
        words = [word for _, word in body]
        if words.count("for") != 1:
            raise Unknown("array()")
        k = words.index("for")
        variable = words[k + 1]
        limits = _Tokens(body[k + 3:])
        first = self._sum(limits)
        limits.need(":")
        last = self._sum(limits)
        pattern = re.compile(rf"(?<![\w.$]){re.escape(variable)}(?![\w.])")
        return [self._if(_Tokens([("num", str(i)) if word == variable else (kind, pattern.sub(str(i), word))
                                  for kind, word in body[:k]])) for i in range(int(first), int(last) + 1)]

    def _list(self, t, end):
        items = []
        while not t.take(end):
            items.append(self._if(t))
            if not t.take(","):
                t.need(end)
                break
        return items


class _Tokens:
    def __init__(self, tokens):
        self.tokens, self.at = tokens, 0

    def peek(self):
        return self.tokens[self.at][1] if self.at < len(self.tokens) else None

    def next(self):
        if self.at >= len(self.tokens):
            raise Unknown("end of expression")
        self.at += 1
        return self.tokens[self.at - 1]

    def take(self, word):
        if self.peek() == word:
            self.at += 1
            return True
        return False

    def need(self, word):
        if not self.take(word):
            raise Unknown(f"{word} expected")

    def skip(self):
        """Pass over one branch of an if expression."""
        depth = nested = 0
        while self.peek() is not None:
            word = self.peek()
            if depth == 0 and nested == 0 and word in ("else", ")", "}", ","):
                return
            depth += (word in ("(", "{")) - (word in (")", "}"))
            nested += (word == "if") - (word == "else")
            self.at += 1


def _divide(x, y):
    if y == 0:
        raise Unknown("division by zero")
    return x / y


def _elementwise(f, *values):
    lists = [v for v in values if isinstance(v, list)]
    if not lists:
        return f(*values)
    if len({len(v) for v in lists}) != 1:
        raise Unknown("array sizes")
    return [_elementwise(f, *(v[i] if isinstance(v, list) else v for v in values)) for i in range(len(lists[0]))]


def _flatten(value):
    return [x for v in value for x in _flatten(v)] if isinstance(value, list) else [value]


# ---------------------------------------------------------------- parts, ports and connections
def owner(port):
    return port.rpartition(".")[0]


def port_name(port):
    return re.sub(r"\[.*", "", port.rpartition(".")[2])


def balances(text):
    """Equations that say that the mass flow rates of some ports add up to zero."""
    term = rf"{NAME}\.m_flow"
    line = re.compile(rf"^  -?\(?-?{term}\)?(?:\s*[-+]\s*\(?-?{term}\)?)*\s*=\s*0(?:\.0)?;\s*$")
    for row in text.splitlines():
        if "m_flow" in row and line.match(row):
            yield [p[: -len(".m_flow")] for p in re.findall(term, row)]


class Loops:
    """The graph of the fluid ports of a model. An edge is (port, port, rise, part); a rise of None is unknown."""

    def __init__(self, text):
        self.values = Values(text)
        self.level, self.unknown, self.edges = [], {}, []
        rows = list(balances(text))
        # a port that never carries flow (a sensor, a closed end) is no way through a part
        still = {ports[0] for ports in rows if len(ports) == 1}
        rows = [[p for p in ports if p not in still] for ports in rows if len(ports) > 1]
        joined = [ports for ports in rows if len({owner(p) for p in ports}) > 1]
        wired, outside = set(), set()                # ports connected to something inside, outside their part
        for ports in joined:
            for p in ports:
                inside = any(q != p and (owner(q).startswith(owner(p) + ".") or not owner(p)) for q in ports)
                (wired if inside else outside).add(p)
        own = defaultdict(list)                      # ports of one part only: its mass balance, or
        for ports in rows:                           # a part connected to itself if they are connected nowhere else
            if ports and len({owner(p) for p in ports}) == 1:
                if outside.isdisjoint(ports):
                    joined.append(ports)
                else:
                    own[owner(ports[0])].append(ports)
        self.edges = [(ports[0], p, 0.0, None) for ports in joined if ports for p in ports[1:]]
        parts, inner = defaultdict(set), defaultdict(set)
        for p in {p for ports in joined for p in ports}:
            (inner if p in wired else parts)[owner(p)].add(p)
        self.parts = {}
        for part, ports in sorted(parts.items()):
            if len(ports) > 1:
                self._add_part(part, sorted(ports), own[part])
            elif inner[part]:                        # half wired, half equations: the way through is not visible
                self.edges += [(*ports, p, None, part) for p in inner[part]]

    def _rise(self, part):
        for name in ("geometry.dheights", "geometry.dheight", "dheight", "height_ab"):
            full = f"{part}.{name}"
            if full in self.values:
                return sum(_flatten([self.values[full]]))
        return None

    def length(self, part):
        for name in ("geometry.dlengths", "geometry.length", "geometry.dlength", "length"):
            try:
                return sum(_flatten([self.values[f"{part}.{name}"]]))
            except Unknown:
                pass
        return 0.0

    def _height(self, part, port, rise):
        """Height of a port above port_a of its part; None if unknown."""
        name = port_name(port)
        of_vessel = f"{part}.portsData_height{port[len(owner(port)) + 1 + len(name):]}"
        if name == "ports" and of_vessel in self.values:   # vessels of the Modelica Standard Library
            try:
                return self.values[of_vessel]
            except Unknown:
                return None
        if name in ("port_a", "ports_a") or rise == 0:
            return 0.0
        return rise if name in ("port_b", "ports_b") else None

    def _add_part(self, part, ports, own):
        try:
            rise = self._rise(part)
            if rise is None:
                rise = 0.0
                if f"{part}.portsData_height" not in self.values:
                    self.level.append(part)
        except Unknown as problem:
            rise = None
            self.unknown[part] = str(problem)
        self.parts[part] = rise
        # the two sides of a heat exchanger have a mass balance each; ports without one share one volume
        groups = [set(ports) & set(balance) for balance in own]
        groups.append(set(ports).difference(*groups))
        for group in groups:
            if len(group) < 2:
                continue
            first, *others = sorted(group, key=lambda p: (self._height(part, p, rise) is None, p))
            start = self._height(part, first, rise)
            for p in others:
                height = self._height(part, p, rise)
                known = rise is not None and None not in (start, height)
                self.edges.append((first, p, height - start if known else None, part))

    def closed(self):
        """Every independent loop: its parts in order, each with the rise along the loop, None if unknown."""
        tree, root, loops = defaultdict(list), {}, []

        def top(p):
            while root.setdefault(p, p) != p:
                root[p] = root[root[p]]
                p = root[p]
            return p
        # known rises first: then no loop of known parts is reported as unknown
        for a, b, rise, part in sorted(self.edges, key=lambda edge: edge[2] is None):
            if top(a) != top(b):
                root[top(a)] = top(b)
                tree[a].append((b, rise, part))
                tree[b].append((a, None if rise is None else -rise, part))
            else:
                loops.append(self._loop(tree, b, a, rise, part))
        return [steps for steps in loops if steps]

    @staticmethod
    def _loop(tree, start, end, rise, part):
        """From start through the tree to end, and back to start through the part that closes the loop."""
        before, queue = {start: None}, deque([start])
        while end not in before:
            p = queue.popleft()
            for q, r, name in tree[p]:
                if q not in before:
                    before[q] = (p, r, name)
                    queue.append(q)
        steps, p = [(part, rise, end)], end          # (part, rise, entered at)
        while before[p]:
            q, r, name = before[p]
            steps.insert(0, (name, r, q))
            p = q
        steps = [step for step in steps if step[0]]
        if sum(1 if port_name(x) in ("port_b", "ports_b") else -1 for _, _, x in steps) > 0:
            steps = [(name, None if r is None else -r, x) for name, r, x in reversed(steps)]
        return [(name, None if r is None else r + 0.0) for name, r, _ in steps]


# ---------------------------------------------------------------- reading, reporting, drawing
class Unreadable(Exception):
    """OpenModelica gave no flattened model."""


def flatten_model(model, load, omc):
    if not re.fullmatch(NAME, model):
        raise Unreadable("give the full name of a model, such as MyPlant.Loop, and its file with --load")
    with tempfile.TemporaryDirectory() as folder:
        out, script = Path(folder) / "flat.txt", Path(folder) / "flat.mos"
        lines = [f'if not loadFile("{Path(f).resolve().as_posix()}") then print(getErrorString()); exit(1); end if;' for f in load]
        lines += [f's := instantiateModel({model});', 'e := getErrorString();',
                  'if s == "" then print(e); exit(1); end if;', f'writeFile("{out.as_posix()}", s);']
        script.write_text("\n".join(lines))
        try:
            run = subprocess.run([omc, str(script)], capture_output=True, text=True, cwd=folder)
        except OSError as problem:
            raise Unreadable(f"OpenModelica did not start ({problem})") from None
        if not out.exists():
            raise Unreadable(f"OpenModelica could not read the model\n{(run.stdout + run.stderr).strip()[-1500:]}")
        return out.read_text()


def draw(path, title, loops, lengths, tol):
    """Height along each loop, unrolled, as one SVG file."""
    width, tall, left, top = 900, 260, 60, 48
    rows = []
    for number, (steps, total) in enumerate(loops):
        x = z = 0.0
        points, names = [(0.0, 0.0)], []
        span = max(sum(lengths(n) for n, _ in steps), 1e-9)
        for name, rise in steps:
            size = max(lengths(name), abs(rise))
            points.append((x + size, z + rise))
            if size > 0.02 * span:
                names.append((x + size / 2, z + rise / 2, name))
            x, z = x + size, z + rise
        low, high = min(p[1] for p in points), max(p[1] for p in points)
        sx, sy = (width - left - 30) / max(x, 1e-9), (tall - 70) / max(high - low, 1e-9)
        base = top + number * tall

        def at(p):
            return f"{left + p[0] * sx:.1f},{base + 35 + (high - p[1]) * sy:.1f}"
        bad = abs(total) > tol
        colour = "#c0392b" if bad else "#1f77b4"
        text = f"does not close: {total:+.3f} m" if bad else "closes"
        rows.append(f'<text x="{left}" y="{base + 12}" font-weight="bold" fill="{colour}">Loop {number + 1}: {text}</text>')
        for h in {low, 0.0, high}:
            y = at((0, h)).split(",")[1]
            rows.append(f'<path d="M{left},{y} H{width - 30}" stroke="#ddd"/><text x="{left - 6}" y="{float(y) + 4:.1f}" '
                        f'text-anchor="end">{h:.2f}</text>')
        rows.append(f'<polyline points="{" ".join(map(at, points))}" fill="none" stroke="{colour}" stroke-width="3"/>')
        for px, pz, name in names:
            cx, cy = at((px, pz)).split(",")
            rows.append(f'<text x="{cx}" y="{float(cy) - 9:.1f}" text-anchor="middle" fill="#333" '
                        f'stroke="white" stroke-width="3" paint-order="stroke">{escape(name)}</text>')
        for p, fill in ((points[0], "white"), (points[-1], "black")):
            cx, cy = at(p).split(",")
            rows.append(f'<circle cx="{cx}" cy="{cy}" r="5" fill="{fill}" stroke="black"/>')
    height = top + len(loops) * tall
    Path(path).write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" font-family="sans-serif" font-size="11">'
        f'<rect width="100%" height="100%" fill="white"/><text x="{left}" y="22" font-size="13">{escape(title)}</text>'
        f'<text x="{left}" y="37" fill="#666">Height in m along each loop, from the white dot to the black dot</text>'
        f'{"".join(rows)}</svg>', encoding="utf-8")


def main(arguments=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("model", nargs="?", help="full name of the model")
    parser.add_argument("--load", action="append", default=[], metavar="FILE", help="package.mo of your own library")
    parser.add_argument("--tol", type=float, default=0.01, help="largest height error of a loop, in m (default 0.01)")
    parser.add_argument("--draw", metavar="FILE.svg", help="draw the height along each loop")
    parser.add_argument("--omc", default="omc", help="the OpenModelica compiler")
    parser.add_argument("--flat", metavar="FILE", help="read this text from OpenModelica's instantiateModel instead of a model")
    parser.add_argument("--verbose", action="store_true", help="list the parts of every loop and the level parts")
    args = parser.parse_args(arguments)
    if bool(args.model) == bool(args.flat):
        parser.error("give the name of a model, or --flat FILE")
    try:
        text = Path(args.flat).read_text() if args.flat else flatten_model(args.model, [LIBRARY, *args.load], args.omc)
        if not re.search(r"^end [^;]+;\s*$", text, re.M) or not re.match(r"\s*(//.*\s*)*(class|model|function|package)\b", text):
            raise Unreadable("this is not a flattened model")
    except (OSError, UnicodeError, Unreadable) as problem:
        print(f"{args.model or args.flat}: {problem}", file=sys.stderr)
        return 2
    title = args.model or Path(args.flat).stem
    found = Loops(text)
    loops, unclear = [], []
    for steps in found.closed():
        if any(rise is None for _, rise in steps):
            unclear.append(steps)
        else:
            loops.append((steps, sum(rise for _, rise in steps)))
    loops.sort(key=lambda item: -abs(item[1]))
    bad = [item for item in loops if abs(item[1]) > args.tol]
    count = len(loops) + len(unclear)
    print(f"{title}: {count} closed loop{'s' * (count != 1)}, {len(bad)} with heights that do not add up to zero"
          + (f", {len(unclear)} that cannot be checked" if unclear else ""))
    for number, (steps, total) in enumerate(loops, 1):
        if abs(total) > args.tol or args.verbose:
            print(f"\nLoop {number}: {'ends %+.3f m from where it started' % total if abs(total) > args.tol else 'closes'}")
            for name, rise in steps:
                if rise or args.verbose:
                    print(f"  {rise:+9.3f} m  {name}")
    for number, steps in enumerate(unclear, len(loops) + 1):
        print(f"\nLoop {number}: cannot be checked")
        for name, rise in steps:
            if rise is None:
                reason = f"its height cannot be read from the model ({found.unknown[name]})" if name in found.unknown else \
                    "the height between the two ports used is not known"
                print(f"  {name}: {reason}")
    if args.verbose and found.level:
        print("\nNo height given, taken as level: " + ", ".join(sorted(found.level)))
    if args.draw and loops:
        draw(args.draw, title, loops, found.length, args.tol)
        print(f"\nDrawn: {args.draw}")
    return 1 if bad else 2 if unclear else 0


if __name__ == "__main__":
    sys.exit(main())
