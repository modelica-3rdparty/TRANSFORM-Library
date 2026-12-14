within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals;
partial model PartialWithInternals "Base model of the transfer areas of internals"
  input SI.Area surfaceAreaInt_WInt=0
    "Inner transfer area of the internals (to the fluid inside them)" annotation(Dialog(group="Inputs: Internal Structure"));
  input SI.Area surfaceAreaInt_WExt=0
    "Outer transfer area of the internals (to the vessel fluid)" annotation(Dialog(group="Inputs: Internal Structure"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialWithInternals;
