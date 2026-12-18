// Layout back end for route.py.  Reads a JSON job on stdin, writes JSON on stdout.
// Coordinates here are screen-like: x right, y DOWN (route.py flips Modelica y).
//
// job = {mode: "elk" | "avoid", options: {...},
//        nodes: [{id, x, y, w, h, ports: [{id, x, y, side}]}],   // port x,y absolute
//        edges: [{id, src, dst}]}                                 // port ids
// mode "elk":   ELK layered (elkjs) places nodes and routes edges orthogonally; port
//               positions and sides are fixed relative to their node.
// mode "avoid": node positions kept; libavoid (libavoid-js, WASM) routes every edge
//               orthogonally around the node boxes.
// Packages: elkjs and libavoid-js in TM_LAYOUT_NODE/node_modules (route.py installs them).
import { createRequire } from 'module';
import path from 'path';

const NODE_DIR = process.env.TM_LAYOUT_NODE || path.join(process.env.HOME, '.cache/transform-modeling/node');
const require = createRequire(path.join(NODE_DIR, 'noop.js'));

async function readStdin() {
  const chunks = [];
  for await (const c of process.stdin) chunks.push(c);
  return JSON.parse(Buffer.concat(chunks).toString('utf8'));
}

const SIDE = { left: 'WEST', right: 'EAST', top: 'NORTH', bottom: 'SOUTH' };

async function runElk(job) {
  const ELK = require('elkjs/lib/elk.bundled.js');
  const elk = new ELK();
  const o = job.options || {};
  const graph = {
    id: 'root',
    layoutOptions: {
      'elk.algorithm': 'layered',
      'elk.direction': o.direction || 'RIGHT',
      'elk.edgeRouting': 'ORTHOGONAL',
      'elk.spacing.nodeNode': String(o.nodeNode ?? 20),
      'elk.layered.spacing.nodeNodeBetweenLayers': String(o.betweenLayers ?? 30),
      'elk.spacing.edgeNode': String(o.edgeNode ?? 6),
      'elk.spacing.edgeEdge': String(o.edgeEdge ?? 4),
      'elk.layered.spacing.edgeNodeBetweenLayers': String(o.edgeNode ?? 6),
      'elk.layered.spacing.edgeEdgeBetweenLayers': String(o.edgeEdge ?? 4),
      'elk.layered.nodePlacement.strategy': o.nodePlacement || 'BRANDES_KOEPF',
      'elk.layered.crossingMinimization.strategy': 'LAYER_SWEEP',
      'elk.separateConnectedComponents': 'true',
      'elk.spacing.componentComponent': String(o.componentComponent ?? 30),
      'elk.layered.unnecessaryBendpoints': 'true',
    },
    children: job.nodes.map(n => ({
      id: n.id, width: n.w, height: n.h,
      layoutOptions: { 'elk.portConstraints': 'FIXED_POS' },
      ports: n.ports.map(p => ({
        id: p.id, width: 0, height: 0, x: p.x - n.x, y: p.y - n.y,
        layoutOptions: { 'elk.port.side': SIDE[p.side] || 'EAST' },
      })),
    })),
    edges: job.edges.map(e => ({ id: e.id, sources: [e.src], targets: [e.dst] })),
  };
  const res = await elk.layout(graph);
  const nodes = {};
  for (const c of res.children) nodes[c.id] = { x: c.x, y: c.y };
  const edges = {};
  for (const e of res.edges || []) {
    const pts = [];
    for (const s of e.sections || []) {
      if (!pts.length) pts.push([s.startPoint.x, s.startPoint.y]);
      for (const b of s.bendPoints || []) pts.push([b.x, b.y]);
      pts.push([s.endPoint.x, s.endPoint.y]);
    }
    edges[e.id] = pts;
  }
  return { nodes, edges, engine: 'elkjs layered' };
}

function isOrthogonal(pts) {
  for (let i = 1; i < pts.length; i++) {
    if (Math.abs(pts[i][0] - pts[i - 1][0]) > 1e-6 && Math.abs(pts[i][1] - pts[i - 1][1]) > 1e-6) return false;
  }
  return true;
}

