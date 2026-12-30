# TRANSFORM-Library
__TRANsient Simulation Framework of Reconfigurable Models__

[![Release](https://img.shields.io/github/v/release/WyrdLab/TRANSFORM-Library)](https://github.com/WyrdLab/TRANSFORM-Library/releases)
[![License: Apache 2.0](https://img.shields.io/badge/license-Apache%202.0-blue)](LICENSE.txt)
[![Modelica Standard Library 4.1.0](https://img.shields.io/badge/Modelica%20Standard%20Library-4.1.0-informational)](https://github.com/modelica/ModelicaStandardLibrary)
[![Tested in Dymola and OpenModelica](https://img.shields.io/badge/tested-Dymola%20%7C%20OpenModelica-success)](https://github.com/WyrdLab/TRANSFORM-UnitTests)
[![DOI](https://img.shields.io/badge/DOI-10.11578%2Fdc.20171025.2022-blue)](https://doi.org/10.11578/dc.20171025.2022)

A Modelica library for transient models of thermal-hydraulic energy systems, such as nuclear reactors,
power cycles and heat exchangers, and of other multi-physics systems.

<div align="center">
  <a href="https://youtu.be/lEhW7kK8ypw">
    <img src="https://img.youtube.com/vi/lEhW7kK8ypw/hqdefault.jpg" alt="TRANSFORM demo reel">
  </a>
</div>

## Getting started

1. Download a [release](https://github.com/WyrdLab/TRANSFORM-Library/releases) or clone this repository.
2. Open `TRANSFORM/package.mo` in a compatible Modelica IDE (e.g., Dymola, OpenModelica, etc.).
   TRANSFORM uses the [Modelica Standard Library](https://github.com/modelica/ModelicaStandardLibrary) 4.1.0.
3. Start from an example: whole systems (reactors, power cycles, test loops) in `TRANSFORM.Examples`,
   single components in the `Examples` package of each part of the library. `TRANSFORM.UsersGuide`
   holds the conventions and modeling tips.

Optional libraries, needed only by the models that use them:

- [ExternalMedia](https://github.com/modelica-3rdparty/ExternalMedia) 4.1.2 or later, for the CoolProp media in `TRANSFORM.Media.ExternalMedia`.
- [SDF](https://github.com/ScientificDataFormat/SDF-Modelica) 0.4.5 or later, for the critical heat flux and film boiling look-up tables. Dymola 2026x ships 0.4.6.

What changed in each release: [CHANGELOG.md](CHANGELOG.md). Training material:
[TRANSFORM-Training](https://github.com/WyrdLab/TRANSFORM-Training).

## Checking the heights of a loop

If the heights around a closed loop do not add up to zero, the fluid is driven by a height that is not
there, and no tool warns about it. With OpenModelica installed, this checks every loop of a model without
running it, and draws the height along each loop:

```
python3 TRANSFORM/Resources/python/check_loops.py TRANSFORM.Fluid.Examples.NaturalCirculation --draw loops.svg
```

`--load <package.mo>` adds your own library.

## Tests

The regression tests and their reference results are in
[TRANSFORM-UnitTests](https://github.com/WyrdLab/TRANSFORM-UnitTests), run in Dymola and OpenModelica
with [DSTF](https://github.com/WyrdLab/DynamicSystemsTestingFramework) (Dynamic Systems Testing
Framework). Its `docs/validation` pages show what each tested part computes and how it is checked.

## Skills for AI coding agents

`plugin/` holds skills that help an AI coding agent (Claude Code or Codex) build and debug TRANSFORM
models, plant cycles and FMUs, and change the library itself. In Claude Code:

```
/plugin marketplace add WyrdLab/TRANSFORM-Library
/plugin install transform@transform
```

This follows `main`. To use the skills of a copy of TRANSFORM you already have, give its folder instead
(`/plugin marketplace add ./TRANSFORM-Library`). Release tags, updates and Codex:
[plugin/README.md](plugin/README.md).

## Contributing

Report problems with the Issues button; pull requests are welcome. [CONTRIBUTING.md](CONTRIBUTING.md)
says how to change the library without breaking user models; [AGENTS.md](AGENTS.md) holds the same
rules for AI coding agents.

## License and citation

Copyright 2017, UT-Battelle, LLC. Licensed under the Apache License, Version 2.0: see
[LICENSE.txt](LICENSE.txt).

Greenwood, M. S. TRANSFORM - TRANsient Simulation Framework of Reconfigurable Models. Computer Software.
https://github.com/WyrdLab/TRANSFORM-Library. USDOE. 26 Sep. 2017. Web. [doi:10.11578/dc.20171025.2022](https://doi.org/10.11578/dc.20171025.2022).
