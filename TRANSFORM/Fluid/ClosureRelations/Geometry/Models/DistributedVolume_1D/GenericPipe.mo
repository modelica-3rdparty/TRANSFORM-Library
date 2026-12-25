within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
model GenericPipe "Generic | Values for each volume"
  constant Integer figure=1 "Index for Icon figure" annotation (choices(
      choice=1 "Pipe",
      choice=2 "Annulus",
      choice=3 "Duct"));
  parameter Integer nV(min=1) = 1 "# of volumes";
  parameter Integer nSurfaces=1 "# of heat and mass transfer surfaces";
  input SI.Length dimensions[nV]=4*crossAreas ./ perimeters
    "Characteristic dimensions; or give crossAreas and perimeters"
    annotation (Dialog(group="Inputs"));
  input SI.Area crossAreas[nV]=pi*dimensions .* dimensions ./ 4
    "Cross-sectional flow area of each volume"
    annotation (Dialog(group="Inputs"));
  input SI.Length perimeters[nV]=4*crossAreas ./ dimensions
    "Wetted perimeter of each volume"
    annotation (Dialog(group="Inputs"));
  input SI.Length dlengths[nV]=ones(nV) "Length of each volume"
    annotation (Dialog(group="Inputs"));
  input SI.Height[nV] roughnesses=fill(2.5e-5, nV)
    "Average heights of surface asperities"
    annotation (Dialog(group="Inputs"));
  input SI.Area surfaceAreas[nV,nSurfaces]={{if j == 1 then perimeters[i]*dlengths[i] else 0 for j in 1:nSurfaces} for i in 1:nV}
    "Area of each transfer surface in each volume"
    annotation (Dialog(group="Inputs"));
  // Elevation
  input SI.Angle[nV] angles(each min=-Modelica.Constants.pi/2-0.01,each max=Modelica.Constants.pi/2+0.01)=fill(0,nV) "Vertical angle from the horizontal (-pi/2 <= x <= pi/2)"
    annotation (Dialog(group="Inputs Elevation"));
  input SI.Length[nV] dheights=dlengths.*sin(angles)  "Height(port_b) - Height(port_a) of each volume"
    annotation (Dialog(group="Inputs Elevation"));
  input SI.Length height_a=0
    "Elevation at port_a, for reference only"
    annotation (Dialog(group="Inputs Elevation"));
  output SI.Length height_b=height_a + sum(dheights)
    "Elevation at port_b, for reference only"
    annotation (Dialog(group="Inputs Elevation", enable=false));
  SI.Volume Vs[nV]=crossAreas .* dlengths "Size of each volume";
  SI.Volume V_total=sum(Vs) "Total fluid volume";
  SI.Area surfaceAreas_nVtotal[nV]={sum(surfaceAreas[i, :]) for i in 1:nV}
    "Total transfer area of each volume";
  SI.Area surfaceArea_total=sum(surfaceAreas_nVtotal) "Total transfer area";
  Real dxs[nV]=dlengths/sum(dlengths) "Fraction of the total length in each volume";
equation
  for i in 1:nV loop
    assert(dimensions[i] > 0, "Characteristic dimension must be > 0");
    assert(abs(perimeters[i] - pi*dimensions[i]) <= 0.01*pi*dimensions[i] or abs(crossAreas[i] - pi*dimensions[i]^2/4) > 1e-6*crossAreas[i], "crossAreas is the area of a circle, but perimeters is not the circumference of that circle. With dimensions and perimeters alone the area is that of a circle: give crossAreas and one of the two.",
      AssertionLevel.warning);
    assert(dlengths[i] >= abs(dheights[i]), "Geometry dlengths must be greater or equal to abs(dheights)");
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-100,-100},{100,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/Geometry_genericVolume.jpg")}),
      Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Shape of a flow path whose volumes may all differ: cross section, length, wall areas and height change of each volume. The straight pipe, the annuli and ducts of this package and the pipes with a wall are built on it.</p>
<h4>Equations</h4>
<pre>dimensions = 4*crossAreas/perimeters
Vs = crossAreas*dlengths
surfaceAreas[:,1] = perimeters*dlengths</pre>
<h4>Use</h4>
<ul>
<li>All values are those of one pipe. The number of parallel pipes is <code>nParallel</code> of the pipe model.</li>
<li>For round volumes give <code>dimensions</code> alone. For another section give <code>crossAreas</code> together with <code>perimeters</code> or <code>dimensions</code>. Do not give <code>dimensions</code> and <code>perimeters</code> alone: the area is then that of a circle, and a warning says so.</li>
<li>By default transfer surface 1 is the whole wetted wall and the others have no area. Set <code>surfaceAreas</code> when the wall is divided or only a part of it transfers heat.</li>
</ul>
</html>"));
end GenericPipe;
