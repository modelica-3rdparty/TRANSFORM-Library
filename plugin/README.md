# TRANSFORM agent skills

Skills for AI coding agents working with the TRANSFORM library:

| Skill | For |
| --- | --- |
| `transform-modeling` | Building a model: finding classes and examples, wiring, start values, first failures, diagrams |
| `transform-thermal-cycle` | Steam and water plant cycles: building, splitting, calibrating, checking |
| `dymola-sim-debug` | Runs that translate but stall, crawl or abort, and Dymola set-up problems |
| `dymola-fmu-cosim` | Exporting a model as an FMU and running it in another program |
| `modelica-library-pr` | Changing TRANSFORM itself: tests, reference results, pull requests |

`bin/` adds the commands `tm_class` (does a class exist?), `tm_index` (find an example to start
from), `tm_run` (translate and simulate in Dymola or OpenModelica) and `tm_layout` (place and route
a diagram). They need Python 3; give them the library with `--library` or `TRANSFORM_LIBRARY`.

## Install

Claude Code, the skills of a release (here 1.4.0):

```
/plugin marketplace add WyrdLab/TRANSFORM-Library#v1.4.0
/plugin install transform@transform
```

Leave out `#v1.4.0` to follow `main`. The marketplace step downloads the whole repository; from
the command line, `claude plugin marketplace add WyrdLab/TRANSFORM-Library --sparse .claude-plugin plugin`
downloads only what the plugin needs.

From a copy of TRANSFORM you already have (a clone, a download or a git submodule), no second
download: give its folder instead, and the skills match that copy.

```
/plugin marketplace add ./TRANSFORM-Library
/plugin install transform@transform
```

Claude Code keeps its own copy of the skills. The plugin has no version number, so Claude Code
names each copy by the commit it came from (`/plugin` shows it as the version), and every new
commit is an update: `/plugin marketplace update transform`, or turn on auto-update for the
`transform` marketplace in `/plugin`. Installed from a tag, the skills stay at that release. To
try skill edits before they are committed, start Claude Code with
`claude --plugin-dir <TRANSFORM-Library>/plugin`.

Codex reads the same skills through `.agents/plugins/marketplace.json`.

## Changing a skill

See "The agent skills" in `CONTRIBUTING.md`.
