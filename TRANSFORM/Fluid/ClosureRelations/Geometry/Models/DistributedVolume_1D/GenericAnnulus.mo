within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
model GenericAnnulus "Annulus | Values for each volume"
  import Modelica.Constants.pi;
  input SI.Length rs_inner[nV] = zeros(nV) "Inner radius"
    annotation (Dialog(group="Inputs"));
  input SI.Length rs_outer[nV] = ones(nV) "Outer radius"
    annotation (Dialog(group="Inputs"));
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe(
    final figure=2,
    final dimensions=4*crossAreas ./ perimeters,
    final crossAreas=pi*(rs_outer .^ 2 - rs_inner .^ 2),
    final perimeters=2*pi*(rs_outer + rs_inner),
    surfaceAreas={{if j == 1 then 2*pi*rs_inner[i]*dlengths[i] + 2*pi*rs_outer[i]*dlengths[i] else 0 for j in 1:nSurfaces} for i in 1:nV});
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Annular channel between an inner and an outer wall. The area of transfer surface 1 is that of both walls together; set <code>surfaceAreas</code> when only one of them transfers heat. To give each wall its own surface, set <code>nSurfaces = 2</code> and give <code>surfaceAreas</code> one row for each volume i with the areas of its inner and outer wall, <code>2*pi*rs_inner[i]*dlengths[i]</code> and <code>2*pi*rs_outer[i]*dlengths[i]</code>, written with the values of your model. For a part of an annulus with side walls, use <code>GenericPipe</code> with the <code>crossAreas</code> and <code>perimeters</code> of that part.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/Geometry/Models/DistributedVolume_1D/GenericAnnulus.html\">Shape of a pipe, annulus or duct</a> (web page).</p>
</html>"));
end GenericAnnulus;
