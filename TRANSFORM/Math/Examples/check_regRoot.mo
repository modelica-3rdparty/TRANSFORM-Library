within TRANSFORM.Math.Examples;
model check_regRoot "Square root with a cubic near zero, next to the exact root"
  extends TRANSFORM.Icons.Example;
  parameter Real deltax=1;
  Real y_act=sqrt(x.y);
  Real y;
  Real dy;
  Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={y,dy})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  Modelica.Blocks.Sources.Trapezoid x(
    amplitude=2,
    rising=0.5,
    width=0,
    falling=0.5,
    period=1) annotation (Placement(transformation(extent={{-10,-8},{10,12}})));
equation
  y = regRoot_cinterp(x=x.y, deltax=deltax);
  dy = der(y);
  annotation (experiment(StopTime=2), Documentation(info="<html>
<p>For arguments smaller than <code>deltax</code> the result <code>y</code> differs on purpose from the exact root <code>y_act</code>: a cubic replaces the root there.</p>
<p>Adapted from Buildings Library</p>
</html>"));
end check_regRoot;
