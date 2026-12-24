within TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels;
model Assembly "Assembly | Pin bundle in a square or hexagonal duct"
  input SI.Length width_FtoF_inner = 0.1 "Distance between opposite inner walls of the duct" annotation(Dialog(group="Inputs"));
  input SI.Length D_wireWrap = 0 "Wire wrap diameter" annotation(Dialog(group="Inputs"));
  extends TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels.Generic(
  final dimension = 4*crossArea/perimeter,
  final crossArea = crossArea_empty - pi*rs_outer[end]^2*(nPins+nPins_nonFuel) - 0.25*pi*D_wireWrap^2*nPins,
  final perimeter = perimeter_empty + 2*pi*rs_outer[end]*(nPins+nPins_nonFuel) + pi*D_wireWrap*nPins,
  surfaceArea={2*pi*rs_outer[end]*length*nPins});
  parameter String assemblyType = "Square" "Shape of the duct" annotation(choices(choice="Square",choice="Hexagonal"),Evaluate=true);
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
  else
    assert(false,"Unknown assemblyType: choose Square or Hexagonal");
  end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>One channel is the inside of a square or hexagonal duct with all its pins; <code>nPins</code> and <code>nPins_nonFuel</code> are the numbers in one duct.</p>
<h4>Equations</h4>
<pre>crossArea = A - pi*r^2*(nPins + nPins_nonFuel) - pi/4*D_wireWrap^2*nPins
perimeter = U + 2*pi*r*(nPins + nPins_nonFuel) + pi*D_wireWrap*nPins
surfaceArea = 2*pi*r*length*nPins</pre>
<p>with <code>r = rs_outer[end]</code> and the width <code>w = width_FtoF_inner</code>. A square duct has <code>A = w^2</code> and <code>U = 4*w</code>, a hexagonal one <code>A = sqrt(3)/2*w^2</code> and <code>U = 2*sqrt(3)*w</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The inner wall of the duct counts as wetted; for an assembly without a duct, use <code>Generic</code>.</li>
<li>The pins without fuel have the same outer radius as the fuel pins and no wire wrap.</li>
</ul>
</html>"));
end Assembly;
