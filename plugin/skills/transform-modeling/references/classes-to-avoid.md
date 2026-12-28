# Classes to avoid in new models

- Anything in `TRANSFORM.Obsolete`, and any class that `extends TRANSFORM.Icons.ObsoleteModel`
  (for example `Fluid.Pipes.GenericPipe` → use `GenericPipe_MultiTransferSurface`). Search:
  `grep -rl ObsoleteModel <library>/TRANSFORM`. Obsolete examples are not patterns to copy.
- For carbon dioxide use `TRANSFORM.Media.Fluids.CarbonDioxide.CarbonDioxide_ph` (0.5 to 400 bar, no extra library).
- `TRANSFORM.Media.ExternalMedia.*` (CoolProp media): needs the separate ExternalMedia library (4.1.2 or later),
  built for your tool and platform. Use them only when the request needs that fluid and the
  library is available.
- Removed classes: listed in the library's `CHANGELOG.md` and
  `Resources/Scripts/Conversion/Removed_*.txt`.
