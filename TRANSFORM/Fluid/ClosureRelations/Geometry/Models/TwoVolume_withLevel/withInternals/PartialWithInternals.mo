within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals;
partial model PartialWithInternals "Base model of the transfer areas of internals"
  input SI.Area surfaceAreaInt_WInt=0
    "Inner transfer area of the internals (to the fluid inside them)" annotation(Dialog(group="Inputs: Internal Structure"));
  input SI.Area surfaceAreaInt_WExt=0
    "Outer transfer area of the internals (to the vessel fluid)" annotation(Dialog(group="Inputs: Internal Structure"));
  input SI.Volume V_internals=0
    "Volume of the internals, taken as above the liquid" annotation(Dialog(group="Inputs: Internal Structure"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The two transfer areas and the volume of the internals of a vessel, for example of a tube bundle. The areas are inside, to the fluid in them, and outside, to the fluid of the vessel.</p>
<h4>Use</h4>
<ul>
<li>Give the areas of all internals together.</li>
<li><code>V_internals</code> does not change the volumes or the level of the vessel. <code>Condenser</code> takes it from the space of the vapor when <code>use_VaporMass=true</code>.</li>
</ul>
</html>"));
end PartialWithInternals;
