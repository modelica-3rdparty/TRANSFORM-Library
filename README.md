# TRANSFORM-Library
__TRANsient Simulation Framework of Reconfigurable Models__

A Modelica library for transient models of thermal-hydraulic energy systems, such as nuclear reactors,
power cycles and heat exchangers, and of other multi-physics systems.

<div align="center">
  <a href="https://youtu.be/lEhW7kK8ypw">
    <img src="https://img.youtube.com/vi/esUoh9zBK-M/0.jpg" alt="TRANSFORM demo reel">
  </a>
</div>

## Getting started

1. Download a [release](https://github.com/WyrdLab/TRANSFORM-Library/releases) or clone this repository.
2. Open `TRANSFORM/package.mo` in Dymola or OpenModelica. It uses the Modelica Standard Library 4.0.0.
3. Start from an example: whole systems (reactors, power cycles, test loops) in `TRANSFORM.Examples`,
   single components in the `Examples` package of each part of the library. `TRANSFORM.UsersGuide`
   holds the conventions and modeling tips.

Optional libraries, needed only by the models that use them:

- [ExternalMedia](https://github.com/modelica-3rdparty/ExternalMedia) 4.0.0, for the CoolProp media in `TRANSFORM.Media.ExternalMedia`.
- [SDF](https://github.com/ScientificDataFormat/SDF-Modelica) 0.4.5, for the critical heat flux and film boiling look-up tables. Dymola 2026x ships it.

What changed in each release: [CHANGELOG.md](CHANGELOG.md). Training material:
[TRANSFORM-Training](https://github.com/WyrdLab/TRANSFORM-Training).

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
https://github.com/WyrdLab/TRANSFORM-Library. USDOE. 26 Sep. 2017. Web. doi:10.11578/dc.20171025.2022.
