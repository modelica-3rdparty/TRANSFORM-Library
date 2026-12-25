within TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Volume;
model Generic "Generic | Values for each node"
  extends TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Volume.PartialGeometry;
  annotation (defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Flow path of <code>nNodes</code> volumes in series that may all differ, each with one cross section.</p>
<h4>Equations</h4>
<pre>dimensions = 4*crossAreas/perimeters
nodeVolume = crossAreas*lengths
surfaceAreas = perimeters*lengths
Volume_total = nParallel*sum(nodeVolume)
surfaceArea_total = nParallel*sum(surfaceAreas)
height_b = height_a + sum(dheights)</pre>
<h4>Use</h4>
<ul>
<li>For round volumes give <code>dimensions</code>. For others set <code>use_Dimensions = false</code> and give <code>crossAreas</code> and <code>perimeters</code>.</li>
<li>Give <code>surfaceAreas</code> when only a part of the wall transfers heat.</li>
<li>The inputs are those of one path. Results whose name ends in <code>_parallel</code> or <code>_total</code> are for all <code>nParallel</code> paths.</li>
</ul>
</html>"));
end Generic;