async function runAvoid(job) {
  const { AvoidLib } = await import(path.join(NODE_DIR, 'node_modules/libavoid-js/dist/index-node.mjs'));
  await AvoidLib.load();
  const A = AvoidLib.getInstance();
  // pass 1: pins leave their component on the connector's side.  libavoid falls back to a
  // straight (diagonal) line when it finds no route, e.g. when a neighbouring box blocks
  // that side; pass 2 lets the pins of those edges leave in any direction.
  const first = routeAvoid(A, job, new Set());
  const bad = new Set();
  for (const e of job.edges) if (!isOrthogonal(first.edges[e.id])) { bad.add(e.src); bad.add(e.dst); }
  if (!bad.size) return first;
  const second = routeAvoid(A, job, bad);
  const nBad = r => job.edges.filter(e => !isOrthogonal(r.edges[e.id])).length;
  const best = nBad(second) < nBad(first) ? second : first;
  best.engine += ` (2nd pass, free pin directions for ${bad.size} pins; non-orthogonal left: ${nBad(best)})`;
  return best;
}

function routeAvoid(A, job, freePins) {
  const o = job.options || {};
  const r = new A.Router(A.OrthogonalRouting);
  r.setRoutingParameter(A.shapeBufferDistance, o.buffer ?? 2);
  r.setRoutingParameter(A.idealNudgingDistance, o.nudge ?? 2);
  r.setRoutingParameter(A.segmentPenalty, o.segmentPenalty ?? 10);
  r.setRoutingParameter(A.crossingPenalty, o.crossingPenalty ?? 200);
  r.setRoutingOption(A.nudgeOrthogonalSegmentsConnectedToShapes, true);
  r.setRoutingOption(A.nudgeSharedPathsWithCommonEndPoint, true);
  const dirs = { left: A.ConnDirLeft, right: A.ConnDirRight, top: A.ConnDirUp, bottom: A.ConnDirDown };
  const pinOf = {};
  let cls = 1;
  for (const n of job.nodes) {
    // obstacle = node box grown to contain its own connectors (pins must lie inside)
    let x0 = n.x, y0 = n.y, x1 = n.x + n.w, y1 = n.y + n.h;
    for (const p of n.ports) { x0 = Math.min(x0, p.x); y0 = Math.min(y0, p.y); x1 = Math.max(x1, p.x); y1 = Math.max(y1, p.y); }
    if (x1 - x0 < 1e-6) { x0 -= 0.5; x1 += 0.5; }
    if (y1 - y0 < 1e-6) { y0 -= 0.5; y1 += 0.5; }
    const shape = new A.ShapeRef(r, new A.Rectangle(new A.Point(x0, y0), new A.Point(x1, y1)));
    for (const p of n.ports) {
      const id = cls++;
      const pin = new A.ShapeConnectionPin(shape, id, (p.x - x0) / (x1 - x0), (p.y - y0) / (y1 - y0), true, 0,
        freePins.has(p.id) ? A.ConnDirAll : (dirs[p.side] ?? A.ConnDirAll));
      pin.setExclusive(false);
      pinOf[p.id] = [shape, id];
    }
  }
  const conns = {};
  for (const e of job.edges) {
    const [s1, c1] = pinOf[e.src], [s2, c2] = pinOf[e.dst];
    const c = new A.ConnRef(r, new A.ConnEnd(s1, c1), new A.ConnEnd(s2, c2));
    if (o.hateCrossings) c.setHateCrossings(true);
    conns[e.id] = c;
  }
  r.processTransaction();
  const edges = {};
  for (const [id, c] of Object.entries(conns)) {
    const pl = c.displayRoute();
    const pts = [];
    for (let i = 0; i < pl.size(); i++) { const p = pl.get_ps(i); pts.push([p.x, p.y]); }
    edges[id] = pts;
  }
  const nodes = {};
  for (const n of job.nodes) nodes[n.id] = { x: n.x, y: n.y };
  return { nodes, edges, engine: 'libavoid-js orthogonal' };
}

const job = await readStdin();
const out = job.mode === 'elk' ? await runElk(job) : await runAvoid(job);
process.stdout.write(JSON.stringify(out));
