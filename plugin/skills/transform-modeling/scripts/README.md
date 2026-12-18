# transform-modeling scripts

Four command-line tools for building Modelica models with the TRANSFORM
library. Python 3 standard library only; no install step. `tm_layout.py` also
needs OpenModelica (omc), and Node.js or Dymola to route lines.

The library is the `TRANSFORM` package folder (the one holding
`package.mo`), or a folder that contains it. Give it with `--library DIR` or
set `TRANSFORM_LIBRARY`.

## tm_class.py: does this class exist?

```
tm_class.py TRANSFORM.Fluid.Volumes.SimpleVolume [--library DIR] [--extra DIR ...]
```

Found: the kind, file and line, and description string (a package also lists
its members). Not found: the deepest part of the name that exists, the closest
names there, any file of that name elsewhere in the library, and the members
of that package. Classes nested inside a `.mo` file are found too. Members
inherited through `extends` are not seen.

Exit: 0 found, 1 not found, 3 setup error.

## tm_index.py: find an example to start from

```
tm_index.py build  [--library DIR] [--test-spec FILE] [--om-skips FILE]
                   [--check-names FILE] [--out FILE]
tm_index.py search TEXT [--index FILE] [--limit N]
```

`build` writes one record per example model: a non-partial class under any
package named `Examples` with an `experiment` annotation. A tested example
(one with a stored Dymola baseline) that has no `experiment` annotation is
indexed too; its stop time is the Modelica default, 1 s, and its record (and
`search`) says so. Each record has the
class path, description, the component types it declares (full names where
they resolve), the experiment settings, and the tools it is known to pass in.
Tools come from the DSTF test list `--test-spec` (test_spec.json): a stored
baseline for a backend means it passes there; an OpenModelica `skip` mark (or
a name in `--om-skips`, one per line, `# reason` optional) makes it
"Dymola only"; "not tested" means it is not in the test suite. Without
`--test-spec` the tools are "unknown".

`--check-names FILE` (one class name per line, `#` comments) makes `build`
exit 1 and list every named class that is missing.

`search` ranks examples by the words of TEXT in the class name, description
and component types. Every word must match; if no example matches them all,
partial matches are shown and say so.

Index file: `--out` / `--index`, else `$TM_INDEX`, else
`~/.cache/transform-modeling/examples_index.json`.

Exit: 0 ok, 1 a `--check-names` class is missing (build) or nothing found
(search), 3 setup error.

## tm_run.py: translate or simulate, with a short report

```
tm_run.py check|simulate MODEL [--library DIR] [--extra DIR ...]
          [--tool dymola|om] [--stop-time T] [--work DIR] [--timeout S]
          [--dymola EXE] [--omc EXE]
```

`check` translates only. `simulate` translates and runs with the settings in
the model's own `experiment` annotation (StartTime, StopTime, Interval or
`__Dymola_NumberOfIntervals`, Tolerance, `__Dymola_Algorithm`), or with
`--stop-time`. The report says whether it translated, the first 10 errors
(with the file and line they name), the settings used, the last time reached
against the stop time (read from the result file), and the first 5 run-time
warnings with the head of their function stack.

- `--extra` loads another package (a folder with `package.mo`, or a `.mo`
  file), e.g. your own scratch package; repeatable.
- Dymola runs as `dymola -nowindow`; OpenModelica as `omc script.mos` (it
  always uses dassl). Executables come from PATH or `--dymola` / `--omc`.
- Dymola keeps global flags between sessions. The script turns on
  `Advanced.TranslationInCommandLog` (so translation errors reach the log),
  turns it off before exit, and checks Dymola's `setup.dymx` afterwards; if
  the flag was left there, it runs Dymola once more to clear it.
- OpenModelica loads a library many times faster from a native Linux disk
  than from a Windows drive mounted in WSL (`/mnt/...`); give it a copy.
