# Dymola and OpenModelica differences that matter

- **Stop time, method, tolerance.** Dymola's scripted `simulateModel("M")` ignores the model's
  `experiment` annotation: it runs Dassl at 1e-4 to 1 s. Before calling a model broken, rerun it
  with the annotation's own method and tolerance. OpenModelica executables ignore `-override=stopTime=...`; set it
  in `simulate()`. Always confirm the last time in the result. [verified]
- **Translation errors in Dymola scripts** only reach the command log with
  `Advanced.TranslationInCommandLog := true;`. Global flags set in a `-nowindow` script are saved
  to Dymola's setup file on exit — reset them before `exit();`. `tm_run.py` does both. [verified]
- **Start values for joined pressure states**: each tool picks differently; do not rely on
  either. [verified]
- **`min` attributes**: Dymola may treat them as proven and remove guards (`max(x, limit)`) inside
  non-inlined functions. Write such guards inline, and bound them where no physical value changes.
  [verified]
- **A medium without a thermal conductivity** runs in Dymola with the value 1, without a message;
  OpenModelica stops. [once]
- **OpenModelica**: a Boolean declared with a `noEvent(...)` binding fails ("variability discrete has
  binding"), a plain relation works; a slice assignment `id[1:3] := 1:3` gives a template error; an
  entry that can be zero as its own variable can give a division by zero where one sum does not.
  [once each]
- **Conditional connector arrays**: Dymola rejects equations on a removed connector ("Undeclared
  variables") and prints "Error in indexing of empty matrix" when one element of an empty array is
  connected (the result is right); connect the whole array. `exportDiagram` draws ports whose
  condition is false. [once each]
- **Solver**: OpenModelica uses dassl; Dymola models often ask for `Esdirk45a` or `Dassl`. A
  model that is stiff in one may still run in the other — report both if they differ.
- **Loading speed**: OpenModelica loading TRANSFORM from a Windows drive under WSL takes minutes;
  from a Linux-disk copy, seconds. [verified]
- **External C code** (ExternalMedia/CoolProp): recent GCC rejects some generated calls as
  incompatible pointer types. Dymola on Linux passes extra C flags through the `DYMOLACL`
  environment variable (for example `-Wno-incompatible-pointer-types`). [once]
