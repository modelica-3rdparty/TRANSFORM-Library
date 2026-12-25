within TRANSFORM.Media.Fluids.Therminol_66.Utilities_Therminol_66;
function cp_T "Specific heat capacity of Therminol 66"
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp :=1e3*(0.003313*(T-273.15) + 0.0000008970785*(T-273.15)^2 + 1.496005);
  annotation (Documentation(info="<html>
<p>Specific heat capacity of liquid Therminol 66, in J/(kg.K):</p>
<p><code>cp = 1000*(1.496005 + 0.003313*t + 8.970785e-7*t^2)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>t</code> is the temperature in degrees Celsius.</li>
<li>Equation of the supplier [Solutia1998]. It agrees with the table there within 0.2 % from 0 to 380 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Solutia1998] Solutia. <i>Therminol 66: High Performance Highly Stable Heat Transfer Fluid</i>. 1998.</p>
</html>"));
end cp_T;
