within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
model GenericDuct "Rectangular duct | Values for each volume"
  import Modelica.Constants.pi;
  input SI.Length widths_inner[nV] = zeros(nV) "Inner duct width"
    annotation (Dialog(group="Inputs"));
  input SI.Length heights_inner[nV] = zeros(nV) "Inner duct height"
    annotation (Dialog(group="Inputs"));
  input SI.Length widths_outer[nV] = ones(nV) "Outer duct width"
    annotation (Dialog(group="Inputs"));
  input SI.Length heights_outer[nV] = ones(nV) "Outer duct height"
    annotation (Dialog(group="Inputs"));
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe(
    final figure=3,
    final dimensions=4*crossAreas ./ perimeters,
    final crossAreas=widths_outer .* heights_outer - widths_inner .*
        heights_inner,
    final perimeters=2*widths_outer + 2*heights_outer + 2*widths_inner + 2*
        heights_inner,
    surfaceAreas={{if j ==1 then 2*widths_inner[i]*dlengths[i] + 2*heights_inner[i]*dlengths[i] + 2*widths_outer[i]* dlengths[i] + 2*heights_outer[i]* dlengths[i] else 0 for j in 1:nSurfaces} for i in 1:nV});
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Duct between an outer and an inner rectangle. The area of transfer surface 1 is that of all the inner and outer walls together; set <code>surfaceAreas</code> when only some of them transfer heat. To give the inner and the outer walls a surface each, set <code>nSurfaces = 2</code> and give <code>surfaceAreas</code> one row for each volume i with their areas, <code>2*(widths_inner[i] + heights_inner[i])*dlengths[i]</code> and <code>2*(widths_outer[i] + heights_outer[i])*dlengths[i]</code>, written with the values of your model.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/Geometry/Models/DistributedVolume_1D/GenericDuct.html\">Shape of a pipe, annulus or duct</a> (web page).</p>
</html>"));
end GenericDuct;
