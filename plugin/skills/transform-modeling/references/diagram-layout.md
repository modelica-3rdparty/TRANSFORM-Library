# Diagram layout

A model an agent writes has no diagram: every component sits at the origin and every
connection is a straight line from one port to another. `tm_layout.py` gives it a readable
one. You describe the arrangement in words (the relation language below); the scripts do
every coordinate: they place and turn the components, route the lines, score the result
and write the `Placement(...)` and `Line(...)` annotations into the `.mo` file. Only
annotation text changes.

## When

- **Lay out after the model works**, as a separate pass: translate and simulate first
  (`tm_run.py`), then lay out, then `tm_run.py check` once more. [verified]
- **Never re-lay a model that already has a diagram unless you are asked to.** `place` and
  `apply` refuse such a model; `--relayout` overrides it. A drawing someone made by hand stays theirs.
  [verified]
- **Adding parts to a drawn model: `extend`.** It keeps every placed component and every
  existing line exactly as they are, places only the components without a Placement (near
  what they connect to, or by the relations you give), and routes only the lines that touch
  them or that have no Line yet. An existing line whose end is off its connector is
  reported, not changed; `--repair-ends` re-routes such lines, only when asked. A Placement
  or Line written as an expression (`origin={x0,0}`) is kept as written. [verified]
- **Moving a few drawn parts: `extend --free a,b`**, only when asked (to clear an overlap,
  say). The named parts are placed again as if new, with their lines; every other
  Placement and Line stays byte-identical, even one off the grid. [verified]
- **Parts declared `if <condition>` and off by default are drawn too** (tools show them
  whatever the condition): their connectors come from their class, and their lines are
  routed like any other. [verified]

## Workflow

```bash
S=${CLAUDE_SKILL_DIR}/scripts
$S/tm_layout.py hints-template My.Model --extra My.mo -o hints.json   # components, ports, connections
# edit hints.json: relations, flow directions, groups (below)
$S/tm_layout.py place My.Model --extra My.mo --hints hints.json --render /tmp/my_layout
#   -> placed scene, score, notes on every guess; look at /tmp/my_layout.png (or .svg)
$S/tm_layout.py place My.Model --extra My.mo --hints hints.json --apply   # write it
$S/tm_run.py check My.Model --extra My.mo
```

`--library` (or `TRANSFORM_LIBRARY`) as for the other scripts. A model inside the library
is found from its name; a model in its own file needs `--extra FILE` (written in place, or
to `--out-mo`). `extend` takes the same arguments and an optional `--hints`.

Read the score line: **hard problems must be 0** (a component without a placement,
overlapping icons, a line end off its connector, a line through another icon);
`place --apply` writes nothing while any remain (`--allow-hard` overrides it). The soft
numbers (crossings, bends, diagonal segments, signal lines running right to left) guide;
fewer is better. `place` and `extend` then list every hard problem (one entry per problem
the score counts: a line through two icons is two) and every connection left without a
Line, by name, with the reason. Each `note:` line names a guess the placer
made — a component it placed by the default rule, a hint it could not apply. Fix the hints
and place again; it is cheap.

**Grid.** `place` puts every component's centre on a crossing of a 20-unit grid (the
default 20 x 20 icon), so parts in a row or column sit whole grid steps apart and repeated
parts line up; `extend` does it only for the parts it places, never for a drawn one.
The exception is the model's own inputs and outputs on their edge: they are on the grid
along the edge only, because across it the border rule places them (an output's back on the
border puts a 20-wide RealOutput's centre 10 outside it, as MSL draws it), and the score
checks them the same way. `--pitch P` changes the grid (an even number up to 100);
`--pitch 0` turns it off. The cost: a line to a connector that is not a whole grid step from
its icon's centre (an Add block's inputs, 6 off it) takes a bend. `off_grid_centres` (soft)
counts centres off the grid; Line points stay on the 2-unit grid (`off_grid`). [verified]

`interface_off_edge` (soft) counts the model's own inputs and outputs that are not on their
edge of the diagram (see Interface connectors). `oversized_connector` (soft) counts the
model's own connectors drawn more than 2.5 times their class's default size. The default is the class extent times its initialScale: 20 x 20
for fluid ports and RealOutput, 40 x 40 for RealInput and the signal buses (initialScale
0.2), and the library's examples draw them at that size or smaller. A connector the size of a component is a
mistake; draw it at its default. [verified]

## The relation language

<!-- relation-language:start -->
A hints file says how an engineer would arrange a model's diagram, in words, without any
coordinates. A script turns it into positions, rotations and routed lines. The file is
JSON with four optional parts:

```json
{
  "spacing": "normal",
  "components": {
    "feedPipe":  {"flow": "down"},
    "valve":     {"orient": "horizontal"},
    "drain":     {"port": "left"},
    "levelPlot": {"size": "large"}
  },
  "relations": [
    ["feedTank", "left_of", "valve"],
    ["feedPipe", "below", "feedTank"],
    ["valve", "same_row", "drain"],
    ["levelPlot", "below", "valve", "wide"]
  ],
  "groups": [
    {"name": "valveControl", "members": ["setPoint", "controller"], "arrange": "signal_flow", "direction": "right"}
  ]
}
```

