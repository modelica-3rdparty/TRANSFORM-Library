within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger;
model GenericHX "Generic heat exchanger | Values for each volume"
  import TRANSFORM.Math.fillArray_1D;
  parameter Integer nV(min=1) = 1 "# of volumes on each side";
  parameter Integer nSurfaces_shell=1 "# of heat and mass transfer surfaces"
  annotation (Dialog(tab="Shell Side"));
  input SI.Length dimensions_shell[nV]= 4*crossAreas_shell ./ perimeters_shell
    "Characteristic dimensions; or give the areas and perimeters"
    annotation (Dialog(tab="Shell Side",group="Inputs"));
  input SI.Area crossAreas_shell[nV]=0.25*pi*dimensions_shell .* dimensions_shell
    "Cross-sectional flow area of each volume"
    annotation (Dialog(tab="Shell Side",group="Inputs"));
  input SI.Length perimeters_shell[nV]=4*crossAreas_shell ./ dimensions_shell
    "Wetted perimeter of each volume"
    annotation (Dialog(tab="Shell Side",group="Inputs"));
  input SI.Length dlengths_shell[nV]=ones(nV) "Length of each volume"
    annotation (Dialog(tab="Shell Side",group="Inputs"));
  input SI.Height[nV] roughnesses_shell=fill(2.5e-5, nV)
    "Average heights of surface asperities"
    annotation (Dialog(tab="Shell Side",group="Inputs"));
  input SI.Area surfaceAreas_shell[nV,nSurfaces_shell]={{if j == 1 then pi*dimensions_tube_outer[i]*dlengths_tube[i]*nTubes else 0 for j in 1:nSurfaces_shell} for i in 1:nV}
    "Area of each transfer surface in each volume, all tubes"
    annotation (Dialog(tab="Shell Side",group="Inputs"));
  // Elevation
  input SI.Angle[nV] angles_shell=fill(0,nV) "Vertical angle from the horizontal  (-pi/2 < x <= pi/2)"
    annotation (Dialog(tab="Shell Side",group="Inputs Elevation"));
  input SI.Length[nV] dheights_shell=dlengths_shell.*sin(angles_shell)  "Height(port_b) - Height(port_a) of each volume"
    annotation (Dialog(tab="Shell Side",group="Inputs Elevation"));
  input SI.Length height_a_shell=0
    "Elevation at port_a, for reference only"
    annotation (Dialog(tab="Shell Side",group="Inputs Elevation"));
  output SI.Length height_b_shell=height_a_shell + sum(dheights_shell)
    "Elevation at port_b, for reference only"
    annotation (Dialog(tab="Shell Side",group="Inputs Elevation", enable=false));
  // Tube Side
  parameter Real nTubes=1 "# of tubes per heat exchanger" annotation (Dialog(tab="Tube Side"));
  parameter Integer nR(min=1) = 1 "# of radial nodes in the tube wall" annotation(Dialog(tab="Tube Side"));
  parameter Integer nSurfaces_tube=1 "# of heat and mass transfer surfaces"
  annotation (Dialog(tab="Tube Side"));
  input SI.Length dimensions_tube[nV]= 4*crossAreas_tube ./ perimeters_tube
    "Characteristic dimensions; or give the areas and perimeters"
    annotation (Dialog(tab="Tube Side",group="Inputs"));
  input SI.Area crossAreas_tube[nV]=0.25*pi*dimensions_tube .* dimensions_tube
    "Cross-sectional flow area of one tube in each volume"
    annotation (Dialog(tab="Tube Side",group="Inputs"));
  input SI.Length perimeters_tube[nV]=4*crossAreas_tube ./ dimensions_tube
    "Wetted perimeter of one tube in each volume"
    annotation (Dialog(tab="Tube Side",group="Inputs"));
  input SI.Length dlengths_tube[nV]=ones(nV) "Length of each volume"
    annotation (Dialog(tab="Tube Side",group="Inputs"));
  input SI.Height[nV] roughnesses_tube=fill(2.5e-5, nV)
    "Average heights of surface asperities"
    annotation (Dialog(tab="Tube Side",group="Inputs"));
  input SI.Area surfaceAreas_tube[nV,nSurfaces_tube]={{if j ==1 then perimeters_tube[i]* dlengths_tube[i] else 0 for j in 1:nSurfaces_tube} for i in 1:nV}
    "Area of each transfer surface in each volume, one tube"
    annotation (Dialog(tab="Tube Side",group="Inputs"));
  // Elevation
  input SI.Angle[nV] angles_tube=fill(0,nV) "Vertical angle from the horizontal  (-pi/2 < x <= pi/2)"
    annotation (Dialog(tab="Tube Side",group="Inputs Elevation"));
  input SI.Length[nV] dheights_tube=dlengths_tube.*sin(angles_tube)  "Height(port_b) - Height(port_a) of each volume"
    annotation (Dialog(tab="Tube Side",group="Inputs Elevation"));
  input SI.Length height_a_tube=0
    "Elevation at port_a, for reference only"
    annotation (Dialog(tab="Tube Side",group="Inputs Elevation"));
  output SI.Length height_b_tube=height_a_tube + sum(dheights_tube)
    "Elevation at port_b, for reference only"
    annotation (Dialog(tab="Tube Side",group="Inputs Elevation", enable=false));
  // Tube Wall
  input SI.Length ths_wall[nV]=fill(0.001, nV)
    "Tube wall thickness in each volume"
    annotation (Dialog(tab="Tube Side",group="Inputs: Tube Wall"));
  input SI.Length drs[nR,nV](each min=0) = fillArray_1D(ths_wall/nR, nR) "Radial thickness of each tube wall node"
    annotation (Dialog(tab="Tube Side", group="Inputs: Tube Wall"));
  parameter Boolean use_flatWall=false "= true if the wall is flat, not a round tube"
    annotation (Dialog(tab="Tube Side", group="Inputs: Tube Wall"));
  input SI.Length widths_wall[nV]=perimeters_tube "Flat wall width of one tube in each volume"
    annotation (Dialog(tab="Tube Side", group="Inputs: Tube Wall", enable=use_flatWall));
  // A flat wall is a narrow sector (less than 1 rad) of a cylinder at least 100 times as wide as the wall is thick.
  SI.Length r_inner_wall = if use_flatWall then sum(widths_wall)/nV + 99.5*sum(drs)/nV else 0.5*sum(dimensions_tube)/nV "Inner radius of the wall, average";
  SI.Length r_outer_wall = if use_flatWall then sum(widths_wall)/nV + 100.5*sum(drs)/nV else 0.5*sum(dimensions_tube_outer)/nV "Outer radius of the wall, average";
  SI.Angle angles_wall[nV] = if use_flatWall then 2*widths_wall/(r_inner_wall + r_outer_wall) else fill(2*pi, nV) "Angle of the wall around its axis";
  SI.Length dimensions_tube_outer[nV] = {dimensions_tube[i] + 2*sum(drs[:,i]) for i in 1:nV} "Tube outer diameter in each volume";
  SI.Length D_o_tube = sum(dimensions_tube_outer)/nV "Average outer diameter of the tubes";
