within TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Flow;
model StraightPipe "Straight pipe | Constant cross section"
  input SI.Length length = 1.0 "Length for flow models"
    annotation (Dialog(group="General"));
  parameter Boolean use_Dimension=true
    "= true to use dimension, false crossArea and perimeter"
   annotation(Dialog(group="General"), Evaluate=true);
  input SI.Length dimension = if use_Dimension then 0.0 else 4*crossArea/perimeter "Characteristic dimension, used if use_Dimension = true"
   annotation (Dialog(group="General", enable=use_Dimension));
  input SI.Area crossArea = pi*dimension*dimension/4 "Cross-sectional flow area"
   annotation (Dialog(group="General", enable=not use_Dimension));
  input SI.Length perimeter=4*crossArea/dimension "Wetted perimeter"
   annotation (Dialog(group="General", enable=not use_Dimension));
  input SI.Height roughness = 2.5e-5 "Average heights of surface asperities"
    annotation (Dialog(group="General"));
  // Static head
  input SI.Length dheight= 0.0
    "Height(port_b) - Height(port_a) distributed by flow segment"
    annotation (Dialog(group="Static head"));
  extends TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Flow.PartialGeometry(
    final lengths=fill(length/nNodes, nNodes),
    final use_Dimensions=use_Dimension,
    final dimensions=fill(4*crossArea/perimeter, nNodes + 1),
    final crossAreas=fill(crossArea, nNodes + 1),
    final perimeters=fill(perimeter, nNodes + 1),
    final roughnesses=fill(roughness, nNodes + 1),
    final dheights=fill(dheight/nNodes, nNodes));
  annotation (defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p><a href=\"modelica://TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Flow.Generic\">Generic</a> with one cross section, divided into <code>nNodes</code> segments of equal length.</p>
<h4>Equations</h4>
<pre>crossArea = pi/4*dimension^2       (use_Dimension = true)
dimension = 4*crossArea/perimeter  (use_Dimension = false)
lengths = length/nNodes
dheights = dheight/nNodes</pre>
<h4>Use</h4>
<ul>
<li>For a round pipe give <code>dimension</code>, the diameter. For another section set <code>use_Dimension = false</code> and give <code>crossArea</code> and <code>perimeter</code>.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Volumes/ClosureModels/Geometry/Models/Flow/StraightPipe.html\">Shape of a mixed volume</a> (web page).</p>
</html>"));
end StraightPipe;