**Names** are the component instance names from the model (`valve`, not `valve.port_a`). A
group's name can be used in relations like a component name.

**relations** — a list of `[a, relation, b]`, optionally with a fourth word for the gap:
- `left_of`, `right_of`: a is in a column left (right) of b. This orders the two and nothing
  else: it does not put them in the same row.
- `above`, `below`: a is in a row above (below) b. It does not put them in the same column.
- `same_row`, `same_column`: a and b are aligned horizontally (vertically). Use these when
  alignment matters. Parts in one row that no relation orders are put side by side in the
  order their connections suggest, else in declaration order (the same for a column).
- gap (optional 4th word): `close`, `normal` (default) or `wide` — the space between a and b.
Where the relations leave a row or column open, the connections decide: a connector facing
down puts its neighbour below, two connectors facing each other sideways share a row, and a
part joining a row above to a row below (a vertical pipe between a tank and a pump) gets a
row between them. Connected neighbours facing each other are lined up when that overlaps
nothing. Contradicting relations are dropped (later ones first) and reported.

**components** — optional, per component, how it is turned:
- `flow`: `right`, `left`, `up` or `down` — the direction flow runs through it, inlet to
  outlet (port_a to port_b). For a signal block: input to output. "A vertical pipe, flow
  upwards" is `{"flow": "up"}`.
- `orient`: `horizontal` or `vertical` — the axis only; the script picks the direction.
- `port`: `right`, `left`, `up` or `down` — for a part with one connected point (a
  boundary, a sensor on a pipe, a heat source), the side that connected point is on.