- Work folder: `--work`, else `$TM_WORK/<model>-<tool>-<time>-<pid>`, else under
  `~/.cache/transform-modeling/runs/`. Result: `tm_result.mat` (Dymola) or
  `tm_result_res.mat` (OpenModelica).

- A value in the `experiment` annotation that is not a plain number (e.g.
  `StopTime=tStop`) is a setup error naming the key; nothing falls back to a
  default. Comments after a value are ignored. A short class definition
  (`model A = B annotation(experiment(...));`) uses its own annotation.
- The run counts as failed when the tool itself says so, even if the result
  reaches the stop time (e.g. an assert in the terminal section): Dymola's
  `simulateModel` returning false or "FAILED" in `dslog.txt`; OpenModelica's
  "Simulation execution failed" or an empty `resultFile`. The tool's own
  message is listed under "run errors".

Exit codes:

| code | meaning |
|---|---|
| 0 | reached the stop time and the tool reported success (`check`: translated) |
| 1 | translation failed |
| 2 | simulation stopped before the stop time, or the tool reported the run failed |
| 3 | setup error: tool, library or model not found; the tool never ran the script or could not load the library; a bad command line; no readable stop time |
| 4 | timed out (`--timeout`): the report says whether while translating or simulating, and the last time reached when known |
| 5 | internal error in tm_run.py (a traceback is printed) |

## tm_layout.py: give a model a readable diagram

```
tm_layout.py extract MODEL            [-o SCENE.json]
tm_layout.py score SCENE.json|MODEL   [--json OUT] [--pitch P]
tm_layout.py hints-template MODEL     [-o HINTS.json]
tm_layout.py place MODEL --hints H.json [-o PLACED.json] [--router auto|node|dymola|none]
                                      [--render BASE] [--apply [--out-mo X.mo] [--allow-hard]]
                                      [--relayout] [--pitch P]
tm_layout.py apply PLACED.json        [--file X.mo] [-o OUT.mo] [--relayout]
tm_layout.py extend MODEL [--hints H.json] [--file X.mo] [-o OUT.mo] [--margin M] [--dry-run]
                          [--repair-ends] [--free NAME,...] [--allow-hard] [--pitch P]
tm_layout.py render SCENE.json|MODEL  [-o BASE] [--problems] [--no-png]
common: [--library DIR] [--extra PATH ...] [--omc EXE] [--work DIR]
```

The relation language and the workflow: `../references/diagram-layout.md`.

- `extract` reads the model's geometry with omc (`getModelInstance`): component
  boxes, connector positions and sides, existing lines. A "scene" (JSON) is what
  the other commands read and write.
- `score` lists the problems. Hard (must be 0): `no_placement`, `overlap` (icons
  overlapping by more than 2 units), `end_off` (a line end more than 1 unit from
  its connector), `through_box` (a line through another icon; one problem per icon
  passed through). Soft: crossings, bends, diagonal segments, off-grid points,
  signal lines running right to left (not feedback), parts outside the diagram
  extent (a connector of the model itself only when its box does not reach the
  extent: by convention it sits just outside); `no_line` counts connections
  without a Line; `oversized_connector` counts connectors of the model itself drawn
  more than 2.5 times their class's default size (class extent x initialScale);
  `interface_off_edge` counts its inputs and outputs not on their edge of the
  extent (inputs left, outputs right, or the edge a hint named; `score` of a file
  has no hints); `off_grid_centres` counts components whose centre is not on the
  `--pitch` grid (default 20; 0 turns it off; inherited parts not counted; an input
  or output on its edge is checked along the edge only). The
  last two are not in `soft_score` = crossings + diagonal + 0.25 bends + 0.5
  signal_rtl.
- `hints-template` writes a starter hints file: every component (empty), its
  class, connectors and their sides in the unrotated icon, and every connection.
