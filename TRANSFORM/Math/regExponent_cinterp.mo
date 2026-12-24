within TRANSFORM.Math;
function regExponent_cinterp
 "Power x^z of both signs of x with a cubic near 0"
 extends TRANSFORM.Icons.Function;
 input Real x "Base of the power";
 input Real deltax=0.01 "Interpolation interval near 0";
 input Real z(max=3) = 0.5 "Exponent";
 output Real y "Power, or cubic near 0";
protected
 Real C3;
 Real C1;
 Real deltax_abs;
algorithm
 deltax_abs := abs(deltax);
 if (x > deltax_abs) then
   y := x^z;
 elseif (x < -deltax_abs) then
   y := -(-x)^z;
 else
   C1 := deltax_abs^(z - 1)*(3 - z)/2;
   C3 := deltax_abs^(z - 3)*(z - 1)/2;
   y := (C1 + C3*x*x)*x;
 end if;

  annotation (derivative(
      zeroDerivative=deltax,
      zeroDerivative=z) = regExponent_cinterp_der,
    Documentation(info="<html>
<p>Power <code>sign(x)*abs(x)^z</code> with a cubic in place of the power between <code>-deltax</code> and <code>deltax</code>, so that the slope at zero has a value, for example for a flow from a pressure difference that changes its sign.</p>
<h4>Equations</h4>
<pre>y = (C1 + C3*x^2)*x   for abs(x) &lt;= deltax
C1 = (3 - z)/2*deltax^(z - 1)
C3 = (z - 1)/2*deltax^(z - 3)</pre>
<p>The cubic has the value and the slope of the power at <code>deltax</code>. <code>C1</code> is the slope at zero.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Between <code>-deltax</code> and <code>deltax</code> the result is not the power: choose <code>deltax</code> well below the values that matter.</li>
<li><code>deltax</code> must not be zero. Its sign does not matter.</li>
<li><code>z</code> is greater than 0 and at most 3.</li>
</ul>
</html>"));
end regExponent_cinterp;
