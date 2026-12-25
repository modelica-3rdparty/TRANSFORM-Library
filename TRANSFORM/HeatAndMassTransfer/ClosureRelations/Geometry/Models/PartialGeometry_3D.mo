within TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
partial model PartialGeometry_3D "Base geometry model divided in three dimensions"
  parameter Integer figure=1 "Index for Icon figure" annotation (choices(
      choice=1 "Plane",
      choice=2 "Cylinder",
      choice=3 "Sphere"));
  parameter Integer ns[3](each min=1) = {1,1,1}
    "# of nodes in each dimension {1,2,3}";
  final parameter Integer n_total=ns[1]*ns[2]*ns[3] "Total # of nodes";
  parameter Boolean closedDim_1[ns[2],ns[3]](each fixed=false) "= true if the conduction path of dimension 1 is closed on itself" annotation(Dialog(tab="Internal Interface"));
  parameter Boolean closedDim_2[ns[1],ns[3]](each fixed=false) "= true if the conduction path of dimension 2 is closed on itself" annotation(Dialog(tab="Internal Interface"));
  parameter Boolean closedDim_3[ns[1],ns[2]](each fixed=false) "= true if the conduction path of dimension 3 is closed on itself" annotation(Dialog(tab="Internal Interface"));
  parameter Boolean hasPoles_1=false "= true if a closed path of dimension 1 runs from pole to pole of a sphere instead of around the axis" annotation(Dialog(tab="Internal Interface"));
  parameter Boolean hasPoles_2=false "= true if a closed path of dimension 2 runs from pole to pole of a sphere instead of around the axis" annotation(Dialog(tab="Internal Interface"));
  parameter Boolean hasPoles_3=false "= true if a closed path of dimension 3 runs from pole to pole of a sphere instead of around the axis" annotation(Dialog(tab="Internal Interface"));
  output SI.Volume Vs[ns[1],ns[2],ns[3]] "Unit volumes" annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  output SI.Area crossAreas_1[ns[1] + 1,ns[2],ns[3]]
    "Cross sectional area of unit volume faces perpendicular to dimension-1"
    annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  output SI.Length dlengths_1[ns[1],ns[2],ns[3]]
    "Unit cell length in dimension-1" annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  output SI.Area crossAreas_2[ns[1],ns[2] + 1,ns[3]]
    "Cross sectional area of unit volume faces perpendicular to dimension-2"
    annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  output SI.Length dlengths_2[ns[1],ns[2],ns[3]]
    "Unit cell length in dimension-2" annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  output SI.Area crossAreas_3[ns[1],ns[2],ns[3] + 1]
    "Cross sectional area of unit volume faces perpendicular to dimension-3"
    annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  output SI.Length dlengths_3[ns[1],ns[2],ns[3]]
    "Unit cell length in dimension-3" annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  SI.Volume V_total=sum(Vs) "Total volume of component";
  SI.Length cs_1[ns[1],ns[2],ns[3]]
    "Unit cell centers dimension-1 cartesian coordinate";
  SI.Length cs_2[ns[1],ns[2],ns[3]]
    "Unit cell centers dimension-2 cartesian coordinate";
  SI.Length cs_3[ns[1],ns[2],ns[3]]
    "Unit cell centers dimension-3 cartesian coordinate";
  annotation (
    defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={Bitmap(extent={
              {-116,-100},{116,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/Geometry_genericVolume.jpg")}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Volumes and faces of a body divided into nodes along three dimensions. The indices of an array count the nodes of dimension 1, 2 and 3, in that order. All outer sides belong to a divided dimension, so there are no separate surface areas: they are the first and last faces in <code>crossAreas_1</code> to <code>crossAreas_3</code>.</p>
<h4>Use</h4>
<ul>
<li><code>PartialGeometry_1D</code> has the rules that all geometries share: node sizes given as arrays, angles, sides a and b and the faces between nodes.</li>
<li>A class that extends this one gives the volumes, the face areas and node lengths of the three dimensions, and the centers.</li>
<li>A closed path is one that returns to its start, such as a full circle. A class that extends this one has to set every element of <code>closedDim_1</code> and the like, to true or false, and sets <code>hasPoles_1</code> and the like where the closed path runs over the poles of a sphere.</li>
</ul>
</html>"));
end PartialGeometry_3D;
