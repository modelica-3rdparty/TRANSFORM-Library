within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals;
partial model PartialWithInternals "Base model of the transfer areas of internals"
  input SI.Area surfaceAreaInt_WInt=0
    "Inner transfer area of the internals (to the fluid inside them)" annotation(Dialog(group="Inputs: Internal Structure"));
  input SI.Area surfaceAreaInt_WExt=0
    "Outer transfer area of the internals (to the vessel fluid)" annotation(Dialog(group="Inputs: Internal Structure"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The two transfer areas of the internals of a vessel, for example of a tube bundle: inside, to the fluid in them, and outside, to the fluid of the vessel.</p>
<h4>Use</h4>
<ul>
<li>Give the areas of all internals together.</li>
<li>Only the areas are here. A class that extends this one decides whether the volume of the internals is taken from the volume of the vessel.</li>
</ul>
</html>"));
end PartialWithInternals;
