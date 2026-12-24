within TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
partial model PartialGeometry_1D "Base geometry model divided in one dimension"
  parameter Integer figure=1 "Index for Icon figure" annotation (choices(
      choice=1 "Plane",
      choice=2 "Cylinder",
      choice=3 "Sphere"));
  parameter Integer ns[1](each min=1) = {1} "# of nodes in each dimension {1}";
  final parameter Integer n_total=ns[1] "Total # of nodes";
  parameter Boolean closedDim_1(fixed=false) "= true if the conduction path of dimension 1 is closed on itself" annotation(Dialog(tab="Internal Interface"));
  output SI.Volume Vs[ns[1]] "Unit volumes" annotation (Dialog(
      tab="Internal Interface",
      group="Outputs",
      enable=false));
  output SI.Area crossAreas_1[ns[1] + 1]
    "Cross sectional area of unit volume faces perpendicular to dimension-1"
    annotation (Dialog(
      group="Outputs",
      tab="Internal Interface",
      enable=false));
  output SI.Length dlengths_1[ns[1]] "Unit cell length in dimension-1"
    annotation (Dialog(
      group="Outputs",
      tab="Internal Interface",
      enable=false));
  SI.Volume V_total=sum(Vs) "Total volume of component";
  SI.Area surfaceAreas_2a[ns[1]] "Surface area in non-discretized dimension 2a";
  SI.Area surfaceAreas_2b[ns[1]] "Surface area in non-discretized dimension 2b";
  SI.Area surfaceAreas_3a[ns[1]] "Surface area in non-discretized dimension 3a";
  SI.Area surfaceAreas_3b[ns[1]] "Surface area in non-discretized dimension 3b";
  SI.Area surfaceAreas_2[ns[1]]={surfaceAreas_2a[i] + surfaceAreas_2b[i] for i in
          1:ns[1]} "Dimension 2 discretized surface area";
  SI.Area surfaceAreas_3[ns[1]]={surfaceAreas_3a[i] + surfaceAreas_3b[i] for i in
          1:ns[1]} "Dimension 3 discretized surface area";
  SI.Area surfaceAreas_23[ns[1]]={surfaceAreas_2[i] + surfaceAreas_3[i] for i in
          1:ns[1]} "Dimension 2 and 3 total discretized surface area";
  SI.Area surfaceArea_total=sum(surfaceAreas_23) "Total surface area";
  SI.Length cs_1[ns[1]] "Unit cell centers dimension-1 cartesian coordinate";
  annotation (
    defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={Bitmap(extent={{
              -116,-100},{116,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/Geometry_genericVolume.jpg")}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Volumes, faces and outer areas of a body divided into nodes along one dimension. These rules also hold for the geometries divided in two and three dimensions.</p>
<h4>Use</h4>
<ul>
<li>An array of node sizes (<code>dxs</code>, <code>dys</code>, <code>dzs</code>, <code>drs</code>, <code>dthetas</code> or <code>dphis</code>) replaces the overall length or angle. With <code>drs</code> set, the nodes start at <code>r_inner</code> and <code>r_outer</code> has no effect.</li>
<li><code>angle_theta</code> runs around the axis, <code>angle_phi</code> starts at a pole of the sphere: a smaller <code>angle_phi</code> leaves a cap around that pole, not a band around the equator.</li>
<li>Where neighboring nodes have a different cross-section, the face between them has that of the node with the higher number, not a mean value.</li>
<li>Side a of a dimension is its lower end and side b its upper end. <code>surfaceAreas_2</code> and <code>surfaceAreas_3</code> add both: for the outer surface of <code>Cylinder_1D_z</code> alone, take <code>surfaceAreas_2b</code>.</li>
<li><code>surfaceArea_total</code> adds the sides of the dimensions that are not divided. The two end faces of a divided dimension are not in it.</li>
<li><code>cs_1</code> to <code>cs_3</code> are x, y or z of the center of a volume, not its radius: in one volume that goes all around the axis, the center angle is 180 degrees and x is negative. For the radius, use <code>rs</code>.</li>
</ul>
</html>"));
end PartialGeometry_1D;
