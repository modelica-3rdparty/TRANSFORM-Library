within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
model StraightPipe "Straight pipe | Constant cross section"
  input SI.Length dimension = 4*crossArea/perimeter "Characteristic dimension; or give crossArea and perimeter"
   annotation (Dialog(group="Inputs"));
  input SI.Area crossArea = pi*dimension*dimension/4 "Cross-sectional flow area"
   annotation (Dialog(group="Inputs"));
  input SI.Length perimeter=4*crossArea/dimension "Wetted perimeter"
   annotation (Dialog(group="Inputs"));
  input SI.Length length = 1.0 "Pipe length"
    annotation (Dialog(group="Inputs"));
  input SI.Height roughness = 2.5e-5 "Average heights of surface asperities"
    annotation (Dialog(group="Inputs"));
  input SI.Area surfaceArea[nSurfaces] = {if i == 1 then perimeter*length else 0 for i in 1:nSurfaces} "Area per transfer surface"
   annotation (Dialog(group="Inputs"));
  // Static head
  input SI.Angle angle=0.0 "Vertical angle from the horizontal (-pi/2 < x <= pi/2)"
    annotation (Dialog(group="Inputs Elevation"));
  input SI.Length dheight= length*sin(angle)
    "Height(port_b) - Height(port_a), split evenly over the volumes"
    annotation (Dialog(group="Inputs Elevation"));
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe(
    final figure=1,
    final dimensions=fill(4*crossArea/perimeter, nV),
    final crossAreas=fill(crossArea, nV),
    final perimeters=fill(perimeter, nV),
    final dlengths=fill(length/nV, nV),
    final roughnesses=fill(roughness, nV),
    // fill(), not an array comprehension or a function call: OpenModelica treats such a
    // binding as time-varying. Same form as in StraightPipeHX, where it caused an internal error.
    final surfaceAreas=fill(surfaceArea/nV, nV),
    final angles=fill(angle,nV),
    final dheights=fill(dheight/nV, nV));
equation
  assert(abs(perimeter - pi*dimension) <= 0.01*pi*dimension or abs(crossArea - pi*dimension^2/4) > 1e-6*crossArea, "crossArea is the area of a circle, but perimeter is not the circumference of that circle. With dimension and perimeter alone the area is that of a circle: give crossArea and one of the two.",
    AssertionLevel.warning);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Straight pipe with one cross section, divided into <code>nV</code> volumes of equal length.</p>
<h4>Use</h4>
<ul>
<li>For a round pipe give <code>dimension</code>, the diameter. For another section give <code>crossArea</code> together with <code>perimeter</code> or <code>dimension</code>, the hydraulic diameter. Do not give <code>dimension</code> and <code>perimeter</code> alone: the area is then that of a circle, and a warning says so.</li>
<li><code>surfaceArea</code> and <code>dheight</code> are those of the whole pipe; each volume gets an equal share.</li>
</ul>
</html>"));
end StraightPipe;
