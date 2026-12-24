within TRANSFORM.Math;
function arrheniusEquation "Arrhenius equation y = A*exp(-(Ea/(R*T))^beta)"
  extends TRANSFORM.Icons.Function;
  input SI.Temperature T "Temperature";
  input Real A "Pre-exponential factor";
  input SI.MolarEnergy Ea "Activation energy";
  input SI.MolarHeatCapacity R = Modelica.Constants.R "Universal gas constant";
  input Real beta = 1.0 "Exponent of Ea/(R*T)";
  output Real y "Result";
algorithm
 y :=A .* exp(-(Ea ./ (R .* T)) .^ beta);
 annotation(smoothOrder=4, Documentation(info="<html>
<p>Rate constant that rises with the temperature by the Arrhenius equation, with an exponent on the exponential term. The result has the unit of <code>A</code>.</p>
<h4>Equations</h4>
<pre>y = A*exp(-(Ea/(R*T))^beta)</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>beta</code> is not the exponent of the temperature in the modified Arrhenius equation <code>A*T^n*exp(-Ea/(R*T))</code>. For that one, put <code>T^n</code> into <code>A</code>.</li>
<li><code>Ea</code> and <code>R</code> must refer to the same amount: per mole with the default <code>R</code>.</li>
<li>With a <code>beta</code> that is not a whole number <code>Ea</code> must not be negative.</li>
</ul>
</html>"));
end arrheniusEquation;
