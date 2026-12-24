within TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Volume;
model StraightPipe "Straight pipe | Constant cross section"
  parameter SI.Length length = 1.0 "Length for flow models"
    annotation (Dialog(group="General"));
  parameter Boolean use_Dimension=true
    "= true to use dimension, false crossArea and perimeter"
   annotation(Dialog(group="General"), Evaluate=true);
  parameter SI.Length dimension = if use_Dimension then 0.0 else 4*crossArea/perimeter "Characteristic dimension, used if use_Dimension = true"
   annotation (Dialog(group="General", enable=use_Dimension));
  parameter SI.Area crossArea = pi*dimension*dimension/4 "Cross-sectional flow area"
   annotation (Dialog(group="General", enable=not use_Dimension));
  parameter SI.Length perimeter=4*crossArea/dimension "Wetted perimeter"
   annotation (Dialog(group="General", enable=not use_Dimension));
  parameter SI.Height roughness = 2.5e-5 "Average heights of surface asperities"
    annotation (Dialog(group="General"));
  // Heat Transfer
  parameter SI.Area surfaceArea = perimeter*length
    "Heat transfer surface area (not including parallel)"
  annotation (Dialog(group="Heat transfer"));
  // Static head
  parameter SI.Length dheight= 0.0
    "Height(port_b) - Height(port_a) distributed by flow segment"
    annotation (Dialog(group="Static head"), Evaluate=true);
  extends TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Volume.PartialGeometry(
    final lengths=fill(length/nNodes, nNodes),
    final use_Dimensions=use_Dimension,
    final dimensions=fill(4*crossArea/perimeter, nNodes),
    final crossAreas=fill(crossArea, nNodes),
    final perimeters=fill(perimeter, nNodes),
    final roughnesses=fill(roughness, nNodes),
    final surfaceAreas=fill(surfaceArea/nNodes, nNodes),
    final dheights=fill(dheight/nNodes, nNodes));
  annotation (defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p><a href=\"modelica://TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Volume.Generic\">Generic</a> with one cross section, divided into <code>nNodes</code> volumes of equal length.</p>
<h4>Equations</h4>
<pre>crossArea = pi/4*dimension^2       (use_Dimension = true)
dimension = 4*crossArea/perimeter  (use_Dimension = false)
surfaceArea = perimeter*length</pre>
<h4>Use</h4>
<ul>
<li>For a round pipe give <code>dimension</code>, the diameter. For another section set <code>use_Dimension = false</code> and give <code>crossArea</code> and <code>perimeter</code>.</li>
<li><code>surfaceArea</code> and <code>dheight</code> are those of one whole pipe; each volume gets an equal share.</li>
</ul>
</html>"));
end StraightPipe;
