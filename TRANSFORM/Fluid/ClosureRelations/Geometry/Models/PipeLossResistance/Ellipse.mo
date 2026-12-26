within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance;
model Ellipse "Ellipse"
  // Source: Idelčik, I. E. & Ginevskiĭ, A. S. Handbook of hydraulic resistance. (Begell House, 2007).
  // Diagram 2.6 - Non-circular correction factor for stabilized flow - Ellipse
  input SI.Length a0=0.01 "Major radial dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length b0=0.02 "Minor radial dimension"
    annotation (Dialog(group="Inputs"));
  extends PartialGeometry(
    final dimension=4*crossArea/perimeter,
    final crossArea=Modelica.Constants.pi*a0*b0,
    final perimeter=Modelica.Constants.pi*(a0+b0)*(1+3*(a0-b0)^2/(a0+b0)^2/(10+(4-3*(a0-b0)^2/(a0+b0)^2)^(0.5))));
equation
  ks[1] = 0.125*(dimension/b0)^2*(1+(b0/a0)^2);
  ks[2] = 1.0;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Pipe with an elliptic section. <code>a0</code> and <code>b0</code> are half the axes; either one may be the longer.</p>
<h4>Equations</h4>
<pre>crossArea = pi*a0*b0
perimeter = pi*(a0 + b0)*(1 + 3*h/(10 + sqrt(4 - 3*h))),   h = ((a0 - b0)/(a0 + b0))^2
ks[1] = dimension^2/8*(1/a0^2 + 1/b0^2)
ks[2] = 1</pre>
<p>The perimeter is the second approximation of Ramanujan. The laminar factor <code>ks[1]</code> is the exact solution of laminar flow in an ellipse. In turbulent flow the friction factor is that of a round pipe with the same hydraulic diameter.</p>
<p><img src=\"modelica://TRANSFORM/Resources/Images/Information/Resistences_ Geometry_PipeLoss_Ellipse.jpg\"/></p>
<h4>References</h4>
<p>Idelchik, I. E. and Ginevskii, A. S. <i>Handbook of Hydraulic Resistance</i>, diagram 2.6. Begell House, 2007.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/Geometry/Models/PipeLossResistance/Ellipse.html\">Section of a pipe with friction only</a> (web page).</p>
</html>"));
end Ellipse;
