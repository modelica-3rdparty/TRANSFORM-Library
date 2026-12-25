within TRANSFORM.Math.Examples;
model check_regExponent "Power function with a cubic near zero, next to the exact power"
  extends TRANSFORM.Icons.Example;
  parameter Real deltax=1;
  parameter Real z = 0.5;
  Real y_act=sign(x.y)*abs(x.y)^z "Exact power";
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
  y = regExponent_cinterp(x=x.y, deltax=deltax,z=z);
  dy = der(y);

  annotation (experiment(StopTime=2), Documentation(info="<html>
<p>For arguments smaller than <code>deltax</code> a cubic replaces the power, so that the slope at zero stays finite. From <code>deltax</code> on, <code>y</code> is the exact power <code>y_act</code>.</p>
<p>Adapted from Buildings Library</p>
</html>"));
end check_regExponent;
