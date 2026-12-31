# Contributing to TRANSFORM

TRANSFORM is released and used by people we do not know by name. A change must not break their models without warning. This file says how to make changes so that it does not, and how a release is made.

## Every change

- Base pull requests on `main`.
- Follow the conventions in `TRANSFORM.UsersGuide.Conventions`, the style guide inside the library ([TRANSFORM/UsersGuide/Conventions](TRANSFORM/UsersGuide/Conventions)). Its Checklist page lists what to check before a pull request.
- Add or update a test. Unit tests and their reference results live in [TRANSFORM-UnitTests](https://github.com/WyrdLab/TRANSFORM-UnitTests). If results change, update the reference results there in a pull request of its own.
- Add a line to [CHANGELOG.md](CHANGELOG.md) under **Unreleased**, saying what changed and whether results change.
- Reviewers, people or agents, start from [REVIEW.md](REVIEW.md): what a wrong change looks like in this library.

## Versions

Versions have three parts, for example `1.1.0`. The version is written in `TRANSFORM/package.mo`:

```modelica
version="1.1.0-dev",
conversion(noneFromVersion="0.5", noneFromVersion="1.0"),
```

- Between releases, `main` carries the next version with `-dev` added. It tells people that their copy is not a release. Modelica tools read only this annotation, never git tags.
- The `conversion` annotation tells Dymola and OpenModelica how to upgrade a model written for an older version. `noneFromVersion="1.0"` promises that models written for 1.0 run unchanged, apart from classes and old parameter names removed after their deprecation (see Removing a class). `from(version="1.0", script="…")` instead names a conversion script that rewrites them.
- A **minor** release (1.1.0, 1.2.0, …) may add classes, fix bugs, change results, and rename or deprecate classes as long as the old name keeps working. A model written for the previous 1.x release must still run without conversion. A minor release may also remove a class, or the old name of a parameter, that the previous release deprecated (see Removing a class).
- A **major** release (2.0.0) makes any other change that stops an old model running unless it is converted. Major releases are planned, so that such changes are grouped together.
- Classes **under construction**, marked with the icon `TRANSFORM.Icons.UnderConstruction` (for example `Fluid.TraceComponents.TraceDecayAdsorberBed`), are outside these promises: any release may change, move or remove them without deprecation. CHANGELOG.md still records the change. Mark a class this way only while it is still being developed, and say so in its documentation.
- A major release must replace **every** `noneFromVersion` entry (0.5, 1.0, the `-dev` strings, 1.1.0, …) with a `from(version={…}, script="…")` entry. Otherwise tools would load those old models without converting them. The guard checks only the newest release, so it does not catch this.
- When there are several conversion scripts, give each `from` entry a `to=` version, for example `from(version="1.0", to="1.1.0", script="…_from_1.0_to_1.1.0.mos")`, so that a model is converted step by step through every script. Without `to=`, a script converts straight to the current version and later scripts are skipped.

## Renaming or moving a class

1. Move the code to the new name.
2. Keep the old name as a thin class that extends the new one and says when it goes and what to use instead:

   ```modelica
   model OldName "Deprecated; use TRANSFORM.Some.NewName"
     extends TRANSFORM.Some.NewName;
     annotation (obsolete="Deprecated in 1.1.0, removed in 2.0.0; use TRANSFORM.Some.NewName");
   end OldName;
   ```

   Use the same kind of class as the new one (`block`, `function`, `connector`, …), and keep `partial` if the new class is partial.

3. If the old name keeps working, leave the conversion annotation alone in a minor release: with a rule Dymola stops at a model that uses the old name until the user converts it. The rule comes with the release that removes the old name. Otherwise add a rule to the conversion script for this release, `TRANSFORM/Resources/Scripts/Conversion/ConvertTRANSFORM_from_1.0_to_1.1.0.mos`:

   ```
   convertClass("TRANSFORM.Some.OldName", "TRANSFORM.Some.NewName");
   ```

   If this is the first rule of the release, create the script. Then, in `TRANSFORM/package.mo`, replace `noneFromVersion="1.0"` with
   `from(version="1.0", script="modelica://TRANSFORM/Resources/Scripts/Conversion/ConvertTRANSFORM_from_1.0_to_1.1.0.mos")`.
4. Add a line to CHANGELOG.md under **Deprecated**: the old name, the new name and the version that removes the old one.
5. Run the conversion guard (below).

## Renaming a parameter or connector

Modelica has no way to mark a single parameter as deprecated. So a parameter or connector rename waits for a major release, unless the old name can be kept working simply and a test shows it does. For example, keep the old parameter with the old default and give the new one `newName = oldName`, so a user who still sets the old name changes the model; the other direction (`oldName = newName`) would silently ignore their value. The conversion rule is `convertElement({"TRANSFORM.Cls", <every class that extends it>}, "oldName", "newName");`. List the subclasses, because rules do not follow inheritance. An old name kept working this way may be removed in the next minor release, like a deprecated class; mark it in its description ("Deprecated, removed in 1.5.0: use newName") and add it under **Deprecated** in CHANGELOG.md.

## Removing a class

In two releases. First deprecate it: move it into `TRANSFORM.Obsolete`, keep a one-line alias at the old path marked `obsolete` (for example `package Old = TRANSFORM.Obsolete.Old "Deprecated: moved to TRANSFORM.Obsolete.Old" annotation (obsolete="…");`), so models that use it keep running with a warning, and add `convertClass("TRANSFORM.Old", "TRANSFORM.Obsolete.Old")` to the conversion script. That release's CHANGELOG says when it goes and what to use instead. The next minor release (or a later one) may then delete the class and its alias: add a line under **Removed** in CHANGELOG.md, drop its `convertClass` rule, and list the class in `TRANSFORM/Resources/Scripts/Conversion/Removed_<version>.txt` (one class name per line; name a package only if the whole package is removed). The conversion guard accepts a class missing since the last release only if that list names it or a package removed with it, and fails if the list names a class that still exists.

## Conversion guard

The guard runs Dymola's `checkConversion`. It compares the library with its newest release tag and fails if a model written for that release would have no upgrade path. A class removed on purpose passes when the removal list (see Removing a class) names it. For example, it fails when a class is gone without a conversion rule, or when the version was not bumped after a release. Run it before merging any pull request that changes `TRANSFORM/`, since an accidental removal is exactly what it catches, and say in the pull request that it passed:

```
python3 <TRANSFORM-UnitTests>/scripts/check_conversion.py --library <TRANSFORM-Library>
```

It needs Dymola, git and tar. See the TRANSFORM-UnitTests README for the options.

## Making a release

**When:** when a piece of work that users would notice is finished. Before it, the whole library and all tests pass in Dymola and OpenModelica, on Linux and Windows, and models built on TRANSFORM outside this repository, such as those of [TRANSFORM-Training](https://github.com/WyrdLab/TRANSFORM-Training), have been run on the last release and on `main`: what stops or changes there goes into the release notes. A fix of wrong results is released soon; it does not wait for the next large piece of work.

**How:**

1. In `TRANSFORM/package.mo`, set `version="1.1.0"` and `versionDate="YYYY-MM-DD"`; set the same version in `plugin/.codex-plugin/plugin.json` (`python3 plugin/check_skills.py` checks it; the Claude Code manifest has no version). Add the development version to the conversion annotation: `noneFromVersion="1.1.0-dev"`, or add `"1.1.0-dev"` to the `from(version=…)` list if the release has a conversion script.
2. Run the conversion guard on this edited annotation.
3. In CHANGELOG.md, rename **Unreleased** to `[1.1.0] - YYYY-MM-DD` and start a new empty **Unreleased** section.
4. Add a class for the version to `TRANSFORM.UsersGuide.ReleaseNotes`, summarizing the changelog section and saying whether models need conversion.
5. Commit, tag the commit `v1.1.0`, and make a GitHub release from the tag.
6. On `main`, set the next development version, for example `version="1.2.0-dev"`, also in the Codex plugin manifest, with `noneFromVersion="1.1.0"` added. Use `"2.0.0-dev"` instead once the first change that waits for 2.0 is merged; when main moves from `"1.2.0-dev"` to `"2.0.0-dev"`, add `"1.2.0-dev"` to the conversion annotation as in step 1, because Dymola matches version strings exactly.

## The agent skills

`plugin/` holds skills for AI coding agents (Claude Code and Codex): building and debugging models, plant cycles, FMU export, and changing the library. They ship with the library so that they change with it: installed from a release tag they match that release, installed from `main` they follow every commit (`plugin/README.md`).

A change to `plugin/` comes as a pull request with a line in CHANGELOG.md, and `python3 plugin/check_skills.py` must pass. It checks that every `TRANSFORM.` class a skill names exists, that the links between the skill files work, and that the plugin's versions are set as the release steps say. A pull request that renames or removes a class runs it too.

Where a lesson goes. Ask these in order; the first that settles it wins.

1. Would an agent find it anyway, in the code or the documentation, when it needs it? Then leave it out, or add one line that points there.
2. Is it how one person or team likes to work? It belongs in their own agent instructions, not here.
3. Is it a fact about one machine or its installed tools? It belongs in that machine's notes.
4. Can the reason be given from the library code, the Modelica language or physics, without a private model? If not, it stays in your project. Better than arguing: show it on a small model that shares nothing with yours.
5. Would a library change make it unnecessary? Propose that change. A skill line that works around it says so, and goes when the change lands.
6. When is it needed? Choosing or wiring parts: `transform-modeling`. A run that is slow or stalls: `dymola-sim-debug`. A steam or water cycle, calibration, regression checks: `transform-thermal-cycle`. Exporting an FMU: `dymola-fmu-cosim`. Changing the library: `modelica-library-pr`.

A lesson with two homes is split: the rule and its reason in the skill, the local fact in your project.
