within TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Flow;
model Generic "Generic | Values for each node"
  extends TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Flow.PartialGeometry;
  annotation (defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Flow path of <code>nNodes</code> segments in series that may all differ. The cross sections are given at the <code>nNodes + 1</code> ends of the segments.</p>
<h4>Equations</h4>
<pre>dimensions = 4*crossAreas/perimeters
height_b = height_a + sum(dheights)
dxs = lengths/sum(lengths)</pre>
<h4>Use</h4>
<ul>
<li>For round sections give <code>dimensions</code>. For others set <code>use_Dimensions = false</code> and give <code>crossAreas</code> and <code>perimeters</code>.</li>
<li>All values are those of one path; <code>nParallel</code> is the number of equal paths.</li>
</ul>
</html>"));
end Generic;
