within TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels;
model Assembly "Assembly | Pin bundle in a duct"
  input SI.Length width_FtoF_inner = 0.1 "Distance between opposite inner walls of the duct; of the whole hexagon for a part of one, diameter of a circle" annotation(Dialog(group="Inputs"));
  input SI.Length D_wireWrap = 0 "Wire wrap diameter" annotation(Dialog(group="Inputs"));
  extends TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels.Generic(
  final dimension = 4*crossArea/perimeter,
  final crossArea = crossArea_empty - pi*rs_outer[end]^2*(nPins+nPins_nonFuel) - 0.25*pi*D_wireWrap^2*nPins,
  final perimeter = perimeter_empty + 2*pi*rs_outer[end]*(nPins+nPins_nonFuel) + pi*D_wireWrap*nPins,
  surfaceArea={2*pi*rs_outer[end]*length*nPins},
  final perimeter_duct = perimeter_empty);
  parameter String assemblyType = "Square" "Shape of the duct" annotation(choices(choice="Square",choice="Hexagonal",choice="Circular",choice="Trapezoidal" "Trapezoidal: half of a hexagon",choice="Rhombic" "Rhombic: third of a hexagon",choice="Triangular" "Triangular: sixth of a hexagon"),Evaluate=true);
protected
  SI.Area crossArea_empty "Cross-sectional area inside the duct";
  SI.Length perimeter_empty "Inner perimeter of the duct";
equation
  if assemblyType == "Square" then
    crossArea_empty = width_FtoF_inner^2;
    perimeter_empty = 4*width_FtoF_inner;
  elseif assemblyType == "Hexagonal" then
    crossArea_empty = 0.5*3*sqrt(3)*(width_FtoF_inner/sqrt(3))^2;
    perimeter_empty = 6*(width_FtoF_inner/sqrt(3));
  elseif assemblyType == "Circular" then
    crossArea_empty = 0.25*pi*width_FtoF_inner^2;
    perimeter_empty = pi*width_FtoF_inner;
  elseif assemblyType == "Trapezoidal" then
    crossArea_empty = 0.5*0.5*3*sqrt(3)*(width_FtoF_inner/sqrt(3))^2;
    perimeter_empty = 5*(width_FtoF_inner/sqrt(3));
  elseif assemblyType == "Rhombic" then
    crossArea_empty = 0.5*3*sqrt(3)*(width_FtoF_inner/sqrt(3))^2/3;
    perimeter_empty = 4*(width_FtoF_inner/sqrt(3));
  elseif assemblyType == "Triangular" then
    crossArea_empty = 0.5*3*sqrt(3)*(width_FtoF_inner/sqrt(3))^2/6;
    perimeter_empty = 3*(width_FtoF_inner/sqrt(3));
  else
    assert(false,"Unknown assemblyType: choose Square, Hexagonal, Circular, Trapezoidal, Rhombic or Triangular");
  end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>One channel is the inside of a duct with all its pins; <code>nPins</code> and <code>nPins_nonFuel</code> are the numbers in one duct.</p>
<h4>Equations</h4>
<pre>crossArea = A - pi*r^2*(nPins + nPins_nonFuel) - pi/4*D_wireWrap^2*nPins
perimeter = U + 2*pi*r*(nPins + nPins_nonFuel) + pi*D_wireWrap*nPins
surfaceArea = 2*pi*r*length*nPins</pre>
<p>with <code>r = rs_outer[end]</code> and the width <code>w = width_FtoF_inner</code>. The shape of the duct gives:</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>assemblyType</th><th>A</th><th>U</th></tr>
<tr><td>Square</td><td><code>w^2</code></td><td><code>4*w</code></td></tr>
<tr><td>Hexagonal</td><td><code>sqrt(3)/2*w^2</code></td><td><code>2*sqrt(3)*w</code></td></tr>
<tr><td>Circular, <code>w</code> is the diameter</td><td><code>pi/4*w^2</code></td><td><code>pi*w</code></td></tr>
<tr><td>Trapezoidal, half of the hexagon</td><td><code>sqrt(3)/4*w^2</code></td><td><code>5/sqrt(3)*w</code></td></tr>
<tr><td>Rhombic, a third of it</td><td><code>sqrt(3)/6*w^2</code></td><td><code>4/sqrt(3)*w</code></td></tr>
<tr><td>Triangular, a sixth of it</td><td><code>sqrt(3)/12*w^2</code></td><td><code>sqrt(3)*w</code></td></tr>
</table>
<p>For the last three <code>w</code> is the width of the whole hexagon, between two opposite sides.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The inner wall of the duct counts as wetted on all sides; for an assembly without a duct, use <code>Generic</code>. A part of a hexagonal assembly that is cut only for symmetry has no wall at the cut: use <code>Hexagonal</code> with the whole assembly.</li>
<li>The wire counts as straight along the pin.</li>
<li>The pins without fuel have the same outer radius as the fuel pins and no wire wrap.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Nuclear/ClosureRelations/Geometry/Models/CoreSubchannels/Assembly.html\">Geometry of a coolant channel between fuel rods</a> (web page).</p>
</html>"));
end Assembly;
