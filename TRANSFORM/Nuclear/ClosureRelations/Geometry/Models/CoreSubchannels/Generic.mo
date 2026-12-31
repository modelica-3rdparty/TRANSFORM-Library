within TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels;
model Generic "Generic | Channel and pin dimensions"
  import Modelica.Constants.pi;
  parameter Integer nRegions = 1 "# of pin regions" annotation(Dialog(tab="Internal Interface"));
  parameter Integer nV=4 "# of discrete axial volumes";
  parameter Integer nSurfaces=1 "# of heat and mass transfer surfaces";
  parameter Real nPins = 1 "# of fuel pins cooled by one channel";
  parameter Real nPins_nonFuel = 0 "# of unheated pins per channel (e.g., guide tubes)";
  parameter Integer nRs[nRegions]=fill(3,nRegions) "# of radial nodes in each region";
  input SI.Length dimension = 4*crossArea/perimeter "Characteristic dimension; or give crossArea and perimeter" annotation(Dialog(group="Inputs"));
  input SI.Area crossArea = pi*dimension*dimension/4 "Cross-sectional flow area of one channel" annotation(Dialog(group="Inputs"));
  input SI.Length perimeter=4*crossArea/dimension "Wetted perimeter of one channel" annotation(Dialog(group="Inputs"));
  input SI.Length perimeter_duct=0 "Part of perimeter that is the wall of a duct or channel box" annotation(Dialog(group="Inputs"));
  input SI.Length length = 1.0 "Channel length" annotation(Dialog(group="Inputs"));
  input SI.Height roughness = 2.5e-5 "Average heights of surface asperities" annotation(Dialog(group="Inputs"));
  input SI.Area surfaceArea[nSurfaces]={2*pi*rs_outer[end]*length*nPins}
    "Area of each transfer surface of one channel" annotation (Dialog(group="Inputs"));
  // Static head
  input SI.Angle angle=0.0 "Vertical angle from the horizontal (-pi/2 < x <= pi/2)"
    annotation (Dialog(group="Inputs Elevation"));
  input SI.Length dheight= length*sin(angle)
    "Height(port_b) - Height(port_a), split evenly over the volumes"
    annotation (Dialog(group="Inputs Elevation"));
  input SI.Length height_a=0
    "Elevation at port_a, for reference only"
    annotation (Dialog(group="Inputs Elevation"));
  input SI.Length rs_outer[nRegions]={if i == 1 then 0.01 else rs_outer[i-1] + 0.001 for i in 1:nRegions} "Outer radius of each region, from the center out"
    annotation (Dialog(group="Inputs Solid Media"));
equation
  assert(dimension > 0, "Characteristic dimension must be > 0");
  assert(abs(perimeter - pi*dimension) <= 0.01*pi*dimension or abs(crossArea - pi*dimension^2/4) > 1e-6*crossArea, "crossArea is the area of a circle, but perimeter is not the circumference of that circle. With dimension and perimeter alone the area is that of a circle: give crossArea and one of the two.",
    AssertionLevel.warning);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-100,-100},{100,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/Geometry_genericVolume.jpg")}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Dimensions of one coolant channel and of the pins it cools. Give <code>crossArea</code> and one of <code>perimeter</code> and <code>dimension</code>; only a circular channel needs no more than <code>dimension</code>. Do not give <code>dimension</code> and <code>perimeter</code> alone: <code>crossArea</code> would be that of a circle, and a warning says so when the two differ from a circle by more than 1 %.</p>
<ul>
<li><code>surfaceArea</code> is the heated surface, that of the fuel pins; <code>perimeter</code> is the wetted one and includes the unheated pins and walls.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Nuclear/ClosureRelations/Geometry/Models/CoreSubchannels/Generic.html\">Geometry of a coolant channel between fuel rods</a> (web page).</p>
</html>"));
end Generic;
