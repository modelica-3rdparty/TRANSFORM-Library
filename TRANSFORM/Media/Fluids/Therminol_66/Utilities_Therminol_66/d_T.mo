within TRANSFORM.Media.Fluids.Therminol_66.Utilities_Therminol_66;
function d_T "Density of Therminol 66"
  input SI.Temperature T "Temperature";
  output SI.Density d "Density";
algorithm
  d :=-0.614254*(T-273.15) - 0.000321*(T-273.15)^2.0 + 1020.62;
  annotation (Documentation(info="<html>
<p>Density of liquid Therminol 66, in kg/m3:</p>
<p><code>d = 1020.62 - 0.614254*t - 0.000321*t^2</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>t</code> is the temperature in degrees Celsius.</li>
<li>Equation of the supplier [Solutia1998]. It agrees with the table there within 0.1 % from 30 to 345 &deg;C and 0.4 % from 0 to 380 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Solutia1998] Solutia. <i>Therminol 66: High Performance Highly Stable Heat Transfer Fluid</i>. 1998.</p>
</html>"));
end d_T;
