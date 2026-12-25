within TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Volume;
model PlateHX "Plate heat exchanger | One rectangular gap"
  import Modelica.Utilities.Strings.isEqual;
  parameter SI.Length H "Plate gap height" annotation(Dialog(group="General"));
  parameter SI.Length W "Plate width" annotation(Dialog(group="General"));
  parameter SI.Length L "Plate length" annotation(Dialog(group="General"));
  parameter Real nAreas_NoHT = 0 "# of plate faces without heat transfer, 2 for both ends" annotation(Dialog(group="General"));
  final parameter SI.Area crossAreap = H*W "Single plate cross sectional flow area";
  final parameter SI.Length perimeterp = 2*H + 2*W "Single plate wetted perimeter";
  final parameter SI.Area surfaceAreap = L*W*(2*nParallel-nAreas_NoHT)/nParallel "Single plate heat transfer area corrected with non participating heat transfer areas";
  extends TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Volume.StraightPipe(
    final length=L,
    final use_Dimension=false,
    final dimension=4*crossAreap/perimeterp,
    final crossArea=crossAreap,
    final perimeter=perimeterp,
    final surfaceArea=surfaceAreap);
  annotation (defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>One fluid of a plate heat exchanger: <code>nParallel</code> gaps between flat plates. A <a href=\"modelica://TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Volume.StraightPipe\">StraightPipe</a> with a rectangular section.</p>
<h4>Equations</h4>
<pre>crossArea = H*W
perimeter = 2*H + 2*W
dimension = 4*crossArea/perimeter
surfaceArea_total = L*W*(2*nParallel - nAreas_NoHT)</pre>
<h4>Use</h4>
<ul>
<li>Set <code>nAreas_NoHT</code> to the number of plate faces of this fluid that pass no heat: 2 if both outer gaps of the stack hold this fluid, 1 if one does.</li>
<li>The heated area counts the two broad faces of a gap, not its narrow sides. The area without heat transfer is spread evenly over all gaps.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>The plates are flat: chevrons and other patterns, which enlarge the area, are not included.</li>
</ul>
</html>"));
end PlateHX;
