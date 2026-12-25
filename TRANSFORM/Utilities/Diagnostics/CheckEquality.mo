within TRANSFORM.Utilities.Diagnostics;
block CheckEquality "Difference of two signals, 0 below a threshold"
  extends Modelica.Blocks.Icons.Block;
  parameter Real threshold(min=0) = 1e-2 "Difference below which the output is 0";
  Modelica.Blocks.Interfaces.RealInput u1 "First value to check"
    annotation (Placement(transformation(extent={{-140,40},{-100,80}})));
  Modelica.Blocks.Interfaces.RealInput u2 "Second value to check"
    annotation (Placement(transformation(extent={{-140,-80},{-100,-40}})));
  Modelica.Blocks.Interfaces.RealOutput y "Difference u2 - u1, or 0 below threshold"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
equation
  y = noEvent(if abs(u2-u1)<threshold  then 0 else u2-u1);
annotation (
defaultComponentName="check",
Documentation(info="<html>
<p>Shows by how much two signals differ: the output is 0 where <code>abs(u1 - u2) &lt; threshold</code>, otherwise <code>u2 - u1</code>. To stop the simulation instead, use <a href=\"modelica://TRANSFORM.Utilities.Diagnostics.AssertEquality\">AssertEquality</a>.</p>
</html>",
revisions="<html>
</html>"),
    Icon(graphics={
        Text(
          extent={{-62,-38},{54,-68}},
          textColor={0,0,255},
          textString="%threshold"),
               Text(
          extent={{-100,20},{100,-20}},
          textColor={0,0,0},
          textString="u1 = u2 ?")}));
end CheckEquality;