- `size`: `small`, `normal` (default), `large` or `xlarge` (0.6, 1, 1.5, 2 times the default
  size, which is the class's own icon size times its initialScale, usually 20 x 20).
- `edge`: `left`, `right`, `top`, `bottom` or `none` — only for the model's own connectors:
  the edge of the diagram it sits on (inputs go on the left and outputs on the right without
  it; `none` places it like any other part).
Without these, each component is turned so that its connection points face the components
they connect to. An icon is never turned upside down unless a hint leaves no other way;
mirroring is preferred.

**groups** — optional; members are placed inside the group's own box, and the group is
placed as one unit by the relations:
- `arrange`: `row` (members left to right in the listed order), `column` (top to bottom in
  the listed order) or `signal_flow` (automatic layered layout by signal direction, inputs
  to outputs).
- `direction`: `right` (default for row and signal_flow), `left`, `down` (default for
  column), `up`. A control section feeding something on its left uses `"direction": "left"`.
- `edge`: as for a component; applies to the group's members that are the model's own
  connectors (they leave the group and go on that edge).
A relation between two members of one group is ignored (the arrangement decides).

**spacing** — `tight`, `normal` (default) or `wide`: the gap between rows and columns.

**Components you do not mention** are placed next to the placed component they connect to,
on the side its connected point faces (between them when they join two or more placed
parts). Unconnected ones (System, UnitTests, plots) go to the top-left corner (System), the
top-right corner (UnitTests) or a row under the drawing, unless you place them.
<!-- relation-language:end -->

## Interface connectors

The model's own connectors (its interface, declared in the model, not in a component) are
drawn on the edge of the diagram, as MSL and TRANSFORM draw them, so signals read left to
right. [verified — 208 connectors of 60 MSL 4.1.0 and 45 TRANSFORM classes: 108
of 125 inputs on the left edge, 73 of 83 outputs on the right; 163 of those 181 sit just
outside the border, touching it, at their class's default size]

- **By default** an input (RealInput, IntegerInput, BooleanInput, or any `input`
  connector) goes on the left edge with its tip on the border; an output on the right edge
  with its flat back on the border; at the class's default size, pointing left to right.
  Fluid and heat ports stay where the relations and connections put them.
- **Order:** along each edge in the order of what each connector connects to (top to
  bottom on the sides, left to right on top and bottom), so the lines are short and do not
  cross; neighbours at least touching; one connected to nothing placed goes after the rest.
- **The extent comes first:** it is set from the placed parts (never smaller than the one
  the class already has), then the connectors are put on it; an edge too short for its
  connectors makes the extent larger.
- **`"edge"`** on a component or a group puts a connector on another edge (an input on
  top, a fluid port at the bottom) or, with `none`, keeps it among the parts. A relation or
  group naming a connector that goes on an edge is ignored, with a note.
- **`extend`** puts only a new connector (no Placement) on its edge of the existing extent;
  a drawn one stays where it is, wherever that is, unless `--free` names it. The extent
  grows only if the edge has no room.
- The score counts `interface_off_edge` (soft): an input or output not on its edge.
  `score` of a file does not know your hints and counts against the default edges.

## Writing good hints

1. **Describe the physical arrangement first**, the way the plant is drawn on paper: a loop
   as a rectangle (downcomer down on the left, riser up on the right, the tank on top, the
   pump or resistance at the bottom), a cycle clockwise. Then give each pipe its `flow`.
   [verified — the library's loop and cycle examples come out recognisable]
2. **Relations order; they do not align.** `["pump", "left_of", "tank"]` says nothing about
   height. When two parts must share a row or column, say `same_row` / `same_column`; when
   the connection between them already says it (two ports facing each other), leave it.
   [verified — an earlier version aligned on `left_of` and put a resistance between two
   pipes instead of under them]
3. **Name only the parts whose place matters.** Sensors, boundaries and small blocks follow
   what they connect to; give a `port` side for a one-port part when the side matters.
4. **Control sections are groups** (`signal_flow`), placed beside what they act on, with a
   `direction` pointing at it.
5. **`large` is for the main equipment only** (vessels, turbines, heat exchangers); it
   adds half the size. Spread comes from `spacing` and the gap words.

## What the scripts guarantee

- **Annotation text only.** Outside `annotation(...)` the file stays byte-identical: before
  writing, the annotation-free text before and after is compared, and so is every piece of
  annotation content other than the Placement transformation, Line points, colour and
  smooth, and the Diagram extent; omc must load the new text without an error, read it
  back and score it the same as the planned layout; omc's checkModel must pass (a
  failure the original text already has is reported, not blamed on the layout). If any
  check fails, nothing is written. [verified — round trip on ten library examples, both
  tools]
- **Existing annotation content is kept:** a Placement's other arguments
  (`iconTransformation`, `visible`), `Dialog(...)` and other items, a Line's colour,
  thickness and pattern. A new Line gets its connector's colour. A re-routed Line loses
  `smooth=Smooth.Bezier` (the route is a polyline). [verified]
- **A connection inside a `for` loop gets no Line** (one annotation would serve every
  iteration); tools draw it straight, and the scorer counts it as `no_line`. `place` and
  `extend` leave it as the file has it, so the score they print before writing is the
  score of what gets written. [verified]
- **Components and connections declared in a base class keep their base-class drawing.**
  [verified]
- **extend writes only if the drawing is not worse:** no hard problem the drawing did not
  have may appear, even when `--free` removes others (`--allow-hard` writes anyway; the
  hard-problem count still may not rise), and the soft score may rise by at most 1 + 1.5
  per routed line (`--margin`). The output names each new hard problem. [verified]
  A connect with no Line counts 2 in that soft score, before and after: a drawn line with
  3 bends and 1 crossing costs 1.75, so drawing a missing line counts as an improvement,
  and a line extend leaves undrawn (a `for` loop, an unknown end) costs the same on both
  sides. [verified]

## Known gaps

Found on one re-lay of a large drawn plant model (64 parts, 96 connections, a ring of fluid
parts with heat paths inside and outside it). Each is [once]. None is fixed in the
scripts yet; each says what to do until it is.

- **A re-lay leaves some lines on their old route.** Two kinds of connect are not matched
  to a new route: one inside a `for` loop that the file already draws (Dymola writes one
  Line for the whole loop), and one whose subscript is an expression
  (`a.heatPorts[idx[m]]`). After `place --relayout` their Lines still run to where the
  parts used to be (16 of the 96 there). Until fixed: set those Lines yourself, matched by
  the connect's text and, where that fails, by its position in the file; then render the
  written file and look for a line that ends off its connector.
- **The relations cannot hold a ring with parts inside it.** Flow chains order the parts
  along a loop, but nothing says "these parts lie inside the loop, those outside", so the
  automatic placement of such a drawing comes out loose. Until fixed: give every part its
  exact place (in `scripts/tmlayout/place.py`: a `Placer` on the stripped scene, each
  part's `origin` and `orient`, then `build_scene`) and keep the scripts' score, checks and
  write-back.
- **Lines from a signal bus cross the drawing.** A bus's connection point is its centre and
  the router takes each of its lines the shortest way, through the parts (the routed result
  there: 31 lines through a box, 29 not orthogonal). Until fixed: put the bus and the
  signal blocks in a row along one edge and give the signal lines their corner points by
  hand, along a channel no part stands in. Hard problems must still be 0.

## Tools it needs

- **omc** (OpenModelica) reads the geometry: required.
- **Node.js** routes the lines (libavoid-js) and arranges `signal_flow` groups (elkjs).
  The two packages are installed on first use into `~/.cache/transform-modeling/node`
  (`$TM_LAYOUT_NODE`), pinned versions, `npm install --ignore-scripts`.
- Without Node: **Dymola** routes the lines (`SetConnectionRoute`, run headless on a renamed
  copy of the class; Dymola loads the model's file but never saves it).
- Without either: components are placed and lines left without a route (tools draw them
  straight); the score says `no_line`.
- **Pillow** (optional) adds a PNG beside the SVG render.
