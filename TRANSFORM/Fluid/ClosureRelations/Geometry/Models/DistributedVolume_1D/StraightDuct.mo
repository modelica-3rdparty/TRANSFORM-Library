within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
model StraightDuct "Rectangular duct | Constant cross section"
  import Modelica.Constants.pi;
  input SI.Length width_inner = 0 "Inner duct width"
    annotation (Dialog(group="Inputs"));
  input SI.Length height_inner = 0 "Inner duct height"
    annotation (Dialog(group="Inputs"));
  input SI.Length width_outer = 1.0 "Outer duct width"
    annotation (Dialog(group="Inputs"));
  input SI.Length height_outer = 1.0 "Outer duct height"
    annotation (Dialog(group="Inputs"));
  input SI.Length length = 1.0 "Duct length"
    annotation (Dialog(group="Inputs"));
  input SI.Height roughness = 2.5e-5 "Average heights of surface asperities"
    annotation (Dialog(group="Inputs"));
  // Surface Area
  input SI.Area surfaceArea[nSurfaces] = {if i == 1 then 2*width_inner*length + 2*height_inner*length + 2*width_outer*length + 2*height_outer*length else 0 for i in 1:nSurfaces} "Area per transfer surface, inner plus outer walls unless given"
   annotation (Dialog(group="Inputs"));
  // Static head
  input SI.Angle angle=0.0 "Vertical angle from the horizontal  (-pi/2 < x <= pi/2)"
    annotation (Dialog(group="Inputs Elevation"));
  input SI.Length dheight= length*sin(angle)
    "Height(port_b) - Height(port_a), split evenly over the volumes"
    annotation (Dialog(group="Inputs Elevation"));
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe(
    final figure=3,
    final dimensions=4*crossAreas ./ perimeters,
    final crossAreas=fill(width_outer*height_outer - width_inner*height_inner,
        nV),
    final perimeters=fill(2*width_outer + 2*height_outer + 2*width_inner + 2*
        height_inner, nV),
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
<p>Straight duct between an outer and an inner rectangle, with one cross section, divided into <code>nV</code> volumes of equal length. Without an inner rectangle it is a rectangular duct.</p>
<h4>Equations</h4>
<pre>crossAreas = width_outer*height_outer - width_inner*height_inner
perimeters = 2*(width_outer + height_outer + width_inner + height_inner)</pre>
<h4>Use</h4>
<ul>
<li>The area of transfer surface 1 is that of all inner and outer walls together. Set <code>surfaceArea</code> when only some of them transfer heat. To give the inner and the outer walls a surface each, set <code>nSurfaces = 2</code> and give <code>surfaceArea</code> their areas, <code>2*(width_inner + height_inner)*length</code> and <code>2*(width_outer + height_outer)*length</code>, written with the values of your model.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/Geometry/Models/DistributedVolume_1D/StraightDuct.html\">Shape of a pipe, annulus or duct</a> (web page).</p>
</html>"));
end StraightDuct;