equation
  for i in 1:nV loop
    assert(dimensions_shell[i] > 0, "Characteristic dimension must be > 0");
    assert(dlengths_shell[i] >= abs(dheights_shell[i]), "Geometry dlengths_shell must be greater or equal to abs(dheights_shell)");
    assert(dimensions_shell[i] > 0, "Characteristic dimension must be > 0");
    assert(dlengths_shell[i] >= abs(dheights_shell[i]), "Geometry dlengths_shell must be greater or equal to abs(dheights_shell)");
    assert(dimensions_tube[i] > 0, "Characteristic dimension must be > 0");
    assert(dlengths_tube[i] >= abs(dheights_tube[i]), "Geometry dlengths_tube must be greater or equal to abs(dheights_tube)");
    assert(dimensions_tube[i] > 0, "Characteristic dimension must be > 0");
    assert(dlengths_tube[i] >= abs(dheights_tube[i]), "Geometry dlengths_tube must be greater or equal to abs(dheights_tube)");
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
                                                                Bitmap(extent={{
              -100,-100},{100,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/Geometry_genericVolume.jpg")}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Shell and tube sides of a heat exchanger, divided into the same number of volumes. The tube-side values are those of one tube, the shell-side values those of the whole shell with all <code>nTubes</code> tubes in it.</p>
</html>"));
end GenericHX;