- `place` strips any existing positions, places from the hints, routes, scores
  and saves the placed scene. The model's own connectors go on the edges of the
  diagram extent: inputs on the left (tip on the border), outputs on the right (back
  on the border), ordered as what they connect to, after the extent is set from the
  placed parts (it grows when an edge is too short); an `edge` hint
  (`left|right|top|bottom|none`, per component or group) changes that, and puts
  an acausal connector on an edge. Every component's centre goes on a crossing of
  the `--pitch` grid (default 20, the default 20 x 20 icon), so parts in a row or
  column are whole grid steps apart; an input or output on its edge only along the
  edge (across it the border rule places it, as MSL does). `--pitch` takes 0 or an
  even number up to 100; `--pitch 0` turns centre snapping off (parts on the 2-unit grid only).
  Line points stay on the 2-unit grid. It refuses a model that already has a layout
  (exit 2) unless `--relayout`. `--apply` writes it (as `apply` does), but not
  while hard problems remain (exit 1) unless `--allow-hard`. A hints file that is
  empty, not JSON or not a JSON object is a setup error (exit 3).
- `apply` writes a placed scene into the model's file (the file omc read the
  class from, or `--file`): Placement on each declaration, Line on each connect,
  a larger Diagram extent when needed. Like `place`, it refuses a file whose class
  already has a layout (exit 2) unless `--relayout`. Nothing is written unless the
  annotation-free text is byte-identical, every other piece of annotation content
  (all but the Placement transformation, Line points/colour/smooth and Diagram
  extent; an existing Line colour is never changed) is unchanged, omc loads the
  new text without an error and reads it back to the same scores, and omc's
  checkModel passes (a failure the original text already has is reported, not
  counted).
- `extend` keeps every placed component and existing line, places the components
  without a Placement, routes the lines that touch them or have no Line, and
  writes only those annotations, and only if no hard problem the drawing did not
  have appears (each is named; `--allow-hard` writes anyway, a part freed or
  moved elsewhere does not offset it), the hard-problem count does not rise, and
  the soft score rises by at most `--margin` (default 1 + 1.5 per routed line).
  In that comparison a connect of the existing drawing with no Line costs 2
  (`MISSING_LINE_COST`), before and after, so drawing missing lines counts as an
  improvement. A line whose end is off its connector is reported and left as drawn;
  `--repair-ends` re-routes it. A Placement or Line that omc returns as an
  expression (`origin={x0,0}`) is kept as written, and so are lines to such a
  component. `--free a,b` places the named components again (as if new) with
  their lines; everything else stays as drawn. Only the parts extend places (new
  and freed) go on the `--pitch` grid; a placed part is never moved or snapped,
  even when its centre is off the grid. A new (or freed) connector of the
  model itself goes on its edge of the existing extent; the extent is written only
  when it had to grow. A component declared `if <cond>`
  and off by default is drawn like any other: its connectors are read from its
  class (one more omc session), and a line to it that still has no known end is
  reported as "conditional, off by default".
- `place` and `extend` list every hard problem (one entry per problem the score
  counts) and every connection left without a Line, by name, with the reason (a
  `for` loop, an end whose position is unknown, a base class, no route found).
- `render` draws a scene: SVG always, PNG too when Pillow is installed. A JSON file
  that is not a scene (a `score --json` output, say) is a setup error (exit 3).

Routing (`--router auto`): libavoid-js through Node, installed on first use into
`~/.cache/transform-modeling/node` (`$TM_LAYOUT_NODE`; pinned versions,
`npm install --ignore-scripts`); without Node, Dymola's `SetConnectionRoute` on
a renamed copy of the class; without either, lines are left unrouted. omc runs
as `nice -n 10` with 4 threads and is stopped after 290 s (`$TM_LAYOUT_OMC_TIMEOUT`), or when
free memory falls below `$TM_LAYOUT_MIN_MEM_GB` if that is set. Scenes and work files go to
`~/.cache/transform-modeling/layout/` (`$TM_LAYOUT_CACHE`) unless `-o` / `--work`.

Exit: 0 done (place/score/extend: no hard problem), 1 hard problems remain or a
check refused the write, 2 refused (model already has a layout), 3 setup error,
5 internal error.
