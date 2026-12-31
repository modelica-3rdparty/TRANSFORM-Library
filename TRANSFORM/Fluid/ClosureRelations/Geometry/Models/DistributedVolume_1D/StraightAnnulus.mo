within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
model StraightAnnulus "Annulus | Constant cross section"
  import Modelica.Constants.pi;
  input SI.Length r_inner = 0 "Inner radius"
    annotation (Dialog(group="Inputs"));
  input SI.Length r_outer = 1.0 "Outer radius"
    annotation (Dialog(group="Inputs"));
  input SI.Length length = 1.0 "Annulus length"
    annotation (Dialog(group="Inputs"));
  input SI.Height roughness = 2.5e-5 "Average heights of surface asperities"
    annotation (Dialog(group="Inputs"));
  input SI.Area surfaceArea[nSurfaces] = {if i == 1 then 2*pi*r_inner*length + 2*pi*r_outer*length else 0 for i in 1:nSurfaces} "Area per transfer surface, inner plus outer wall unless given"
   annotation (Dialog(group="Inputs"));
  // Static head
  input SI.Angle angle=0.0 "Vertical angle from the horizontal  (-pi/2 < x <= pi/2)"
    annotation (Dialog(group="Inputs Elevation"));
  input SI.Length dheight= length*sin(angle)
    "Height(port_b) - Height(port_a), split evenly over the volumes"
    annotation (Dialog(group="Inputs Elevation"));
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe(
    final figure=2,
    final dimensions=4*crossAreas ./ perimeters,
    final crossAreas=fill(pi*(r_outer^2 - r_inner^2), nV),
    final perimeters=fill(2*pi*(r_outer + r_inner), nV),
    final dlengths=fill(length/nV, nV),
    final roughnesses=fill(roughness, nV),
    // fill(), not an array comprehension or a function call: OpenModelica treats such a
    // binding as time-varying. Same form as in StraightPipeHX, where it caused an internal error.
    final surfaceAreas=fill(surfaceArea/nV, nV),
    final angles=fill(angle,nV),
    final dheights=fill(dheight/nV, nV));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Straight annular channel between two round walls, with one cross section, divided into <code>nV</code> volumes of equal length.</p>
<h4>Equations</h4>
<pre>crossAreas = pi*(r_outer^2 - r_inner^2)
perimeters = 2*pi*(r_outer + r_inner)
dimensions = 2*(r_outer - r_inner)</pre>
<h4>Use</h4>
<ul>
<li>The area of transfer surface 1 is that of both walls together. Set <code>surfaceArea</code> when only one of them transfers heat. To give each wall its own surface, set <code>nSurfaces = 2</code> and give <code>surfaceArea</code> the areas of the inner and the outer wall, <code>2*pi*r_inner*length</code> and <code>2*pi*r_outer*length</code>, written with the values of your model.</li>
<li>For a part of an annulus with side walls, use <code>StraightPipe</code> with the <code>crossArea</code> and <code>perimeter</code> of that part.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/Geometry/Models/DistributedVolume_1D/StraightAnnulus.html\">Shape of a pipe, annulus or duct</a> (web page).</p>
</html>"));
end StraightAnnulus;
