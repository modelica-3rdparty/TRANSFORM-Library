within TRANSFORM.Math.Examples;
model check_regExponent "Power function with a cubic near zero, next to the exact power"
  extends TRANSFORM.Icons.Example;
  parameter Real deltax=1;
  parameter Real z = 1;
  Real y_act=x.y^z;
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
<p>With the default <code>z</code> = 1 the function returns its argument. Set another exponent to see the cubic that replaces the power for arguments smaller than <code>deltax</code>.</p>
<p>Adapted from Buildings Library</p>
</html>"));
end check_regExponent;
