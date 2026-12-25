within TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
partial model PartialGeometry_2D "Base geometry model divided in two dimensions"
  parameter Integer figure=1 "Index for Icon figure" annotation (choices(
      choice=1 "Plane",
      choice=2 "Cylinder",
      choice=3 "Sphere"));
  parameter Integer ns[2](each min=1) = {1,1}
    "# of nodes in each dimension {1,2}";
  final parameter Integer n_total=ns[1]*ns[2] "Total # of nodes";
  parameter Boolean closedDim_1[ns[2]](each fixed=false) "= true if the conduction path of dimension 1 is closed on itself" annotation(Dialog(tab="Internal Interface"));
  parameter Boolean closedDim_2[ns[1]](each fixed=false) "= true if the conduction path of dimension 2 is closed on itself" annotation(Dialog(tab="Internal Interface"));
  parameter Boolean hasPoles_1=false "= true if a closed path of dimension 1 runs from pole to pole of a sphere instead of around the axis" annotation(Dialog(tab="Internal Interface"));
  parameter Boolean hasPoles_2=false "= true if a closed path of dimension 2 runs from pole to pole of a sphere instead of around the axis" annotation(Dialog(tab="Internal Interface"));
  output SI.Volume Vs[ns[1],ns[2]] "Unit volumes" annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  output SI.Area crossAreas_1[ns[1] + 1,ns[2]]
    "Cross sectional area of unit volume faces perpendicular to dimension-1"
    annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  output SI.Length dlengths_1[ns[1],ns[2]] "Unit cell length in dimension-1"
    annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  output Modelica.Blocks.Interfaces.RealOutput crossAreas_2[ns[1],ns[2] + 1]
    "Cross sectional area of unit volume faces perpendicular to dimension-2"
    annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  output SI.Length dlengths_2[ns[1],ns[2]] "Unit cell length in dimension-2"
    annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  SI.Volume V_total=sum(Vs) "Total volume of component";
  SI.Area surfaceAreas_3a[ns[1],ns[2]]
    "Surface area in non-discretized dimension 3a";
  SI.Area surfaceAreas_3b[ns[1],ns[2]]
    "Surface area in non-discretized dimension 3b";
  SI.Area surfaceAreas_3[ns[1],ns[2]]={{surfaceAreas_3a[i, j] + surfaceAreas_3b[
      i, j] for j in 1:ns[2]} for i in 1:ns[1]}
    "Dimension 3 discretized surface area";
  SI.Area surfaceArea_total=sum(surfaceAreas_3) "Total surface area";
  SI.Length cs_1[ns[1],ns[2]]
    "Unit cell centers dimension-1 cartesian coordinate";
  SI.Length cs_2[ns[1],ns[2]]
    "Unit cell centers dimension-2 cartesian coordinate";
  annotation (
    defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={Bitmap(extent={
              {-116,-100},{116,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/Geometry_genericVolume.jpg")}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Volumes, faces and outer areas of a body divided into nodes along two dimensions. The first index of an array counts the nodes of dimension 1, the second those of dimension 2.</p>
<h4>Use</h4>
<ul>
<li><code>PartialGeometry_1D</code> has the rules that all geometries share: node sizes given as arrays, angles, sides a and b and the faces between nodes.</li>
<li>A class that extends this one gives the volumes, the face areas and node lengths of both dimensions, the areas of the two sides of the dimension that is not divided, and the centers.</li>
<li>A closed path is one that returns to its start, such as a full circle. A class that extends this one has to set every element of <code>closedDim_1</code> and the like, to true or false, and sets <code>hasPoles_1</code> and the like where the closed path runs over the poles of a sphere.</li>
<li><code>surfaceArea_total</code> has only the two sides of the dimension that is not divided.</li>
</ul>
</html>"));
end PartialGeometry_2D;
